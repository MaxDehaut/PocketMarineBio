# Pocket Marine Bio

An iPhone app for scuba divers interested in marine biology. Pick a species and swipe through short pages on its biology, behaviour, habitat and more. All content is bundled, so it works offline.

**Status:** initial structure, with one draft species (common octopus). The app has not yet been built in Xcode or run on a simulator.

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

Checks the content loader and every species file. It needs only the Xcode command line tools.

## Layout

| Path | Contents |
|---|---|
| `App/` | SwiftUI app: species list, topic pages, sources page |
| `Packages/SpeciesKit/` | Content model, loader, species JSON files and tests |
| `docs/` | Scope, architecture, content guide, roadmap, decisions |
| `project.yml` | Xcode project definition |

## Documentation

- [Purpose and scope](docs/01-purpose-and-scope.md)
- [Architecture](docs/02-architecture.md)
- [Content guide](docs/03-content-guide.md): how to add a species
- [Roadmap and open questions](docs/04-roadmap.md)
- [Decision log](docs/DECISIONS.md)

## Author

[Max Dehaut](https://github.com/maxdehaut). Released under the [MIT License](LICENSE).
