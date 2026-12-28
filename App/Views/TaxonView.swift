import SpeciesKit
import SwiftUI

/// One group in the classification, such as the cephalopods.
struct TaxonView: View {
    let taxon: Taxon

    var body: some View {
        ContentPage(title: taxon.name) {
            Text(taxon.summary).font(.title3)
            ForEach(taxon.paragraphs, id: \.self) { Text($0) }
            FactList(facts: taxon.facts)
            Text("Sources").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            SourceList(sources: taxon.sources, reviewStatus: taxon.reviewStatus)
        }
        .navigationTitle(taxon.rank.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
