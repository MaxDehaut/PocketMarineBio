# iScuba Species

An iPhone app for scuba divers interested in marine biology. Choose a continent, a region and a specific place on a map to see the species found there, pick from all species, or explore the taxonomy, then swipe through short pages on its biology, behaviour, habitat and more. All places and species work offline; only the map background needs a connection.

**Status:** early prototype, with two regions, one specific place and two draft species (common octopus and day octopus). It runs in the iPhone simulator and has not been tried on a device.

## Prerequisites

- Xcode 16 or later
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`

## Start

```bash
./start.sh
```

This generates `PocketMarineBio.xcodeproj` and opens it. Choose an iPhone simulator and run. The project file is not committed: change `project.yml` instead.

## Test

```bash
./start.sh --test
```

Checks the content loader and every species folder. It needs only the Xcode command line tools.

## Layout

| Path | Contents |
|---|---|
| `App/` | SwiftUI app: welcome screen, place maps, species list, species and classification pages |
| `Packages/SpeciesKit/` | Content model, loader and tests, with the content in `Sources/SpeciesKit/Resources`: folders that follow the taxonomy down to each species, plus shared lists of places, taxa and species |
| `scripts/make-icon.swift` | Draws the app icon. After editing, run `swift scripts/make-icon.swift` |
| `docs/` | Scope, architecture, content guide, roadmap, decisions |
| `project.yml` | Xcode project definition |

## Documentation

- [Purpose and scope](docs/01-purpose-and-scope.md)
- [Architecture](docs/02-architecture.md)
- [Content guide](docs/03-content-guide.md): how to add a species or place
- [Roadmap and open questions](docs/04-roadmap.md)
- [Decision log](docs/DECISIONS.md)

## Author

[Max Dehaut](https://github.com/maxdehaut). Released under the [MIT License](LICENSE).
