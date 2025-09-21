import Foundation

enum FixtureLoader {
    static func url(for filename: String) throws -> URL {
        let env = ProcessInfo.processInfo.environment["RAMUS_FIXTURE_DIR"]
        guard let basePath = env, !basePath.isEmpty else {
            throw NSError(domain: "FixtureLoader", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "RAMUS_FIXTURE_DIR environment variable is not set"
            ])
        }
        let url = URL(fileURLWithPath: basePath, isDirectory: true).appendingPathComponent(filename)
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw NSError(domain: "FixtureLoader", code: 2, userInfo: [
                NSLocalizedDescriptionKey: "Fixture \(filename) not found at \(url.path)"
            ])
        }
        return url
    }
}
