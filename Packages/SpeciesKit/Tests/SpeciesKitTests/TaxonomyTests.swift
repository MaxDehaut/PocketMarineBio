import Testing
@testable import SpeciesKit

@Suite struct TaxonomyTests {
    /// Two genera in one family, and a second family with no species.
    private let catalogue = SpeciesCatalogue(
        places: [],
        species: [species("b", genus: "g1"), species("a", genus: "g1"), species("c", genus: "g2")],
        taxa: [
            taxon("k", .kingdom, nil), taxon("f", .family, "k"), taxon("empty", .family, "k"),
            taxon("g2", .genus, "f"), taxon("g1", .genus, "f"),
        ]
    )

    @Test func treeFollowsTheTaxa() throws {
        let root = try #require(catalogue.taxonomy.first)
        #expect(catalogue.taxonomy.count == 1)
        #expect(root.allIDs == ["k", "f", "g1", "g2"], "groups are sorted, and empty ones are left out")
        #expect(root.allSpecies.map(\.id) == ["a", "b", "c"])
    }

    @Test func opensToTheFirstBranch() throws {
        #expect(try #require(catalogue.taxonomy.first).idsToFirstBranch == ["k", "f"])
    }

    @Test func findsTheSpeciesInAGroup() throws {
        let genus = try #require(catalogue.taxa.first { $0.id == "g1" })
        #expect(catalogue.species(in: genus).map(\.id) == ["a", "b"])
    }

    /// A species added to the app must show up in the tree without further work.
    @Test func everyBundledSpeciesIsInTheTreeOnce() throws {
        let catalogue = try SpeciesCatalogue.load()
        #expect(catalogue.taxonomy.flatMap(\.allSpecies).map(\.id).sorted() == catalogue.species.map(\.id).sorted())
    }
}

private func taxon(_ id: String, _ rank: TaxonRank, _ parent: String?) -> Taxon {
    Taxon(
        id: id, rank: rank, name: id, parent: parent, summary: "", reviewStatus: .draft,
        illustration: nil, paragraphs: [], facts: []
    )
}

private func species(_ id: String, genus: String) -> Species {
    Species(
        id: id, commonName: id, scientificName: id, summary: "", reviewStatus: .draft, places: [], endemicTo: nil,
        classification: Classification(genus: genus, blocks: []), pages: [], illustrations: []
    )
}
