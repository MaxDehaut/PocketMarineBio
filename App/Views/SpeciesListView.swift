import SpeciesKit
import SwiftUI

/// The species tagged for one region.
struct SpeciesListView: View {
    let region: Region
    let species: [Species]

    var body: some View {
        List(species) { item in
            NavigationLink(value: item) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.commonName).font(.headline)
                    Text(item.scientificName).font(.subheadline).italic()
                    Text(item.summary).font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
        .overlay {
            if species.isEmpty {
                ContentUnavailableView(
                    "No species yet",
                    systemImage: "fish",
                    description: Text("Species for \(region.name) have not been added.")
                )
            }
        }
        .navigationTitle(region.name)
    }
}
