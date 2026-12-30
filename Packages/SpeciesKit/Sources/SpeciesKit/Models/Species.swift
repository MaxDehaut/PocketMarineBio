import Foundation

/// A species with its pages, ready to display. Built from a folder in Resources/Species.
public struct Species: Identifiable, Hashable, Sendable {
    /// The folder name: the scientific name in lowercase, with hyphens.
    public let id: String
    public let commonName: String
    public let scientificName: String
    public let summary: String
    public let reviewStatus: ReviewStatus
    /// Ids of the regions where the species is found. Each must exist in Regions.json.
    public let regions: [String]
    public let classification: Classification
    /// In display order.
    public let pages: [Page]
    public let illustrations: [Illustration]
    public let sources: [Source]
}

/// Places a species in the tree. Everything above the genus comes from Taxa.json.
public struct Classification: Hashable, Sendable {
    /// Id of the genus in Taxa.json.
    public let genus: String
    public let blocks: [ContentBlock]
}

public struct Page: Identifiable, Hashable, Sendable {
    /// The Markdown file name, unique within a species.
    public let id: String
    public let title: String
    public let blocks: [ContentBlock]
}
