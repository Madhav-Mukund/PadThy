import SwiftUI

/// How the map and the cards look on the screen. Each look has its own way of showing a level, not only its own colours.
enum PadLook: String, Codable, CaseIterable, Identifiable {
    case rim, tuner, fields, halftone, signpost, classic
    var id: String { rawValue }
    var title: String {
        switch self {
        case .rim: return "Rim light"
        case .tuner: return "Tuner"
        case .fields: return "Colour fields"
        case .halftone: return "Halftone"
        case .signpost: return "Signpost"
        case .classic: return "Classic"
        }
    }
    var note: String {
        switch self {
        case .rim: return "The edge of the pad lights up"
        case .tuner: return "A dial with a needle"
        case .fields: return "A colour for each control"
        case .halftone: return "Dots that grow with the level"
        case .signpost: return "Bold and easy to see"
        case .classic: return "Uses your Mac's accent colour"
        }
    }
}
enum LookTone: String, Codable, CaseIterable, Identifiable {
    case auto, light, dark
    var id: String { rawValue }
    var title: String { self == .auto ? "Match my Mac" : rawValue.capitalized }
    func dark(_ s: ColorScheme) -> Bool { self == .auto ? s == .dark : self == .dark }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
}

// MARK: - Colours and type

struct LookStyle {
    let look: PadLook, dark: Bool
    /// Paper, ink, quieter ink, accent, and what is written on the accent. The classic look takes all of these from the system instead.
    static func hexes(_ l: PadLook, dark: Bool) -> (paper: UInt32, ink: UInt32, soft: UInt32, accent: UInt32, on: UInt32) {
        switch (l, dark) {
        case (.rim, true), (.classic, true): return (0x24264A, 0xFFFFFF, 0xC9CBE4, 0xFFFFFF, 0x24264A)
        case (.rim, false), (.classic, false): return (0xEDEDFA, 0x1D1B4B, 0x4C4A78, 0x3D36D6, 0xFFFFFF)
        case (.tuner, false): return (0xF7F8F6, 0x1B1D1F, 0x55595C, 0xD92B12, 0xFFFFFF)
        case (.tuner, true): return (0x1E2123, 0xECEEEA, 0xA9AFB1, 0xFF6A4D, 0x1E2123)
        case (.fields, false): return (0xFBF8FF, 0x2E1A47, 0x5E4B78, 0x6A3FC4, 0xFFFFFF)
        case (.fields, true): return (0x21162F, 0xF6F0FF, 0xC3B3D8, 0xC9A9FF, 0x21162F)
        case (.halftone, false): return (0x1F3FD1, 0xFFFFFF, 0xDCE3FF, 0xFFFFFF, 0x1F3FD1)
        case (.halftone, true): return (0x0C1745, 0xE6ECFF, 0xA9B8F0, 0xE6ECFF, 0x0C1745)
        case (.signpost, false): return (0xFFD21F, 0x141414, 0x3A3208, 0x141414, 0xFFD21F)
        case (.signpost, true): return (0x141414, 0xFFD21F, 0xD9B737, 0xFFD21F, 0x141414)
        }
    }
    private var h: (paper: UInt32, ink: UInt32, soft: UInt32, accent: UInt32, on: UInt32) { Self.hexes(look, dark: dark) }
    var classic: Bool { look == .classic }
    var paper: Color { Color(hex: h.paper) }
    var ink: Color { classic ? .primary : Color(hex: h.ink) }
    var soft: Color { classic ? .secondary : Color(hex: h.soft) }
    var accent: Color { classic ? .accentColor : Color(hex: h.accent) }
    var onAccent: Color { classic ? .white : Color(hex: h.on) }
    /// Around the card.
    var edge: (color: Color, width: CGFloat) {
        switch look {
        case .tuner: return (Color(hex: dark ? 0x4A5053 : 0xAEB4B4), 1)
        case .signpost: return (ink, 3)
        case .rim: return (ink.opacity(0.14), 1)
        default: return (.clear, 0)
        }
    }
    func font(_ size: CGFloat, _ w: Font.Weight = .medium) -> Font {
        switch look {
        case .tuner: return .system(size: size * 1.06, weight: w).width(.condensed)
        case .fields: return .system(size: size, weight: w == .semibold ? .bold : .semibold, design: .rounded)
        case .signpost: return .system(size: size, weight: w == .semibold ? .heavy : .bold)
        case .halftone: return .system(size: size, weight: w == .semibold ? .bold : .semibold)
        case .rim, .classic: return .system(size: size, weight: w)
        }
    }
    /// Large numbers: the one thing that is looked for.
    func number(_ size: CGFloat) -> Font { font(size, .semibold).monospacedDigit() }
    /// The colour a control owns, and the paler one behind it.
    func hue(_ k: SliderKind?) -> (full: Color, pale: Color) {
        let x = Self.hueHexes(k, dark: dark)
        return (Color(hex: x.full), Color(hex: x.pale))
    }
    static func hueHexes(_ k: SliderKind?, dark: Bool) -> (full: UInt32, pale: UInt32) {
        let x: (UInt32, UInt32, UInt32, UInt32)  // full and pale by day, full and pale by night
        switch k {
        case .volume: x = (0x86C5FF, 0xD6EBFF, 0x2C66A8, 0x1B3553)
        case .brightness, .keyboardLight: x = (0xFFB46B, 0xFFE3C9, 0x9A5518, 0x4C3017)
        case .track, .none?, nil: x = (0xD3BCFA, 0xEBE0FF, 0x6B4FA8, 0x35264F)
        case .scroll, .zoom: x = (0x9BE0B8, 0xDDF5E6, 0x2A714C, 0x1C3D2D)
        default: x = (0xFFB0C8, 0xFFE1EA, 0x9A3A60, 0x4A2233)
        }
        return dark ? (x.2, x.3) : (x.0, x.1)
    }
    func radius(_ r: CGFloat) -> CGFloat {
        switch look {
        case .tuner: return r * 0.5
        case .signpost: return r * 0.6
        case .halftone: return r * 0.8
        case .fields: return r * 1.1
        case .rim, .classic: return r
        }
    }
    /// Between the pad and the edge of its card.
    var inset: CGFloat {
        switch look {
        case .fields: return 0
        case .signpost, .tuner: return 6
        default: return 10
        }
    }
    /// How a taught shape is drawn. The dot at its start is that many line widths across, so thick lines don't end in a blob.
    func shape(width: CGFloat) -> (width: CGFloat, start: CGFloat, dots: Bool, sharp: Bool) {
        switch look {
        case .rim: return (width * 0.8, 1.5, false, false)
        case .tuner: return (width * 1.15, 1.35, false, true)
        case .fields: return (width * 1.5, 0.95, false, false)
        case .halftone: return (width * 1.25, 1, true, false)
        case .signpost: return (width * 1.6, 0.95, false, true)
        case .classic: return (width, 1.35, false, false)
        }
    }
}

