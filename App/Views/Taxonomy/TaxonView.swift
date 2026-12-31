import SpeciesKit
import SwiftUI

/// One group in the classification, such as the cephalopods.
struct TaxonView: View {
    let taxon: Taxon
    /// The species in the app that belong to this group.
    let species: [Species]

    var body: some View {
        ContentPage(title: taxon.name) {
            if let illustration = taxon.illustration {
                IllustrationView(illustration: illustration, maxHeight: 170)
            }
            Text(taxon.summary).font(.title3)
            ForEach(taxon.paragraphs, id: \.self) { Text($0) }
            FactList(facts: taxon.facts, style: .stacked)
            TaxonPageLinks(title: "Read more", taxon: taxon)
            Text("Species in this group").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            ForEach(species) { item in
                NavigationLink(value: item) { SpeciesName(species: item) }
            }
            if taxon.reviewStatus == .draft {
                Label("Draft content, not yet reviewed", systemImage: "pencil").foregroundStyle(.secondary)
            }
            if let illustration = taxon.illustration {
                Text(illustration.credit).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle(taxon.rank.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
