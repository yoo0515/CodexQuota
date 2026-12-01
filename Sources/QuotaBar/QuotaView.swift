import AppKit

final class QuotaView: NSView {
    var snapshot: QuotaSnapshot? { didSet { needsDisplay = true; updateAccessibility() } }
    var stale = false { didSet { needsDisplay = true } }
    let compact: Bool
    init(compact: Bool) {
        self.compact = compact
        super.init(frame: NSRect(x: 0, y: 0, width: compact ? 590 : 430, height: compact ? 30 : 102))
        setAccessibilityElement(true)
        setAccessibilityRole(.staticText)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    override var isFlipped: Bool { true }
    private func updateAccessibility() {
        setAccessibilityLabel("5小时剩余 \(snapshot?.fiveHour?.percentage ?? "未知")，周限额剩余 \(snapshot?.weekly?.percentage ?? "未知")")
    }
    override func draw(_ dirtyRect: NSRect) {
        let rows: [(String, QuotaWindow?)] = [("5小时", snapshot?.fiveHour), ("周限额", snapshot?.weekly)]
        for (index, row) in rows.enumerated() {
            let y = compact ? CGFloat(index) * 15 : CGFloat(index) * 48 + 12
            let font = NSFont.systemFont(ofSize: compact ? 10 : 12, weight: .medium)
            let color: NSColor = compact ? .white : .labelColor
            text(row.0, rect: NSRect(x: compact ? 2 : 16, y: y, width: 48, height: 17), font: font, color: color)
            let barX: CGFloat = compact ? 53 : 72
            let barWidth: CGFloat = compact ? 315 : 170
            let barY = y + (compact ? 2 : 3)
            let barHeight: CGFloat = compact ? 10 : 12
            let remaining = row.1?.remaining ?? 0
            let tint: NSColor = remaining <= 10 ? .systemRed : remaining <= 30 ? .systemOrange : .systemGreen
            let count = 20
            let segmentWidth = (barWidth - CGFloat(count - 1) * 3) / CGFloat(count)
            for segment in 0..<count {
                let rect = NSRect(x: barX + CGFloat(segment) * (segmentWidth + 3), y: barY, width: segmentWidth, height: barHeight)
                (compact ? NSColor(white: 0.23, alpha: 1) : NSColor.quaternaryLabelColor).setFill()
                NSBezierPath(roundedRect: rect, xRadius: 1.5, yRadius: 1.5).fill()
                let fill = min(1, max(0, remaining / 5 - Double(segment)))
                if row.1 != nil && fill > 0 {
                    tint.withAlphaComponent(stale ? 0.5 : 1).setFill()
                    NSBezierPath(roundedRect: NSRect(x: rect.minX, y: rect.minY, width: rect.width * fill, height: rect.height), xRadius: 1, yRadius: 1).fill()
                }
            }
            let percentage = row.1?.percentage ?? "--"
            text(percentage, rect: NSRect(x: barX + barWidth + 10, y: y, width: 47, height: 17),
                 font: .monospacedDigitSystemFont(ofSize: compact ? 11 : 13, weight: .semibold), color: color)
            let reset = row.1?.resetText ?? "暂无额度数据"
            text((stale ? "旧 · " : "") + reset,
                 rect: NSRect(x: compact ? 425 : 302, y: y + (compact ? 0 : 1), width: compact ? 164 : 125, height: 17),
                 font: .systemFont(ofSize: compact ? 10 : 10), color: compact ? .lightGray : .secondaryLabelColor)
            if !compact {
                let used = row.1.map { String(format: "已用 %.0f%%", $0.usedPercent) } ?? "等待 app-server 返回"
                text(used, rect: NSRect(x: barX, y: y + 20, width: 210, height: 16), font: .systemFont(ofSize: 10), color: .secondaryLabelColor)
            }
        }
    }
    private func text(_ string: String, rect: NSRect, font: NSFont, color: NSColor) {
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = .byTruncatingTail
        (string as NSString).draw(in: rect, withAttributes: [.font: font, .foregroundColor: color, .paragraphStyle: style])
    }
}