struct LookSurface: ViewModifier {
    var style: LookStyle, radius: CGFloat
    /// In a small picture there is nothing behind the glass worth showing.
    var solid = false
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        let line = shape.strokeBorder(style.edge.color, lineWidth: style.edge.width).allowsHitTesting(false)
        if style.classic, !solid {
            content.surface(radius)
        } else if style.classic {
            content.background(Color(white: style.dark ? 0.12 : 0.98), in: shape).overlay(shape.strokeBorder(Color.primary.opacity(0.12)))
        } else if style.look == .rim, !solid, !Kit.flat {
            // Enough of its own colour that it can be read over a white page and over a dark film.
            if #available(macOS 26.0, *) {
                content.background(style.paper.opacity(style.dark ? 0.62 : 0.8), in: shape).glassEffect(.regular, in: shape).overlay(line)
            } else {
                content.background(style.paper.opacity(0.7), in: shape).background(.ultraThinMaterial, in: shape).overlay(line)
            }
        } else {
            content.clipShape(shape).background(shape.fill(style.paper).shadow(color: .black.opacity(solid ? 0.2 : 0.3), radius: 8, y: 3))
                .overlay(line)
        }
    }
}
struct LookButtonStyle: ButtonStyle {
    var style: LookStyle, prominent = false
    func makeBody(configuration c: Configuration) -> some View {
        Face(c: c, style: style, prominent: prominent)
    }
    private struct Face: View {
        let c: ButtonStyleConfiguration
        let style: LookStyle, prominent: Bool
        @State private var hover = false
        var body: some View {
            let base = prominent ? style.accent : style.ink
            c.label.font(style.font(11)).lineLimit(1).fixedSize().padding(.horizontal, 9).frame(minWidth: 26, minHeight: 24)
                .foregroundStyle(prominent ? style.onAccent : style.ink)
                .background(
                    base.opacity(prominent ? (c.isPressed ? 0.75 : hover ? 0.88 : 1) : (c.isPressed ? 0.28 : hover ? 0.2 : 0.13)),
                    in: RoundedRectangle(cornerRadius: style.radius(7), style: .continuous)
                )
                .contentShape(Rectangle()).animation(Motion.state, value: hover).onHover { hover = $0 }
        }
    }
}
extension View {
    func surface(_ style: LookStyle, _ radius: CGFloat, solid: Bool = false) -> some View {
        modifier(LookSurface(style: style, radius: radius, solid: solid))
    }
    @ViewBuilder func button(_ style: LookStyle, prominent: Bool = false) -> some View {
        if style.classic {
            buttonStyle(SmallButtonStyle(prominent: prominent))
        } else {
            buttonStyle(LookButtonStyle(style: style, prominent: prominent))
        }
    }
}

