# Decisions log

Newest stage at the bottom. Each entry records what was decided, why, and when it was confirmed.

## Setup (2026-12-19)

- Repo mirrors the Playgrounds App project: `App/`, `Models/`, `Views/`, `Services/`, plus `docs/`.
- `Package.swift` stays out of the repo. Playgrounds manages it; capabilities are set in App Settings.
- Toolchain: Swift Playgrounds 4.7 or later (first version with Swift 6 and the iOS 26 SDK).

## Discuss (confirmed by Jehan 2026-12-19)

**Environment**
- Jehan's setup: iPad Pro 11-inch (M4), iPadOS 26.6.2, Swift Playgrounds 4.7. iOS 26 APIs (Liquid Glass, current SwiftData and Vision) are available today.
- Testing happens on iPad until TestFlight, so layouts stay adaptive and get checked in a narrow, iPhone-sized width.

**Camera**
- Use the system camera (`UIImagePickerController` wrapped for SwiftUI) instead of a custom AVFoundation camera. It already has flash, front/back, tap to focus and zoom, and users know it. The "Also save to Photos" setting still applies.
- A custom camera stays possible later if something is missing.

**Wear tracking**
- A wear is one item on one calendar day. Each item stores a set of worn days, not a running counter.
- "Worn today" adds today. A logged outfit adds the outfit's event date (taken from the photo, editable), not the day it was imported.
- The same item on the same day counts once, whether it comes from the button, an outfit, or both. Five outfit photos from five different days count as five wears.
- Removing an outfit or undoing "Worn today" removes that day only if nothing else still claims it.
- Frequency category, from wears in the last 12 months (a year window so seasonal clothes aren't punished off-season):
  - **Favourite**: 24 or more (about twice a month)
  - **Regular**: 6 to 23
  - **Occasional**: 1 to 5
  - **Unworn**: 0
- Cost per wear = price ÷ total wears ever. With no wears, cost per wear shows the full price.
- "Not worn in 6 months" = last worn date more than 6 months ago, or never worn and added more than 6 months ago.

**Playgrounds risks accepted**
- Permissions text (camera, Photos) is added by hand in App Settings > Capabilities; each PR that needs one says so.
- Backup uses Apple Archive (`.aar`, built in) or a folder export, not zip, because iOS has no public unzip API. To be settled in Design.
- SwiftData schema is versioned from the first model.
- No unit-test target: each PR ships a manual test script, and logic lives in `Services/`.
- Every file and type name is unique (Playgrounds folders don't namespace).

## Design, Phase 1 (confirmed by Jehan 2026-12-19)

Full detail in `design.md`.

- Tabs: Wardrobe and Search (`role: .search`) in Phase 1. Outfits, Studio and Trial Room are added as their phases ship. Settings is a sheet from a gear button in the Wardrobe toolbar.
- Wardrobe: adaptive grid of cutouts on plain cards, toolbar filter, sort and `+` (Take Photo, Choose from Library). Archived and donated items are hidden unless filtered for.
- Add item: photo first, cutout runs in the background while the tag form is open. Only type is required.
- Item page: Cutout / Original toggle with **cutout as the default**. Stats row (wears, cost per wear, frequency, last worn). Floating Liquid Glass "Worn today" button; a second tap the same day undoes it.
- Tags: type, occasion and colour come from starter lists; colour is a fixed palette of about 16 named colours, and the suggestion picks the nearest.
- Images stored as files: original JPEG (max 2048 px) and cutout PNG, referenced by file name from SwiftData.
- Backup: one Apple Archive (`.aar`) with `data.json` and `Images/`, via `fileExporter` / `fileImporter`. Restore replaces everything after a confirmation. Reminder banner after 14 days without a backup; no notifications.
- Glass only on bars and floating controls, never on content.
