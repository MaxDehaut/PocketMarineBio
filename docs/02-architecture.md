# Architecture

```
Regions.json + Taxa.json + Species/ ──▶ SpeciesKit (model, loader, tests) ──▶ App (SwiftUI views)
```

## Content

```
Resources/
├── Regions.json
├── Taxa.json
├── Images/                  pictures of groups, used by Taxa.json
└── Species/
    ├── species.json         every species: details, page order, and links to its files
    └── octopus-vulgaris/
        ├── overview.md      one Markdown file per page
        ├── …
        ├── classification.md
        └── images/
```

## SpeciesKit

A local Swift package with no UI code.

- `Models/`: the content as the app sees it.
  - `Species.swift`: a species, its pages, and the link to its genus.
  - `Content.swift`: the blocks that make up a page, and facts and review status.
  - `TaxonomyNode.swift`: the taxonomy tree, worked out from the taxa and species. Nothing about the tree is stored.
  - `Region.swift`, `Taxon.swift`, `Illustration.swift`: a dive region, a group in the tree of life, and a bundled picture.
- `Loading/`: the only code that knows the file layout.
  - `SpeciesCatalogue.swift`: loads everything, filters species by region, and works out the lineage of a species.
  - `SpeciesFolder.swift`: reads `species.json` and the species folders it lists.
  - `MarkdownParser.swift`: splits a page into blocks.
- Tests apply the content rules to every species folder, so new species are covered automatically. They also fail if a file is linked but missing, or present but not linked, and if a species folder is not listed.

## App

- `RootView`: owns the navigation, which starts at the welcome screen.
- `Welcome/`: the welcome screen and its animated background, which holds still when Reduce Motion is on.
- `Regions/`: a map and a list of the same regions.
- `Species/`: the list of species, and the swipeable pages for one species.
- `Taxonomy/`: the interactive tree of all groups, the path from kingdom to one species, and the page for one group, with links to its species.
- `Shared/`: the building blocks of the reading pages. `ContentBlocks` renders any Markdown page, so new content needs no new view. Change the layout here, once.

## Error handling

The loader stops at the first unreadable file and names it. The app then shows an error screen instead of a partial list. Tests should catch this before release.

## Known gaps

- No UI tests.
- The map shows about half the world at a time on an iPhone, which is as far as MapKit zooms out. See decision 6.
- Region names at the edge of the map can be slightly cut off.
- Only part of Markdown is supported. Anything else, such as a table, shows as plain text. See the [content guide](03-content-guide.md#markdown).
