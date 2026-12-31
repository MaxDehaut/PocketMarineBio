import Foundation

/// A species with its pages, ready to display. Built from species.json and its folder in Resources/Taxonomy.
public struct Species: Identifiable, Hashable, Sendable {
    /// The folder name: the scientific name in lowercase, with hyphens.
    public let id: String
    public let commonName: String
    public let scientificName: String
    public let summary: String
    public let reviewStatus: ReviewStatus
    /// Ids of the regions and specific places where the species is recorded. Each must exist in Places.json.
    public let places: [String]
    /// Id of the only place where the species is found. Nil if it is not endemic, or not known to be.
    public let endemicTo: String?
    public let classification: Classification
    /// In display order.
    public let pages: [Page]
    public let illustrations: [Illustration]
}

/// Places a species in the tree. Everything above the genus comes from Taxonomy.json.
public struct Classification: Hashable, Sendable {
    /// Id of the genus in Taxonomy.json.
    public let genus: String
    public let blocks: [ContentBlock]
}

public struct Page: Identifiable, Hashable, Sendable {
    /// The Markdown file name, unique within a species.
    public let id: String
    public let title: String
    public let blocks: [ContentBlock]
}
