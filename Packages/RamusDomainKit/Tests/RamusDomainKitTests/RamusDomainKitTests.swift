import XCTest
@testable import RamusDomainKit

final class RamusDomainKitTests: XCTestCase {
    func testProjectInitializationKeepsMetadata() throws {
        let metadata = ProjectMetadata(applicationName: "Ramus", applicationVersion: "2.0.2")
        let project = RamusProject(metadata: metadata)
        XCTAssertEqual(project.metadata.applicationName, "Ramus")
        XCTAssertTrue(project.qualifiers.isEmpty)
    }
}
