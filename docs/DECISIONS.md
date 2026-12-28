# Decision log

All entries were proposed with the initial structure on 2026-12-28 and are open to change.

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
