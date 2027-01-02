import Foundation

/// Allowlisted support events, separate from the upstream raw console capture.
/// No API accepts credentials, error descriptions, URLs, headers, or device IDs.
actor SafeDiagnostics {
    static let shared = SafeDiagnostics()

    enum Stage: String, Codable, Sendable {
        case signIn, anisette, appleAuthentication, verification, provisioning, appOperation, refresh
    }

    enum Outcome: String, Codable, Sendable {
        case started, succeeded, failed, cancelled
    }

    private struct Event: Codable {
        let timestamp: Date
        let attempt: UUID
        let stage: Stage
        let outcome: Outcome
        let code: Int?
    }

    private let directory: URL
    private let maxBytes: Int
    private var currentURL: URL { directory.appendingPathComponent("events.jsonl") }
    private var previousURL: URL { directory.appendingPathComponent("previous.jsonl") }

    init(directory: URL? = nil, maxBytes: Int = 256 * 1024) {
        self.directory = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ReimaginedDiagnostics", isDirectory: true)
        self.maxBytes = max(1024, maxBytes)
    }

    func record(_ stage: Stage, _ outcome: Outcome, attempt: UUID, code: Int? = nil) {
        do {
            try prepareDirectory()
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            var data = try encoder.encode(Event(timestamp: Date(), attempt: attempt, stage: stage, outcome: outcome, code: code))
            data.append(0x0A)
            let size = (try? currentURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            if size + data.count > maxBytes {
                if FileManager.default.fileExists(atPath: previousURL.path) {
                    try FileManager.default.removeItem(at: previousURL)
                }
                if FileManager.default.fileExists(atPath: currentURL.path) {
                    try FileManager.default.moveItem(at: currentURL, to: previousURL)
                }
            }
            if !FileManager.default.fileExists(atPath: currentURL.path) {
                try Data().write(to: currentURL, options: .atomic)
            }
            let handle = try FileHandle(forWritingTo: currentURL)
            defer { try? handle.close() }
            try handle.seekToEnd()
            try handle.write(contentsOf: data)
        } catch {
            // Diagnostics must never interrupt signing or leak a failing path.
        }
    }

    func export() throws -> URL {
        try prepareDirectory()
        // One bounded, replaceable snapshot; sharing is explicitly user initiated.
        let url = directory.appendingPathComponent("SideStore-Reimagined-Diagnostics.log")
        var report = Data("SideStore Reimagined safe diagnostics v1\nPatch: PR #15 + experimental matching cpd app identity (AuthIdentity-v2)\n".utf8)
        for file in [previousURL, currentURL] {
            if FileManager.default.fileExists(atPath: file.path) {
                report.append(try Data(contentsOf: file))
            }
        }
        try report.write(to: url, options: .atomic)
        return url
    }

    func clear() throws {
        for url in [currentURL, previousURL, directory.appendingPathComponent("SideStore-Reimagined-Diagnostics.log")] {
            if FileManager.default.fileExists(atPath: url.path) {
                try FileManager.default.removeItem(at: url)
            }
        }
    }

    private func prepareDirectory() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var url = directory
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try url.setResourceValues(values)
    }
}
