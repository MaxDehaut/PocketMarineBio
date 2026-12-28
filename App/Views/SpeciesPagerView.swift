import SpeciesKit
import SwiftUI

/// Swipeable pages for one species: its topics, then its classification and sources.
struct SpeciesPagerView: View {
    let species: Species
    let lineage: [Taxon]

    var body: some View {
        TabView {
            ForEach(species.pages) { TopicPageView(page: $0) }
            ClassificationPageView(species: species, lineage: lineage)
            ContentPage(title: "Sources") {
                SourceList(sources: species.sources, reviewStatus: species.reviewStatus)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .navigationTitle(species.commonName)
        .navigationBarTitleDisplayMode(.inline)
    }
}
