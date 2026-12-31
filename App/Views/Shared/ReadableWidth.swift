import SwiftUI

extension View {
    /// Keeps lines short enough to read on an iPad, centred. No effect at iPhone width.
    func readableWidth() -> some View {
        frame(maxWidth: 680).frame(maxWidth: .infinity)
    }
}
