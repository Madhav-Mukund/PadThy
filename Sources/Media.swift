import Foundation

/// What is playing, as far as moving through it goes. Times are in seconds.
struct Playing: Equatable {
    var app: String, pid = 0, title = "", artist = "", album = "", duration: Double, position: Double
    /// How fast it is moving now. 0 while paused.
    var rate = 1.0
    /// Browsers give the same video a new content ID after every jump, so that ID says nothing about the track. These do.
    func same(_ o: Playing) -> Bool {
        app == o.app && pid == o.pid && title == o.title && artist == o.artist && album == o.album && abs(duration - o.duration) < 1
    }
    /// A second short of the end, so that sliding too far doesn't start the next track.
    func clamp(_ t: Double) -> Double { t.isFinite ? min(max(position, duration - 1, 0), max(0, t)) : position }
    /// How far a slide goes. Up to ten minutes, a whole edge is the whole track. Something longer starts at that same speed and gets faster the further the finger is from where it landed, up to an hour for a whole edge.
    /// Moved inwards, distance doesn't matter: it is always a quarter of the starting speed.
    func reach(_ s: Slide) -> Double {
        let near = min(duration, 600)
        return (s.near + s.fine / 4) * near + s.far * max(0, min(duration, 3600) - 600)
    }
    /// The adapter takes a positive whole number of microseconds.
    func micros(_ t: Double) -> Int { max(1, min(Int(duration * 1e6), Int((clamp(t) * 1e6).rounded()))) }
    static func time(_ t: Double) -> String {
        let s = Int(max(0, t.isFinite ? t : 0))
        return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60) : String(format: "%d:%02d", s / 60, s % 60)
    }
}
/// Finger movement in parts of a whole edge, kept until the length of the track is known.
struct Slide: Equatable {
    var near = 0.0, far = 0.0, fine = 0.0
    init() {}
    /// From and to are measured from where the finger landed. Speed is 1 on the edge and a quarter furthest in.
    init(from a: Double, to b: Double, speed: Double) {
        let out = min(1, max(0, (speed - 0.25) / 0.75))
        near = (b - a) * out
        far = (b * abs(b) - a * abs(a)) * out
        fine = (b - a) * (1 - out)
    }
    static func + (a: Slide, b: Slide) -> Slide {
        var s = a
        s.near += b.near
        s.far += b.far
        s.fine += b.fine
        return s
    }
    static func * (a: Slide, k: Double) -> Slide {
        var s = a
        s.near *= k
        s.far *= k
        s.fine *= k
        return s
    }
}
enum MediaResult: Equatable { case ready(Playing), none(String) }

/// The music or video that is playing. Called on the main thread, and answers there too, always once.
protocol MediaSource: AnyObject {
    func read(_ done: @escaping (MediaResult) -> Void)
    /// Moves only if `t` is still what is playing, and only if that can be started in time. Answers nil, or why it didn't.
    func seek(_ to: Double, in t: Playing, within: TimeInterval, _ done: @escaping (String?) -> Void)
    func warm()
}

/// Since macOS 15.4 only Apple's own programs may ask what is playing. mediaremote-adapter (BSD 3-Clause) has /usr/bin/perl ask.
/// Every question is a short-lived process. Nothing here runs on the main thread except the bookkeeping.
final class NowPlaying: MediaSource {
    static let unreachable = "The player couldn't be reached", changed = "The track changed", nothing = "Nothing is playing"
    /// The self-test switches this off. A stress build can't switch it on.
    static var live = true
    /// How often a test tried to use the real one.
    private(set) static var stopped = 0
    private let script: String, framework: String, real: Bool, patience: TimeInterval
    private let reads = DispatchQueue(label: "media.read", qos: .userInitiated),
        seeks = DispatchQueue(label: "media.seek", qos: .userInitiated)
    private var waiting: [(MediaResult) -> Void] = [], warmed = false

    init() {
        let b = Bundle.main.bundleURL.appendingPathComponent("Contents")
        script = b.appendingPathComponent("Resources/mediaremote-adapter.pl").path
        framework = b.appendingPathComponent("Frameworks/MediaRemoteAdapter.framework").path
        real = true
        patience = 2
    }
    /// For the checks, with a script that only pretends.
    init(pretend script: String, patience: TimeInterval) {
        self.script = script
        framework = "/none"
        real = false
        self.patience = patience
    }
    private var barred: Bool {
        #if STRESS
            return real
        #else
            return real && !NowPlaying.live
        #endif
    }

