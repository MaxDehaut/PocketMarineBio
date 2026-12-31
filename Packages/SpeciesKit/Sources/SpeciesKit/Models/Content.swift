import Foundation

/// One piece of a page. Text may contain inline Markdown, such as *italics* and links.
public enum ContentBlock: Hashable, Sendable {
    case heading(String)
    case paragraph(String)
    case facts([Fact])
    case list([String])
    case illustration(Illustration)
}

public struct Fact: Codable, Hashable, Sendable {
    public let label: String
    public let value: String
}

public enum ReviewStatus: String, Codable, Sendable {
    case draft
    case reviewed
}

extension [ContentBlock] {
    var illustrations: [Illustration] {
        compactMap { if case let .illustration(illustration) = $0 { illustration } else { nil } }
    }
}