// MARK: - Gauges

/// Collects what a gauge is made of, and shows it as plain shapes. A Canvas would do the same, but it starts the graphics engine, and that
/// alone keeps over 40 MB for as long as the app runs.
struct Sketch {
    enum Paint { case color(Color) }
    private var parts: [(path: Path, color: Color)] = [], words: [(text: Text, at: CGPoint)] = []
    mutating func fill(_ p: Path, with paint: Paint) {
        guard case .color(let c) = paint else { return }
        // Neighbours of one colour become one shape: a dial has a hundred ticks.
        if parts.last?.color == c { parts[parts.count - 1].path.addPath(p) } else { parts.append((p, c)) }
    }
    /// The words stand on the point.
    mutating func write(_ t: Text, at p: CGPoint) { words.append((t, p)) }
    mutating func turn(_ t: CGAffineTransform) { for i in parts.indices { parts[i].path = parts[i].path.applying(t) } }
    var view: some View {
        ZStack(alignment: .topLeading) {
            ForEach(parts.indices, id: \.self) { i in parts[i].path.fill(parts[i].color) }
            ForEach(words.indices, id: \.self) { i in
                words[i].text.fixedSize().frame(width: 0, height: 0, alignment: .bottom).position(words[i].at)
            }
        }
    }
}
struct Drawn: View {
    var draw: (inout Sketch, CGSize) -> Void
    var body: some View {
        GeometryReader { r in sketch(r.size).view }.accessibilityHidden(true)
    }
    private func sketch(_ s: CGSize) -> Sketch {
        var g = Sketch()
        draw(&g, s)
        return g
    }
}

