import AppKit

@main enum QuotaBarApp {
    @MainActor static func main() {
        if let index = CommandLine.arguments.firstIndex(of: "--render-preview"), CommandLine.arguments.count > index + 1 {
            _ = NSApplication.shared
            do { try PreviewRenderer.write(to: URL(fileURLWithPath: CommandLine.arguments[index + 1])); exit(0) }
            catch { fputs("Preview export failed\n", stderr); exit(1) }
        }
        if CommandLine.arguments.contains("--check") {
            let client = AppServerClient()
            Task {
                do {
                    let result = try await client.read()
                    print("5小时剩余：\(result.fiveHour?.percentage ?? "未知")；周剩余：\(result.weekly?.percentage ?? "未知")")
                    client.stop(); exit(0)
                } catch {
                    fputs("\(error.localizedDescription)\n", stderr)
                    client.stop(); exit(1)
                }
            }
            dispatchMain()
        }
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }
}

@MainActor final class AppDelegate: NSObject, NSApplicationDelegate {
    private let store = QuotaStore()
    private let client = AppServerClient()
    private var statusItem: NSStatusItem!
    private let popover = NSPopover()
    private let quotaView = QuotaView(compact: false)
    private let windowQuotaView = QuotaView(compact: false)
    private var dashboard: NSWindow?
    private let windowStatus = NSTextField(wrappingLabelWithString: "正在连接 Codex…")
    private let touch = TouchBarController()
    private let statusLabel = NSTextField(wrappingLabelWithString: "正在连接 Codex…")
    private var refreshButton: NSButton!
    private var timer: Timer?
    private var wakeObserver: NSObjectProtocol?
    private var touchRequested = false
    private let follow = FollowSettings()
    private let demo = CommandLine.arguments.contains("--demo")
    private var notice: String?

