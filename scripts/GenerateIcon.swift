import AppKit
import Foundation
let output = CommandLine.arguments[1]
let image = NSImage(size: NSSize(width: 1024, height: 1024))
image.lockFocus()
let tile = NSBezierPath(roundedRect: NSRect(x: 74, y: 74, width: 876, height: 876), xRadius: 200, yRadius: 200)
NSGradient(starting: NSColor(red: 0.14, green: 0.20, blue: 0.29, alpha: 1), ending: NSColor(red: 0.035, green: 0.065, blue: 0.12, alpha: 1))!.draw(in: tile, angle: -75)
NSColor(white: 1, alpha: 0.13).setStroke(); tile.lineWidth = 3; tile.stroke()
// Two inset battery tracks, five segments each. No text or third-party brand mark.
for (row, filled) in [4, 3].enumerated() {
    let y = CGFloat(555 - row * 210)
    let track = NSBezierPath(roundedRect: NSRect(x: 230, y: y, width: 532, height: 144), xRadius: 39, yRadius: 39)
    NSColor(white: 0.01, alpha: 0.35).setFill(); track.fill()
    NSColor(white: 1, alpha: 0.22).setStroke(); track.lineWidth = 4; track.stroke()
    for index in 0..<5 {
        let rect = NSRect(x: 249 + CGFloat(index) * 99, y: y + 20, width: 86, height: 104)
        let segment = NSBezierPath(roundedRect: rect, xRadius: 19, yRadius: 19)
        if index < filled {
            NSGradient(starting: NSColor(red: 0.32, green: 0.97, blue: 0.77, alpha: 1), ending: NSColor(red: 0.08, green: 0.70, blue: 0.67, alpha: 1))!.draw(in: segment, angle: -90)
        } else { NSColor(white: 1, alpha: 0.09).setFill(); segment.fill() }
    }
    NSColor(red: 0.25, green: 0.84, blue: 0.75, alpha: 0.8).setFill()
    NSBezierPath(roundedRect: NSRect(x: 774, y: y + 49, width: 18, height: 46), xRadius: 8, yRadius: 8).fill()
}
image.unlockFocus()
let bitmap = NSBitmapImageRep(data: image.tiffRepresentation!)!
try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: output))
