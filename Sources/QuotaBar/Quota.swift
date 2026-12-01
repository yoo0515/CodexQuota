import Foundation

struct QuotaWindow: Codable, Equatable {
    let usedPercent: Double
    let windowDurationMins: Int?
    let resetsAt: Double?
    var remaining: Double { min(100, max(0, 100 - usedPercent)) }
    var percentage: String { String(format: "%.0f%%", remaining) }
    var resetText: String {
        guard let resetsAt else { return "重置未知" }
        let date = Date(timeIntervalSince1970: resetsAt)
        if date <= Date() { return "待重置确认" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd HH:mm"
        return formatter.string(from: date) + " 重置"
    }
}
struct RateLimits: Decodable {
    let limitId: String?
    let primary: QuotaWindow?
    let secondary: QuotaWindow?
}
struct RateLimitResponse: Decodable {
    let rateLimits: RateLimits?
    let rateLimitsByLimitId: [String: RateLimits]?
    func snapshot() throws -> QuotaSnapshot {
        guard let limits = rateLimitsByLimitId?["codex"] ?? rateLimits,
              limits.limitId == nil || limits.limitId == "codex" else {
            throw MonitorError.message("未返回 Codex 额度；请确认已使用 ChatGPT 账户登录。")
        }
        let windows = [limits.primary, limits.secondary].compactMap { $0 }
        let five = windows.first { $0.windowDurationMins == 300 }
            ?? (limits.primary?.windowDurationMins == nil && limits.secondary?.windowDurationMins != 300 ? limits.primary : nil)
        let week = windows.first { $0.windowDurationMins == 10080 }
            ?? (limits.secondary?.windowDurationMins == nil && limits.primary?.windowDurationMins != 10080 ? limits.secondary : nil)
        guard five != nil || week != nil else {
            throw MonitorError.message("账户未提供 5 小时或周额度（API Key 账户可能不支持）。")
        }
        return QuotaSnapshot(fiveHour: five, weekly: week, updatedAt: Date())
    }
}
struct QuotaSnapshot: Equatable {
    let fiveHour: QuotaWindow?
    let weekly: QuotaWindow?
    let updatedAt: Date
}
enum MonitorError: LocalizedError {
    case message(String)
    var errorDescription: String? { if case .message(let message) = self { return message }; return nil }
}

@MainActor final class QuotaStore {
    private(set) var snapshot: QuotaSnapshot?
    private(set) var isRefreshing = false
    private(set) var error: String?
    var changed: (() -> Void)?
    func refresh(using fetch: () async throws -> QuotaSnapshot) async {
        guard !isRefreshing else { return }
        isRefreshing = true
        changed?()
        defer { isRefreshing = false; changed?() }
        do { snapshot = try await fetch(); error = nil }
        catch { self.error = error.localizedDescription }
    }
}
