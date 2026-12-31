import SpeciesKit
import SwiftUI

/// A species in a list, linking to its pages.
struct SpeciesRow: View {
    let species: Species
    let endemicPlace: Place?

    var body: some View {
        NavigationLink(value: species) {
            VStack(alignment: .leading, spacing: 4) {
                SpeciesName(species: species)
                if let endemicPlace { EndemicLabel(place: endemicPlace) }
                Text(species.summary).font(.footnote).foregroundStyle(.secondary)
            }
        }
    }
}

/// Says that a species is found in one place only.
struct EndemicLabel: View {
    let place: Place

    var body: some View {
        // Not a Label: a list would widen the gap after its icon.
        HStack(spacing: 6) {
            Image(systemName: "mappin.and.ellipse").accessibilityHidden(true)
            Text("Endemic to \(place.name)")
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(.tint)
    }
}
