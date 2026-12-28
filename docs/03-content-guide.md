# Content guide

## Add a species

1. Create `Packages/SpeciesKit/Sources/SpeciesKit/Resources/Species/<id>.json`. The id is the scientific name in lowercase with hyphens, such as `octopus-vulgaris`.
2. Copy the structure of [`octopus-vulgaris.json`](../Packages/SpeciesKit/Sources/SpeciesKit/Resources/Species/octopus-vulgaris.json).
3. List in `regions` the id of every region where a source places the species.
4. Set `classification.genus` to the id of its genus in `Taxa.json`. If the genus is missing, see "Add a taxon".
5. Run `./start.sh --test`.

No Swift changes are needed.

## Add a taxon

`Packages/SpeciesKit/Sources/SpeciesKit/Resources/Taxa.json` holds every group once, from kingdom to genus. Each entry names its `parent`, so a new species only needs the groups that are not there yet. For a cuttlefish, that means everything below `coleoidea`.

- Put a fact at the highest group it is true for. "Three hearts" belongs to the cephalopods, not to each species.
- Leave `paragraphs` and `facts` empty if the summary says enough. The app then shows no separate page.
- To add a picture, put the file in `Resources/Images` and fill in `illustration` with the file name, a description for VoiceOver and a credit. Use at least 1,000 pixels on the long side, and only artwork whose licence is known.
- Facts about the species itself, such as the meaning of its name, go in `classification.facts` in the species file.

## Add a region

Add an entry to `Packages/SpeciesKit/Sources/SpeciesKit/Resources/Regions.json`, with a unique id, a name, and the latitude and longitude of its pin. A region with no species shows "No species yet".

Tag a species only where a source supports it. Close relatives are often confused between regions: the common octopus is not tagged in North Sulawesi, because no source we checked places it there.

## Topics

Pages must follow this order. Only `overview` is required: leave out a topic rather than pad it.

| Topic | Covers |
|---|---|
| `overview` | What it is, with key figures |
| `identification` | How to recognise it, and similar species |
| `biology` | Anatomy, physiology, reproduction |
| `behaviour` | Feeding, defence, social life |
| `habitat` | Where it lives, range and depth |
| `encounter` | Where to look, and how to observe it without disturbing it |
| `conservation` | Status and threats |

To add a topic, add a case and title to `Topic` in `Species.swift`.

## Writing rules

- UK English, metric units, short paragraphs.
- Every claim must be supported by a listed source. If sources disagree, give a range or leave the figure out.
- New content starts as `"reviewStatus": "draft"`. Change it to `reviewed` only after someone has checked each claim against the sources.

## Reviews

Each species, and the shared taxa, has a sheet in `docs/reviews/` that links every claim to its source and lists points to settle. See the [common octopus](reviews/octopus-vulgaris.md) and [taxa](reviews/taxa.md) sheets.
