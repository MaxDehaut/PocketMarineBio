import Foundation

public struct Species: Codable, Identifiable, Hashable, Sendable {
    /// Lowercase, hyphenated scientific name. Matches the JSON file name.
    public let id: String
    public let commonName: String
    public let scientificName: String
    public let summary: String
    public let reviewStatus: ReviewStatus
    /// Ids of the regions where the species is found. Each must exist in Regions.json.
    public let regions: [String]
    public let classification: Classification
    public let pages: [SpeciesPage]
    public let sources: [Source]
}

public enum ReviewStatus: String, Codable, Sendable {
    case draft
    case reviewed
}

public struct SpeciesPage: Codable, Identifiable, Hashable, Sendable {
    public let topic: Topic
    public let paragraphs: [String]
    public let facts: [Fact]

    public var id: Topic { topic }
}

/// The fixed set of page topics. Case order is display order.
public enum Topic: String, Codable, CaseIterable, Sendable {
    case overview
    case identification
    case biology
    case behaviour
    case habitat
    case encounter
    case conservation

    public var title: String {
        switch self {
        case .overview: "Overview"
        case .identification: "Identification"
        case .biology: "Biology"
        case .behaviour: "Behaviour"
        case .habitat: "Habitat"
        case .encounter: "Diver encounters"
        case .conservation: "Conservation"
        }
    }
}

public struct Fact: Codable, Hashable, Sendable {
    public let label: String
    public let value: String
}

public struct Source: Codable, Hashable, Sendable {
    public let title: String
    public let url: URL
}
