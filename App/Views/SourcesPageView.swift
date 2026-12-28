import SpeciesKit
import SwiftUI

struct SourcesPageView: View {
    let species: Species

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Sources")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                if species.reviewStatus == .draft {
                    Label("Draft content, not yet reviewed", systemImage: "pencil")
                        .foregroundStyle(.secondary)
                }
                ForEach(species.sources, id: \.self) { Link($0.title, destination: $0.url) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .padding(.bottom, 48) // Keeps text clear of the page dots.
        }
    }
}
