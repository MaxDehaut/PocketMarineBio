import SpeciesKit
import SwiftUI

/// A bundled picture, scaled to fit. Shows nothing if the file is missing, which the tests rule out.
struct IllustrationView: View {
    let illustration: Illustration
    let maxHeight: CGFloat

    var body: some View {
        if let url = illustration.url, let image = UIImage(contentsOfFile: url.path) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .clipShape(.rect(cornerRadius: 12))
                .frame(maxHeight: maxHeight)
                .accessibilityLabel(illustration.description)
        }
    }
}
