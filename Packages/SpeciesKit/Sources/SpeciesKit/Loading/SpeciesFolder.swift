import Foundation

/// The contents of species.json: the details of a species, and links to the files in its folder.
struct SpeciesManifest: Decodable {
    struct ClassificationLink: Decodable {
        let genus: String
        let file: String
    }

    struct PageLink: Decodable {
        let title: String
        let file: String
    }

    struct ImageLink: Decodable {
        let file: String
        let credit: String
    }

    let commonName: String
    let scientificName: String
    let summary: String
    let reviewStatus: ReviewStatus
    let regions: [String]
    let classification: ClassificationLink
    let pages: [PageLink]
    let images: [ImageLink]
    let sources: [Source]

    /// Every file the manifest links to, relative to the species folder.
    var linkedFiles: [String] {
        [classification.file] + pages.map(\.file) + images.map(\.file)
    }
}

/// One folder in Resources/Species, holding species.json, Markdown pages and images.
struct SpeciesFolder {
    static let manifestName = "species.json"

    let url: URL
    var id: String { url.lastPathComponent }

    static func all() -> [SpeciesFolder] {
        guard let root = Bundle.module.url(forResource: "Species", withExtension: nil),
              let contents = try? FileManager.default.contentsOfDirectory(
                  at: root, includingPropertiesForKeys: [.isDirectoryKey], options: .skipsHiddenFiles
              )
        else { return [] }
        return contents
            .filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true }
            .map(SpeciesFolder.init)
    }

    func manifest() throws -> SpeciesManifest {
        try SpeciesCatalogue.decode(SpeciesManifest.self, from: url.appending(path: Self.manifestName))
    }

    func load() throws -> Species {
        let manifest = try manifest()
        let pages = try manifest.pages.map { link in
            Page(id: link.file, title: link.title, blocks: try blocks(in: link.file, images: manifest.images))
        }
        let classification = Classification(
            genus: manifest.classification.genus,
            blocks: try blocks(in: manifest.classification.file, images: manifest.images)
        )
        return Species(
            id: id,
            commonName: manifest.commonName,
            scientificName: manifest.scientificName,
            summary: manifest.summary,
            reviewStatus: manifest.reviewStatus,
            regions: manifest.regions,
            classification: classification,
            pages: pages,
            illustrations: (pages.flatMap(\.blocks) + classification.blocks).compactMap {
                if case let .illustration(illustration) = $0 { illustration } else { nil }
            },
            sources: manifest.sources
        )
    }

    /// Reads a Markdown file, matching each image to its credit in the manifest.
    private func blocks(in file: String, images: [SpeciesManifest.ImageLink]) throws -> [ContentBlock] {
        func failure(_ reason: String) -> SpeciesCatalogue.LoadError {
            .invalidFile(name: "\(id)/\(file)", reason: reason)
        }

        let text: String
        do {
            text = try String(contentsOf: url.appending(path: file), encoding: .utf8)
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
                    throw failure("\(path) is not listed under images in \(Self.manifestName)")
                }
                return .illustration(Illustration(
                    file: "Species/\(id)/\(path)", description: description, credit: image.credit
                ))
            }
        }
    }
}
