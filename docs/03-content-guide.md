# Content guide

## Add a species

1. In `Packages/SpeciesKit/Sources/SpeciesKit/Resources/Taxonomy/`, create a folder inside the folder of its genus. If the genus is missing, see "Add a taxon". Name the folder after the scientific name, in lowercase with hyphens, such as `octopus-vulgaris`.
2. Copy the structure of [`octopus-vulgaris/`](../Packages/SpeciesKit/Sources/SpeciesKit/Resources/Taxonomy/animalia/mollusca/cephalopoda/coleoidea/octopodiformes/octopoda/octopodidae/octopus/octopus-vulgaris): one Markdown file per page, and an `images` folder.
3. Add an entry to [`species.json`](../Packages/SpeciesKit/Sources/SpeciesKit/Resources/species.json), which lists every species. List in `places` where sources record the species. See "Tag a species with places".
4. Check that its genus is in `Taxonomy.json`. The first word of `scientificName` places the species there, so it must match the `name` of the genus.
5. Run `./start.sh --test`.

No Swift changes are needed. The species also appears in the taxonomy tree, in its place, and on the page of every group it belongs to.

### species.json

One file, next to `Taxonomy.json`, with one entry per species:

| Field | Contents |
|---|---|
| `id` | The name of the species folder |
| `commonName`, `scientificName`, `summary` | Shown in the species list |
| `reviewStatus` | `draft` or `reviewed`. Not shown in the app |
| `places` | Ids of regions and specific places from `Places.json` |
| `endemicTo` | Optional. The id of the only place where the species is found |
| `pages` | The title and file of each page, in display order |

File paths are relative to the species folder. Every page in the folder except `classification.md` must be linked here, and every folder must have an entry. Images are named only in the Markdown: record who made them in the review sheet.

### Markdown

Pages support this subset. The page title comes from `species.json`, so do not repeat it in the file.

| Write | For |
|---|---|
| `- **Label:** value` | A fact. Every item in the list must follow this pattern |
| `- item` | An ordinary list |
| `## Heading` | A heading within the page |
| `![Description](images/file.png)` | An image, on a line of its own. VoiceOver reads the description. |
| `*italics*`, `**bold**`, `[text](url)` | Styles within the text. Put scientific names in italics |

Separate paragraphs with an empty line. Images should be at least 1,000 pixels on the long side, with a known licence.

## Add a taxon

`Packages/SpeciesKit/Sources/SpeciesKit/Resources/Taxonomy.json` holds every group once, from kingdom to genus. Each entry names its `parent`, so a new species only needs the groups that are not there yet. For a squid, that means everything below `decapodiformes`.

- Put a fact at the highest group it is true for. "Three hearts" belongs to the cephalopods, not to each species.
- Leave `paragraphs` and `facts` empty if the summary says enough. The app then shows no separate page.
- Folders follow the same path: one per group from the kingdom down, named after its `id`. If you change a `parent` or an `id`, move or rename the folder too, and update the picture paths in `Taxonomy.json`.
- To add a picture, put the file in an `images` folder inside the group's folder and fill in `illustration` with its path from `Resources`, a description for VoiceOver and a credit. Use at least 1,000 pixels on the long side, and only artwork whose licence is known.
- Facts about the species itself, such as the meaning of its name, go in its `classification.md`. The file is optional, and is not listed in `species.json`.

### Pages about a group

A group can have its own pages, such as "Intelligence" for the family Octopodidae. They open from the group's screen (the info button in the taxonomy tree), and from the overview of every species in the group. The links appear by themselves.

1. Put the Markdown file in the group's folder, such as `octopodidae/intelligence.md`. End it with a `## References` section.
2. List it under `pages` in the group's entry in `Taxonomy.json`, with a `title` and `file`, in display order.
3. Put any picture it uses in an `images` folder next to it. The Markdown is the only place that names it, so record who made it in the review sheet.
4. Name the species each finding comes from, if it was not tested across the group.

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
- Close relatives are often confused between regions: the common octopus is not tagged in North Sulawesi, because no source checked records it there.

## Topics

Use these pages, in this order, so that species stay comparable. Only `overview.md` is required, and it comes first: leave out a topic rather than pad it.

| File | Title | Covers |
|---|---|---|
| `overview.md` | Overview | What it is, with key figures. Ends with "References" |
| `identification.md` | Identification | How to recognise it, and similar species |
| `biology.md` | Biology | Anatomy, physiology, reproduction |
| `behaviour.md` | Behaviour | Feeding, defence, social life |
| `habitat.md` | Habitat | Where it lives, range and depth |
| `encounters.md` | Diver encounters | Where to look, and how to observe it without disturbing it |
| `conservation.md` | Conservation | Status and threats |

End every `overview.md` with a `## References` section: a list of links, starting with the species in the World Register of Marine Species (WoRMS). Write the space in the name as `%20`:

```markdown
## References

- [World Register of Marine Species](https://www.marinespecies.org/aphia.php?p=taxlist&tName=Octopus%20vulgaris): *Octopus vulgaris*
```

A species can have an extra page: add the file and link it in `species.json`.

## Writing rules

- UK English, metric units, short paragraphs.
- Every claim must be supported by a source listed in its review sheet, in `docs/reviews/`. If sources disagree, give a range or leave the figure out.
- New content starts as `"reviewStatus": "draft"`. Change it to `reviewed` only after someone has checked each claim against the sources.

## Reviews

Each species, and the shared taxa, has a sheet in `docs/reviews/` that links every claim to its source and lists points to settle. See the [common octopus](reviews/octopus-vulgaris.md), [greater blue-ringed octopus](reviews/hapalochlaena-lunulata.md), [Anna's chromodoris](reviews/chromodoris-annae.md), [flamboyant cuttlefish](reviews/ascarosepion-pfefferi.md), [Octopodidae](reviews/octopodidae.md) and [taxa](reviews/taxa.md) sheets.
