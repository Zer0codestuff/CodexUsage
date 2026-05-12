import Foundation

public enum ShellQuotaProviderError: Error, LocalizedError {
    case nonZeroExit(Int32, String)
    case emptyOutput

    public var errorDescription: String? {
        switch self {
        case .nonZeroExit(let code, let output): "Provider exited with code \(code): \(output)"
        case .emptyOutput: "Provider produced no output"
        }
    }
}

public final class ShellQuotaProvider: QuotaProvider {
    private let command: ProviderCommand

    public init(command: ProviderCommand) {
        self.command = command
    }

    public func fetchQuota() async throws -> CodexQuotaSnapshot {
        let output = try runProcess()
        return try CodexQuotaParser.parse(output, providerName: command.name)
    }

    private func runProcess() throws -> String {
        let process = Process()
        process.executableURL = command.executableURL
        process.arguments = command.arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        try process.run()
        process.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard process.terminationStatus == 0 else { throw ShellQuotaProviderError.nonZeroExit(process.terminationStatus, output) }
        guard !output.isEmpty else { throw ShellQuotaProviderError.emptyOutput }
        return output
    }
}
