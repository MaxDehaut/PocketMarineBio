import SpeciesKit
import SwiftUI

struct SpeciesListView: View {
    let species: [Species]

    var body: some View {
        NavigationStack {
            List(species) { item in
                NavigationLink(value: item) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.commonName).font(.headline)
                        Text(item.scientificName).font(.subheadline).italic()
                        Text(item.summary).font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Species")
            .navigationDestination(for: Species.self) { SpeciesPagerView(species: $0) }
        }
    }
}
