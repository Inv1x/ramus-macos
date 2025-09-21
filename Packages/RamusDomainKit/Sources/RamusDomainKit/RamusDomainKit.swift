import Foundation

/// Root model representing a Ramus project loaded from an `.rsf` archive.
public struct RamusProject: Codable, Sendable {
    public var metadata: ProjectMetadata
    public var qualifiers: [Qualifier]
    public var elements: [Element]
    public var diagrams: [Diagram]

    public init(
        metadata: ProjectMetadata,
        qualifiers: [Qualifier] = [],
        elements: [Element] = [],
        diagrams: [Diagram] = []
    ) {
        self.metadata = metadata
        self.qualifiers = qualifiers
        self.elements = elements
        self.diagrams = diagrams
    }
}

/// High level information embedded in `data/application_metadata.xml`.
public struct ProjectMetadata: Codable, Sendable {
    public var applicationName: String
    public var applicationVersion: String
    public var createdAt: Date?

    public init(
        applicationName: String,
        applicationVersion: String,
        createdAt: Date? = nil
    ) {
        self.applicationName = applicationName
        self.applicationVersion = applicationVersion
        self.createdAt = createdAt
    }
}

/// Qualifiers group elements and define available attributes.
public struct Qualifier: Codable, Identifiable, Sendable {
    public var id: Int64
    public var name: String
    public var attributes: [Attribute]

    public init(id: Int64, name: String, attributes: [Attribute] = []) {
        self.id = id
        self.name = name
        self.attributes = attributes
    }
}

/// Attributes describe typed properties attached to elements.
public struct Attribute: Codable, Identifiable, Sendable {
    public enum ValueType: String, Codable, Sendable {
        case string
        case integer
        case decimal
        case bool
        case date
        case reference
        case file
        case unknown
    }

    public var id: Int64
    public var name: String
    public var pluginIdentifier: String
    public var valueType: ValueType

    public init(
        id: Int64,
        name: String,
        pluginIdentifier: String,
        valueType: ValueType = .unknown
    ) {
        self.id = id
        self.name = name
        self.pluginIdentifier = pluginIdentifier
        self.valueType = valueType
    }
}

/// Elements are the concrete instances the modeller works with.
public struct Element: Codable, Identifiable, Sendable {
    public var id: Int64
    public var qualifierID: Int64
    public var name: String?
    public var createdBranchID: Int64
    public var removedBranchID: Int64?

    public init(
        id: Int64,
        qualifierID: Int64,
        name: String?,
        createdBranchID: Int64,
        removedBranchID: Int64? = nil
    ) {
        self.id = id
        self.qualifierID = qualifierID
        self.name = name
        self.createdBranchID = createdBranchID
        self.removedBranchID = removedBranchID
    }
}

/// Simplified diagram placeholder – the full layout data will arrive with the parser phase.
public struct Diagram: Codable, Identifiable, Sendable {
    public var id: Int64
    public var title: String
    public var type: DiagramType

    public init(id: Int64, title: String, type: DiagramType) {
        self.id = id
        self.title = title
        self.type = type
    }
}

public enum DiagramType: String, Codable, Sendable {
    case idef0
    case chart
    case unknown
}

/// Shared error type for the domain layer.
public enum RamusDomainError: Error, Sendable {
    case inconsistentQualifierReference(elementID: Int64, qualifierID: Int64)
    case missingAttributeDefinition(attributeID: Int64)
    case malformedXML(description: String)
}
