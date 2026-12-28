import Foundation
import Testing
@testable import SpeciesKit

/// These rules apply to every bundled file, so new species are checked automatically.
@Suite struct SpeciesCatalogueTests {
    @Test func loadsBundledSpecies() throws {
        #expect(try SpeciesCatalogue.load().species.contains { $0.id == "octopus-vulgaris" })
    }

    @Test(arguments: SpeciesCatalogue.contentFiles())
    func contentFollowsTheRules(file: URL) throws {
        let species = try SpeciesCatalogue.decode(Species.self, from: file)
        let knownRegions = Set(try SpeciesCatalogue.load().regions.map(\.id))

        #expect(species.id == file.deletingPathExtension().lastPathComponent, "id must match the file name")
        #expect(species.id == species.scientificName.lowercased().replacingOccurrences(of: " ", with: "-"))
        #expect(!species.sources.isEmpty, "at least one source is required")
        #expect(species.pages.first?.topic == .overview, "the overview page is required and comes first")

        #expect(!species.regions.isEmpty, "at least one region is required, or the species cannot be reached")
        #expect(Set(species.regions).count == species.regions.count, "regions must be unique")
        #expect(knownRegions.isSuperset(of: species.regions), "every region must exist in Regions.json")

        let lineage = try SpeciesCatalogue.load().lineage(of: species)
        #expect(lineage.first?.rank == .kingdom, "the classification must lead up to a kingdom")
        #expect(lineage.last?.rank == .genus)
        #expect(lineage.last?.name == species.scientificName.split(separator: " ").first.map(String.init))

        let topics = species.pages.map(\.topic)
        #expect(topics == Topic.allCases.filter(topics.contains), "topics must be unique and in display order")
        for page in species.pages {
            #expect(!page.paragraphs.isEmpty, "\(page.topic) has no text")
        }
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
            #expect(!taxon.sources.isEmpty, "\(taxon.id) needs at least one source")
            if let illustration = taxon.illustration {
                #expect(illustration.url != nil, "\(illustration.file) is missing from Resources/Images")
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
            try SpeciesCatalogue.decode(Species.self, from: file)
        }
        #expect(error?.localizedDescription.contains(file.lastPathComponent) == true)
    }
}
