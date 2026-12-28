import MapKit
import SpeciesKit
import SwiftUI

/// A map with a pin for each dive region, and the same regions as a list.
struct RegionMapView: View {
    let regions: [Region]
    let onSelect: (Region) -> Void

    var body: some View {
        List {
            Section { map.listRowInsets(EdgeInsets()) }
            // Regions stay reachable when map tiles cannot load, such as offline.
            Section("Regions") {
                ForEach(regions) { region in
                    NavigationLink(region.name, value: region)
                }
            }
        }
        .navigationTitle("Choose a region")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// MapKit cannot show the whole world at iPhone width: it opens centred on the regions, and pans to the rest.
    private var map: some View {
        Map(initialPosition: .automatic) {
            ForEach(regions) { region in
                Annotation(region.name, coordinate: region.coordinate) {
                    Button { onSelect(region) } label: {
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
