// Renders the CoPi app icon to the PNG path given as argument.
// Same language as SoundPath's icon: graphite squircle with a faint dot grid, cream shapes with dark
// outlines, one glowing orange wire. Here the wire is a paperclip holding a sheet (front) over a grey one (history).
// macOS icon grid: 1024 canvas, 824×824 body.
import AppKit

let size: CGFloat = 1024
let out = CommandLine.arguments[1]

func color(_ hex: UInt32, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}

let graphiteTop = color(0x2A2D35), graphiteBottom = color(0x16181D)
let orange = color(0xFF6B3D), cream = color(0xF4EFE6), ink = color(0x16181C)
let grey = color(0xA6A49E), creamLine = color(0xCFC9BE)

func withShadow(_ shadowColor: NSColor, blur: CGFloat, y: CGFloat = 0, _ draw: () -> Void) {
    NSGraphicsContext.saveGraphicsState()
    let s = NSShadow()
    s.shadowBlurRadius = blur
    s.shadowOffset = NSSize(width: 0, height: -y)
    s.shadowColor = shadowColor
    s.set()
    draw()
    NSGraphicsContext.restoreGraphicsState()
}

func rotated(_ degrees: CGFloat, around c: NSPoint, _ draw: () -> Void) {
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: c.x, yBy: c.y)
    t.rotate(byDegrees: degrees)
    t.translateX(by: -c.x, yBy: -c.y)
    t.concat()
    draw()
    NSGraphicsContext.restoreGraphicsState()
}

/// Classic two-loop paperclip centred on x = cx, spanning y = bottom...top.
func paperclip(cx: CGFloat, bottom: CGFloat, top: CGFloat) -> NSBezierPath {
    let r1: CGFloat = 92, r2: CGFloat = 66, r3: CGFloat = 40
    let p = NSBezierPath()
    p.move(to: NSPoint(x: cx - r1, y: bottom + 150))
    p.line(to: NSPoint(x: cx - r1, y: top - r1))
    p.appendArc(withCenter: NSPoint(x: cx, y: top - r1), radius: r1, startAngle: 180, endAngle: 0, clockwise: true)
    p.line(to: NSPoint(x: cx + r1, y: bottom + r2))
    p.appendArc(withCenter: NSPoint(x: cx + r1 - r2, y: bottom + r2), radius: r2, startAngle: 0, endAngle: 180, clockwise: true)
    let innerX = cx + r1 - 2 * r2
    p.line(to: NSPoint(x: innerX, y: top - r1 - 40))
    p.appendArc(withCenter: NSPoint(x: innerX + r3, y: top - r1 - 40), radius: r3, startAngle: 180, endAngle: 0, clockwise: true)
    p.line(to: NSPoint(x: innerX + 2 * r3, y: bottom + 190))
    p.lineCapStyle = .round
    p.lineJoinStyle = .round
    return p
}

let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { _ in
    // Body
    let body = NSRect(x: 100, y: 100, width: 824, height: 824)
    let bodyPath = NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185)
    withShadow(.black.withAlphaComponent(0.35), blur: 28, y: 12) {
        graphiteBottom.setFill()
        bodyPath.fill()
    }
    NSGradient(starting: graphiteTop, ending: graphiteBottom)!.draw(in: bodyPath, angle: -90)

    // Faint dot grid
    NSGraphicsContext.saveGraphicsState()
    bodyPath.addClip()
    color(0xFFFFFF, 0.045).setFill()
    var y: CGFloat = 132
    while y < 924 {
        var x: CGFloat = 132
        while x < 924 {
            NSBezierPath(ovalIn: NSRect(x: x - 3, y: y - 3, width: 6, height: 6)).fill()
            x += 56
        }
        y += 56
    }
    NSGraphicsContext.restoreGraphicsState()

    // Rim highlight
    color(0xFFFFFF, 0.07).setStroke()
    let rim = NSBezierPath(roundedRect: body.insetBy(dx: 2, dy: 2), xRadius: 183, yRadius: 183)
    rim.lineWidth = 4
    rim.stroke()

    // Sheets: grey one behind (history), cream one in front; dark outlines like SoundPath's nodes.
    let sheet = NSRect(x: 318, y: 236, width: 400, height: 470)
    let centre = NSPoint(x: sheet.midX, y: sheet.midY)
    rotated(-11, around: centre) {
        let back = NSBezierPath(roundedRect: sheet.offsetBy(dx: 40, dy: -10), xRadius: 54, yRadius: 54)
        grey.setFill(); back.fill()
        ink.setStroke(); back.lineWidth = 16; back.stroke()
    }
    let front = NSBezierPath(roundedRect: sheet, xRadius: 54, yRadius: 54)
    withShadow(.black.withAlphaComponent(0.35), blur: 24, y: 10) {
        cream.setFill(); front.fill()
    }
    ink.setStroke(); front.lineWidth = 16; front.stroke()
    creamLine.setFill()
    for (i, w) in [250, 290, 210].enumerated() {
        let ly = sheet.minY + 190 - CGFloat(i) * 64
        NSBezierPath(roundedRect: NSRect(x: sheet.minX + 70, y: ly, width: CGFloat(w), height: 34),
                     xRadius: 17, yRadius: 17).fill()
    }

    // Paperclip: dark outline under a glowing orange wire, over the sheet's top edge.
    let clip = paperclip(cx: sheet.minX + 150, bottom: sheet.maxY - 250, top: sheet.maxY + 120)
    rotated(-8, around: NSPoint(x: sheet.minX + 150, y: sheet.maxY - 60)) {
        ink.setStroke()
        clip.lineWidth = 46
        clip.stroke()
        withShadow(orange.withAlphaComponent(0.6), blur: 30) {
            orange.setStroke()
            clip.lineWidth = 24
            clip.stroke()
        }
    }
    return true
}
let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
