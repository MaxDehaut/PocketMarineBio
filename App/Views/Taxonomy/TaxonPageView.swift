import SpeciesKit
import SwiftUI

/// A page and the group it belongs to.
struct TaxonPage: Hashable {
    let taxon: Taxon
    let page: Page
}

/// One page about a group as a whole, such as the intelligence of the genus Octopus.
struct TaxonPageView: View {
    let item: TaxonPage

    var body: some View {
        ContentPage(title: item.page.title) {
            ContentBlocks(blocks: item.page.blocks)
            if item.taxon.reviewStatus == .draft {
                Label("Draft content, not yet reviewed", systemImage: "pencil").foregroundStyle(.secondary)
            }
        }
        .navigationTitle(item.taxon.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
