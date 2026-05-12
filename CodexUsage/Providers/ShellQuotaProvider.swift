import Foundation

public enum ShellQuotaProviderError: Error, LocalizedError {
    case nonZeroExit(Int32, String)
    case emptyOutput
    case timedOut(TimeInterval)
    case outputTooLarge(Int)

    public var errorDescription: String? {
        switch self {
        case .nonZeroExit(let code, let output): "Provider exited with code \(code): \(output)"
        case .emptyOutput: "Provider produced no output"
        case .timedOut(let timeout): "Provider timed out after \(Int(timeout)) seconds"
        case .outputTooLarge(let limit): "Provider output exceeded \(limit) bytes"
        }
    }
}

public final class ShellQuotaProvider: QuotaProvider {
    private let command: ProviderCommand
    private let timeout: TimeInterval
    private let maxOutputBytes: Int

    public init(command: ProviderCommand, timeout: TimeInterval = 8, maxOutputBytes: Int = 64 * 1024) {
        self.command = command
        self.timeout = timeout
        self.maxOutputBytes = maxOutputBytes
    }

    public func fetchQuota() async throws -> CodexQuotaSnapshot {
        let output = try await runProcess()
        return try CodexQuotaParser.parse(output, providerName: command.name)
    }

    private func runProcess() async throws -> String {
        let command = command
        let timeout = timeout
        let maxOutputBytes = maxOutputBytes
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .utility).async {
                do {
                    let output = try Self.runProcessBlocking(command: command, timeout: timeout, maxOutputBytes: maxOutputBytes)
                    continuation.resume(returning: output)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private static func runProcessBlocking(command: ProviderCommand, timeout: TimeInterval, maxOutputBytes: Int) throws -> String {
        let process = Process()
        process.executableURL = command.executableURL
        process.arguments = command.arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        try process.run()

        let deadline = Date().addingTimeInterval(timeout)
        while process.isRunning && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.05)
        }

        guard !process.isRunning else {
            process.terminate()
            throw ShellQuotaProviderError.timedOut(timeout)
        }

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        guard data.count <= maxOutputBytes else {
            throw ShellQuotaProviderError.outputTooLarge(maxOutputBytes)
        }
        let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard process.terminationStatus == 0 else { throw ShellQuotaProviderError.nonZeroExit(process.terminationStatus, output) }
        guard !output.isEmpty else { throw ShellQuotaProviderError.emptyOutput }
        return output
    }
}
