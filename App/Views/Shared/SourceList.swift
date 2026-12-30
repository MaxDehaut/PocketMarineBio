import SpeciesKit
import SwiftUI

/// Picture credits and links to the sources, with a notice while the content is a draft.
struct SourceList: View {
    let sources: [Source]
    let reviewStatus: ReviewStatus
    let illustrations: [Illustration]

    var body: some View {
        if reviewStatus == .draft {
            Label("Draft content, not yet reviewed", systemImage: "pencil")
                .foregroundStyle(.secondary)
        }
        ForEach(credits, id: \.self) { credit in
            Text(credit).font(.footnote).foregroundStyle(.secondary)
        }
        ForEach(sources, id: \.self) { Link($0.title, destination: $0.url) }
    }

    /// Each credit once, even when several pictures share it.
    private var credits: [String] {
        Set(illustrations.map(\.credit)).sorted()
    }
}