/// A level from 0 to 1. Upright, its first side is the outer edge of the pad.
struct LookGauge: View {
    enum Way { case across, left, right }
    var style: LookStyle, value: Double?, way = Way.across, rows = 4, numbers = false, k: CGFloat = 1
    var body: some View {
        Drawn { g, size in
            let v = value.map { min(1, max(0, $0)) }
            guard way != .across else {
                return Self.level(&g, style, v, long: size.width, thick: size.height, rows: rows, numbers: numbers, k: k)
            }
            // Drawn lying down, then stood up: x runs up the edge and y runs inwards from it.
            Self.level(&g, style, v, long: size.height, thick: size.width, rows: rows, numbers: numbers, k: k)
            g.turn(CGAffineTransform(a: 0, b: -1, c: way == .right ? -1 : 1, d: 0, tx: way == .right ? size.width : 0, ty: size.height))
        }
    }
    static func level(
        _ g: inout Sketch, _ s: LookStyle, _ v: Double?, long: CGFloat, thick: CGFloat, rows: Int, numbers: Bool, k: CGFloat
    ) {
        switch s.look {
        case .rim, .classic, .fields: line(&g, s, v, long: long, y: thick / 2, k: k)
        case .tuner:
            let deep = numbers ? thick * 0.52 : thick
            let edge = numbers ? 7 * k : 1
            let n = long > 130 * k ? 50 : 20
            for i in 0...n {
                let x = edge + (long - edge * 2) * CGFloat(i) / CGFloat(n)
                let main = i % (n / 5) == 0
                tick(&g, x, deep * (main ? 1 : i % 5 == 0 ? 0.66 : 0.42), main ? 1.4 * k : 0.8 * k, s.ink)
                if main, numbers {
                    g.write(
                        Text("\(i * 100 / n)").font(s.font(8.5 * k)).foregroundStyle(s.soft), at: CGPoint(x: x, y: thick))
                }
            }
            if let v { tick(&g, edge + (long - edge * 2) * v, deep * 1.12, 3 * k, s.accent) }
        case .halftone: dots(&g, s, v ?? 0, long: long, thick: thick, rows: rows)
        case .signpost:
            if numbers { tick(&g, long - k, thick, 2 * k, s.ink) }
            if let v, v > 0 { arrow(&g, from: 0, to: long * v, y: thick / 2, thick: thick, s.ink) }
        }
    }
    static func tick(_ g: inout Sketch, _ x: CGFloat, _ deep: CGFloat, _ w: CGFloat, _ c: Color) {
        g.fill(Path(CGRect(x: x - w / 2, y: 0, width: w, height: deep)), with: .color(c))
    }
    static func line(_ g: inout Sketch, _ s: LookStyle, _ v: Double?, long: CGFloat, y: CGFloat, k: CGFloat) {
        let w = 3.5 * k
        func bar(_ l: CGFloat, _ w: CGFloat, _ c: Color) {
            g.fill(Path(roundedRect: CGRect(x: 0, y: y - w / 2, width: l, height: w), cornerRadius: w / 2), with: .color(c))
        }
        bar(long, w, s.ink.opacity(0.22))
        guard let v, v > 0 else { return }
        bar(max(w, long * v), w * 2.4, s.accent.opacity(0.24))
        bar(max(w, long * v), w, s.accent)
    }
    static func dots(_ g: inout Sketch, _ s: LookStyle, _ v: Double, long: CGFloat, thick: CGFloat, rows: Int) {
        let gap = thick / CGFloat(rows)
        let n = max(1, Int(long / gap))
        let step = long / CGFloat(n)
        var p = Path()
        for i in 0..<n {
            // Three rows of dots grow at once. At the ends all are small, or all are large.
            let grown = min(1, max(0, (v * Double(n + 3) - Double(i)) / 3))
            let r = gap * (0.09 + 0.35 * grown)
            for j in 0..<rows {
                p.addEllipse(
                    in: CGRect(x: (CGFloat(i) + 0.5) * step - r, y: (CGFloat(j) + 0.5) * gap - r, width: r * 2, height: r * 2))
            }
        }
        g.fill(p, with: .color(s.ink))
    }
    static func arrow(_ g: inout Sketch, from a: CGFloat, to b: CGFloat, y: CGFloat, thick: CGFloat, _ c: Color) {
        let d: CGFloat = b < a ? -1 : 1
        let head = min(thick * 0.62, abs(b - a))
        // Both ways round the same way: laid over another shape, an outline that runs backwards would cut a hole in it.
        let shaft = thick * 0.18 * d
        let wing = thick * 0.46 * d
        let neck = b - d * head
        var p = Path()
        p.addLines([
            CGPoint(x: a, y: y - shaft), CGPoint(x: neck, y: y - shaft), CGPoint(x: neck, y: y - wing), CGPoint(x: b, y: y),
            CGPoint(x: neck, y: y + wing), CGPoint(x: neck, y: y + shaft), CGPoint(x: a, y: y + shaft),
        ])
        p.closeSubpath()
        g.fill(p, with: .color(c))
    }
}

