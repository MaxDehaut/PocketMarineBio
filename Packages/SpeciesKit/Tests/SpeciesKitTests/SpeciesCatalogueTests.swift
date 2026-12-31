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

        #expect(!species.regions.isEmpty, "at least one region is required")
        #expect(Set(species.regions).count == species.regions.count, "regions must be unique")
        #expect(Set(catalogue.regions.map(\.id)).isSuperset(of: species.regions), "every region must exist in Regions.json")

        let lineage = catalogue.lineage(of: species)
        #expect(lineage.first?.rank == .kingdom, "the classification must lead up to a kingdom")
        #expect(lineage.last?.rank == .genus)
        #expect(lineage.last?.name == species.scientificName.split(separator: " ").first.map(String.init))

        #expect(species.pages.first?.id == "overview.md", "the overview page is required and comes first")
        #expect(Set(species.pages.map(\.id)).count == species.pages.count, "pages must be unique")
        for page in species.pages {
            #expect(!page.title.isEmpty && !page.blocks.isEmpty, "\(page.id) needs a title and text")
        }
        for illustration in species.illustrations {
            #expect(illustration.url != nil, "\(illustration.file) is missing")
            #expect(!illustration.description.isEmpty && !illustration.credit.isEmpty, "\(illustration.file) needs a description and credit")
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
        let files = try FileManager.default.subpathsOfDirectory(atPath: resources.appending(path: "Taxonomy").path)
            .filter { !$0.hasSuffix(".DS_Store") && $0.contains(".") }
            .map { "Taxonomy/\($0)" }

        #expect(Set(linked).subtracting(files).sorted() == [], "linked but missing")
        #expect(Set(files).subtracting(linked).sorted() == [], "not linked, or in the wrong folder")
    }

    @Test func regionsAreValid() throws {
        let regions = try SpeciesCatalogue.load().regions
        #expect(!regions.isEmpty)
        #expect(Set(regions.map(\.id)).count == regions.count, "ids must be unique")
        for region in regions {
            #expect((-90...90).contains(region.latitude) && (-180...180).contains(region.longitude))
        }
    }

    @Test func taxaAreValid() throws {
        let taxa = try SpeciesCatalogue.load().taxa
        #expect(Set(taxa.map(\.id)).count == taxa.count, "ids must be unique")
        for taxon in taxa {
            if let illustration = taxon.illustration {
                #expect(illustration.url != nil, "\(illustration.file) is missing from Resources")
                #expect(illustration.file.hasPrefix(taxa.folderPath(of: taxon.id) + "/"), "\(illustration.file) must be in the folder of \(taxon.id), or below it")
                #expect(!illustration.description.isEmpty && !illustration.credit.isEmpty)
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

    @Test func filtersSpeciesByRegion() throws {
        let tagged = Region(id: "mediterranean", name: "Tagged", latitude: 0, longitude: 0)
        let untagged = Region(id: "nowhere", name: "Untagged", latitude: 0, longitude: 0)
        let octopus = try #require(try SpeciesCatalogue.load().species.first { $0.id == "octopus-vulgaris" })
        let catalogue = SpeciesCatalogue(regions: [tagged, untagged], species: [octopus], taxa: [])

        #expect(catalogue.species(in: tagged) == [octopus])
        #expect(catalogue.species(in: untagged).isEmpty)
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
        [{ "id": "a-b", "commonName": "A", "scientificName": "A b", "summary": "", "reviewStatus": "draft", "regions": [],
           "classification": { "genus": "a", "file": "overview.md" },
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
