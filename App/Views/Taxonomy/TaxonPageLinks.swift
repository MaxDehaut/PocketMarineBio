import SpeciesKit
import SwiftUI

/// Links to the pages about a group. Shows nothing if it has none.
struct TaxonPageLinks: View {
    let title: String
    let taxon: Taxon

    var body: some View {
        if !taxon.pages.isEmpty {
            Text(title).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            ForEach(taxon.pages) { page in
                NavigationLink(page.title, value: TaxonPage(taxon: taxon, page: page))
            }
        }
    }
}
