import SpeciesKit
import SwiftUI

/// Links to the sources, with a notice while the content is a draft.
struct SourceList: View {
    let sources: [Source]
    let reviewStatus: ReviewStatus

    var body: some View {
        if reviewStatus == .draft {
            Label("Draft content, not yet reviewed", systemImage: "pencil")
                .foregroundStyle(.secondary)
        }
        ForEach(sources, id: \.self) { Link($0.title, destination: $0.url) }
    }
}
