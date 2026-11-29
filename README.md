# Bib-dle

A daily Bible-verse guessing game for iOS. Players see one verse and have 6 guesses to name its
book, chapter and verse. Each guess gets feedback on Testament, Genre, Book, Chapter and Verse
(green = correct, red = wrong, with ↑/↓ for book order, chapter and verse).

Design doc: https://claude.ai/artifact/82xcNTTV2pCZdd6nPsw7uh

## Requirements

- Xcode 16 or later (the project uses folder-synced groups: new files dropped into
  `Bibdle/` or `BibdleTests/` are picked up automatically)
- iOS 17+ deployment target, SwiftUI, no third-party dependencies

## Getting started

1. Open `Bibdle.xcodeproj`.
2. Pick an iPhone simulator and press Run. The simulator needs no signing; for a real device,
   choose your team under Signing & Capabilities.
3. Run the tests with Cmd-U (Swift Testing).

## Bible text

The app reads `Bibdle/Data/asv.sqlite`, the full ASV (31,102 verses, 66 books, 1,189 chapters),
built from `Tools/t_asv.csv` (scrollmapper/bible_databases format):

```
python3 Tools/build_bible_db.py Tools/t_asv.csv
```

The script strips the ASV's supplied-word markers (`` `them' `` becomes `them`) and drops empty
placeholder verses (3 John 1:15, whose text is in 1:14). Do not rebuild after release unless the
verse list stays identical: the daily shuffle runs over it.

`Tools/sample_asv.csv` builds a 7-verse sample: `python3 Tools/build_bible_db.py Tools/sample_asv.csv`.

## Layout

| Path | What it holds |
| --- | --- |
| `Bibdle/App` | App entry point |
| `Bibdle/Models` | `Book`, `Books` (the 66 books, genres, autocomplete), `Reference`, feedback types |
| `Bibdle/Data` | `BibleStore` (read-only SQLite), `GameStore` (saves today's game), `asv.sqlite` |
| `Bibdle/Game` | `GameEngine` (scoring), `DailyPuzzle` + `SeededRandom` (verse of the day), `GameViewModel` |
| `Bibdle/Views` | SwiftUI screens |
| `BibdleTests` | Unit tests |
| `Tools` | Bible database build script |

## Rules that must not change after release

`DailyPuzzle.seed`, `DailyPuzzle.launchDate` and the verse list the shuffle runs over decide
everyone's daily verse. Changing any of them changes every player's puzzle.
