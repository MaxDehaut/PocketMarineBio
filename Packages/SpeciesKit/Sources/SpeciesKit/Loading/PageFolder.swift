import Foundation

/// A page listed in species.json or Taxa.json.
struct PageLink: Codable, Hashable {
    let title: String
    let file: String
}

/// An image used by a page, listed in the same file as the page.
struct ImageLink: Codable, Hashable {
    let file: String
    let credit: String
}

/// A folder of Markdown pages, belonging to a species or a group.
struct PageFolder {
    /// The Resources folder.
    let root: URL
    /// Path from the Resources folder.
    let path: String
    let images: [ImageLink]
    /// The JSON file that lists the pages and images, named in error messages.
    let manifestName: String

    func pages(_ links: [PageLink]) throws -> [Page] {
        try links.map { Page(id: $0.file, title: $0.title, blocks: try blocks(in: $0.file)) }
    }

    /// Reads a Markdown file, matching each image to its credit.
    func blocks(in file: String) throws -> [ContentBlock] {
        func failure(_ reason: String) -> SpeciesCatalogue.LoadError {
            .invalidFile(name: "\(self.path)/\(file)", reason: reason)
        }

        let text: String
        do {
            text = try String(contentsOf: root.appending(path: "\(path)/\(file)"), encoding: .utf8)
        } catch {
            throw failure(error.localizedDescription)
        }
        return try MarkdownParser.parse(text).map { block in
            switch block {
            case let .heading(text): return .heading(text)
            case let .paragraph(text): return .paragraph(text)
            case let .facts(facts): return .facts(facts)
            case let .list(items): return .list(items)
            case let .image(description, path):
                guard let image = images.first(where: { $0.file == path }) else {
                    throw failure("\(path) is not listed under images in \(manifestName)")
                }
                return .illustration(Illustration(
                    file: "\(self.path)/\(path)", description: description, credit: image.credit
                ))
            }
        }
    }
}