    func applicationDidFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.register(defaults: ["touchBarEnabled": false])
        touchRequested = UserDefaults.standard.bool(forKey: "touchBarEnabled")
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePopover)
        statusItem.button?.font = .monospacedDigitSystemFont(ofSize: 11, weight: .medium)
        buildPopover()
        store.changed = { [weak self] in self?.render() }
        if touchRequested && !demo { _ = touch.enable() }
        if demo {
            Task { await store.refresh { QuotaSnapshot(
                fiveHour: QuotaWindow(usedPercent: 24, windowDurationMins: 300, resetsAt: Date().addingTimeInterval(7200).timeIntervalSince1970),
                weekly: QuotaWindow(usedPercent: 61, windowDurationMins: 10080, resetsAt: Date().addingTimeInterval(172800).timeIntervalSince1970), updatedAt: Date()) } }
        }
        render()
        showDashboard()
        if !demo { refresh() }
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in if self?.demo == false { self?.refresh() } }
        }
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.client.stop()
                if self.touchRequested && !self.demo { _ = self.touch.enable() }
                // Allow any interrupted refresh to finish before retrying.
                try? await Task.sleep(nanoseconds: 500_000_000)
                if !self.demo { self.refresh() }
            }
        }
    }
    private func buildPopover() {
        let controller = NSViewController()
        controller.view = NSView(frame: NSRect(x: 0, y: 0, width: 446, height: 228))
        let title = NSTextField(labelWithString: "Codex 额度")
        title.font = .systemFont(ofSize: 17, weight: .semibold)
        title.frame = NSRect(x: 18, y: 190, width: 240, height: 25)
        controller.view.addSubview(title)
        let subtitle = NSTextField(labelWithString: "剩余额度 · 每分钟更新")
        subtitle.font = .systemFont(ofSize: 10)
        subtitle.textColor = .secondaryLabelColor
        subtitle.frame = NSRect(x: 280, y: 195, width: 160, height: 16)
        controller.view.addSubview(subtitle)
        quotaView.frame.origin = NSPoint(x: 0, y: 83)
        controller.view.addSubview(quotaView)
        statusLabel.frame = NSRect(x: 18, y: 40, width: 410, height: 39)
        statusLabel.font = .systemFont(ofSize: 10)
        statusLabel.textColor = .secondaryLabelColor
        controller.view.addSubview(statusLabel)
        refreshButton = NSButton(title: "刷新", target: self, action: #selector(refresh))
        refreshButton.frame = NSRect(x: 14, y: 8, width: 70, height: 28)
        controller.view.addSubview(refreshButton)
        let settings = NSButton(title: "设置…", target: self, action: #selector(showSettings(_:)))
        settings.frame = NSRect(x: 350, y: 8, width: 80, height: 28)
        controller.view.addSubview(settings)
        popover.contentViewController = controller
        popover.contentSize = controller.view.frame.size
        popover.behavior = .transient
    }
    private func showDashboard() {
        if dashboard == nil {
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 446, height: 220),
                                  styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
            window.title = demo ? "CodexQuota · 演示数据 / Demo" : "CodexQuota · 额度监控"
            window.isReleasedWhenClosed = false
            window.center()
            windowQuotaView.frame.origin = NSPoint(x: 8, y: 100)
            window.contentView?.addSubview(windowQuotaView)
            windowStatus.frame = NSRect(x: 24, y: 50, width: 398, height: 42)
            windowStatus.font = .systemFont(ofSize: 11)
            window.contentView?.addSubview(windowStatus)
            let refresh = NSButton(title: "立即刷新", target: self, action: #selector(refresh))
            refresh.frame = NSRect(x: 20, y: 12, width: 95, height: 30)
            window.contentView?.addSubview(refresh)
            let settings = NSButton(title: "设置…", target: self, action: #selector(showSettings(_:)))
            settings.frame = NSRect(x: 340, y: 12, width: 85, height: 30)
            window.contentView?.addSubview(settings)
            dashboard = window
        }
        NSApp.activate(ignoringOtherApps: true)
        dashboard?.makeKeyAndOrderFront(nil)
    }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showDashboard()
        return true
    }
    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown { popover.performClose(nil) }
        else { popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY) }
    }
    @objc private func refresh() {
        guard !demo else { return }
        notice = nil
        Task { await store.refresh { try await client.read() } }
    }
    private func render() {
        let snapshot = store.snapshot
        quotaView.snapshot = snapshot
        windowQuotaView.snapshot = snapshot
        touch.quotaView.snapshot = snapshot
        let stale = store.error != nil
        quotaView.stale = stale; touch.quotaView.stale = stale
        windowQuotaView.stale = stale
        statusItem.button?.title = "5h \(snapshot?.fiveHour?.percentage ?? "--")  周 \(snapshot?.weekly?.percentage ?? "--")" + (stale ? " !" : "")
        refreshButton.isEnabled = !store.isRefreshing
        refreshButton.title = store.isRefreshing ? "刷新中" : "刷新"
        if let error = store.error {
            statusLabel.stringValue = (snapshot != nil ? "保留上次数据 · " : "") + error
        } else if store.isRefreshing {
            statusLabel.stringValue = snapshot == nil ? "正在连接 Codex…" : "正在刷新，继续显示上次数据…"
        } else if let snapshot {
            statusLabel.stringValue = "更新于 \(DateFormatter.localizedString(from: snapshot.updatedAt, dateStyle: .none, timeStyle: .medium)) · 重置时间使用系统时区"
        }
        if demo { statusLabel.stringValue = "演示数据 / Demo data · 未连接账户 / No account connected" }
        if let notice { statusLabel.stringValue = notice }
        windowStatus.stringValue = statusLabel.stringValue
        statusItem.button?.toolTip = statusLabel.stringValue
    }
    @objc private func showSettings(_ sender: NSButton) {
        let menu = NSMenu()
        func add(_ title: String, _ action: Selector) -> NSMenuItem {
            let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
            item.target = self; menu.addItem(item); return item
        }
        let item = add("Touch Bar 常驻", #selector(toggleTouch))
        item.state = touchRequested ? .on : .off
        _ = add("重新显示 Touch Bar", #selector(restoreTouch))
        menu.addItem(.separator())
        let followItem = add("随 Codex 启动时弹出窗口", #selector(toggleFollow))
        followItem.state = follow.isEnabled ? .on : .off
        _ = add("卸载自动跟随并重置设置…", #selector(resetSettings))
        menu.addItem(.separator())
        _ = add("选择 Codex 可执行文件…", #selector(selectExecutable))
        _ = add("恢复自动查找路径", #selector(resetExecutable))
        menu.addItem(.separator())
        _ = add("退出", #selector(quit))
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: sender.bounds.maxY), in: sender)
    }
    @objc private func toggleFollow() {
        guard !demo else { return }
        do {
            if follow.isEnabled { try follow.disable(); notice = "已关闭自动跟随。" }
            else { try follow.enable(); notice = "已开启；下次启动 Codex 时自动弹出窗口。" }
        } catch { notice = error.localizedDescription }
        render()
    }
    @objc private func resetSettings() {
        guard !demo else { return }
        let alert = NSAlert()
        alert.messageText = "关闭自动跟随并重置 CodexQuota？"
        alert.informativeText = "将移除本应用的登录代理和设置，然后退出。不会删除 Codex 或其账户数据。之后可把 CodexQuota.app 拖到废纸篓。"
        alert.addButton(withTitle: "重置并退出")
        alert.addButton(withTitle: "取消")
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        do {
            try follow.disable()
            if let identifier = Bundle.main.bundleIdentifier { UserDefaults.standard.removePersistentDomain(forName: identifier) }
            quit()
        } catch { notice = "无法移除自动跟随，请重试或按卸载文档操作。"; render() }
    }
    @objc private func toggleTouch() {
        touchRequested.toggle()
        UserDefaults.standard.set(touchRequested, forKey: "touchBarEnabled")
        if touchRequested { restoreTouch() } else { touch.disable() }
    }
    @objc private func restoreTouch() {
        guard !demo else { return }
        if !touch.enable() { notice = "当前系统不支持 Touch Bar 私有接口，菜单栏监控仍可使用。" }
        render()
    }
    @objc private func selectExecutable() {
        guard !demo else { return }
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false
        panel.message = "选择 codex 可执行文件（不是 .app 文件夹）"
        panel.showsHiddenFiles = true
        panel.treatsFilePackagesAsDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard FileManager.default.isExecutableFile(atPath: url.path) else {
            notice = "所选文件不可执行"; render(); return
        }
        let confirmation = NSAlert()
        confirmation.messageText = "运行所选 Codex 文件？"
        confirmation.informativeText = "请只选择你信任的 Codex 可执行文件。程序将以当前用户权限运行。"
        confirmation.addButton(withTitle: "使用此文件")
        confirmation.addButton(withTitle: "取消")
        guard confirmation.runModal() == .alertFirstButtonReturn else { return }
        UserDefaults.standard.set(url.path, forKey: "codexPath")
        reconnect()
    }
    @objc private func resetExecutable() {
        UserDefaults.standard.removeObject(forKey: "codexPath")
        reconnect()
    }
    private func reconnect() {
        client.stop()
        Task { try? await Task.sleep(nanoseconds: 100_000_000); refresh() }
    }
    @objc private func quit() { NSApp.terminate(nil) }
    func applicationWillTerminate(_ notification: Notification) {
        timer?.invalidate()
        if let wakeObserver { NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver) }
        client.stop()
        touch.disable()
    }
}