/// Where a lift would go to in a song or video, and where the slide began.
struct TrackGauge: View {
    var style: LookStyle, to: Double?, from: Double?, length: Double, k: CGFloat
    /// Seconds between the numbers on the dial: round ones, with room to read them.
    static func step(_ length: Double, most: Int) -> Double {
        let round: [Double] = [5, 10, 30, 60, 120, 300, 600, 900, 1800, 3600]
        if let s = round.first(where: { length / $0 <= Double(max(1, most)) }) { return s }
        return (length / Double(max(1, most)) / 3600).rounded(.up) * 3600
    }
    static func name(_ t: Double, step: Double, length: Double) -> String {
        step >= 3600 ? "\(Int(t / 3600)) h" : step >= 60 ? "\(Int(t / 60))" : Playing.time(t)
    }
    var body: some View {
        Drawn { g, size in
            let w = size.width
            let h = size.height
            let known = length > 0 && length.isFinite
            func share(_ t: Double?) -> Double? { known ? t.map { min(1, max(0, $0 / length)) } : nil }
            let at = share(to)
            let start = share(from)
            switch style.look {
            case .rim, .classic, .fields:
                LookGauge.line(&g, style, at, long: w, y: h - 3.5 * k, k: k)
                if let start {
                    let x = min(w - 1.25 * k, max(1.25 * k, w * start))
                    g.fill(
                        Path(roundedRect: CGRect(x: x - 1.25 * k, y: 0, width: 2.5 * k, height: h - 1.5 * k), cornerRadius: k),
                        with: .color(style.ink))
                }
            case .tuner:
                let edge = 9 * k
                let span = w - edge * 2
                let deep = h * 0.5
                if known {
                    let step = Self.step(length, most: Int(span / (27 * k)))
                    let fifth = step / 5
                    for i in 0...Int((length / fifth).rounded(.down)) {
                        let t = Double(i) * fifth
                        let x = edge + span * t / length
                        let main = i % 5 == 0
                        LookGauge.tick(&g, x, deep * (main ? 1 : 0.5), main ? 1.4 * k : 0.8 * k, style.ink)
                        if main {
                            g.write(
                                Text(Self.name(t, step: step, length: length)).font(style.font(8.5 * k)).foregroundStyle(style.soft),
                                at: CGPoint(x: x, y: h))
                        }
                    }
                } else {
                    for i in 0...20 { LookGauge.tick(&g, edge + span * CGFloat(i) / 20, deep * 0.5, 0.8 * k, style.ink) }
                }
                if let start {
                    let x = edge + span * start
                    var p = Path()
                    p.addLines([CGPoint(x: x - 5 * k, y: 0), CGPoint(x: x + 5 * k, y: 0), CGPoint(x: x, y: 8 * k)])
                    p.closeSubpath()
                    g.fill(p, with: .color(style.ink))
                }
                if let at { LookGauge.tick(&g, edge + span * at, deep * 1.12, 3 * k, style.accent) }
            case .halftone:
                LookGauge.dots(&g, style, at ?? 0, long: w, thick: h, rows: 3)
                if let start {
                    let x = min(w - 2 * k, max(2 * k, w * start))
                    g.fill(Path(CGRect(x: x - 4 * k, y: 0, width: 8 * k, height: h)), with: .color(style.paper))
                    g.fill(
                        Path(roundedRect: CGRect(x: x - 2 * k, y: 0, width: 4 * k, height: h), cornerRadius: 2 * k), with: .color(style.ink)
                    )
                }
            case .signpost:
                g.fill(Path(CGRect(x: 0, y: h - 2.5 * k, width: w, height: 2.5 * k)), with: .color(style.ink))
                let y = (h - 4 * k) / 2
                if let start {
                    let x = min(w - 1.5 * k, max(1.5 * k, w * start))
                    g.fill(Path(CGRect(x: x - 1.5 * k, y: 0, width: 3 * k, height: h)), with: .color(style.ink))
                    if let at { LookGauge.arrow(&g, from: x, to: w * at, y: y, thick: h - 5 * k, style.ink) }
                } else if let at {
                    // Nothing has moved yet, so there is only a place.
                    let r = 5 * k
                    g.fill(
                        Path(ellipseIn: CGRect(x: min(w - r, max(r, w * at)) - r, y: h - 2.5 * k - r * 2, width: r * 2, height: r * 2)),
                        with: .color(style.ink))
                }
            }
        }
    }
}

