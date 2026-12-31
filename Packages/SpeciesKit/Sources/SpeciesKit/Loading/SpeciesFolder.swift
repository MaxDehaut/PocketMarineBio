import Foundation

/// One entry in species.json: the details of a species, and links to the files in its folder.
struct SpeciesManifest: Decodable {
    static let fileName = "species.json"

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
    let pages: [PageLink]
    let images: [ImageLink]

    /// The first word of the scientific name.
    var genusName: String {
        String(scientificName.prefix { $0 != " " })
    }

    /// Every file the manifest links to, relative to the species folder.
    var linkedFiles: [String] {
        pages.map(\.file) + images.map(\.file)
    }
}

/// The folder of a species, inside that of its genus. It holds the Markdown pages and images.
struct SpeciesFolder {
    /// Optional facts about the species itself, such as the meaning of its name. Found by name, so not listed in species.json.
    static let classificationFile = "classification.md"

    /// The Resources folder.
    let root: URL
    /// Path from the Resources folder.
    let path: String
    /// Id of the genus in Taxa.json.
    let genus: String
    let manifest: SpeciesManifest

    var id: String { manifest.id }
    var url: URL { root.appending(path: path) }

    /// The species listed in species.json. The taxa determine where their folders are.
    static func all(in root: URL, taxa: [Taxon]) throws -> [SpeciesFolder] {
        try SpeciesCatalogue.decode([SpeciesManifest].self, from: root.appending(path: SpeciesManifest.fileName))
            .map { manifest in
                guard let genus = taxa.first(where: { $0.rank == .genus && $0.name == manifest.genusName })?.id else {
                    throw SpeciesCatalogue.LoadError.invalidFile(
                        name: SpeciesManifest.fileName, reason: "\(manifest.id) has an unknown genus, \(manifest.genusName)"
                    )
                }
                return SpeciesFolder(
                    root: root, path: "\(taxa.folderPath(of: genus))/\(manifest.id)", genus: genus, manifest: manifest
                )
            }
    }

    func load() throws -> Species {
        let pages = try manifest.pages.map { link in
            Page(id: link.file, title: link.title, blocks: try blocks(in: link.file, images: manifest.images))
        }
        let hasClassificationFile = FileManager.default.fileExists(atPath: url.appending(path: Self.classificationFile).path)
        let classification = Classification(
            genus: genus,
            blocks: hasClassificationFile ? try blocks(in: Self.classificationFile, images: manifest.images) : []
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
