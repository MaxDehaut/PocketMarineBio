# Architecture

```
Regions.json + Taxa.json + Species/*.json ──▶ SpeciesKit (model, loader, tests) ──▶ App (SwiftUI views)
```

## SpeciesKit

A local Swift package with no UI code.

- `Species.swift`: the content model. A species has region ids and pages, and each page has a topic, paragraphs and facts.
- `Region.swift`: a dive region, with a name and map position.
- `Taxon.swift`: a group in the tree of life, and the link from a species to its genus.
- `Illustration.swift`: a bundled picture, with its description and credit.
- `SpeciesCatalogue.swift`: loads the content, filters species by region, and works out the lineage of a species.
- Tests apply the content rules to every bundled file, so new species are covered automatically.

## App

- `RootView`: owns the navigation, which starts at the welcome screen.
- `WelcomeView`: the app name, a short introduction, and buttons to the region map and the list of all species.
- `UnderwaterScene`: the animated background of the welcome screen. It holds still when Reduce Motion is on.
- `RegionMapView`: a map and a list of the same regions.
- `SpeciesListView`: the species of one region, or all species.
- `SpeciesPagerView`: the swipeable pages for one species.
- `TopicPageView`: renders any topic, so a new species needs no new view.
- `ClassificationPageView`: the path from kingdom to species, built from the lineage.
- `TaxonView`: one group, such as the cephalopods.
- `ContentPage`, `FactList`, `SourceList`, `IllustrationView`: the shared building blocks of these pages. Change the layout here, once.

## Error handling

The loader stops at the first unreadable file and names it. The app then shows an error screen instead of a partial list. Tests should catch this before release.

## Known gaps

- No UI tests.
- The map shows about half the world at a time on an iPhone, which is as far as MapKit zooms out. See decision 6.
- Region names at the edge of the map can be slightly cut off.
- Images are supported for taxa, not yet for species or topics.
