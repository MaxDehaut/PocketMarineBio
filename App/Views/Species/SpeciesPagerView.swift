import SpeciesKit
import SwiftUI

/// Swipeable pages for one species: its Markdown pages, then its classification.
struct SpeciesPagerView: View {
    let species: Species
    let lineage: [Taxon]
    let endemicPlace: Place?

    var body: some View {
        TabView {
            ForEach(species.pages) { page in
                ContentPage(title: page.title) {
                    if let endemicPlace, page == species.pages.first { EndemicLabel(place: endemicPlace) }
                    ContentBlocks(blocks: page.blocks)
                    if page == species.pages.first {
                        // Closest group first.
                        ForEach(lineage.reversed()) { taxon in
                            TaxonPageLinks(title: "About the \(taxon.rank.rawValue) \(taxon.name)", taxon: taxon)
                        }
                    }
                }
            }
            ClassificationPageView(species: species, lineage: lineage)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .navigationTitle(species.commonName)
        .navigationBarTitleDisplayMode(.inline)
    }
}
