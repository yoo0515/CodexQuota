import AppKit

// A login agent observes app launches, without polling or accessibility access.
final class CodexFollower {
    let quotaURL: URL
    let identifiers: Set<String> = ["com.openai.codex"]
    var observer: NSObjectProtocol?
    init(path: String) {
        quotaURL = URL(fileURLWithPath: path)
        observer = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didLaunchApplicationNotification, object: nil, queue: .main
        ) { [weak self] notification in
            guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
            self?.handle(app)
        }
        for app in NSWorkspace.shared.runningApplications { handle(app) }
    }
    func handle(_ app: NSRunningApplication) {
        guard let identifier = app.bundleIdentifier, identifiers.contains(identifier) else { return }
        let config = NSWorkspace.OpenConfiguration()
        config.activates = true
        NSWorkspace.shared.openApplication(at: quotaURL, configuration: config) { _, error in
            if error != nil { fputs("Unable to open quota monitor. Reinstall CodexQuota and re-enable Follow Codex.\n", stderr) }
        }
    }
}
guard CommandLine.arguments.count == 2,
      FileManager.default.fileExists(atPath: CommandLine.arguments[1] + "/Contents/MacOS/QuotaBar") else { exit(0) }
let follower = CodexFollower(path: CommandLine.arguments[1])
withExtendedLifetime(follower) { RunLoop.main.run() }
