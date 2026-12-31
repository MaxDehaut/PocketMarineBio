# Decision log

Entries date from 2026-12-28 and are open to change. Max asked for the region map and the species folders; the other choices are proposals.

## 1. Native SwiftUI, iOS 17 or later

**Extended by decision 22**, which adds the iPad.

**Why:** the app is iPhone only, and SwiftUI covers lists and paging without dependencies.
**Trade-off:** no Android version without a rewrite, and older iPhones are excluded.

## 2. Content as bundled JSON, one file per species

**Replaced by decision 12**, except that content is still bundled with the app.

**Why:** works offline, needs no backend, and a species can be added without touching Swift.
**Trade-off:** new content needs an app update, and JSON is less pleasant than Markdown for long text.

## 3. A fixed list of topics

**Replaced by decision 12.** The topics are now a convention in the content guide.

**Why:** species stay consistent and comparable, and one view renders every page.
**Trade-off:** a new topic needs a small code change.

## 4. Content and model in a separate Swift package

**Why:** content can be tested from the command line, without Xcode or a simulator.
**Trade-off:** one more module than a small app strictly needs.

## 5. Xcode project generated with XcodeGen

**Why:** `project.yml` is short and readable, and avoids merge conflicts in the project file.
**Trade-off:** contributors must install XcodeGen, and settings changed in Xcode are lost when the project is regenerated.

## 6. Region map with MapKit, plus a list

**Extended by decision 21**, which adds a map for each continent, region and place.

**Why:** MapKit needs no artwork or dependency. The list keeps regions reachable offline.
**Trade-off:** the map background needs a connection, and MapKit does not zoom out to the whole world at iPhone width. A globe style did not appear in the simulator, so it could not be checked.
**Alternative:** bundle our own world map. It would show the whole world and work offline, but needs map data and more code.

## 7. Region tags stored with each species

**Extended by decision 21.** The tags are now called `places`.

**Why:** a species and its regions are written and reviewed together, and tests reject unknown regions.
**Trade-off:** seeing every species in a region means searching the files, or using the app.

## 8. Welcome screen drawn in code, shown at each launch

**Why:** it works offline, fits any screen size, and needs no image licences.
**Trade-off:** a photo or illustration would look richer, and regular users need one extra tap. It is also the way to switch between browsing by region and by species, so skipping it would need another way to switch.

## 9. Taxonomy stored once and shared by all species

**Why:** most classification content applies to whole groups. Each group is written and corrected in one place, and a new species gets its classification page by naming its genus.
**Trade-off:** adding a species from a new group means adding its missing taxa first, and an error in a shared group shows up in every species below it.
**Alternative:** a classification topic written in each species file. Simpler for one species, but the text would be copied into every cephalopod.

## 10. App icon drawn by a script

**Why:** the icon can be changed and regenerated without a design tool, and there is no artwork licence to manage. It uses the welcome screen's colours.
**Trade-off:** fine for a simple shape, but slower than a design tool for detailed artwork. There are no custom dark or tinted versions yet.

## 11. Pictures bundled with the content, one per taxon

**Why:** the picture, its description and its credit sit next to the text they illustrate, and tests catch a missing file. Every species in a group shares the picture.
**Trade-off:** each image makes the app slightly larger, and images are not resized for each screen density as they would be in an asset catalogue.

## 12. One folder per species, with Markdown pages

**Why:** long text is easier to write and review in Markdown than in JSON, and everything about a species sits in one place. `species.json` holds the details, page order and links, so a page can be added without touching Swift.
**Trade-off:** more files per species, and page titles and order are no longer enforced by the code. Tests check that every file is linked and that the overview comes first.
**Parser:** a small one of our own, for the few block types the app needs. It adds no dependency, but does not cover all of Markdown.
**Taxa stay in JSON:** their texts are short and shared by many species. The Octopoda group borrows its picture from the common octopus folder, to avoid a second copy, so moving that file means updating `Taxa.json`.

## 13. No sources page for species

**Extended by decision 15**, which removes sources from the content files too.

