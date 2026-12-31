# Content guide

## Add a species

1. In `Packages/SpeciesKit/Sources/SpeciesKit/Resources/Taxonomy/`, create a folder inside the folder of its genus. If the genus is missing, see "Add a taxon". Name the folder after the scientific name, in lowercase with hyphens, such as `octopus-vulgaris`.
2. Copy the structure of [`octopus-vulgaris/`](../Packages/SpeciesKit/Sources/SpeciesKit/Resources/Taxonomy/animalia/mollusca/cephalopoda/coleoidea/octopodiformes/octopoda/octopodidae/octopus/octopus-vulgaris): one Markdown file per page, and an `images` folder.
3. Add an entry to [`species.json`](../Packages/SpeciesKit/Sources/SpeciesKit/Resources/species.json), which lists every species. List in `places` where sources record the species. See "Tag a species with places".
4. Set `classification.genus` to the id of its genus in `Taxa.json`.
5. Run `./start.sh --test`.

No Swift changes are needed. The species also appears in the taxonomy tree, in its place, and on the page of every group it belongs to.

### species.json

One file, next to `Taxa.json`, with one entry per species:

| Field | Contents |
|---|---|
| `id` | The name of the species folder |
| `commonName`, `scientificName`, `summary` | Shown in the species list |
| `reviewStatus` | `draft` or `reviewed`. Not shown in the app |
| `places` | Ids of regions and specific places from `Places.json` |
| `endemicTo` | Optional. The id of the only place where the species is found |
| `classification` | The genus id, and the Markdown file with facts about the species itself, such as the meaning of its name |
| `pages` | The title and file of each page, in display order |
| `images` | The file and credit of each image. The credit is not shown in the app |

File paths are relative to the species folder. Every file in the folder must be linked here, and every folder must have an entry.

### Markdown

Pages support this subset. The page title comes from `species.json`, so do not repeat it in the file.

| Write | For |
|---|---|
| `- **Label:** value` | A fact. Every item in the list must follow this pattern |
| `- item` | An ordinary list |
| `## Heading` | A heading within the page |
| `![Description](images/file.png)` | An image, on a line of its own. VoiceOver reads the description. List the image in `species.json` too |
| `*italics*`, `**bold**`, `[text](url)` | Styles within the text. Put scientific names in italics |

Separate paragraphs with an empty line. Images should be at least 1,000 pixels on the long side, with a known licence.

## Add a taxon

`Packages/SpeciesKit/Sources/SpeciesKit/Resources/Taxa.json` holds every group once, from kingdom to genus. Each entry names its `parent`, so a new species only needs the groups that are not there yet. For a cuttlefish, that means everything below `coleoidea`.

- Put a fact at the highest group it is true for. "Three hearts" belongs to the cephalopods, not to each species.
- Leave `paragraphs` and `facts` empty if the summary says enough. The app then shows no separate page.
- Folders follow the same path: one per group from the kingdom down, named after its `id`. If you change a `parent` or an `id`, move or rename the folder too, and update the picture paths in `Taxa.json`.
- To add a picture, put the file in an `images` folder inside the group's folder and fill in `illustration` with its path from `Resources`, a description for VoiceOver and a credit. Use at least 1,000 pixels on the long side, and only artwork whose licence is known.
- Facts about the species itself, such as the meaning of its name, go in its `classification.md`.

## Add a place

`Packages/SpeciesKit/Sources/SpeciesKit/Resources/Places.json` holds every place once, on three levels:

| `level` | Example | `parent` |
|---|---|---|
| `continent` | Asia | None |
| `region` | North Sulawesi | A continent |
| `site` | Lembeh Strait | A region |

- `latitude` and `longitude` set the pin, and the centre of the place's own map. `span` is how many degrees that map shows. Every place must fall within the map of its parent.
- A sea that touches several continents goes under one: the Mediterranean is under Europe.

## Tag a species with places

- List the regions where a source records the species, and any specific place a source names. Do not list continents. A species in a specific place also appears in its region and continent.
- Set `endemicTo` only if a source says the species is found nowhere else. Being recorded in one place is not enough. It can name a specific place, a region or a continent, and every place in `places` must be inside it.
- Add each tag, and any endemic claim, to the review sheet with its source.
- Close relatives are often confused between regions: the common octopus is not tagged in North Sulawesi, where the day octopus is the species divers report.

## Topics

Use these pages, in this order, so that species stay comparable. Only `overview.md` is required, and it comes first: leave out a topic rather than pad it.

| File | Title | Covers |
|---|---|---|
| `overview.md` | Overview | What it is, with key figures |
| `identification.md` | Identification | How to recognise it, and similar species |
| `biology.md` | Biology | Anatomy, physiology, reproduction |
| `behaviour.md` | Behaviour | Feeding, defence, social life |
| `habitat.md` | Habitat | Where it lives, range and depth |
| `encounters.md` | Diver encounters | Where to look, and how to observe it without disturbing it |
| `conservation.md` | Conservation | Status and threats |

A species can have an extra page: add the file and link it in `species.json`.

## Writing rules

- UK English, metric units, short paragraphs.
- Every claim must be supported by a source listed in its review sheet, in `docs/reviews/`. If sources disagree, give a range or leave the figure out.
- New content starts as `"reviewStatus": "draft"`. Change it to `reviewed` only after someone has checked each claim against the sources.

## Reviews

Each species, and the shared taxa, has a sheet in `docs/reviews/` that links every claim to its source and lists points to settle. See the [common octopus](reviews/octopus-vulgaris.md), [day octopus](reviews/octopus-cyanea.md) and [taxa](reviews/taxa.md) sheets.
