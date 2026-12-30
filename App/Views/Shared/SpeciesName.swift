import SpeciesKit
import SwiftUI

/// The common name above the scientific name.
struct SpeciesName: View {
    let species: Species

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(species.commonName).font(.headline)
            Text(species.scientificName).font(.subheadline).italic()
        }
    }
}
