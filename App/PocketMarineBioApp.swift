import SpeciesKit
import SwiftUI

@main
struct PocketMarineBioApp: App {
    private let catalogue = Result { try SpeciesCatalogue.load() }

    var body: some Scene {
        WindowGroup {
            switch catalogue {
            case let .success(catalogue):
                RegionMapView(catalogue: catalogue)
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
