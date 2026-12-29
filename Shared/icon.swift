import AppKit
// Draws both apps' icons: a dark tile, with one part lit.
let kind = CommandLine.arguments[1]
let out = CommandLine.arguments[2]
func draw(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(px) / 1024
    let c = NSGraphicsContext.current!.cgContext
    c.scaleBy(x: s, y: s)
    let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 186, yRadius: 186)
    c.saveGState()
    c.setShadow(offset: CGSize(width: 0, height: -10 * s), blur: 24 * s, color: NSColor.black.withAlphaComponent(0.3).cgColor)
    NSColor(srgbRed: 0.13, green: 0.14, blue: 0.16, alpha: 1).setFill()
    tile.fill()
    c.restoreGState()
    let ours = kind == "padthy"
    NSGradient(colors: [
        ours ? NSColor(srgbRed: 0.333, green: 0.314, blue: 0.498, alpha: 1) : NSColor(srgbRed: 0.23, green: 0.25, blue: 0.28, alpha: 1),
        ours ? NSColor(srgbRed: 0.145, green: 0.149, blue: 0.294, alpha: 1) : NSColor(srgbRed: 0.10, green: 0.11, blue: 0.13, alpha: 1),
    ])!.draw(in: tile, angle: -90)
    let lit = NSColor(srgbRed: 0.31, green: 0.83, blue: 0.72, alpha: 1)
    let quiet = NSColor.white.withAlphaComponent(0.16)
    func bar(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat, _ col: NSColor) {
        col.setFill()
        NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: r, yRadius: r).fill()
    }
    if ours {
        // A trackpad with its left edge lit. The lit edge runs on below it, and the two together are a P.
        let u: CGFloat = 824 / 124
        func at(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: 100 + x * u, y: 924 - y * u) }
        let bowl = NSBezierPath()
        bowl.move(to: at(37, 34))
        bowl.appendArc(from: at(90, 34), to: at(90, 80), radius: 14 * u)
        bowl.appendArc(from: at(90, 80), to: at(37, 80), radius: 14 * u)
        bowl.line(to: at(37, 80))
        bowl.lineWidth = 11 * u
        NSColor(srgbRed: 0.61, green: 0.61, blue: 0.72, alpha: 1).setStroke()
        bowl.stroke()
        let stem = NSBezierPath()
        stem.move(to: at(37, 34))
        stem.line(to: at(37, 94))
        stem.lineWidth = 11 * u
        stem.lineCapStyle = .round
        c.setShadow(offset: .zero, blur: 46 * s, color: NSColor.white.withAlphaComponent(0.55).cgColor)
        NSColor.white.setStroke()
        stem.stroke()
    } else {
        for (i, h) in [0.42, 0.78, 0.58].enumerated() {
            let x = 292 + CGFloat(i) * 164
            bar(x, 292, 112, 440, 44, quiet)
            bar(x, 292, 112, 440 * h, 44, i == 1 ? lit : NSColor.white.withAlphaComponent(0.92))
        }
    }
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}
try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
for p in [16, 32, 128, 256, 512] {
    try! draw(p).write(to: URL(fileURLWithPath: "\(out)/icon_\(p)x\(p).png"))
    try! draw(p * 2).write(to: URL(fileURLWithPath: "\(out)/icon_\(p)x\(p)@2x.png"))
}
