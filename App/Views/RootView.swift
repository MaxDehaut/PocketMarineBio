import SpeciesKit
import SwiftUI

/// Owns the navigation. The welcome screen is the start, with routes by place, by species and by taxonomy.
struct RootView: View {
    private enum Route: Hashable {
        case places
        case allSpecies
        case taxonomy
    }

    let catalogue: SpeciesCatalogue
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            WelcomeView(
                onChooseRegion: { path.append(Route.places) },
                onChooseSpecies: { path.append(Route.allSpecies) },
                onExploreTaxonomy: { path.append(Route.taxonomy) }
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .places:
                    PlaceView(place: nil, catalogue: catalogue) { path.append($0) }
                case .allSpecies:
                    SpeciesListView(catalogue: catalogue)
                case .taxonomy:
                    TaxonomyTreeView(roots: catalogue.taxonomy)
                }
            }
            .navigationDestination(for: Place.self) { place in
                PlaceView(place: place, catalogue: catalogue) { path.append($0) }
            }
            .navigationDestination(for: Species.self) { species in
                SpeciesPagerView(
                    species: species,
                    lineage: catalogue.lineage(of: species),
                    endemicPlace: catalogue.endemicPlace(of: species)
                )
            }
            .navigationDestination(for: Taxon.self) { taxon in
                TaxonView(taxon: taxon, species: catalogue.species(in: taxon))
            }
            .navigationDestination(for: TaxonPage.self) { TaxonPageView(item: $0) }
        }
    }
}
