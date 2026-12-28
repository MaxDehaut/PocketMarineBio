#!/usr/bin/env bash
# Generates the Xcode project and opens it. Use --test to run the content tests only.
set -euo pipefail
cd "$(dirname "$0")"

fail() { echo "Error: $1" >&2; exit 1; }

if [[ "${1:-}" == "--test" ]]; then
  command -v swift >/dev/null || fail "swift not found. Run: xcode-select --install"
  exec swift test --package-path Packages/SpeciesKit
fi

[[ $# -eq 0 ]] || fail "unknown option '$1'. Usage: ./start.sh [--test]"
xcodebuild -version >/dev/null 2>&1 \
  || fail "Xcode 16+ is required. Install it, then run: sudo xcode-select -s /Applications/Xcode.app"
command -v xcodegen >/dev/null || fail "XcodeGen not found. Run: brew install xcodegen"

xcodegen generate
open PocketMarineBio.xcodeproj
