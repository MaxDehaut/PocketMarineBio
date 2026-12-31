import SwiftUI

/// The shared layout of every reading page: a title above scrolling content.
struct ContentPage<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(title)
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .padding(.bottom, 48) // Keeps text clear of the page dots.
            .readableWidth()
        }
    }
}
