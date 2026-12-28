import Foundation
import Testing
@testable import SpeciesKit

/// These rules apply to every bundled file, so new species are checked automatically.
@Suite struct SpeciesCatalogueTests {
    @Test func loadsBundledSpecies() throws {
        #expect(try SpeciesCatalogue.load().contains { $0.id == "octopus-vulgaris" })
    }

    @Test(arguments: SpeciesCatalogue.contentFiles())
    func contentFollowsTheRules(file: URL) throws {
        let species = try SpeciesCatalogue.decode(file)

        #expect(species.id == file.deletingPathExtension().lastPathComponent, "id must match the file name")
        #expect(species.id == species.scientificName.lowercased().replacingOccurrences(of: " ", with: "-"))
        #expect(!species.sources.isEmpty, "at least one source is required")
        #expect(species.pages.first?.topic == .overview, "the overview page is required and comes first")

        let topics = species.pages.map(\.topic)
        #expect(topics == Topic.allCases.filter(topics.contains), "topics must be unique and in display order")
        for page in species.pages {
            #expect(!page.paragraphs.isEmpty, "\(page.topic) has no text")
        }
    }

    @Test func reportsTheFileThatFailed() throws {
        let file = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).json")
        try Data("{}".utf8).write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }

        let error = #expect(throws: SpeciesCatalogue.LoadError.self) { try SpeciesCatalogue.decode(file) }
        #expect(error?.localizedDescription.contains(file.lastPathComponent) == true)
    }
}
