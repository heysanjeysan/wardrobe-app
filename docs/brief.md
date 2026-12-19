# Brief

## Summary

A personal wardrobe app for iPhone, shared only with friends and family. No user accounts, no backend: everything stays on-device.

## Environment

- Developed on iPad in **Swift Playgrounds** (App project). Code is copied manually from this GitHub repo.
- All code must compile and run in Swift Playgrounds: no Xcode-only features, no third-party packages unless Playgrounds supports them.
- No capabilities that need the paid Apple Developer Program (no CloudKit yet). TestFlight distribution comes later; until then testing happens inside Playgrounds.

## Tech constraints

- SwiftUI, SwiftData for persistence, iOS 26 minimum, iPhone-first, Swift 6.
- Apple HIG: native navigation (TabView, NavigationStack, sheets), SF Symbols, Dynamic Type, dark mode, accessibility.
- Liquid Glass for bars and floating controls (`glassEffect`, `GlassEffectContainer`). No glass on content.
- On-device only: Vision for subject cutout and text recognition, dominant-colour extraction for colour suggestions.
- Photos stored as files in the app container, referenced from SwiftData.

## Repo workflow

- The GitHub repo is the source of truth.
- Mirror the Swift Playgrounds file layout exactly (`/App`, `/Models`, `/Views`, `/Services`) so any file copies 1:1.
- Docs live in `/docs`: `brief.md` (this spec), `decisions.md`, `plan.md`, `CHANGELOG.md`.
- One pull request per feature or step, with a short title. The PR description lists every file to create, replace or delete in Playgrounds, and how to test it.
- Files stay small and self-contained so copy-paste is practical. Code is never split across partial snippets.
- Playgrounds compile errors are fixed in the same PR.

## Stages

Discuss > Design > Plan > Build > Test > Review > Deploy. No skipping ahead. Each stage ends with a summary of decisions, logged in `decisions.md`, and a confirmation. Build in small, runnable increments. Challenge ideas when there is a simpler or more Apple-native way.

## Features

### Phase 1: Wardrobe + Backup

- Add an item from the photo library or the in-app camera. The camera has flash (auto/on/off), front/back switching, tap to focus and zoom. A setting controls whether in-app photos also save to the Photos library.
- Automatic background cutout, keeping both the cutout and the original.
- Tags: type, brand, size, occasion, colour (app suggests it), price, purchase date, notes.
- Wear tracking: a manual "Worn today" button plus automatic counts from logged outfits. Frequency category, cost per wear, and a "Not worn in 6 months" filter.
- Archive/donate status. Search and filtering across all tags.
- Backup: export all data and images as one file to Files/iCloud Drive, and import to restore. Show a "Last backed up" date and a reminder.

### Phase 2: Outfit log

- Import an outfit photo. It's dated and titled (e.g. "Jehan's birthday party").
- Tap points on the photo to link wardrobe items. Create a new item inline if it's missing.
- An outfit gallery with favourites. Each item's page shows the outfits it was worn in.

### Phase 3: Flat lay

- A canvas to drag in cutouts from the wardrobe and the Trial Room. Resize, rotate, stack, bring forward/send backward.
- Save flat lays. Swipeable variants within one flat lay, with "Save variant as new outfit".

### Phase 4: Trial Room

- Wishlist items from screenshots plus a product URL, with the same tagging.
- A "Copy for sale tracking" button that builds a ready-to-paste prompt (items, URLs, target prices) for Meta's Muse AI.

### Phase 5: Care labels

- Scan a care label and pull its text with Vision OCR. Store the structured info, not the photo. Add a care-symbol picker prefilled where possible.