// MARK: - The map

/// The pad on the screen in every look but the classic one. The parts are exactly where the finger finds them.
struct LookMap: View {
    var style: LookStyle, layout: PadLayout, sizes: PadSizes, size: CGSize, scale: Double, levels: [Side: Double], shapes: [PadShape]
    var body: some View {
        let g = PadGeometry(layout, sizes, size: size)
        ZStack(alignment: .topLeading) {
            ForEach(g.parts.indices, id: \.self) { i in
                let r = g.parts[i].rect
                let s = CGSize(width: r.width * scale, height: r.height * scale)
                part(g.parts[i].zone, s).frame(width: s.width, height: s.height)
                    .offset(x: r.minX * scale, y: (size.height - r.maxY) * scale)
            }
            lines(g)
        }.frame(width: size.width * scale, height: size.height * scale, alignment: .topLeading).foregroundStyle(style.ink)
    }
    @ViewBuilder private func lines(_ g: PadGeometry) -> some View {
        let w = size.width * scale
        let h = size.height * scale
        let out = style.inset
        let m = g.rect(.middle)
        let top = (size.height - m.maxY) * scale
        if !layout.buttons.isEmpty {
            switch style.look {
            case .rim: Rectangle().fill(style.ink.opacity(0.2)).frame(width: w * 0.8, height: 1).offset(x: w * 0.1, y: top)
            case .tuner: Rectangle().fill(style.edge.color).frame(width: w + out * 2, height: 1).offset(x: -out, y: top)
            case .signpost: Rectangle().fill(style.ink).frame(width: w + out * 2, height: 3).offset(x: -out, y: top - 1.5)
            default: EmptyView()
            }
        }
        if style.look == .tuner || style.look == .signpost {
            let t: CGFloat = style.look == .tuner ? 1 : 3
            let from = layout.buttons.isEmpty ? -out : top
            ForEach([Side.left, .right].filter { layout[$0].kind != .none }, id: \.self) { s in
                Rectangle().fill(style.edge.color).frame(width: t, height: h + out - from)
                    .offset(x: (s == .left ? m.minX : m.maxX) * scale - t / 2, y: from)
            }
            if layout.bottom.kind != .none {
                Rectangle().fill(style.edge.color).frame(width: m.width * scale, height: t)
                    .offset(x: m.minX * scale, y: (size.height - m.minY) * scale - t / 2)
            }
        }
    }
    @ViewBuilder private func part(_ z: Zone, _ s: CGSize) -> some View {
        switch z {
        case .button(let i):
            let a = layout.buttons[i]
            VStack(spacing: 3) {
                Image(systemName: a.icon).font(.system(size: 14.5, weight: .medium)).frame(height: 17)
                Text(a.label).font(style.font(s.width < 56 ? 9 : 10.5)).lineLimit(s.width < 56 ? 2 : 1).minimumScaleFactor(0.75)
                    .multilineTextAlignment(.center)
            }.padding(.horizontal, 3).frame(width: s.width, height: s.height).background(
                style.look == .fields ? style.hue(nil).full : .clear)
        case .side(.bottom): bottom(layout.bottom, levels[.bottom], s)
        case .side(let side): upright(layout[side], levels[side], side, s)
        case .middle: middle(s)
        }
    }
    private func number(_ v: Double) -> some View { Text("\(Int((v * 100).rounded()))").font(style.number(12)).fixedSize() }
    private func icon(_ k: SliderKind) -> some View {
        Image(systemName: k.symbol).font(.system(size: 12, weight: .medium)).frame(height: 15)
    }
    private func turned(_ t: String, _ room: CGFloat) -> some View {
        Text(t).font(style.font(10.5)).lineLimit(1).frame(width: max(0, room)).rotationEffect(.degrees(-90)).frame(
            width: 14, height: max(0, room))
    }