**Why:** Max asked to remove it. Sources stay in `species.json`, where the tests still require them, and in the review sheets.
**Trade-off:** readers no longer see the sources, the draft notice or the picture credits of a species. The group pages, such as Cephalopoda, still show theirs. A picture whose licence requires a visible credit would need a new place for it.

## 14. One species.json for all species

**Moved by decision 18** to `Resources`, next to `Taxa.json`.

**Why:** Max asked to move it from the species folder to `Resources/Species`. As a list, it covers every species, and the whole catalogue can be read in one place.
**Trade-off:** a species is no longer self-contained: adding one means a folder and an entry in the shared file, which grows with each species and can cause merge conflicts. Tests catch a folder without an entry, and the reverse.

## 15. Sources kept only in the review sheets

**Why:** Max removed them from `species.json` and `Taxa.json`. The app no longer shows them for species, and the review sheets already link each claim to its source.
**Trade-off:** tests can no longer check that content has a source, so this now depends on the review. The group pages keep their draft notice and picture credit, without a list of sources.

## 16. Day octopus, not common octopus, for North Sulawesi

**Why:** recent genetic work limits *Octopus vulgaris* to the Mediterranean and north-east Atlantic, and no source checked records it in North Sulawesi. Dive operators there list *Octopus cyanea*. Max chose it over tagging the common octopus.
**Trade-off:** divers who know every octopus as "common octopus" will not find that name in this region.

## 17. Taxonomy tree worked out from the content

**Why:** Max asked for an interactive taxonomy, opened from the welcome screen, that grows with each new species. The tree is built from `Taxa.json` and `species.json` each time it is shown, so there is no second list to maintain. A test checks that every species is in it once.
**Behaviour:** opening a group also opens the groups below it until the tree branches, so steps with only one choice cost no extra taps. Groups without a species are hidden.
**Trade-off:** a species from a new group still needs its missing groups in `Taxa.json` first. With only octopuses, the tree is a single line down to the genus; it starts to branch with the first species from another group.

## 18. Resource folders follow the taxonomy

**Why:** Max asked for it. Related species sit together, and the picture of a group sits in that group's folder. `Taxa.json` and `species.json` stay as central lists, now next to each other.
**Trade-off:** the hierarchy exists twice, in `Taxa.json` and in the folders. Reclassifying a group means moving its folder and updating picture paths as well as its `parent`. Tests fail if the two differ. Paths are also long.
**Alternative:** a details file in every folder, with the hierarchy read from the folders. Nothing would be stored twice, but it would undo decision 14 and there would be no single list to read.
**Shared picture:** the Octopoda group still borrows its picture from the common octopus folder (decision 12).

## 19. Shown as iScuba Species, still PocketMarineBio in the code

**Why:** Max renamed the app. Only the name people see changed: the welcome screen, the name under the icon and the README.
**Trade-off:** the repository, Xcode project, target and bundle identifier keep the old name, so the two differ. Changing the bundle identifier is easiest before the first release, because the App Store treats a new one as a different app.

## 20. Six kingdoms

**Why:** Max asked for the five other kingdoms next to Animalia. That matches the six-kingdom system: Animalia, Plantae, Fungi, Protista, Archaea and Bacteria.
**Trade-off:** the system is simple and familiar, but dated. Protista is not a natural group, and seaweeds are split between kingdoms differently by different sources. See the [taxa review sheet](reviews/taxa.md).
**Behaviour:** the tree still hides groups without a species (decision 17), so the new kingdoms appear with their first species.

## 21. Places in three levels, with endemic species marked

**Why:** Max asked to choose a continent, then a region, then a specific place, and to pin endemic species. `Places.json` replaces the flat list of regions, with parent links like those in `Taxa.json`.
**One continent per region:** Max chose a strict tree. It is simple to browse and check, but a sea on several continents is listed under one, such as the Mediterranean under Europe.
**Endemic is stated, not worked out:** `endemicTo` is a separate field that needs a source. The app covers few places, so a species recorded in only one of them is often not endemic.
**Wider area:** a specific place also lists species recorded only for its region, in a separate section, so that it does not claim more than the source.
**Trade-off:** every species takes up to two more taps to reach by place, which pays off only once there are more places.

