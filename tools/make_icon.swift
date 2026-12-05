// Draws the 1024x1024 app icon. Usage: swift tools/make_icon.swift <output.png>
import AppKit

let size: CGFloat = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
let ctx = NSGraphicsContext(bitmapImageRep: rep)!
NSGraphicsContext.current = ctx
let cg = ctx.cgContext

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: r, green: g, blue: b, alpha: a)
}

// Background: purple-to-sky gradient with a soft glow behind the bars.
NSGradient(colors: [rgb(0.47, 0.36, 0.98), rgb(0.33, 0.62, 1.0)])!
    .draw(in: NSRect(x: 0, y: 0, width: size, height: size), angle: -60)
NSGradient(colors: [rgb(1, 1, 1, 0.35), rgb(1, 1, 1, 0)])!
    .draw(fromCenter: NSPoint(x: 512, y: 540), radius: 0, toCenter: NSPoint(x: 512, y: 540), radius: 520, options: [])

// Little sparkle stars.
func star(_ c: NSPoint, _ r: CGFloat, _ alpha: CGFloat) {
    let p = NSBezierPath()
    for i in 0..<8 {
        let rad = i % 2 == 0 ? r : r * 0.38
        let a = CGFloat(i) * .pi / 4 + .pi / 2
        let pt = NSPoint(x: c.x + cos(a) * rad, y: c.y + sin(a) * rad)
        i == 0 ? p.move(to: pt) : p.line(to: pt)
    }
    p.close()
    rgb(1, 1, 1, alpha).setFill()
    p.fill()
}
star(NSPoint(x: 150, y: 880), 34, 0.9)
star(NSPoint(x: 880, y: 160), 26, 0.75)
star(NSPoint(x: 905, y: 905), 20, 0.6)
star(NSPoint(x: 110, y: 170), 18, 0.55)

// Rails.
let railColor = rgb(0.55, 0.34, 0.18)
for (y, tilt) in [(CGFloat(735), CGFloat(-26)), (CGFloat(300), CGFloat(26))] {
    let p = NSBezierPath()
    p.lineWidth = 30
    p.lineCapStyle = .round
    p.move(to: NSPoint(x: 120, y: y))
    p.line(to: NSPoint(x: 900, y: y + tilt))
    railColor.setStroke()
    cg.saveGState()
    cg.setShadow(offset: CGSize(width: 0, height: -6), blur: 10, color: NSColor(white: 0, alpha: 0.25).cgColor)
    p.stroke()
    cg.restoreGState()
}

// Bars.
let colors: [NSColor] = [
    rgb(0.95, 0.26, 0.30), rgb(1.0, 0.55, 0.15), rgb(1.0, 0.80, 0.10), rgb(0.35, 0.80, 0.30),
    rgb(0.15, 0.70, 0.85), rgb(0.25, 0.45, 0.95), rgb(0.62, 0.40, 0.95), rgb(0.95, 0.40, 0.78),
]
let w: CGFloat = 80, gap: CGFloat = 16
let total = w * 8 + gap * 7
for (i, color) in colors.enumerated() {
    let h = 660 - CGFloat(i) * 46
    let x = (size - total) / 2 + CGFloat(i) * (w + gap)
    let r = NSRect(x: x, y: 518 - h / 2, width: w, height: h)
    let path = NSBezierPath(roundedRect: r, xRadius: 26, yRadius: 26)

    cg.saveGState()
    cg.setShadow(offset: CGSize(width: 0, height: -14), blur: 22, color: NSColor(white: 0, alpha: 0.3).cgColor)
    color.setFill()
    path.fill()
    cg.restoreGState()

    // Shading: lighter left edge, darker right edge.
    cg.saveGState()
    path.addClip()
    NSGradient(colors: [NSColor(white: 1, alpha: 0.35), NSColor(white: 1, alpha: 0), NSColor(white: 0, alpha: 0.15)],
               atLocations: [0, 0.45, 1], colorSpace: .sRGB)!
        .draw(in: r, angle: 0)
    cg.restoreGState()

    // Pegs.
    for py in [r.maxY - 52, r.minY + 32] {
        rgb(1, 1, 1, 0.9).setFill()
        NSBezierPath(ovalIn: NSRect(x: r.midX - 11, y: py, width: 22, height: 22)).fill()
    }
}

// Mallet resting across the bars.
cg.saveGState()
cg.translateBy(x: 640, y: 250)
cg.rotate(by: .pi / 5.2)
cg.setShadow(offset: CGSize(width: 0, height: -10), blur: 16, color: NSColor(white: 0, alpha: 0.35).cgColor)
rgb(0.93, 0.78, 0.55).setFill()
NSBezierPath(roundedRect: NSRect(x: -14, y: -40, width: 28, height: 380), xRadius: 14, yRadius: 14).fill()
let head = NSRect(x: -62, y: 300, width: 124, height: 124)
rgb(0.98, 0.98, 1).setFill()
NSBezierPath(ovalIn: head).fill()
cg.restoreGState()
cg.saveGState()
cg.translateBy(x: 640, y: 250)
cg.rotate(by: .pi / 5.2)
NSGradient(colors: [rgb(1, 1, 1), rgb(0.82, 0.84, 0.95)])!
    .draw(in: NSBezierPath(ovalIn: head), relativeCenterPosition: NSPoint(x: -0.3, y: 0.3))
cg.restoreGState()

// App Store icons must not have transparency: redraw into an opaque RGB context.
import UniformTypeIdentifiers
let opaque = CGContext(data: nil, width: Int(size), height: Int(size), bitsPerComponent: 8, bytesPerRow: 0,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
opaque.draw(rep.cgImage!, in: CGRect(x: 0, y: 0, width: size, height: size))
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL,
                                           UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, opaque.makeImage()!, nil)
CGImageDestinationFinalize(dest)
