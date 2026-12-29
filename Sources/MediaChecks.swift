import AppKit

/// Stands in for a player, so the checks never move real music or video.
final class FakeMedia: MediaSource {
    var now = MediaResult.ready(FakeMedia.song), late: [() -> Void] = [], slow = false, seeks: [Double] = [], asked = 0,
        within: [TimeInterval] = []
    static let song = Playing(app: "player", title: "Song", artist: "Someone", album: "Album", duration: 200, position: 50)
    func read(_ done: @escaping (MediaResult) -> Void) {
        let r = now
        if slow { late.append { done(r) } } else { done(r) }
    }
    /// Looks again before it moves, as the real one does.
    func seek(_ to: Double, in t: Playing, within s: TimeInterval, _ done: @escaping (String?) -> Void) {
        asked += 1
        within.append(s)
        switch now {
        case .none(let why): done(why)
        case .ready(var n):
            guard t.same(n) else { return done(NowPlaying.changed) }
            seeks.append(to)
            n.position = to
            now = .ready(n)
            done(nil)
        }
    }
    func warm() {}
    func answer() {
        let l = late
        late = []
        l.forEach { $0() }
    }
}

/// The track position: one jump per gesture, on lift, and never into the wrong thing.
enum MediaTest {
    static func run(_ check: (Bool, String, Any) -> Void) {
        let home = NSTemporaryDirectory() + "macropad-mediatest-\(getpid())"
        defer { try? FileManager.default.removeItem(atPath: home) }
        try? FileManager.default.createDirectory(atPath: home, withIntermediateDirectories: true)
        func make() -> (Engine, FakeMedia) {
            let s = Store(folder: "/dev/null/none")
            let m = FakeMedia()
            let r = Runner()
            r.intercept = { _ in }
            s.config.layout.left = PadSlider(.track)
            let e = Engine(store: s, runner: r, levels: FakeLevels(), media: m)
            e.pointer = nil
            e.later = { _, _ in }
            return (e, m)
        }
        var (e, m) = make()
        var now = Date(timeIntervalSince1970: 1_000_000)
        var song = FakeMedia.song
        func fresh() {
            (e, m) = make()
            e.clock = { now }
        }
        func down(_ y: Double, _ x: Double = 2) {
            e.handle(.began(Finger(id: 1, at: CGPoint(x: x, y: y)), size: Pad.practice), from: .practice)
        }
        func to(_ y: Double, _ x: Double = 2) { e.handle(.moved([Finger(id: 1, at: CGPoint(x: x, y: y))]), from: .practice) }
        func up() { e.handle(.ended, from: .practice) }
        func near(_ a: Double?, _ b: Double) -> Bool { a.map { abs($0 - b) < 0.01 } ?? false }
        var shown: Double? {
            if case .track(_, let t, _, _, _) = e.hud.state { return t }
            return nil
        }
        var origin: Double? {
            if case .track(_, _, let b, _, _) = e.hud.state { return b }
            return nil
        }
        func reason(_ why: String) -> Bool { e.hud.state == .unavailable("Track", "timeline.selection", why) }

        fresh()
        down(10)
        check(near(shown, 50), "a finger on the track edge shows the position now", e.hud.state)
        for y in 11...43 { to(Double(y)) }
        check(m.asked == 0 && near(shown, 150), "sliding only previews", "\(m.asked) \(e.hud.state)")
        check(near(origin, 50), "and shows where the slide began", e.hud.state)
        up()
        check(near(origin, 50), "also after the lift", e.hud.state)
        check(m.seeks.count == 1 && near(m.seeks.first, 150), "lifting jumps once, to what was shown", m.seeks)
        up()
        e.handle(.cancelled, from: .practice)
        check(m.asked == 1, "and never twice", m.asked)
        fresh()
        down(0)
        to(66)
        up()
        check(near(m.seeks.first, 199), "a full slide covers the track, and stops just short of the end", m.seeks)
        fresh()
        song.position = 0
        m.now = .ready(song)
        down(0)
        to(33)
        up()
        check(near(m.seeks.first, 100), "half the edge is half the track", m.seeks)
        fresh()
        down(60)
        to(0)
        up()
        check(m.seeks == [0], "sliding too far down stops at the start", m.seeks)
        func long(_ length: Double, _ a: Double, _ b: Double, _ steps: Int = 1) -> Double {
            fresh()
            song.duration = length
            song.position = 3700
            m.now = .ready(song)
            down(a)
            for i in 1...steps { to(a + (b - a) * Double(i) / Double(steps)) }
            up()
            song = FakeMedia.song
            return (m.seeks.first ?? .nan) - 3700
        }
        let first = long(10800, 0, 3.3)
        let whole = long(10800, 0, 66)
        let back = long(10800, 65, 0)
        check(first >= 30 && first < 40, "something long starts about as slowly as something short", first)
        check(
            near(whole, 3600) && near(back, -long(10800, 0, 65)), "it gets faster on the way: a full slide is an hour, either way",
            "\(whole) \(back)")
        let parts = [0.0, 16.5, 33, 49.5, 66].map { $0 == 0 ? 0 : long(10800, 0, $0) }
        let steps = zip(parts, parts.dropFirst()).map { $1 - $0 }
        check(
            zip(steps, steps.dropFirst()).allSatisfy { $1 > $0 * 1.3 }, "every quarter of the edge goes further than the one before", steps)
        check(near(long(10800, 0, 60, 300), long(10800, 0, 60)), "in many small moves or one big one", "")
        fresh()
        song.duration = 1800
        song.position = 0
        m.now = .ready(song)
        down(0)
        to(66)
        up()
        check(near(m.seeks.first, 1799), "a full slide covers half an hour whole", m.seeks)
        fresh()
        song.duration = 600
        m.now = .ready(song)
        down(0)
        to(33)
        up()
        check(near(m.seeks.first, 300), "ten minutes and less don't speed up", m.seeks)
        fresh()
        song.duration = 10800
        song.position = 3700
        m.now = .ready(song)
        down(0)
        to(40)
        let far = shown ?? 0
        to(40, 40)
        to(50, 40)
        check(near(shown, far + 10 / 66 * 150), "inwards is as fine as ever, however far the finger has come", "\(far) \(e.hud.state)")
        to(40, 40)
        to(40, 2)
        to(0)
        up()
        check(m.asked == 0, "and the same way back ends where it began", m.seeks)
        fresh()
        m.slow = true
        m.now = .ready(song)
        down(0)
        to(20)
        up()
        m.answer()
        check(near(m.seeks.first, 3700 + long(10800, 0, 20)), "a quick swipe speeds up too", m.seeks)
        song = FakeMedia.song
        fresh()
        down(20)
        to(20, 40)
        to(30, 40)
        up()
        check(near(m.seeks.first, 50 + 10 / 66 * 200 * 0.25), "moving inwards is a quarter of the speed here too", m.seeks)

        fresh()
        down(20)
        up()
        down(20)
        to(20.4)
        up()
        check(m.asked == 0, "a tap does nothing", m.asked)
        down(20)
        to(40)
        to(20)
        up()
        check(m.asked == 0, "back where it began does nothing", m.asked)
        fresh()
        down(20)
        to(40)
        e.handle(.cancelled, from: .practice)
        up()
        check(m.asked == 0 && e.hud.state == .hidden, "a cancelled slide never jumps", e.hud.state)
        fresh()
        down(20)
        to(40)
        e.handle(.moved([Finger(id: 1, at: CGPoint(x: 2, y: 41)), Finger(id: 2, at: CGPoint(x: 60, y: 30))]), from: .practice)
        up()
        check(m.asked == 0, "nor does one that a second finger ends", m.asked)
        for why in [NowPlaying.nothing, "Live, or without a length", NowPlaying.unreachable] {
            fresh()
            m.now = .none(why)
            down(20)
            to(40)
            let said = reason(why)
            up()
            check(said && m.asked == 0 && reason(why), "says why and does nothing: \(why)", e.hud.state)
        }

        fresh()
        m.slow = true
        down(20)
        to(40)
        check(shown == nil && e.hud.state.kind == 12, "shows that it is asking", e.hud.state)
        m.answer()
        check(near(shown, 50 + 20 / 66 * 200), "what was slid while waiting counts", e.hud.state)
        up()
        check(m.seeks.count == 1, "and jumps on lift", m.seeks)
        fresh()
        m.slow = true
        down(20)
        to(40)
        up()
        check(m.asked == 0, "a quick swipe waits for the position", m.asked)
        now += 1
        m.answer()
        check(
            m.seeks.count == 1 && near(m.seeks.first, 50 + 20 / 66 * 200) && near(m.within.first, 0.5),
            "and jumps when it comes, in what is left of 1.5 seconds", "\(m.seeks) \(m.within)")
        fresh()
        m.slow = true
        down(20)
        to(40)
        up()
        now += 1.6
        m.answer()
        check(m.asked == 0, "a position that comes later than that is dropped", m.asked)
        fresh()
        m.slow = true
        down(20)
        to(40)
        e.handle(.cancelled, from: .practice)
        m.answer()
        check(m.asked == 0 && e.hud.state == .hidden, "a late answer to a cancelled slide is ignored", e.hud.state)
        fresh()
        m.slow = true
        down(20)
        up()
        m.answer()
        check(m.asked == 0, "a late answer to a tap too", m.asked)
        fresh()
        m.slow = true
        down(20)
        to(40)
        up()
        down(20)
        to(30)
        m.answer()
        let one = m.seeks.count
        up()
        check(one == 1 && m.seeks.count == 2 && near(m.seeks.last, 50 + 30 / 66 * 200), "two quick swipes add up, one jump each", m.seeks)
        fresh()
        m.slow = true
        m.now = .none(NowPlaying.nothing)
        down(20)
        to(40)
        up()
        m.answer()
        check(m.asked == 0 && reason(NowPlaying.nothing), "a quick swipe with nothing playing says so", e.hud.state)

        for (what, edit) in [("track", { $0.title = "Next" }), ("player", { $0.app = "other" }), ("length", { $0.duration = 90 })]
            as [(String, (inout Playing) -> Void)]
        {
            fresh()
            down(20)
            to(40)
            var other = song
            edit(&other)
            m.now = .ready(other)
            up()
            check(
                m.seeks.isEmpty && reason(NowPlaying.changed), "another \(what) by the time it lifts is left alone",
                "\(m.seeks) \(e.hud.state)")
        }
        fresh()
        down(20)
        to(40)
        m.now = .none(NowPlaying.nothing)
        up()
        check(m.seeks.isEmpty && reason(NowPlaying.nothing), "a player that quit is left alone", e.hud.state)
        fresh()
        down(20)
        to(40)
        up()
        let went = m.seeks[0]
        m.now = .ready(song)
        now += 0.3
        down(20)
        check(near(shown, went + 0.3), "a second slide starts from the jump, though the player still gives the old position", e.hud.state)
        up()
        now += 3
        down(20)
        check(near(shown, 50), "but not for long", e.hud.state)
        up()

        check(
            song.micros(-5) == 1 && song.micros(1e9) == 199_000_000 && song.micros(.nan) == 50_000_000 && song.micros(12.5) == 12_500_000,
            "the player is given a positive whole number inside the track", song.micros(-5))
        check(
            Playing.time(754) == "12:34" && Playing.time(2700) == "45:00" && Playing.time(11275) == "3:07:55" && Playing.time(5) == "0:05",
            "times read well", Playing.time(11275))
        check(
            !SliderKind.track.needsPermission && !SliderKind.track.isLevel && !Config().usesTrack
                && !Template.all.contains { t in Side.allCases.contains { t.layout[$0].kind == .track } },
            "needs no permission, and no layout has it from the start", "")

        // What the adapter says, read the way the app reads it.
        let at = Date(timeIntervalSince1970: 2_000_010)
        func parse(_ more: String) -> MediaResult {
            NowPlaying.parse(
                Data(
                    #"{"bundleIdentifier":"a","title":"T","durationMicros":100000000,"elapsedTimeMicros":20000000,"timestampEpochMicros":2000000000000,\#(more)}"#
                        .utf8), now: at)
        }
        func place(_ r: MediaResult) -> Double? {
            if case .ready(let p) = r { return p.position }
            return nil
        }
        check(
            near(place(parse(#""playing":true,"playbackRate":2"#)), 40) && near(place(parse(#""playing":true"#)), 30)
                && near(place(parse(#""playing":false,"playbackRate":1"#)), 20),
            "the position moves on since it was noted, unless it is paused", parse(#""playing":true"#))
        check(
            NowPlaying.parse(Data("null".utf8)) == .none(NowPlaying.nothing)
                && NowPlaying.parse(Data("oops".utf8)) == .none(NowPlaying.unreachable)
                && NowPlaying.parse(Data()) == .none(NowPlaying.unreachable), "nothing and nonsense are told apart", "")
        check(
            NowPlaying.parse(Data(#"{"bundleIdentifier":"a","title":"T","playing":true}"#.utf8)) == .none("Live, or without a length")
                && parse(#""playing":true,"supportedCommands":[{"id":24,"enabled":false}]"#) == .none("This player can't jump right now"),
            "live streams and players that can't jump are explained", "")
        check(
            NowPlaying.parse(
                Data(#"{"bundleIdentifier":"a","title":"T","durationMicros":100000000,"elapsedTimeMicros":5,"playing":true}"#.utf8))
                == .none("This player doesn't share its position"), "a position of unknown age isn't trusted", "")

        // The part that starts processes, with a script that only pretends to be the adapter.
        let script = home + "/fake.pl"
        let log = home + "/log"
        let says = home + "/says"
        try?
            #"my $d = "\#(home)"; if ($ARGV[1] eq "get") { sleep 5 if -e "$d/hang"; exit 3 if -e "$d/fail"; open(F, "$d/says"); print <F>; } else { open(L, ">>$d/log"); print L "$ARGV[1] $ARGV[2]\n"; }"#
            .write(toFile: script, atomically: true, encoding: .utf8)
        func say(_ title: String) {
            try? #"{"bundleIdentifier":"a","title":"\#(title)","durationMicros":100000000,"elapsedTimeMicros":20000000,"playing":false}"#
                .write(toFile: says, atomically: true, encoding: .utf8)
        }
        func wait(_ s: Double = 4, _ ok: () -> Bool) {
            let end = Date().addingTimeInterval(s)
            while !ok(), Date() < end { RunLoop.main.run(until: Date().addingTimeInterval(0.005)) }
        }
        func sent() -> String { (try? String(contentsOfFile: log, encoding: .utf8)) ?? "" }
        let real = NowPlaying(pretend: script, patience: 3)
        say("One")
        var got: [MediaResult] = []
        var main = true
        let began = Date()
        for _ in 0..<3 {
            real.read {
                got.append($0)
                main = main && Thread.isMainThread
            }
        }
        let took = Date().timeIntervalSince(began)
        wait { got.count == 3 }
        guard case .ready(let one)? = got.first, got.count == 3 else { return check(false, "the adapter's answer arrives", got) }
        check(main && took < 0.05 && one.title == "One" && one.position == 20, "asking doesn't hold up the main thread", took)
        var ends: [String?] = []
        real.seek(42.5, in: one, within: 3) { ends.append($0) }
        wait { ends.count == 1 }
        check(ends == [nil] && sent() == "seek 42500000\n", "one jump, in microseconds", "\(ends) \(sent())")
        say("Two")
        real.seek(10, in: one, within: 3) { ends.append($0) }
        wait { ends.count == 2 }
        check(
            ends.last == NowPlaying.changed && sent() == "seek 42500000\n", "it looks once more, and leaves another track alone",
            "\(ends) \(sent())")
        say("One")
        real.seek(10, in: one, within: 0) { ends.append($0) }
        wait { ends.count == 3 }
        check(ends.last == NowPlaying.unreachable && sent() == "seek 42500000\n", "too late is too late", "\(ends) \(sent())")
        try? "".write(toFile: home + "/fail", atomically: true, encoding: .utf8)
        got = []
        real.read { got.append($0) }
        wait { got.count == 1 }
        check(got == [.none(NowPlaying.unreachable)], "an adapter that fails is explained", got)
        try? "".write(toFile: home + "/hang", atomically: true, encoding: .utf8)
        let brief = NowPlaying(pretend: script, patience: 0.3)
        let t0 = Date()
        got = []
        brief.read { got.append($0) }
        wait { got.count == 1 }
        let gave = Date().timeIntervalSince(t0)
        check(got == [.none(NowPlaying.unreachable)] && gave < 1.5, "one that hangs is given up on", gave)
        got = []
        NowPlaying(pretend: home + "/none.pl", patience: 1).read { got.append($0) }
        wait { got.count == 1 }
        check(got == [.none(NowPlaying.unreachable)], "a missing one too", got)
        let n = NowPlaying.stopped
        ends = []
        got = []
        let true_ = NowPlaying()
        true_.read { got.append($0) }
        true_.seek(1, in: song, within: 1) { ends.append($0) }
        check(
            NowPlaying.stopped == n + 1 && ends == ["Not available here"] && got == [.none("Not available here")],
            "the checks can't reach the real player", ends)
    }
}
