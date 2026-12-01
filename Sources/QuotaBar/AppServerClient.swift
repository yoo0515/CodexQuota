import Foundation

@MainActor final class AppServerClient {
    static let preferredPath = "/Applications/Codex.app/Contents/Resources/codex"
    static func resolvePath() throws -> String {
        try resolvePath(override: UserDefaults.standard.string(forKey: "codexPath"),
                        home: FileManager.default.homeDirectoryForCurrentUser)
    }
    static func resolvePath(override: String?, home: URL,
                            isExecutable: (String) -> Bool = { FileManager.default.isExecutableFile(atPath: $0) }) throws -> String {
        let candidates = override.map { [$0] } ?? [
            preferredPath,
            "/Applications/Codex.app/Contents/Resources/codex-cli/bin/codex",
            home.appendingPathComponent("Applications/Codex.app/Contents/Resources/codex").path,
            "/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex",
            home.appendingPathComponent("Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex").path,
            "/opt/homebrew/bin/codex", "/usr/local/bin/codex",
            home.appendingPathComponent(".local/bin/codex").path
        ]
        guard let path = candidates.first(where: isExecutable) else {
            throw MonitorError.message("找不到 Codex 可执行文件，请通过菜单选择路径。")
        }
        return path
    }
    private var process: Process?
    private var input: FileHandle?
    private var output: FileHandle?
    private var diagnostics: FileHandle?
    private var buffer = Data()
    private var generation = UUID()
    private var nextID = 0
    private var initialized = false
    private var pending: [Int: CheckedContinuation<Data, Error>] = [:]
    private var timeouts: [Int: Task<Void, Never>] = [:]
    private let timeout: TimeInterval
    private let executable: (() throws -> String)
    init(timeout: TimeInterval = 20, executable: (() throws -> String)? = nil) {
        self.timeout = timeout
        self.executable = executable ?? { try AppServerClient.resolvePath() }
    }

    func read() async throws -> QuotaSnapshot {
        if process == nil { try launch() }
        if !initialized {
            _ = try await request("initialize", params: ["clientInfo": [
                "name": "codex_quota", "title": "CodexQuota", "version": "0.1.0"
            ]])
            try send(["method": "initialized", "params": [:]])
            initialized = true
        }
        let data = try await request("account/rateLimits/read", params: [:])
        do { return try JSONDecoder().decode(RateLimitResponse.self, from: data).snapshot() }
        catch let error as MonitorError { throw error }
        catch { throw MonitorError.message("额度响应格式不兼容；请更新 Codex 或提交不含账户信息的错误报告。") }
    }

    private func launch() throws {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: try executable())
        task.arguments = ["app-server", "--listen", "stdio://"]
        task.currentDirectoryURL = FileManager.default.homeDirectoryForCurrentUser
        let environment = ProcessInfo.processInfo.environment
        let allowed = ["HOME", "USER", "LOGNAME", "PATH", "TMPDIR", "LANG", "LC_ALL", "CODEX_HOME", "XDG_CONFIG_HOME", "SSL_CERT_FILE", "SSL_CERT_DIR", "HTTPS_PROXY", "HTTP_PROXY", "ALL_PROXY", "NO_PROXY"]
        task.environment = Dictionary(uniqueKeysWithValues: allowed.compactMap { key in environment[key].map { (key, $0) } })
        let stdin = Pipe(), stdout = Pipe(), stderr = Pipe()
        task.standardInput = stdin; task.standardOutput = stdout; task.standardError = stderr
        generation = UUID()
        let token = generation
        input = stdin.fileHandleForWriting
        output = stdout.fileHandleForReading
        diagnostics = stderr.fileHandleForReading
        output?.readabilityHandler = { [weak self] handle in
            let chunk = handle.availableData
            Task { @MainActor in
                guard let self, self.generation == token else { return }
                if chunk.isEmpty { self.stop(reason: "Codex app-server 已断开，将在下次刷新重连。") }
                else { self.receive(chunk) }
            }
        }
        // Drain stderr without persisting authentication or diagnostic contents.
        diagnostics?.readabilityHandler = { handle in
            if handle.availableData.isEmpty { handle.readabilityHandler = nil }
        }
        task.terminationHandler = { [weak self] _ in
            Task { @MainActor in
                guard let self, self.generation == token else { return }
                self.stop(reason: "Codex app-server 已退出，将在下次刷新重连。")
            }
        }
        process = task
        do { try task.run() }
        catch { stop(reason: "无法启动所选 Codex；请检查路径及执行权限。")
            throw MonitorError.message("无法启动所选 Codex；请检查路径及执行权限。") }
    }

    private func send(_ object: [String: Any]) throws {
        guard let input else { throw MonitorError.message("app-server 未连接") }
        var data = try JSONSerialization.data(withJSONObject: object)
        data.append(0x0A)
        try input.write(contentsOf: data)
    }

    private func request(_ method: String, params: [String: Any]) async throws -> Data {
        nextID += 1
        let id = nextID
        return try await withCheckedThrowingContinuation { continuation in
            pending[id] = continuation
            timeouts[id] = Task { [weak self, timeout] in
                do { try await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000)) }
                catch { return }
                self?.stop(reason: "请求超时；保留上次数据，下次刷新自动重连。")
            }
            do { try send(["id": id, "method": method, "params": params]) }
            catch { stop(reason: "无法向 app-server 发送请求，将在下次刷新重连。") }
        }
    }

    private func receive(_ chunk: Data) {
        buffer.append(chunk)
        guard buffer.count <= 8 * 1024 * 1024 else { stop(reason: "app-server 响应过大"); return }
        while let newline = buffer.firstIndex(of: 0x0A) {
            let line = buffer.subdata(in: buffer.startIndex..<newline)
            buffer.removeSubrange(buffer.startIndex...newline)
            if line.isEmpty { continue }
            guard let object = (try? JSONSerialization.jsonObject(with: line)) as? [String: Any] else {
                stop(reason: "app-server 返回了无效 JSON"); return
            }
            // Notifications have no id. Never mistake them for a pending response.
            guard let id = object["id"] as? Int else { continue }
            if object["method"] != nil {
                try? send(["id": id, "error": ["code": -32601, "message": "Method not supported"]])
                continue
            }
            guard let continuation = pending.removeValue(forKey: id) else { continue }
            timeouts.removeValue(forKey: id)?.cancel()
            if let error = object["error"] as? [String: Any] {
                continuation.resume(throwing: MonitorError.message("额度读取失败（RPC \(error["code"] as? Int ?? -1)）；请检查 Codex 登录状态或版本。"))
            } else if let result = object["result"], JSONSerialization.isValidJSONObject(result),
                      let data = try? JSONSerialization.data(withJSONObject: result) {
                continuation.resume(returning: data)
            } else {
                continuation.resume(throwing: MonitorError.message("app-server 响应缺少 result"))
            }
        }
    }

    func stop(reason: String = "连接已关闭") {
        generation = UUID()
        initialized = false
        output?.readabilityHandler = nil; diagnostics?.readabilityHandler = nil
        try? input?.close(); try? output?.close(); try? diagnostics?.close()
        input = nil; output = nil; diagnostics = nil
        if let process, process.isRunning {
            process.terminate()
            // Ensure a stuck child does not survive this monitor.
            DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
                if process.isRunning { kill(process.processIdentifier, SIGKILL) }
            }
        }
        process = nil
        buffer.removeAll()
        let waiting = pending.values
        pending.removeAll()
        timeouts.values.forEach { $0.cancel() }; timeouts.removeAll()
        waiting.forEach { $0.resume(throwing: MonitorError.message(reason)) }
    }
}