    /// One question at a time. Whoever asks while one is on its way gets the same answer, so a player that hangs can't pile them up.
    func read(_ done: @escaping (MediaResult) -> Void) {
        guard !barred else { return done(.none("Not available here")) }
        waiting.append(done)
        guard waiting.count == 1 else { return }
        reads.async { [self] in
            let r = ask(patience)
            DispatchQueue.main.async { [self] in
                let w = waiting
                waiting = []
                w.forEach { $0(r) }
            }
        }
    }
    func seek(_ to: Double, in t: Playing, within: TimeInterval, _ done: @escaping (String?) -> Void) {
        guard !barred else {
            NowPlaying.stopped += 1
            return done("Not available here")
        }
        let until = Steady.now.addingTimeInterval(within)
        seeks.async { [self] in
            func left() -> TimeInterval { until.timeIntervalSince(Steady.now) }
            var why: String?
            switch ask(min(patience, left())) {
            case .none(let w): why = w
            case .ready(let now):
                if !t.same(now) {
                    why = Self.changed
                } else if left() <= 0 || run(["seek", String(t.micros(to))], patience) == nil {
                    why = Self.unreachable
                }
            }
            DispatchQueue.main.async { done(why) }
        }
    }
    /// The first question after a start takes up to a second, later ones a twentieth of that. So one is asked before anybody waits for it.
    func warm() {
        guard !warmed, !barred else { return }
        warmed = true
        read { _ in }
    }

    private func ask(_ limit: TimeInterval) -> MediaResult {
        run(["get", "--micros", "--no-artwork", "--allow-missing-title"], limit).map { Self.parse($0) } ?? .none(Self.unreachable)
    }

    static func parse(_ d: Data, now: Date = Date()) -> MediaResult {
        guard let any = try? JSONSerialization.jsonObject(with: d, options: .fragmentsAllowed) else { return .none(unreachable) }
        guard let j = any as? [String: Any], let app = j["bundleIdentifier"] as? String else { return .none(nothing) }
        func number(_ k: String) -> Double? { (j[k] as? NSNumber)?.doubleValue }
        func text(_ k: String) -> String { j[k] as? String ?? "" }
        let length = number("durationMicros")
        if text("title").isEmpty, length == nil { return .none(nothing) }
        // Some live streams give an endless length instead of none.
        guard let length, length.isFinite, length > 0, length < 7 * 86400 * 1e6 else { return .none("Live, or without a length") }
        if let c = (j["supportedCommands"] as? [[String: Any]])?.first(where: { ($0["id"] as? NSNumber)?.intValue == 24 }),
            (c["enabled"] as? NSNumber)?.boolValue == false
        {
            return .none("This player can't jump right now")
        }
        // The position is as old as its timestamp. Some players don't say how fast they play, so the adapter's own estimate stands still for them.
        let playing = (j["playing"] as? NSNumber)?.boolValue ?? false
        let rate = playing ? number("playbackRate").flatMap { $0 > 0 ? $0 : nil } ?? 1 : 0
        let stamp = number("timestampEpochMicros")
        guard let elapsed = number("elapsedTimeMicros"), elapsed.isFinite, !playing || stamp != nil else {
            return .none("This player doesn't share its position")
        }
        let since = stamp.map { max(0, now.timeIntervalSince1970 - $0 / 1e6) } ?? 0
        let end = length / 1e6
        return .ready(
            Playing(
                app: app, pid: (j["processIdentifier"] as? NSNumber)?.intValue ?? 0, title: text("title"), artist: text("artist"),
                album: text("album"), duration: end, position: min(end, max(0, elapsed / 1e6 + since * rate)), rate: rate))
    }

    private final class Box { var data = Data() }
    /// Nil when it didn't start, failed, or took too long. Then it is ended.
    private func run(_ a: [String], _ limit: TimeInterval) -> Data? {
        guard limit > 0, FileManager.default.fileExists(atPath: script) else { return nil }
        let p = Process()
        let out = Pipe()
        let all = DispatchGroup()
        let got = Box()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/perl")
        p.arguments = [script, framework] + a
        p.environment = ["PATH": "/usr/bin:/bin"]
        p.currentDirectoryURL = URL(fileURLWithPath: "/")
        p.standardInput = FileHandle.nullDevice
        p.standardOutput = out
        p.standardError = FileHandle.nullDevice
        all.enter()
        p.terminationHandler = { _ in all.leave() }
        do { try p.run() } catch {
            p.terminationHandler = nil
            all.leave()
            return nil
        }
        DispatchQueue.global(qos: .userInitiated).async(group: all) { got.data = out.fileHandleForReading.readDataToEndOfFile() }
        guard all.wait(timeout: .now() + limit) == .success else {
            if p.isRunning { kill(p.processIdentifier, SIGKILL) }
            return nil
        }
        return p.terminationStatus == 0 ? got.data : nil
    }
}
/// Reads what is playing through the app's own copy of the adapter. Never moves it.
enum MediaCheck {
    static func run() {
        let m = NowPlaying()
        var left = 3
        func next() {
            let t = Steady.now
            m.read { r in
                print(String(format: "%.0f ms", Steady.now.timeIntervalSince(t) * 1000), r)
                left -= 1
                if left > 0 { next() }
            }
        }
        next()
        let end = Date().addingTimeInterval(8)
        while left > 0, Date() < end { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
    }
}
