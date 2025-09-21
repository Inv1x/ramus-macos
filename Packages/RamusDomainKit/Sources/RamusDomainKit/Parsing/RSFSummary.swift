import Foundation

public struct RSFProjectSummary: Sendable, Equatable {
    public let fileName: String
    public let applicationName: String
    public let applicationVersion: String
    public let qualifiersCount: Int
    public let elementsCount: Int
    public let attributesCount: Int
    public let namedElementsCount: Int
    public let topQualifiers: [QualifierStat]
    public let attributePluginBreakdown: [AttributePluginStat]

    public init(
        fileName: String,
        applicationName: String,
        applicationVersion: String,
        qualifiersCount: Int,
        elementsCount: Int,
        attributesCount: Int,
        namedElementsCount: Int,
        topQualifiers: [QualifierStat],
        attributePluginBreakdown: [AttributePluginStat]
    ) {
        self.fileName = fileName
        self.applicationName = applicationName
        self.applicationVersion = applicationVersion
        self.qualifiersCount = qualifiersCount
        self.elementsCount = elementsCount
        self.attributesCount = attributesCount
        self.namedElementsCount = namedElementsCount
        self.topQualifiers = topQualifiers
        self.attributePluginBreakdown = attributePluginBreakdown
    }
}

public struct QualifierStat: Sendable, Equatable {
    public let name: String
    public let elementCount: Int

    public init(name: String, elementCount: Int) {
        self.name = name
        self.elementCount = elementCount
    }
}

public struct AttributePluginStat: Sendable, Equatable {
    public let pluginIdentifier: String
    public let attributeCount: Int

    public init(pluginIdentifier: String, attributeCount: Int) {
        self.pluginIdentifier = pluginIdentifier
        self.attributeCount = attributeCount
    }
}

public enum RSFSummaryParser {
    public static func summarize(url: URL) throws -> RSFProjectSummary {
        let metadataData = try RSFArchiveReader.data(for: "data/application_metadata.xml", in: url)
        let qualifiersData = try RSFArchiveReader.data(for: "data/qualifiers.xml", in: url)
        let elementsData = try RSFArchiveReader.data(for: "data/elements.xml", in: url)
        let attributesData = try RSFArchiveReader.data(for: "data/attributes.xml", in: url)

        let properties = parseProperties(from: metadataData)

        let qualifierRows = try TableXML.rows(from: qualifiersData)
        let elementRows = try TableXML.rows(from: elementsData)
        let attributeRows = try TableXML.rows(from: attributesData)

        let qualifiersCount = qualifierRows.count
        let elementsCount = elementRows.count
        let attributesCount = attributeRows.count

        let qualifierNames = qualifierRows.reduce(into: [String: String]()) { result, row in
            guard let id = trimmed(row["QUALIFIER_ID"]) else { return }
            let name = trimmed(row["QUALIFIER_NAME"]) ?? "Qualifier \(id)"
            result[id] = name
        }

        var elementsPerQualifier: [String: Int] = [:]
        var namedElementsCount = 0
        for row in elementRows {
            guard let qualifierID = trimmed(row["QUALIFIER_ID"]) else { continue }
            if let name = trimmed(row["ELEMENT_NAME"]) { if !name.isEmpty { namedElementsCount += 1 } }
            elementsPerQualifier[qualifierID, default: 0] += 1
        }

        let topQualifiers = elementsPerQualifier
            .sorted { $0.value > $1.value }
            .prefix(5)
            .map { entry in
                let name = qualifierNames[entry.key] ?? "Qualifier \(entry.key)"
                return QualifierStat(name: name, elementCount: entry.value)
            }

        var attributePluginCounts: [String: Int] = [:]
        for row in attributeRows {
            let plugin = trimmed(row["ATTRIBUTE_TYPE_PLUGIN_NAME"]) ?? "Unknown"
            attributePluginCounts[plugin, default: 0] += 1
        }

        let attributePluginBreakdown = attributePluginCounts
            .sorted { $0.value > $1.value }
            .map { AttributePluginStat(pluginIdentifier: $0.key, attributeCount: $0.value) }

        return RSFProjectSummary(
            fileName: url.lastPathComponent,
            applicationName: properties["ApplicationName"] ?? "Unknown",
            applicationVersion: properties["ApplicationVersion"] ?? "Unknown",
            qualifiersCount: qualifiersCount,
            elementsCount: elementsCount,
            attributesCount: attributesCount,
            namedElementsCount: namedElementsCount,
            topQualifiers: topQualifiers,
            attributePluginBreakdown: attributePluginBreakdown
        )
    }

