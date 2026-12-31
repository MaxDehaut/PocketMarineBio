# iScuba Species

An iPhone and iPad app for scuba divers interested in marine biology. Choose a continent, a region and a specific place on a map to see the species found there, pick from all species, or explore the taxonomy, then swipe through short pages on its biology, behaviour, habitat and more. All places and species work offline; only the map background needs a connection.

**Status:** early prototype, with two regions, two specific places and four draft species (common octopus, greater blue-ringed octopus, Anna's chromodoris and flamboyant cuttlefish). It runs in the iPhone and iPad simulators, and opens on an iPhone 16 Pro Max and an iPad Air. It has not been tested offline on a device.

## Prerequisites

- Xcode 16 or later
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`

## Start

```bash
./start.sh
```

This generates `PocketMarineBio.xcodeproj` and opens it. Choose an iPhone or iPad simulator and run. The project file is not committed: change `project.yml` instead.

## Run on your own iPhone or iPad

1. In Xcode, sign in with your Apple Account under Settings > Accounts.
2. Create `Config/Local.xcconfig` with your team, then run `./start.sh`. The file is not committed.

   ```
   DEVELOPMENT_TEAM = <team id>
   ```

3. On the device, turn on Developer Mode under Settings > Privacy & Security. It restarts.
4. Connect the device, choose it in Xcode and run.
5. If iOS says the developer is not trusted, trust it on the device under Settings > General > VPN & Device Management.

With a free Apple team, the app stops opening after 7 days. Run it again from Xcode to renew it.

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
| `project.yml`, `Config/` | Xcode project definition, and the signing team |

## Documentation

- [Purpose and scope](docs/01-purpose-and-scope.md)
- [Architecture](docs/02-architecture.md)
- [Content guide](docs/03-content-guide.md): how to add a species or place
- [Roadmap and open questions](docs/04-roadmap.md)
- [Decision log](docs/DECISIONS.md)

## Author

[Max Dehaut](https://github.com/maxdehaut). Released under the [MIT License](LICENSE).
