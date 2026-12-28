# Decision log

Entries date from 2026-12-28 and are open to change. Max asked for the region map; the other choices are proposals.

## 1. Native SwiftUI, iOS 17 or later

**Why:** the app is iPhone only, and SwiftUI covers lists and paging without dependencies.
**Trade-off:** no Android version without a rewrite, and older iPhones are excluded.

## 2. Content as bundled JSON, one file per species

**Why:** works offline, needs no backend, and a species can be added without touching Swift.
**Trade-off:** new content needs an app update, and JSON is less pleasant than Markdown for long text.

## 3. A fixed list of topics

**Why:** species stay consistent and comparable, and one view renders every page.
**Trade-off:** a new topic needs a small code change.

## 4. Content and model in a separate Swift package

**Why:** content can be tested from the command line, without Xcode or a simulator.
**Trade-off:** one more module than a small app strictly needs.

## 5. Xcode project generated with XcodeGen

**Why:** `project.yml` is short and readable, and avoids merge conflicts in the project file.
**Trade-off:** contributors must install XcodeGen, and settings changed in Xcode are lost when the project is regenerated.

## 6. Region map with MapKit, plus a list

**Why:** MapKit needs no artwork or dependency. The list keeps regions reachable offline.
**Trade-off:** the map background needs a connection, and MapKit does not zoom out to the whole world at iPhone width. A globe style did not appear in the simulator, so it could not be checked.
**Alternative:** bundle our own world map. It would show the whole world and work offline, but needs map data and more code.

## 7. Region tags stored in each species file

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
