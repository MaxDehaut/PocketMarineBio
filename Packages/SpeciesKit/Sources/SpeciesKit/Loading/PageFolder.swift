import Foundation

/// A page listed in species.json or Taxa.json.
struct PageLink: Codable, Hashable {
    let title: String
    let file: String
}

/// An image used by a page of a species, listed in species.json with its credit.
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
    /// The images a page may use, with their credits. Nil for a group, whose images are named only in its Markdown.
    let images: [ImageLink]?

    func pages(_ links: [PageLink]) throws -> [Page] {
        try links.map { Page(id: $0.file, title: $0.title, blocks: try blocks(in: $0.file)) }
    }

    /// Reads a Markdown file, matching each image to its credit, if the folder lists them.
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
                let image = images?.first { $0.file == path }
                if images != nil, image == nil {
                    throw failure("\(path) is not listed under images in \(SpeciesManifest.fileName)")
                }
                return .illustration(Illustration(
                    file: "\(self.path)/\(path)", description: description, credit: image?.credit
                ))
            }
        }
    }
}
