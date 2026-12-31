import Foundation

/// One entry in species.json: the details of a species, and links to the files in its folder.
struct SpeciesManifest: Decodable {
    static let fileName = "species.json"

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

    /// The name of the species folder.
    let id: String
    let commonName: String
    let scientificName: String
    let summary: String
    let reviewStatus: ReviewStatus
    let places: [String]
    let endemicTo: String?
    let classification: ClassificationLink
    let pages: [PageLink]
    let images: [ImageLink]

    /// Every file the manifest links to, relative to the species folder.
    var linkedFiles: [String] {
        [classification.file] + pages.map(\.file) + images.map(\.file)
    }
}

/// The folder of a species, inside that of its genus. It holds the Markdown pages and images.
struct SpeciesFolder {
    /// The Resources folder.
    let root: URL
    /// Path from the Resources folder.
    let path: String
    let manifest: SpeciesManifest

    var id: String { manifest.id }
    var url: URL { root.appending(path: path) }

    /// The species listed in species.json. The taxa determine where their folders are.
    static func all(in root: URL, taxa: [Taxon]) throws -> [SpeciesFolder] {
        try SpeciesCatalogue.decode([SpeciesManifest].self, from: root.appending(path: SpeciesManifest.fileName))
            .map { manifest in
                let genus = manifest.classification.genus
                guard taxa.contains(where: { $0.id == genus }) else {
                    throw SpeciesCatalogue.LoadError.invalidFile(
                        name: SpeciesManifest.fileName, reason: "\(manifest.id) has an unknown genus, \(genus)"
                    )
                }
                return SpeciesFolder(root: root, path: "\(taxa.folderPath(of: genus))/\(manifest.id)", manifest: manifest)
            }
    }

    func load() throws -> Species {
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
            places: manifest.places,
            endemicTo: manifest.endemicTo,
            classification: classification,
            pages: pages,
            illustrations: (pages.flatMap(\.blocks) + classification.blocks).compactMap {
                if case let .illustration(illustration) = $0 { illustration } else { nil }
            }
        )
    }

    /// Reads a Markdown file, matching each image to its credit in the manifest.
    private func blocks(in file: String, images: [SpeciesManifest.ImageLink]) throws -> [ContentBlock] {
        func failure(_ reason: String) -> SpeciesCatalogue.LoadError {
            .invalidFile(name: "\(self.path)/\(file)", reason: reason)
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
                    throw failure("\(path) is not listed under images in \(SpeciesManifest.fileName)")
                }
                return .illustration(Illustration(
                    file: "\(self.path)/\(path)", description: description, credit: image.credit
                ))
            }
        }
    }
}
