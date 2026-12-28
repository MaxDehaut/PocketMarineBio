# Content guide

## Add a species

1. Create `Packages/SpeciesKit/Sources/SpeciesKit/Resources/Species/<id>.json`. The id is the scientific name in lowercase with hyphens, such as `octopus-vulgaris`.
2. Copy the structure of [`octopus-vulgaris.json`](../Packages/SpeciesKit/Sources/SpeciesKit/Resources/Species/octopus-vulgaris.json).
3. Run `./start.sh --test`.

No Swift changes are needed.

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
