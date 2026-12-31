import MapKit
import SpeciesKit
import SwiftUI

/// One step in choosing a place: its map, the places inside it, and its species. Starts at the continents.
struct PlaceView: View {
    /// Nil for the whole world.
    let place: Place?
    let catalogue: SpeciesCatalogue
    let onSelect: (Place) -> Void
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var children: [Place] { catalogue.places(in: place) }

    var body: some View {
        List {
            Section { sizedMap.listRowInsets(EdgeInsets()) }
            // Places stay reachable when map tiles cannot load, such as offline.
            if !children.isEmpty {
                Section(childrenTitle) {
                    ForEach(children) { child in
                        NavigationLink(value: child) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(child.name)
                                Text(speciesCount(in: child)).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            if let place { speciesSections(for: place) }
        }
        .navigationTitle(place?.name ?? "Choose a continent")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var childrenTitle: String {
        switch place?.level {
        case nil: "Continents"
        case .continent: "Regions"
        case .region, .site: "Places"
        }
    }

    private func speciesCount(in place: Place) -> String {
        let count = "\(catalogue.species(in: place).count) species"
        let endemic = catalogue.endemicSpecies(in: place).count
        return endemic == 0 ? count : "\(count), \(endemic) endemic"
    }

    @ViewBuilder private func speciesSections(for place: Place) -> some View {
        let endemic = catalogue.endemicSpecies(in: place)
        let others = catalogue.species(in: place).filter { !endemic.contains($0) }
        let around = catalogue.speciesRecordedAround(place)

        if !endemic.isEmpty {
            Section("Endemic species") { rows(endemic) }
        }
        if !others.isEmpty {
            Section(endemic.isEmpty ? "Species" : "Other species") { rows(others) }
        }
        if endemic.isEmpty && others.isEmpty {
            Section("Species") { Text("No species recorded here yet").foregroundStyle(.secondary) }
        }
        if !around.isEmpty {
            Section("Recorded in the wider area") { rows(around) }
        }
    }

    private func rows(_ species: [Species]) -> some View {
        ForEach(species) { SpeciesRow(species: $0, endemicPlace: catalogue.endemicPlace(of: $0)) }
    }

    /// Square on an iPhone. On an iPad, that would push the lists off the screen.
    @ViewBuilder private var sizedMap: some View {
        if sizeClass == .regular {
            map.frame(height: 420)
        } else {
            map.aspectRatio(1, contentMode: .fit)
        }
    }

    /// Pins the places to choose from. A place with none below it shows its own pin.
    private var map: some View {
        Map(initialPosition: place.map { .region($0.mapRegion) } ?? .automatic) {
            ForEach(children) { child in
                Annotation(child.name, coordinate: child.coordinate) {
                    Button { onSelect(child) } label: {
                        Image(systemName: "mappin.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white, .tint)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(child.name)
                }
            }
            if let place, children.isEmpty {
                Marker(place.name, coordinate: place.coordinate)
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
    }
}

private extension Place {
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var mapRegion: MKCoordinateRegion {
        MKCoordinateRegion(center: coordinate, span: MKCoordinateSpan(latitudeDelta: span, longitudeDelta: span))
    }
}
