import Testing
@testable import SpeciesKit

@Suite struct PlaceTests {
    /// One continent with two sites in a region, and a second continent with no species.
    private let catalogue = SpeciesCatalogue(
        places: [
            place("asia", .continent, nil), place("africa", .continent, nil), place("sulawesi", .region, "asia"),
            place("lembeh", .site, "sulawesi"), place("bunaken", .site, "sulawesi"),
        ],
        species: [
            species("regional", places: ["sulawesi"]),
            species("local", places: ["lembeh"]),
            species("endemic", places: ["lembeh"], endemicTo: "lembeh"),
        ],
        taxa: []
    )

    private func find(_ id: String) throws -> Place {
        try #require(catalogue.places.first { $0.id == id })
    }

    @Test func drillsDownFromTheContinents() throws {
        #expect(catalogue.places(in: nil).map(\.id) == ["africa", "asia"])
        #expect(catalogue.places(in: try find("asia")).map(\.id) == ["sulawesi"])
        #expect(catalogue.places(in: try find("sulawesi")).map(\.id) == ["bunaken", "lembeh"])
    }

    @Test func includesSpeciesFromPlacesBelow() throws {
        #expect(catalogue.species(in: try find("asia")).map(\.id) == ["endemic", "local", "regional"])
        #expect(catalogue.species(in: try find("lembeh")).map(\.id) == ["endemic", "local"])
        #expect(catalogue.species(in: try find("africa")).isEmpty)
    }

    @Test func separatesSpeciesOfTheWiderArea() throws {
        #expect(catalogue.speciesRecordedAround(try find("lembeh")).map(\.id) == ["regional"])
        #expect(catalogue.speciesRecordedAround(try find("sulawesi")).isEmpty)
    }

    /// Being recorded in one place only does not make a species endemic.
    @Test func findsEndemicSpecies() throws {
        #expect(catalogue.endemicSpecies(in: try find("lembeh")).map(\.id) == ["endemic"])
        #expect(catalogue.endemicSpecies(in: try find("asia")).map(\.id) == ["endemic"])
        #expect(catalogue.endemicSpecies(in: try find("bunaken")).isEmpty)
    }

    @Test func bundledPlacesAreValid() throws {
        let places = try SpeciesCatalogue.load().places
        #expect(Set(places.map(\.id)).count == places.count, "ids must be unique")
        for place in places {
            #expect((-90...90).contains(place.latitude) && (-180...180).contains(place.longitude) && place.span > 0)
            guard let parentID = place.parent else {
                #expect(place.level == .continent, "\(place.id) needs a parent")
                continue
            }
            let parent = try #require(places.first { $0.id == parentID }, "\(place.id) has an unknown parent")
            let levels = PlaceLevel.allCases
            #expect(levels.firstIndex(of: place.level) == levels.firstIndex(of: parent.level)! + 1, "\(place.id) must be one level below its parent")

            let longitudeGap = (place.longitude - parent.longitude).remainder(dividingBy: 360)
            #expect(max(abs(place.latitude - parent.latitude), abs(longitudeGap)) < parent.span / 2, "\(place.id) is off the map of \(parentID)")
        }
    }
}

private func place(_ id: String, _ level: PlaceLevel, _ parent: String?) -> Place {
    Place(id: id, level: level, name: id, parent: parent, latitude: 0, longitude: 0, span: 1)
}

private func species(_ id: String, places: [String], endemicTo: String? = nil) -> Species {
    Species(
        id: id, commonName: id, scientificName: id, summary: "", reviewStatus: .draft, places: places, endemicTo: endemicTo,
        classification: Classification(genus: "", blocks: []), pages: [], illustrations: []
    )
}
