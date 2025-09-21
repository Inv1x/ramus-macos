import XCTest
@testable import RamusDomainKit

final class RSFSummaryParserTests: XCTestCase {
    override class func setUp() {
        super.setUp()
        if ProcessInfo.processInfo.environment["RAMUS_FIXTURE_DIR"] == nil {
            let fixturesPath = URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent() // RSFSummaryParserTests.swift
                .deletingLastPathComponent() // RamusDomainKitTests
                .appendingPathComponent("Fixtures")
                .path
            setenv("RAMUS_FIXTURE_DIR", fixturesPath, 1)
        }
    }

    func testSummaryParsesFixture() throws {
        let url = try FixtureLoader.url(for: "sample1.rsf")
        let summary = try RSFSummaryParser.summarize(url: url)
        XCTAssertEqual(summary.fileName, "sample1.rsf")
        XCTAssertEqual(summary.qualifiersCount, 14)
        XCTAssertEqual(summary.elementsCount, 132)
        XCTAssertEqual(summary.attributesCount, 55)
        XCTAssertEqual(summary.namedElementsCount, 0)
        XCTAssertFalse(summary.topQualifiers.isEmpty)
        XCTAssertEqual(summary.topQualifiers.first?.name, "F_SECTORS")
        XCTAssertEqual(summary.topQualifiers.first?.elementCount, 108)
        XCTAssertFalse(summary.attributePluginBreakdown.isEmpty)
        XCTAssertEqual(summary.attributePluginBreakdown.first?.pluginIdentifier, "Core")
        XCTAssertEqual(summary.attributePluginBreakdown.first?.attributeCount, 38)
    }
}
