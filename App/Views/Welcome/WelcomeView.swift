import SwiftUI

/// The opening screen, shown at each launch.
struct WelcomeView: View {
    let onChooseRegion: () -> Void
    let onChooseSpecies: () -> Void
    let onExploreTaxonomy: () -> Void
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 46

    var body: some View {
        ViewThatFits(in: .vertical) {
            content
            // Very large text sizes need to scroll.
            ScrollView { content }
        }
        .foregroundStyle(.white)
        .background { UnderwaterScene().ignoresSafeArea().accessibilityHidden(true) }
        .statusBarHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("iScuba\nSpecies")
                .font(.system(size: titleSize, weight: .heavy, design: .rounded))
                .lineLimit(2)
                .minimumScaleFactor(0.4)
                .accessibilityLabel("iScuba Species")
                .accessibilityAddTraits(.isHeader)
            Text("Get to know your favourite scuba species.")
                .font(.title3.weight(.medium))
                .frame(maxWidth: 280, alignment: .leading)
            Spacer(minLength: 48)
            Button(action: onExploreTaxonomy) {
                Text("Explore the taxonomy")
                    .font(.headline)
                    .foregroundStyle(Color(red: 0.01, green: 0.16, blue: 0.27))
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 18)
                    .background(.white, in: .capsule)
            }
            .buttonStyle(.plain)
            outlinedButton("Choose a species", action: onChooseSpecies)
            outlinedButton("Choose a region", action: onChooseRegion)
        }
        .frame(maxWidth: 480, alignment: .leading) // Keeps the buttons from stretching across an iPad.
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 28)
        .padding(.top, 40)
        .padding(.bottom, 16)
    }

    private func outlinedButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.vertical, 18)
                .background(.black.opacity(0.25), in: .capsule)
                .overlay { Capsule().strokeBorder(.white.opacity(0.8), lineWidth: 1.5) }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    WelcomeView(onChooseRegion: {}, onChooseSpecies: {}, onExploreTaxonomy: {})
}
