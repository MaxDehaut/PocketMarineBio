import MapKit
import SpeciesKit
import SwiftUI

/// The welcome screen: a world map with a pin for each dive region, and the same regions as a list.
struct RegionMapView: View {
    let catalogue: SpeciesCatalogue
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section { map.listRowInsets(EdgeInsets()) }
                // Regions stay reachable when map tiles cannot load, such as offline.
                Section("Regions") {
                    ForEach(catalogue.regions) { region in
                        NavigationLink(region.name, value: region)
                    }
                }
            }
            .navigationTitle("Choose a region")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Region.self) { region in
                SpeciesListView(region: region, species: catalogue.species(in: region))
            }
            .navigationDestination(for: Species.self) { SpeciesPagerView(species: $0) }
        }
    }

    /// MapKit cannot show the whole world at iPhone width: it opens centred on the regions, and pans to the rest.
    private var map: some View {
        Map(initialPosition: .automatic) {
            ForEach(catalogue.regions) { region in
                Annotation(region.name, coordinate: region.coordinate) {
                    Button { path.append(region) } label: {
                        Image(systemName: "mappin.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white, .tint)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(region.name)
                }
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .aspectRatio(1, contentMode: .fit)
    }
}

private extension Region {
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
