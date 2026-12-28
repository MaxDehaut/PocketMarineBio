# Architecture

```
Species/*.json ──▶ SpeciesKit (model, loader, tests) ──▶ App (SwiftUI views)
```

## SpeciesKit

A local Swift package with no UI code.

- `Species.swift`: the content model. A species has pages, and each page has a topic, paragraphs and facts.
- `SpeciesCatalogue.swift`: loads and sorts every JSON file in `Resources/Species`.
- Tests apply the content rules to every bundled file, so new species are covered automatically.

## App

- `SpeciesListView`: the entry screen.
- `SpeciesPagerView`: the swipeable pages for one species.
- `TopicPageView`: renders any topic, so a new species needs no new view.
- `SourcesPageView`: sources and review status.

## Error handling

The loader stops at the first unreadable file and names it. The app then shows an error screen instead of a partial list. Tests should catch this before release.

## Known gaps

- No UI tests.
- No image support in the model.
