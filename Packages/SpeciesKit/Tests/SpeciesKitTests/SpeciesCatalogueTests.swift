import Foundation
import Testing
@testable import SpeciesKit

/// These rules apply to every bundled file, so new species are checked automatically.
@Suite struct SpeciesCatalogueTests {
    /// Empty if the content cannot be loaded, which `loadsBundledSpecies` reports.
    static let speciesIDs = (try? SpeciesCatalogue.load().species.map(\.id)) ?? []

    @Test func loadsBundledSpecies() throws {
        #expect(try SpeciesCatalogue.load().species.contains { $0.id == "octopus-vulgaris" })
    }

    @Test(arguments: speciesIDs)
    func speciesFollowsTheRules(id: String) throws {
        let catalogue = try SpeciesCatalogue.load()
        let species = try #require(catalogue.species.first { $0.id == id })

        #expect(id == species.scientificName.lowercased().replacingOccurrences(of: " ", with: "-"), "the folder is named after the species")

        #expect(!species.places.isEmpty, "at least one place is required")
        #expect(Set(species.places).count == species.places.count, "places must be unique")
        for placeID in species.places {
            let place = try #require(catalogue.places.first { $0.id == placeID }, "\(placeID) must exist in Places.json")
            #expect(place.level != .continent, "a continent is too broad: name a region or a specific place")
        }
        if let endemicTo = species.endemicTo {
            #expect(catalogue.places.contains { $0.id == endemicTo }, "\(endemicTo) must exist in Places.json")
            for placeID in species.places {
                #expect(catalogue.places.lineage(to: placeID).contains { $0.id == endemicTo }, "\(placeID) is outside \(endemicTo), so the species is not endemic to it")
            }
        }

        let lineage = catalogue.lineage(of: species)
        #expect(lineage.first?.rank == .kingdom, "the classification must lead up to a kingdom")
        #expect(lineage.last?.rank == .genus)
        #expect(lineage.last?.name == species.scientificName.split(separator: " ").first.map(String.init))

        #expect(species.pages.first?.id == "overview.md", "the overview page is required and comes first")
        let references = species.pages.first?.blocks.drop { $0 != .heading("References") } ?? []
        let register = "marinespecies.org/aphia.php?p=taxlist&tName=" + species.scientificName.replacingOccurrences(of: " ", with: "%20")
        #expect(references.contains { if case .list(let items) = $0 { items.contains { $0.contains(register) } } else { false } }, "the overview needs a References section that links to the species in WoRMS")
        #expect(Set(species.pages.map(\.id)).count == species.pages.count, "pages must be unique")
        for page in species.pages {
            #expect(!page.title.isEmpty && !page.blocks.isEmpty, "\(page.id) needs a title and text")
        }
        for illustration in species.illustrations {
            #expect(illustration.url != nil, "\(illustration.file) is missing")
            #expect(!illustration.description.isEmpty && illustration.credit?.isEmpty == false, "\(illustration.file) needs a description and credit")
        }
    }

    /// Catches a file that is missing, never linked, or in a folder that does not match the taxonomy.
    @Test func everyFileIsLinkedAndInPlace() throws {
        let resources = try #require(Bundle.module.resourceURL)
        let taxa = try SpeciesCatalogue.load().taxa
        let folders = try SpeciesFolder.all(in: resources, taxa: taxa)
        #expect(Set(folders.map(\.id)).count == folders.count, "species must be listed once")

        let linked = folders.flatMap { folder in folder.manifest.linkedFiles.map { "\(folder.path)/\($0)" } }
            + taxa.compactMap(\.illustration?.file)
            + taxa.flatMap { taxon in taxon.pages.map { "\(taxa.folderPath(of: taxon.id))/\($0.id)" } }
            + taxa.flatMap(\.pages).flatMap(\.blocks.illustrations).map(\.file)
        let files = try FileManager.default.subpathsOfDirectory(atPath: resources.appending(path: "Taxonomy").path)
            .filter { !$0.hasSuffix(".DS_Store") && $0.contains(".") }
            .map { "Taxonomy/\($0)" }

        #expect(Set(linked).subtracting(files).sorted() == [], "linked but missing")
        let optional = folders.map { "\($0.path)/\(SpeciesFolder.classificationFile)" }
        #expect(Set(files).subtracting(linked).subtracting(optional).sorted() == [], "not linked, or in the wrong folder")
    }

    @Test func taxaAreValid() throws {
        let taxa = try SpeciesCatalogue.load().taxa
        #expect(Set(taxa.map(\.id)).count == taxa.count, "ids must be unique")
        for taxon in taxa {
            if let illustration = taxon.illustration {
                #expect(illustration.url != nil, "\(illustration.file) is missing from Resources")
                #expect(illustration.file.hasPrefix(taxa.folderPath(of: taxon.id) + "/"), "\(illustration.file) must be in the folder of \(taxon.id), or below it")
                #expect(!illustration.description.isEmpty && illustration.credit?.isEmpty == false)
            }
            #expect(Set(taxon.pages.map(\.id)).count == taxon.pages.count, "pages must be unique")
            for page in taxon.pages {
                #expect(!page.title.isEmpty && !page.blocks.isEmpty, "\(page.id) needs a title and text")
                #expect(page.blocks.contains(.heading("References")), "\(page.id) needs a References section")
                for illustration in page.blocks.illustrations {
                    #expect(illustration.url != nil, "\(illustration.file) is missing")
                    #expect(!illustration.description.isEmpty, "\(illustration.file) needs a description")
                }
            }
            guard let parentID = taxon.parent else {
                #expect(taxon.rank == .kingdom, "\(taxon.id) needs a parent")
                continue
            }
            let parent = try #require(taxa.first { $0.id == parentID }, "\(taxon.id) has an unknown parent")
            let ranks = TaxonRank.allCases
            #expect(ranks.firstIndex(of: parent.rank)! < ranks.firstIndex(of: taxon.rank)!, "\(taxon.id) ranks above its parent")
        }
    }

    @Test func reportsTheFileThatFailed() throws {
        let file = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).json")
        try Data("{}".utf8).write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }

        let error = #expect(throws: SpeciesCatalogue.LoadError.self) {
            try SpeciesCatalogue.decode(SpeciesManifest.self, from: file)
        }
        #expect(error?.localizedDescription.contains(file.lastPathComponent) == true)
    }

    @Test func reportsAnImageMissingFromTheManifest() throws {
        let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: root.appending(path: "Taxonomy/a/a-b"), withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let manifest = """
        [{ "id": "a-b", "commonName": "A", "scientificName": "A b", "summary": "", "reviewStatus": "draft", "places": [],
           "pages": [{ "title": "Overview", "file": "overview.md" }], "images": [] }]
        """
        try Data(manifest.utf8).write(to: root.appending(path: SpeciesManifest.fileName))
        try Data("![A](images/a.png)".utf8).write(to: root.appending(path: "Taxonomy/a/a-b/overview.md"))

        let genus = Taxon(
            id: "a", rank: .genus, name: "A", parent: nil, summary: "", reviewStatus: .draft,
            illustration: nil, paragraphs: [], facts: []
        )
        let folder = try #require(try SpeciesFolder.all(in: root, taxa: [genus]).first)
        let error = #expect(throws: SpeciesCatalogue.LoadError.self) { try folder.load() }
        #expect(error?.localizedDescription.contains("images/a.png") == true)
        #expect(throws: SpeciesCatalogue.LoadError.self, "an unknown genus is reported") {
            try SpeciesFolder.all(in: root, taxa: [])
        }
    }
}
