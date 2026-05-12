import Foundation

public protocol QuotaProvider {
    func fetchQuota() async throws -> CodexQuotaSnapshot
}
