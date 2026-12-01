import AppKit

/// Documentation image with synthetic values. Never connects to Codex or loads preferences.
enum PreviewRenderer {
    @MainActor static func write(to url: URL) throws {
        let canvas = NSView(frame: NSRect(x: 0, y: 0, width: 630, height: 290))
        canvas.wantsLayer = true
        canvas.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        let header = NSTextField(labelWithString: "CodexQuota")
        header.font = .systemFont(ofSize: 24, weight: .semibold)
        header.frame = NSRect(x: 26, y: 236, width: 550, height: 35)
        canvas.addSubview(header)
        let quota = QuotaView(compact: false)
        quota.frame.origin = NSPoint(x: 15, y: 120)
        let demo = QuotaSnapshot(
            fiveHour: QuotaWindow(usedPercent: 24, windowDurationMins: 300, resetsAt: 2000000000),
            weekly: QuotaWindow(usedPercent: 61, windowDurationMins: 10080, resetsAt: 2000400000), updatedAt: Date())
        quota.snapshot = demo
        canvas.addSubview(quota)
        let compact = QuotaView(compact: true)
        compact.frame.origin = NSPoint(x: 20, y: 58)
        compact.snapshot = demo
        compact.wantsLayer = true
        compact.layer?.backgroundColor = NSColor.black.cgColor
        canvas.addSubview(compact)
        let label = NSTextField(labelWithString: "DEMO DATA · Synthetic preview / 演示数据 · 非实机 Touch Bar 照片")
        label.font = .systemFont(ofSize: 11)
        label.textColor = .secondaryLabelColor
        label.frame = NSRect(x: 26, y: 20, width: 580, height: 18)
        canvas.addSubview(label)
        guard let bitmap = canvas.bitmapImageRepForCachingDisplay(in: canvas.bounds) else { throw MonitorError.message("No bitmap") }
        canvas.cacheDisplay(in: canvas.bounds, to: bitmap)
        guard let png = bitmap.representation(using: .png, properties: [:]) else { throw MonitorError.message("No PNG") }
        try png.write(to: url)
    }
}
