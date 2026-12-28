import Foundation

/// A picture bundled in Resources/Images, with the text needed to describe and credit it.
public struct Illustration: Codable, Hashable, Sendable {
    /// File name with its extension, such as "octopus.png".
    public let file: String
    /// Read aloud by VoiceOver.
    public let description: String
    public let credit: String

    public var url: URL? {
        Bundle.module.url(forResource: file, withExtension: nil, subdirectory: "Images")
    }
}
