# Crossword Pen

A cozy native SwiftUI iPad crossword app built for Apple Pencil handwriting.

## Overview

Crossword Pen is an iPad-first crossword experience with a calm paper-like interface, responsive portrait and landscape layouts, and direct handwriting input inside the puzzle grid.

## Figma UI

The current Figma UI previews live in `docs/images`.

### Landscape

![Landscape Figma UI](docs/images/landscape.png)

### Portrait

![Portrait Figma UI](docs/images/portrait.png)

## What Is Included

- Responsive crossword layout for landscape and portrait iPad use.
- Generated puzzle sizes: `5 x 5`, `10 x 10`, `15 x 15`, and `20 x 20`.
- New puzzle setup popup with size and difficulty choices.
- Apple Pencil writing directly inside each crossword square with PencilKit.
- ML Kit Digital Ink Recognition for turning handwriting into answer letters.
- Across/Down tabs, current clue display, and previous/next clue navigation.
- Gear menu for puzzle actions such as check, restart, new puzzle, and show answers.
- Completion popup for starting another configured puzzle.

## Project Structure

- `crosswordapp/`: SwiftUI app source, puzzle generation, seed puzzle data, and asset catalog.
- `docs/figma/`: Figma-ready UI SVG frames for portrait and landscape.
- `docs/images/`: PNG UI previews used in the README.
- `scripts/`: Developer helper scripts.
- `crosswordapp.xcworkspace`: Xcode workspace with CocoaPods dependencies.

## Crossword Data

The puzzle word list and seed puzzles come from the
[`tenmyouji/crossword-data`](https://github.com/tenmyouji/crossword-data)
repository. `CrosswordDataStore` fetches them at launch and caches them on
device, so publishing new data there updates the app without a rebuild. The
copies in `crosswordapp/` (`crossword_entries.json`,
`crossword_seed_puzzles.json`) are the offline fallback used before the first
download.

Refresh the bundled fallback to match the latest published data with:

```sh
scripts/sync-crossword-data.sh                     # from the raw GitHub URLs
scripts/sync-crossword-data.sh ../crossword-data   # from a local checkout
```

The script validates each file and leaves the existing copy untouched if a
source is unreachable or invalid.

## Open In Xcode

Open `crosswordapp.xcworkspace` in Xcode, choose an iPad simulator or iPad device, and press Run.

If the workspace or ML Kit dependency is missing, install the pods first:

```sh
pod install
```

## Build From Command Line

```sh
xcodebuild -workspace crosswordapp.xcworkspace -scheme crosswordapp -sdk iphonesimulator -derivedDataPath /Users/leiva/crosswordpenapp/DerivedData CODE_SIGNING_ALLOWED=NO build
```

## Notes

- The app is configured as iPad-only with iOS 17.0 as the deployment target.
- CocoaPods provides `GoogleMLKit/DigitalInkRecognition`.
- Bundle identifier: `com.example.leivacrossword`.