## 22. One app for iPhone and iPad

**Why:** Max wants to run it on both. The same screens are used: on an iPad, text and buttons have a maximum width and maps a fixed height, and the app rotates.
**Trade-off:** simple to maintain, but it does not use the extra space, for example with a sidebar.
**Signing team kept out of the repository:** each developer sets it in `Config/Local.xcconfig`, so the project works for anyone. It is one more setup step.

## 23. Genus taken from the scientific name

**Why:** Max asked to remove `classification` from `species.json`. It repeated what is known elsewhere: the genus is the first word of the scientific name, and the file always had the same name.
**Trade-off:** a species must use the genus name exactly as in `Taxa.json`. `classification.md` is now optional, so the tests no longer notice if it is missing.

## 24. Day octopus removed

**Why:** Max asked to remove *Octopus cyanea* from the app. This replaces decision 16. The greater blue-ringed octopus is now the only species tagged in North Sulawesi and Lembeh Strait.
**Trade-off:** its pages and review sheet remain only in the git history, up to commit `46c3ef5`.

## 25. One page for the greater blue-ringed octopus

**Why:** Max chose one long overview with a heading per topic, instead of seven pages.
**Trade-off:** everything is in one place, but it is harder to compare with the common octopus, which has a page per topic. First aid is further down a long page, so the risk is also stated at the top.

## 26. Groups can have their own pages

**Why:** Max asked for pages about the genus *Octopus*, such as its intelligence and how to tell a male from a female. Any group can have them, so that a topic is written once, at the level it applies to.
**Trade-off:** they open from the group's screen and from the end of each species' overview, so they are less visible than a species' own pages. The overview shows the pages of every group above the species, so it would become crowded if many groups had pages.

## 27. No pictures in the taxonomy tree

**Why:** Max asked to remove them. Only some groups have a picture, so the rows were uneven. The pictures stay on each group's own screen and on the classification page of each species.
**Trade-off:** the tree is calmer and easier to scan, but gives no visual hint of what a group looks like.

## 28. Pages of a group stay behind its info button

**Why:** Max tried having them in the taxonomy tree, under their group, and preferred to open them from the info button. The tree then shows only groups and species.
**Trade-off:** the pages take one more tap and are less visible, as noted in decision 26.

## 29. Pictures of pages named only in the Markdown

**Why:** Max asked to remove the image lists, first from `Taxa.json`, then from `species.json`. They repeated what the Markdown already says. A group's own `illustration` stays in `Taxa.json`, because no Markdown file names it.
**Trade-off:** the credit of these pictures is no longer in the data, only in the review sheets, and no test checks that it is recorded. It was not shown in the app. Tests still fail if a picture is missing, unused or has no description.

## 30. Octopus pages moved to the family

**Why:** Max moved Intelligence and Male or female? from the genus *Octopus* to the family Octopodidae. They now also open from the greater blue-ringed octopus.
**Trade-off:** more species share the pages, but most findings come from a few *Octopus* species, so the text has to name them and be more cautious.

## 31. Taxa.json renamed to Taxonomy.json

**Why:** Max asked for it. The file now has the same name as the `Taxonomy` folder, whose structure it describes. Earlier decisions keep the old name.
**Trade-off:** the file and the folder now differ only by the extension, so documents must say which one they mean.

## 32. Octopus pages moved to the order

**Why:** Max moved Intelligence and Male or female? again, from the family Octopodidae to the order Octopoda. This replaces decision 30. Intelligence covers more than one family, so it fits better here.
**Trade-off:** the order also includes open-water and deep-sea octopuses, for which the main advice in Male or female? does not hold. The page now says which octopuses it is about.

## 33. No "Open all" button in the taxonomy tree

**Why:** Max asked to remove it, along with its "Close all" state. The tree is explored one group at a time.
**Trade-off:** the screen is simpler, but seeing every species at once takes more taps. The species list still shows them all.
