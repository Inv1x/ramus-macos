import Foundation
import RamusDomainKit

@main
enum RSFInspectCLI {
    static func main() throws {
        var arguments = CommandLine.arguments
        arguments.removeFirst() // executable path

        guard let path = arguments.first else {
            print("Usage: ramusrsfinspect <file.rsf>")
            exit(EXIT_FAILURE)
        }

        let url = URL(fileURLWithPath: path)
        do {
            let summary = try RSFSummaryParser.summarize(url: url)
            print("File: \(summary.fileName)")
            print("Application: \(summary.applicationName) \(summary.applicationVersion)")
            print("Qualifiers: \(summary.qualifiersCount)")
            print("Elements: \(summary.elementsCount) (named: \(summary.namedElementsCount))")
            print("Attributes: \(summary.attributesCount)")

            if !summary.topQualifiers.isEmpty {
                print("Top Qualifiers:")
                for stat in summary.topQualifiers {
                    print("  - \(stat.name): \(stat.elementCount) elements")
                }
            }

            if !summary.attributePluginBreakdown.isEmpty {
                print("Attribute Plugins:")
                for stat in summary.attributePluginBreakdown {
                    print("  - \(stat.pluginIdentifier): \(stat.attributeCount)")
                }
            }
        } catch {
            fputs("Error: \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
