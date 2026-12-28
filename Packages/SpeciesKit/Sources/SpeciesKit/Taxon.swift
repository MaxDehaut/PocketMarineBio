import Foundation

/// A group in the tree of life, such as a class or genus. Shared by every species below it.
public struct Taxon: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let rank: TaxonRank
    public let name: String
    /// Id of the group one step up. Nil only for a kingdom.
    public let parent: String?
    public let summary: String
    public let reviewStatus: ReviewStatus
    public let illustration: Illustration?
    public let paragraphs: [String]
    public let facts: [Fact]
    public let sources: [Source]

    /// Whether there is more to show than the summary.
    public var hasDetails: Bool { !paragraphs.isEmpty || !facts.isEmpty }
}

/// Case order runs from the broadest rank to the narrowest.
public enum TaxonRank: String, Codable, CaseIterable, Sendable {
    case kingdom, phylum, `class`, subclass, superorder, order, family, genus

    public var title: String { rawValue.capitalized }
}

/// Places a species in the tree. Everything above the genus comes from Taxa.json.
public struct Classification: Codable, Hashable, Sendable {
    /// Id of the genus in Taxa.json.
    public let genus: String
    public let facts: [Fact]
}
