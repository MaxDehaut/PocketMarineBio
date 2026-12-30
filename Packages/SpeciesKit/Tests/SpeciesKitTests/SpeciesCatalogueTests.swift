import Foundation
import Testing
@testable import SpeciesKit

/// These rules apply to every bundled file, so new species are checked automatically.
@Suite struct SpeciesCatalogueTests {
    /// Empty if the content cannot be loaded, which `loadsBundledSpecies` reports.
    static let speciesIDs = (try? SpeciesCatalogue.load().species.map(\.id)) ?? []

    private func speciesRoot() throws -> URL {
        try #require(Bundle.module.url(forResource: "Species", withExtension: nil))
    }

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

    /// Catches a file that was added but never linked, or linked but never added.
    @Test(arguments: speciesIDs)
    func manifestLinksEveryFile(id: String) throws {
        let folder = try #require(try SpeciesFolder.all(in: speciesRoot()).first { $0.id == id })
        let paths = try FileManager.default.subpathsOfDirectory(atPath: folder.url.path)
        let files = paths.filter { !$0.hasSuffix(".DS_Store") && $0.contains(".") }

        #expect(folder.manifest.linkedFiles.sorted() == files.sorted())
    }

    /// Catches a folder that was added but never listed, or a species listed twice.
    @Test func manifestListsEveryFolder() throws {
        let root = try speciesRoot()
        let folders = try FileManager.default.contentsOfDirectory(atPath: root.path)
            .filter { !$0.hasPrefix(".") && $0 != SpeciesManifest.fileName }

        #expect(try SpeciesFolder.all(in: root).map(\.id).sorted() == folders.sorted())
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
        try FileManager.default.createDirectory(at: root.appending(path: "a-b"), withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let manifest = """
        [{ "id": "a-b", "commonName": "A", "scientificName": "A b", "summary": "", "reviewStatus": "draft", "regions": [],
           "classification": { "genus": "a", "file": "overview.md" },
           "pages": [{ "title": "Overview", "file": "overview.md" }], "images": [] }]
        """
        try Data(manifest.utf8).write(to: root.appending(path: SpeciesManifest.fileName))
        try Data("![A](images/a.png)".utf8).write(to: root.appending(path: "a-b/overview.md"))

        let folder = try #require(try SpeciesFolder.all(in: root).first)
        let error = #expect(throws: SpeciesCatalogue.LoadError.self) { try folder.load() }
        #expect(error?.localizedDescription.contains("images/a.png") == true)
    }
}
