# Notes for Claude

- Design doc (source of truth for game rules and decisions): https://claude.ai/artifact/82xcNTTV2pCZdd6nPsw7uh
  Read it with the Claude Docs tools at the start of a session; record new decisions there.
- Project uses Xcode 16 folder-synced groups (`objectVersion = 77`): add files to `Bibdle/` or
  `BibdleTests/` on disk; do not hand-edit `project.pbxproj` to register them.
- Game logic (`GameEngine`, `DailyPuzzle`, `Books`) stays free of UI and storage code and is covered
  by tests in `BibdleTests/`.
- `Books.swift` and `BOOK_NAMES` in `Tools/build_bible_db.py` must list the same 66 books in the same order.
- Never change `DailyPuzzle.seed`, `launchDate` or the shuffle algorithm once released.
- Swift 5 language mode, iOS 17+, no third-party dependencies.
