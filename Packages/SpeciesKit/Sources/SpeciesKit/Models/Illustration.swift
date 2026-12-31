import Foundation

/// A bundled picture, with the text needed to describe it.
public struct Illustration: Codable, Hashable, Sendable {
    /// Path from the Resources folder, such as "Taxonomy/animalia/mollusca/images/molluscs.png".
    public let file: String
    /// Read aloud by VoiceOver.
    public let description: String
    /// Set for the main picture of a group. Nil for a picture on a page: its origin is recorded in the review sheet.
    public let credit: String?

    /// Nil if the file is missing.
    public var url: URL? {
        Bundle.module.url(forResource: file, withExtension: nil)
    }
}
