import Foundation

/// A group in the tree of life, such as a class or genus. Shared by every species below it.
public struct Taxon: Decodable, Identifiable, Hashable, Sendable {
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
    /// Pages about the group as a whole, in display order. Read from the group's folder after decoding.
    public private(set) var pages: [Page] = []

    /// The pages and images listed in Taxa.json, relative to the group's folder.
    private(set) var pageLinks: [PageLink]?
    private(set) var imageLinks: [ImageLink]?

    /// Whether there is more to show than the summary.
    public var hasDetails: Bool { !paragraphs.isEmpty || !facts.isEmpty || !pages.isEmpty }

    /// Every file the group's pages need, relative to its folder.
    var linkedFiles: [String] { (pageLinks ?? []).map(\.file) + (imageLinks ?? []).map(\.file) }

    private enum CodingKeys: String, CodingKey {
        case id, rank, name, parent, summary, reviewStatus, illustration, paragraphs, facts
        case pageLinks = "pages", imageLinks = "images"
    }

    func loadingPages(from root: URL, path: String) throws -> Taxon {
        let folder = PageFolder(root: root, path: path, images: imageLinks ?? [], manifestName: "Taxa.json")
        var taxon = self
        taxon.pages = try folder.pages(pageLinks ?? [])
        return taxon
    }
}

extension Taxon {
    init(
        id: String, rank: TaxonRank, name: String, parent: String?, summary: String, reviewStatus: ReviewStatus,
        illustration: Illustration?, paragraphs: [String], facts: [Fact], pageLinks: [PageLink]? = nil
    ) {
        self.id = id
        self.rank = rank
        self.name = name
        self.parent = parent
        self.summary = summary
        self.reviewStatus = reviewStatus
        self.illustration = illustration
        self.paragraphs = paragraphs
        self.facts = facts
        self.pageLinks = pageLinks
    }
}

/// Case order runs from the broadest rank to the narrowest.
public enum TaxonRank: String, Codable, CaseIterable, Sendable {
    case kingdom, phylum, `class`, subclass, superorder, order, family, genus

    public var title: String { rawValue.capitalized }
}
