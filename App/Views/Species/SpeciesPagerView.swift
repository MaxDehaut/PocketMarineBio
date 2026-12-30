import SpeciesKit
import SwiftUI

/// Swipeable pages for one species: its Markdown pages, then its classification.
struct SpeciesPagerView: View {
    let species: Species
    let lineage: [Taxon]

    var body: some View {
        TabView {
            ForEach(species.pages) { page in
                ContentPage(title: page.title) { ContentBlocks(blocks: page.blocks) }
            }
            ClassificationPageView(species: species, lineage: lineage)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .navigationTitle(species.commonName)
        .navigationBarTitleDisplayMode(.inline)
    }
}