    @ViewBuilder private func upright(_ k: PadSlider, _ v: Double?, _ side: Side, _ s: CGSize) -> some View {
        let left = side == .left
        let foot = VStack(spacing: 2) {
            icon(k.kind)
            if let v { number(v) }
        }.padding(.bottom, 5)
        let used: CGFloat = v == nil ? 22 : 38
        switch style.look {
        case .rim, .fields, .classic:
            VStack(spacing: 4) {
                Spacer(minLength: 0)
                turned(k.label, min(96, s.height - used - 12))
                foot
            }.frame(width: s.width, height: s.height)
                .background(alignment: .bottom) {
                    if style.look == .fields {
                        ZStack(alignment: .bottom) {
                            style.hue(k.kind).pale
                            style.hue(k.kind).full.frame(height: s.height * (v ?? 1))
                        }
                    }
                }
                .overlay(alignment: left ? .leading : .trailing) {
                    if style.look == .rim, k.kind.isLevel || v != nil {
                        LookGauge(style: style, value: v, way: left ? .left : .right).frame(width: 9, height: max(0, s.height - 22))
                            .offset(x: left ? -9 : 9, y: -4)
                    }
                }
        default:
            let room = s.height - used - 12
            let wide = s.width >= 34
            let gauge = LookGauge(style: style, value: v, way: left ? .left : .right, rows: 3)
                .frame(width: min(s.width - 4, style.look == .tuner ? 15 : style.look == .halftone ? 22 : 21))
            VStack(spacing: 5) {
                HStack(spacing: 2) {
                    if v != nil, left { gauge }
                    if v == nil || wide { turned(k.label, min(v == nil ? 96 : room, room)) }
                    if v != nil, !left { gauge }
                }.frame(height: max(0, room), alignment: .bottom)
                foot
            }.padding(.top, 6).frame(width: s.width, height: s.height, alignment: .bottom)
        }
    }
    @ViewBuilder private func bottom(_ k: PadSlider, _ v: Double?, _ s: CGSize) -> some View {
        let own = [.tuner, .halftone, .signpost].contains(style.look) && v != nil
        HStack(spacing: 6) {
            icon(k.kind)
            Text(k.label).font(style.font(10.5)).lineLimit(1)
            if own { LookGauge(style: style, value: v, rows: 2).frame(height: min(14, s.height - 10)) }
            if let v { number(v) }
        }.padding(.horizontal, 12).frame(width: s.width, height: s.height)
            .background(alignment: .leading) {
                if style.look == .fields {
                    ZStack(alignment: .leading) {
                        style.hue(k.kind).pale
                        style.hue(k.kind).full.frame(width: s.width * (v ?? 1))
                    }
                }
            }
            .overlay(alignment: .bottom) {
                if style.look == .rim, v != nil {
                    LookGauge(style: style, value: v).frame(width: s.width * 0.86, height: 9).offset(y: 9)
                }
            }
    }
    @ViewBuilder private func middle(_ s: CGSize) -> some View {
        let show = shapes.filter(\.enabled).prefix(6)
        if !layout.draw {
            Color.clear
        } else if show.isEmpty {
            VStack(spacing: 5) {
                Image(systemName: "scribble.variable").font(.system(size: 18))
                Text("Draw a shape").font(style.font(11))
            }.foregroundStyle(style.soft)
        } else {
            let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: show.count == 1 ? 1 : show.count <= 4 ? 2 : 3)
            LazyVGrid(columns: columns, spacing: s.height < 120 ? 6 : 14) {
                ForEach(Array(show)) { x in
                    VStack(spacing: 5) {
                        LookShape(style: style, points: x.samples.first ?? [], width: 1.8).frame(width: 25, height: 23)
                        Text(x.action.label).font(style.font(10.5)).lineLimit(1).minimumScaleFactor(0.8)
                    }
                }
            }.padding(.horizontal, 10)
        }
    }
}
struct LookShape: View {
    var style: LookStyle, points: [CGPoint], width: CGFloat
    var body: some View {
        let x = style.shape(width: width)
        ShapeThumb(points: points, width: x.width, start: x.start, dots: x.dots, sharp: x.sharp)
    }
}