    private static func parseProperties(from data: Data) -> [String: String] {
        guard let xmlString = String(data: data, encoding: .utf8) else { return [:] }
        var result: [String: String] = [:]
        let pattern = #"<entry key=\"([^\"]+)\">([^<]*)</entry>"#
        let regex = try? NSRegularExpression(pattern: pattern, options: [])
        let range = NSRange(xmlString.startIndex..<xmlString.endIndex, in: xmlString)
        regex?.enumerateMatches(in: xmlString, options: [], range: range) { match, _, _ in
            guard
                let match = match,
                let keyRange = Range(match.range(at: 1), in: xmlString),
                let valueRange = Range(match.range(at: 2), in: xmlString)
            else { return }
            result[String(xmlString[keyRange])] = String(xmlString[valueRange])
        }
        return result
    }

    private static func trimmed(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value
    }
}

private enum RSFArchiveReader {
    static func data(for entryName: String, in archiveURL: URL) throws -> Data {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
        process.arguments = ["-p", archiveURL.path, entryName]

        let pipe = Pipe()
        process.standardOutput = pipe
        let errorPipe = Pipe()
        process.standardError = errorPipe

        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        if process.terminationStatus != 0 {
            let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
            let message = String(data: errorData, encoding: .utf8) ?? "Unknown unzip error"
            throw NSError(domain: "RSFSummaryParser", code: Int(process.terminationStatus), userInfo: [
                NSLocalizedDescriptionKey: "Failed to extract \(entryName): \(message.trimmingCharacters(in: .whitespacesAndNewlines))"
            ])
        }

        return data
    }
}

private enum TableXML {
    static func rows(from data: Data) throws -> [[String: String]] {
        let parser = _TableXMLParser()
        return try parser.parse(data: data)
    }

    private final class _TableXMLParser: NSObject, XMLParserDelegate {
        private var fieldNames: [String: String] = [:]
        private var rows: [[String: String]] = []
        private var currentRow: [String: String] = [:]
        private var currentFieldID: String?
        private var currentValue: String = ""

        func parse(data: Data) throws -> [[String: String]] {
            let parser = XMLParser(data: data)
            parser.delegate = self
            guard parser.parse() else {
                throw parser.parserError ?? NSError(domain: "RSFSummaryParser", code: 3, userInfo: [
                    NSLocalizedDescriptionKey: "Failed to parse table XML"
                ])
            }
            return rows
        }

        func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
            switch elementName {
            case "field":
                if let id = attributeDict["id"], let name = attributeDict["name"] {
                    fieldNames[id] = name
                }
            case "row":
                currentRow = [:]
            case "f":
                currentFieldID = attributeDict["id"]
                currentValue = ""
            default:
                break
            }
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) {
            currentValue.append(string)
        }

        func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
            switch elementName {
            case "f":
                if let id = currentFieldID {
                    let key = fieldNames[id] ?? id
                    let value = currentValue.trimmingCharacters(in: .whitespacesAndNewlines)
                    currentRow[key] = value
                }
                currentFieldID = nil
                currentValue = ""
            case "row":
                rows.append(currentRow)
            default:
                break
            }
        }
    }
}
