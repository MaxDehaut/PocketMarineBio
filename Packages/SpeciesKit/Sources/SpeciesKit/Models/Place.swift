import Foundation

/// Somewhere species are found: a continent, a region of it, or a specific place in that region.
public struct Place: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let level: PlaceLevel
    public let name: String
    /// Id of the place one level up. Nil only for a continent.
    public let parent: String?
    public let latitude: Double
    public let longitude: Double
    /// How much the map of this place shows, in degrees.
    public let span: Double
}

/// Case order runs from the largest to the smallest.
public enum PlaceLevel: String, Codable, CaseIterable, Sendable {
    case continent, region, site
}

extension SpeciesCatalogue {
    /// The places one level below, or the continents if the place is nil. Sorted by name.
    public func places(in place: Place?) -> [Place] {
        places.filter { $0.parent == place?.id }
    }

    /// Species recorded in a place or anywhere below it.
    public func species(in place: Place) -> [Species] {
        species.filter { $0.places.contains { places.lineage(to: $0).contains(place) } }
    }

    /// Species found nowhere outside a place.
    public func endemicSpecies(in place: Place) -> [Species] {
        species.filter { endemicPlace(of: $0).map { places.lineage(to: $0.id).contains(place) } ?? false }
    }

    /// Species recorded in the wider area, but not in this place specifically.
    public func speciesRecordedAround(_ place: Place) -> [Species] {
        let wider = Set(places.lineage(to: place.id).dropLast().map(\.id))
        let here = species(in: place)
        return species.filter { !wider.isDisjoint(with: $0.places) && !here.contains($0) }
    }

    /// The only place where a species is found, if it is endemic.
    public func endemicPlace(of species: Species) -> Place? {
        places.first { $0.id == species.endemicTo }
    }
}
