# Content guide

## Add a species

1. Create `Packages/SpeciesKit/Sources/SpeciesKit/Resources/Species/<id>.json`. The id is the scientific name in lowercase with hyphens, such as `octopus-vulgaris`.
2. Copy the structure of [`octopus-vulgaris.json`](../Packages/SpeciesKit/Sources/SpeciesKit/Resources/Species/octopus-vulgaris.json).
3. List in `regions` the id of every region where a source places the species.
4. Run `./start.sh --test`.

No Swift changes are needed.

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

Each species has a sheet in `docs/reviews/` that links every claim to its source and lists points to settle. See the [common octopus sheet](reviews/octopus-vulgaris.md).
