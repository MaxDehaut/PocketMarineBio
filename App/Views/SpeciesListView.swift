import SpeciesKit
import SwiftUI

/// A list of species: those of one region, or all of them.
struct SpeciesListView: View {
    let title: String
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
                    description: Text("Species for \(title) have not been added.")
                )
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
