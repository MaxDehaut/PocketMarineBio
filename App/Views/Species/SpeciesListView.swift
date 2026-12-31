import SpeciesKit
import SwiftUI

/// A list of every species.
struct SpeciesListView: View {
    let catalogue: SpeciesCatalogue

    var body: some View {
        List(catalogue.species) { SpeciesRow(species: $0, endemicPlace: catalogue.endemicPlace(of: $0)) }
            .navigationTitle("Choose a species")
            .navigationBarTitleDisplayMode(.inline)
    }
}
