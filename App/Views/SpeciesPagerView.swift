import SpeciesKit
import SwiftUI

/// Swipeable pages for one species, one per topic, ending with the sources.
struct SpeciesPagerView: View {
    let species: Species

    var body: some View {
        TabView {
            ForEach(species.pages) { TopicPageView(page: $0) }
            SourcesPageView(species: species)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .navigationTitle(species.commonName)
        .navigationBarTitleDisplayMode(.inline)
    }
}
