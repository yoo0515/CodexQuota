import AppKit
import TouchBarBridge

@MainActor final class TouchBarController: NSObject, NSTouchBarDelegate {
    let quotaView = QuotaView(compact: true)
    private let bar = NSTouchBar()
    private let identifier = NSTouchBarItem.Identifier("local.codexquota.quota")
    private let trayIdentifier = NSTouchBarItem.Identifier("local.codexquota.tray")
    private var tray: NSCustomTouchBarItem?
    private(set) var enabled = false
    override init() {
        super.init()
        bar.delegate = self
        bar.defaultItemIdentifiers = [identifier]
    }
    func enable() -> Bool {
        if tray == nil {
            let item = NSCustomTouchBarItem(identifier: trayIdentifier)
            item.view = NSButton(title: "额度", target: self, action: #selector(present))
            if QBInstallTray(item, trayIdentifier.rawValue) { tray = item }
        }
        enabled = QBPresent(bar, trayIdentifier.rawValue)
        return enabled
    }
    @objc func present() { _ = enable() }
    func disable() {
        QBDismiss(bar)
        if let tray { QBRemoveTray(tray, trayIdentifier.rawValue) }
        tray = nil
        enabled = false
    }
    func touchBar(_ touchBar: NSTouchBar, makeItemForIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? {
        guard identifier == self.identifier else { return nil }
        let item = NSCustomTouchBarItem(identifier: identifier)
        item.view = quotaView
        quotaView.widthAnchor.constraint(equalToConstant: 590).isActive = true
        quotaView.heightAnchor.constraint(equalToConstant: 30).isActive = true
        return item
    }
}
