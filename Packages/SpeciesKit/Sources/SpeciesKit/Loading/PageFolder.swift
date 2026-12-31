import Foundation

/// A page listed in species.json or Taxonomy.json.
struct PageLink: Codable, Hashable {
    let title: String
    let file: String
}

/// A folder of Markdown pages, belonging to a species or a group.
struct PageFolder {
    /// The Resources folder.
    let root: URL
    /// Path from the Resources folder.
    let path: String

    func pages(_ links: [PageLink]) throws -> [Page] {
        try links.map { Page(id: $0.file, title: $0.title, blocks: try blocks(in: $0.file)) }
    }

    /// Reads a Markdown file. Images are named only there, relative to the folder.
    func blocks(in file: String) throws -> [ContentBlock] {
        let text: String
        do {
            text = try String(contentsOf: root.appending(path: "\(path)/\(file)"), encoding: .utf8)
        } catch {
            throw SpeciesCatalogue.LoadError.invalidFile(name: "\(path)/\(file)", reason: error.localizedDescription)
        }
        return MarkdownParser.parse(text).map { block in
            switch block {
            case let .heading(text): return .heading(text)
            case let .paragraph(text): return .paragraph(text)
            case let .facts(facts): return .facts(facts)
            case let .list(items): return .list(items)
            case let .image(description, path):
                return .illustration(Illustration(file: "\(self.path)/\(path)", description: description, credit: nil))
            }
        }
    }
}
