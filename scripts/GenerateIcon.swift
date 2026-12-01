import AppKit
import Foundation

let output = CommandLine.arguments[1]
let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
let tile = NSBezierPath(roundedRect: NSRect(x: 64, y: 64, width: 896, height: 896), xRadius: 200, yRadius: 200)
NSColor.white.setFill()
tile.fill()

// Single three-cell battery. Two charged cells share one continuous pink–purple gradient.
let pink = NSColor(red: 0.94, green: 0.55, blue: 0.76, alpha: 1)
let purple = NSColor(red: 0.62, green: 0.43, blue: 0.88, alpha: 1)
let gradient = NSGradient(starting: pink, ending: purple)!
let body = NSRect(x: 200, y: 349, width: 590, height: 326)
let outline = NSBezierPath(roundedRect: body, xRadius: 70, yRadius: 70)
outline.lineWidth = 14
NSGraphicsContext.saveGraphicsState()
let ring = NSBezierPath(roundedRect: body.insetBy(dx: -7, dy: -7), xRadius: 77, yRadius: 77)
ring.append(NSBezierPath(roundedRect: body.insetBy(dx: 7, dy: 7), xRadius: 63, yRadius: 63))
ring.windingRule = .evenOdd
ring.addClip()
gradient.draw(in: NSBezierPath(rect: body.insetBy(dx: -7, dy: -7)), angle: -20)
NSGraphicsContext.restoreGraphicsState()

for index in 0..<3 {
    let cell = NSBezierPath(roundedRect: NSRect(x: 229 + CGFloat(index) * 180, y: 378, width: 166, height: 268), xRadius: 40, yRadius: 40)
    if index < 2 {
        NSGraphicsContext.saveGraphicsState()
        cell.addClip()
        gradient.draw(in: NSBezierPath(rect: NSRect(x: 229, y: 378, width: 346, height: 268)), angle: -20)
        NSGraphicsContext.restoreGraphicsState()
    } else {
        NSColor(red: 0.96, green: 0.94, blue: 0.98, alpha: 1).setFill()
        cell.fill()
    }
}
purple.setFill()
NSBezierPath(roundedRect: NSRect(x: 811, y: 454, width: 28, height: 116), xRadius: 14, yRadius: 14).fill()
NSGraphicsContext.restoreGraphicsState()
try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: output))
