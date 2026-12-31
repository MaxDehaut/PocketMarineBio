# Architecture

```
Places.json + Taxonomy.json + species.json + Taxonomy/ ──▶ SpeciesKit (model, loader, tests) ──▶ App (SwiftUI views)
```

## Content

```
Resources/
├── Places.json              every continent, region and specific place, and its parent
├── Taxonomy.json            every group: details, and its parent
├── species.json             every species: details, and links to its pages in order
└── Taxonomy/                one folder per group, from kingdom to genus
    └── animalia/
        └── mollusca/
            ├── images/      pictures of the group, used by Taxonomy.json
            └── cephalopoda/
                ├── images/
                └── …/octopoda/
                    ├── intelligence.md      a page about the order, listed in Taxonomy.json
                    └── octopodidae/octopus/octopus-vulgaris/
                        ├── overview.md      one Markdown file per page
                        ├── …
                        ├── classification.md
                        └── images/
```

Folders are named after the ids in `Taxonomy.json` and `species.json`. The loader works out where a species is from the `parent` links, so the folders must match them. See decision 18.

## SpeciesKit

A local Swift package with no UI code.

- `Models/`: the content as the app sees it.
  - `Species.swift`: a species, its pages, and the link to its genus.
  - `Content.swift`: the blocks that make up a page, and facts and review status.
  - `TaxonomyNode.swift`: the taxonomy tree, worked out from the taxa and species. Nothing about the tree is stored.
  - `Place.swift`: a continent, region or specific place, and which species are found there.
  - `Taxon.swift`, `Illustration.swift`: a group in the tree of life, and a bundled picture.
  - `TreeItem.swift`: follows the parent links, for both places and taxa.
- `Loading/`: the only code that knows the file layout.
  - `SpeciesCatalogue.swift`: loads everything, and works out the lineage of a species.
  - `SpeciesFolder.swift`: reads `species.json` and the species folders it lists.
  - `PageFolder.swift`: reads the Markdown pages of a species or a group.
  - `MarkdownParser.swift`: splits a page into blocks.
- Tests apply the content rules to every species folder, so new species are covered automatically. They also fail if a file is linked but missing, present but not linked, or in a folder that does not match the taxonomy.

## App

- `RootView`: owns the navigation, which starts at the welcome screen.
- `Welcome/`: the welcome screen and its animated background, which holds still when Reduce Motion is on.
- `Places/`: one screen, used at each level: a map, a list of the places inside, and the species found there.
- `Species/`: the list of species, and the swipeable pages for one species.
- `Taxonomy/`: the interactive tree of all groups, the path from kingdom to one species, and the screen for one group, with links to its own pages and its species.
- `Shared/`: the building blocks of the reading pages. `ContentBlocks` renders any Markdown page, so new content needs no new view. Change the layout here, once. `readableWidth` keeps lines short on an iPad.

## Error handling

The loader stops at the first unreadable file and names it. The app then shows an error screen instead of a partial list. Tests should catch this before release.

## Known gaps

- No UI tests.
- The map shows about half the world at a time on an iPhone, which is as far as MapKit zooms out. See decision 6.
- Place names at the edge of the map can be slightly cut off.
- Only part of Markdown is supported. Anything else, such as a table, shows as plain text. See the [content guide](03-content-guide.md#markdown).