// MARK: - The cards for levels

struct LookLevel: View {
    var style: LookStyle, slider: PadSlider, value: Double?, fine: Bool, k: CGFloat
    var body: some View {
        let number = Text(value.map { fine ? String(format: "%.1f", $0 * 100) : "\(Int(($0 * 100).rounded()))" } ?? "…").font(
            style.number(20 * k)
        ).fixedSize().frame(minWidth: 50 * k, alignment: .trailing)
        let icon = Image(systemName: slider.kind == .volume && value == 0 ? "speaker.slash.fill" : slider.kind.symbol).font(
            .system(size: 16 * k, weight: .medium)
        ).frame(width: 24 * k)
        switch style.look {
        case .rim, .fields, .classic:
            HStack(spacing: 10 * k) {
                icon
                Text(slider.label).font(style.font(14 * k)).lineLimit(1)
                Spacer(minLength: 8 * k)
                number
            }.padding(.horizontal, 20 * k).padding(.bottom, style.look == .rim ? 5 * k : 0).frame(width: 260 * k, height: 54 * k)
                .background(alignment: .leading) {
                    if style.look == .fields {
                        ZStack(alignment: .leading) {
                            style.hue(slider.kind).pale
                            style.hue(slider.kind).full.frame(width: 260 * k * min(1, max(0, value ?? 0)))
                        }
                    }
                }
                .overlay(alignment: .bottom) {
                    if style.look == .rim {
                        LookGauge(style: style, value: value, k: k).frame(width: 224 * k, height: 9 * k).padding(.bottom, 4 * k)
                    }
                }
        default:
            HStack(spacing: 10 * k) {
                icon
                LookGauge(style: style, value: value, rows: 4, numbers: true, k: k).frame(
                    width: 176 * k, height: (style.look == .halftone ? 28 : 30) * k)
                number
            }.padding(.horizontal, 16 * k).frame(height: 54 * k)
        }
    }
}

struct LookTrack: View {
    var style: LookStyle, to: Double?, from: Double?, length: Double, k: CGFloat
    var body: some View {
        let w = 284 * k
        let pad = 18 * k
        let field = style.look == .fields
        let share = { (t: Double) in length > 0 ? min(1, max(0, t / length)) : 0 }
        VStack(alignment: .leading, spacing: 6 * k) {
            HStack(alignment: .center) {
                Text(to.map(Playing.time) ?? "…").font(style.number(25 * k)).fixedSize()
                Spacer(minLength: 8 * k)
                VStack(alignment: .trailing, spacing: 1 * k) {
                    Text(length > 0 ? "of \(Playing.time(length))" : " ").foregroundStyle(style.ink)
                    // Keeps its place while there is no start to tell, so the card doesn't jump.
                    Text(from.map { "from \(Playing.time($0))" } ?? " ").foregroundStyle(style.soft)
                }.font(style.font(12 * k).monospacedDigit()).fixedSize()
            }.frame(height: 32 * k)
            if !field { TrackGauge(style: style, to: to, from: from, length: length, k: k).frame(height: height) }
        }.padding(.horizontal, pad).padding(.top, 9 * k).padding(.bottom, (field ? 17 : style.look == .rim ? 6 : 11) * k).frame(width: w)
            .background(alignment: .leading) {
                if field {
                    ZStack(alignment: .bottomLeading) {
                        style.hue(.track).pale
                        style.hue(.track).full.frame(width: w * share(to ?? 0))
                        // Below the words, never through them.
                        if let from { style.ink.frame(width: 3 * k, height: 14 * k).offset(x: min(w - 3 * k, w * share(from))) }
                    }
                }
            }
    }
    private var height: CGFloat {
        switch style.look {
        case .tuner: return 29 * k
        case .halftone, .signpost: return 25 * k
        default: return 14 * k
        }
    }
}
