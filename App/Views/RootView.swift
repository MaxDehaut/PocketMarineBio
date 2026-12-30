import SpeciesKit
import SwiftUI

/// Owns the navigation. The welcome screen is the start, with routes by region, by species and by taxonomy.
struct RootView: View {
    private enum Route: Hashable {
        case regions
        case allSpecies
        case taxonomy
    }

    let catalogue: SpeciesCatalogue
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            WelcomeView(
                onChooseRegion: { path.append(Route.regions) },
                onChooseSpecies: { path.append(Route.allSpecies) },
                onExploreTaxonomy: { path.append(Route.taxonomy) }
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .regions:
                    RegionMapView(regions: catalogue.regions) { path.append($0) }
                case .allSpecies:
                    SpeciesListView(title: "Choose a species", species: catalogue.species)
                case .taxonomy:
                    TaxonomyTreeView(roots: catalogue.taxonomy)
                }
            }
            .navigationDestination(for: Region.self) { region in
                SpeciesListView(title: region.name, species: catalogue.species(in: region))
            }
            .navigationDestination(for: Species.self) { species in
                SpeciesPagerView(species: species, lineage: catalogue.lineage(of: species))
            }
            .navigationDestination(for: Taxon.self) { taxon in
                TaxonView(taxon: taxon, species: catalogue.species(in: taxon))
            }
        }
    }
}
