import Foundation

func XCTAssertTrue(_ value: Bool) { precondition(value) }
func XCTAssertFalse(_ value: Bool) { precondition(!value) }
func XCTAssertNil<T>(_ value: T?) { precondition(value == nil) }
func XCTAssertEqual<T: Equatable>(_ a: T, _ b: T) { precondition(a == b, "Values differ: \(a), \(b)") }
func XCTFail(_ message: String) { fatalError(message) }
func XCTAssertThrowsError<T>(_ expression: @autoclosure () throws -> T) {
    do { _ = try expression(); fatalError("Expected error") } catch {}
}

@main struct QuotaBarTests {
    @MainActor static func main() async throws {
        let suite = QuotaBarTests()
        try suite.testMappingAndRemaining()
        try suite.testCodexBucketPreferredAndClamping()
        try suite.testUnavailableAndWrongWindow()
        try await suite.testRefreshRetainsSnapshotAndRejectsOverlap()
        try await suite.testRealProcessFramingAndReconnect()
        await suite.testTimeoutAndProcessExit()
        try suite.testExecutableDiscovery()
        try suite.testFollowerLifecycle()
        try suite.testWindowFallbacks()
        await suite.testSanitizedErrorsAndMalformedResponse()
        print("PASS: 10 test groups (mapping, buckets, unavailable, stale refresh, framing/reconnect, timeout/exit, executable discovery, follower lifecycle, fallback mapping, safe errors)")
    }
    func decode(_ json: String) throws -> QuotaSnapshot {
        try JSONDecoder().decode(RateLimitResponse.self, from: Data(json.utf8)).snapshot()
    }
    func testMappingAndRemaining() throws {
        let result = try decode(#"{"rateLimits":{"primary":{"usedPercent":35,"windowDurationMins":10080,"resetsAt":2000000000},"secondary":{"usedPercent":12,"windowDurationMins":300}}}"#)
        XCTAssertEqual(result.fiveHour?.remaining, 88)
        XCTAssertEqual(result.weekly?.remaining, 65)
        XCTAssertEqual(result.weekly?.resetsAt, 2000000000)
    }
    func testCodexBucketPreferredAndClamping() throws {
        let result = try decode(#"{"rateLimits":{"primary":{"usedPercent":0}},"rateLimitsByLimitId":{"codex":{"primary":{"usedPercent":120},"secondary":{"usedPercent":-10}}}}"#)
        XCTAssertEqual(result.fiveHour?.remaining, 0)
        XCTAssertEqual(result.weekly?.remaining, 100)
    }
    func testUnavailableAndWrongWindow() throws {
        XCTAssertThrowsError(try decode(#"{"rateLimits":{"primary":null,"secondary":null}}"#))
        XCTAssertThrowsError(try decode(#"{"rateLimits":{"primary":{"usedPercent":20,"windowDurationMins":60}}}"#))
        let result = try decode(#"{"rateLimits":{"primary":{"usedPercent":20},"secondary":null}}"#)
        XCTAssertNil(result.weekly)
        XCTAssertEqual(result.fiveHour?.resetText, "重置未知")
    }
    @MainActor func testRefreshRetainsSnapshotAndRejectsOverlap() async throws {
        let store = QuotaStore()
        let original = try decode(#"{"rateLimits":{"primary":{"usedPercent":25}}}"#)
        await store.refresh { original }
        var observations = 0
        store.changed = {
            XCTAssertEqual(store.snapshot, original)
            observations += 1
        }
        await store.refresh {
            XCTAssertTrue(store.isRefreshing)
            await store.refresh { XCTFail("overlapping refresh"); return original }
            throw MonitorError.message("offline")
        }
        XCTAssertEqual(store.snapshot, original)
        XCTAssertEqual(store.error, "offline")
        XCTAssertEqual(observations, 2)
        XCTAssertFalse(store.isRefreshing)
        store.changed = nil
        await store.refresh { original }
        XCTAssertNil(store.error)
    }
    @MainActor func testRealProcessFramingAndReconnect() async throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let fixture = root.appendingPathComponent("Fixtures/fake-codex.py").path
        let client = AppServerClient(timeout: 3, executable: { fixture })
        defer { client.stop() }
        let first = try await client.read()
        XCTAssertEqual(first.fiveHour?.remaining, 76)
        XCTAssertEqual(first.weekly?.remaining, 39)
        let second = try await client.read()
        XCTAssertEqual(second.fiveHour, first.fiveHour)
        client.stop()
        let third = try await client.read()
        XCTAssertEqual(third.weekly, first.weekly)
    }
    @MainActor func testTimeoutAndProcessExit() async {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let stall = root.appendingPathComponent("Fixtures/stalled-codex.py").path
        for executable in [stall, "/usr/bin/true"] {
            let client = AppServerClient(timeout: 0.15, executable: { executable })
            do { _ = try await client.read(); XCTFail("must fail") }
            catch {
                XCTAssertFalse(error.localizedDescription.isEmpty)
                if executable == stall { XCTAssertTrue(error.localizedDescription.contains("超时")) }
            }
            client.stop()
        }
    }
    @MainActor func testExecutableDiscovery() throws {
        let home = URL(fileURLWithPath: "/tmp/synthetic user")
        let custom = "/tmp/trusted codex"
        let explicit = try AppServerClient.resolvePath(override: custom, home: home, isExecutable: { $0 == custom })
        XCTAssertEqual(explicit, custom)
        XCTAssertThrowsError(try AppServerClient.resolvePath(override: custom, home: home, isExecutable: { $0 == AppServerClient.preferredPath }))
        let local = home.appendingPathComponent(".local/bin/codex").path
        let found = try AppServerClient.resolvePath(override: nil, home: home, isExecutable: { $0 == local })
        XCTAssertEqual(found, local)
    }
    func testFollowerLifecycle() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + " test user")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let app = root.appendingPathComponent("Applications/CodexQuota.app")
        let helper = app.appendingPathComponent("Contents/Helpers/FollowCodex")
        try FileManager.default.createDirectory(at: helper.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("fixture".utf8).write(to: helper)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: helper.path)
        var commands: [[String]] = []
        let settings = FollowSettings(home: root, appURL: app, run: { commands.append($0); return 0 })
        XCTAssertFalse(settings.isEnabled)
        try settings.enable()
        XCTAssertTrue(settings.isEnabled)
        let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: settings.plistURL), format: nil) as! [String: Any]
        XCTAssertEqual(plist["ProgramArguments"] as? [String], [helper.path, app.path])
        XCTAssertEqual(commands.last?.first, "bootstrap")
        try settings.disable()
        XCTAssertFalse(settings.isEnabled)
        XCTAssertTrue(FileManager.default.fileExists(atPath: helper.path))
        let broken = FollowSettings(home: root, appURL: app, run: { _ in 1 })
        XCTAssertThrowsError(try broken.enable())
        XCTAssertFalse(broken.isEnabled)
        let volume = FollowSettings(home: root, appURL: URL(fileURLWithPath: "/Volumes/Example/CodexQuota.app"), run: { _ in XCTFail("must not run"); return 0 })
        XCTAssertThrowsError(try volume.enable())
    }
    func testWindowFallbacks() throws {
        let response = try decode(#"{"rateLimits":{"primary":{"usedPercent":10,"windowDurationMins":10080},"secondary":{"usedPercent":20}}}"#)
        XCTAssertNil(response.fiveHour)
        XCTAssertEqual(response.weekly?.remaining, 90)
        XCTAssertThrowsError(try decode(#"{"rateLimits":{"limitId":"other","primary":{"usedPercent":20}}}"#))
        XCTAssertThrowsError(try decode(#"{"rateLimits":{"primary":{"usedPercent":"bad"}}}"#))
        let past = QuotaWindow(usedPercent: 100, windowDurationMins: 300, resetsAt: 1)
        XCTAssertEqual(past.remaining, 0)
        XCTAssertEqual(past.resetText, "待重置确认")
    }
    @MainActor func testSanitizedErrorsAndMalformedResponse() async {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for name in ["error-codex.py", "malformed-codex.py"] {
            let path = root.appendingPathComponent("Fixtures/" + name).path
            let client = AppServerClient(timeout: 2, executable: { path })
            defer { client.stop() }
            do { _ = try await client.read(); XCTFail("must fail") }
            catch {
                XCTAssertFalse(error.localizedDescription.contains("SECRET_SENTINEL"))
                XCTAssertFalse(error.localizedDescription.contains("@example"))
                if name == "error-codex.py" { XCTAssertTrue(error.localizedDescription.contains("-32001")) }
            }
        }
    }

}
