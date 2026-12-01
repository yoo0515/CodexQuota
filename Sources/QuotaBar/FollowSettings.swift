import Foundation

/// Owns only this app's LaunchAgent. Never modifies Codex, shell profiles or other login items.
struct FollowSettings {
    static let label = "local.codexquota.follow"
    let home: URL
    let appURL: URL
    let run: ([String]) throws -> Int32

    init(home: URL = FileManager.default.homeDirectoryForCurrentUser,
         appURL: URL = Bundle.main.bundleURL,
         run: @escaping ([String]) throws -> Int32 = FollowSettings.launchctl) {
        self.home = home; self.appURL = appURL; self.run = run
    }
    var plistURL: URL { home.appendingPathComponent("Library/LaunchAgents/\(Self.label).plist") }
    var isEnabled: Bool { FileManager.default.fileExists(atPath: plistURL.path) }
    var helperURL: URL { appURL.appendingPathComponent("Contents/Helpers/FollowCodex") }
    private var domain: String { "gui/\(getuid())" }

    func enable() throws {
        guard appURL.pathExtension == "app", !appURL.path.hasPrefix("/Volumes/"),
              FileManager.default.isExecutableFile(atPath: helperURL.path) else {
            throw MonitorError.message("请先将完整的 CodexQuota.app 复制到应用程序文件夹，再开启自动跟随。")
        }
        let plist: [String: Any] = [
            "Label": Self.label,
            "ProgramArguments": [helperURL.path, appURL.path],
            "RunAtLoad": true, "KeepAlive": true,
            "ProcessType": "Background", "ThrottleInterval": 30
        ]
        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        try FileManager.default.createDirectory(at: plistURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let previous = try? Data(contentsOf: plistURL)
        _ = try? run(["bootout", "\(domain)/\(Self.label)"])
        try data.write(to: plistURL, options: .atomic)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: plistURL.path)
        do {
            guard try run(["bootstrap", domain, plistURL.path]) == 0 else {
                throw MonitorError.message("无法注册自动启动；请检查系统设置 → 通用 → 登录项。")
            }
        } catch {
            if let previous {
                try? previous.write(to: plistURL, options: .atomic)
                _ = try? run(["bootstrap", domain, plistURL.path])
            } else { try? FileManager.default.removeItem(at: plistURL) }
            throw error
        }
    }
    func disable() throws {
        // A nonzero bootout is normal if no job is currently loaded.
        let status = try run(["bootout", "\(domain)/\(Self.label)"])
        if status != 0, try run(["print", "\(domain)/\(Self.label)"]) == 0 {
            throw MonitorError.message("自动跟随仍在运行，暂未删除其配置；请重试。")
        }
        if isEnabled { try FileManager.default.removeItem(at: plistURL) }
    }
    private static func launchctl(_ arguments: [String]) throws -> Int32 {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        task.arguments = arguments
        task.standardOutput = FileHandle.nullDevice
        task.standardError = FileHandle.nullDevice
        try task.run(); task.waitUntilExit()
        return task.terminationStatus
    }
}
