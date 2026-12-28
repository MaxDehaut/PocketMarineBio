# Architecture

```
Regions.json + Species/*.json ──▶ SpeciesKit (model, loader, tests) ──▶ App (SwiftUI views)
```

## SpeciesKit

A local Swift package with no UI code.

- `Species.swift`: the content model. A species has region ids and pages, and each page has a topic, paragraphs and facts.
- `Region.swift`: a dive region, with a name and map position.
- `SpeciesCatalogue.swift`: loads and sorts the regions and species, and filters species by region.
- Tests apply the content rules to every bundled file, so new species are covered automatically.

## App

- `RegionMapView`: the welcome screen, with a map and a list of the same regions.
- `SpeciesListView`: the species tagged for one region.
- `SpeciesPagerView`: the swipeable pages for one species.
- `TopicPageView`: renders any topic, so a new species needs no new view.
- `SourcesPageView`: sources and review status.

## Error handling

The loader stops at the first unreadable file and names it. The app then shows an error screen instead of a partial list. Tests should catch this before release.

## Known gaps

- No UI tests.
- The map shows about half the world at a time on an iPhone, which is as far as MapKit zooms out. See decision 6.
- Region names at the edge of the map can be slightly cut off.
- No image support in the model.
