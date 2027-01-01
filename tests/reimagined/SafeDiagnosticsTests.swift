import Foundation

@main
struct SafeDiagnosticsTests {
    static func main() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let log = SafeDiagnostics(directory: dir, maxBytes: 1024)
        let attempt = UUID()
        for _ in 0..<50 {
            await log.record(.appleAuthentication, .failed, attempt: attempt, code: -20970)
        }
        let reportURL = try await log.export()
        let report = try String(contentsOf: reportURL, encoding: .utf8)
        precondition(report.contains("-20970"))
        precondition(report.contains(attempt.uuidString))
        precondition(report.utf8.count < 2400, "Rotation must bound exported diagnostics")
        let expected: Set<String> = ["timestamp", "attempt", "stage", "outcome", "code"]
        for line in report.split(separator: "\n").dropFirst(2) {
            let event = try JSONSerialization.jsonObject(with: Data(line.utf8)) as! [String: Any]
            precondition(Set(event.keys) == expected, "Only allowlisted fields may be exported")
        }
        try await log.clear()
        let cleared = try await log.export()
        let empty = try String(contentsOf: cleared, encoding: .utf8)
        precondition(!empty.contains(attempt.uuidString), "Clear must remove events and prior exports")
        // A logging failure cannot fail authentication.
        let blocked = dir.appendingPathComponent("not-a-directory")
        try Data().write(to: blocked)
        let unavailable = SafeDiagnostics(directory: blocked)
        await unavailable.record(.signIn, .started, attempt: attempt)
        print("Safe diagnostics: schema, rotation, export, clear, and write-failure checks passed")
    }
}
