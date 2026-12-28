import SpeciesKit
import SwiftUI

@main
struct PocketMarineBioApp: App {
    private let catalogue = Result { try SpeciesCatalogue.load() }

    var body: some Scene {
        WindowGroup {
            switch catalogue {
            case let .success(species):
                SpeciesListView(species: species)
            case let .failure(error):
                ContentUnavailableView(
                    "Species unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: Text(error.localizedDescription)
                )
            }
        }
    }
}
