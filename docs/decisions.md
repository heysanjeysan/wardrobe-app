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

## Visual design (confirmed by Jehan 2026-12-19)

Mockup: https://claude.ai/artifact/WE1EdVwa3BVSGL2kuqCnqL

- Look: **Atelier**. Warm off-white ground (`#FBFAF8`), deep green accent (`#2F5D50`), large rounded cards (28 pt).
- Every item has its own visible card, tinted from the item's own colour (20% mix into the ground). Very light items (white, cream) use a warm linen card (`#ECE6DC`) so they never blend into the background.
- Type: **New York** (system serif, `.fontDesign(.serif)`) for large titles, item names, outfit names and sheet titles. Everything else (tags, numbers, buttons, body) stays San Francisco. No bundled fonts; Dynamic Type and Bold Text work automatically.
- Liquid Glass: system tab bar (Wardrobe, Outfits later, Search as a separate glass button), glass toolbar buttons, floating glass "Worn today" button that fills with the accent once tapped.
- Dark mode: an Atelier dark variant is designed during Build step 1 (same accent family, dark green-black ground).

## Build step 1 (2026-12-19)

- New Playgrounds App projects default to a lower minimum iOS version than 26. Rather than hand-editing `Package.swift` (which Playgrounds manages), every app type is marked `@available(iOS 26.0, *)` and the app entry point checks `#available(iOS 26.0, *)`. This compiles whatever the project's minimum is.
- Previews wrap their view in `if #available(iOS 26.0, *)` for the same reason.
- Colours live in `Theme` with explicit light and dark values. Navigation titles use New York through `UINavigationBar` appearance; in-view serif text uses `Theme.serif(_:)`.

## Build step 2 (2026-12-19)

- `WardrobeItem` holds every Phase 1 tag from day one (most are filled in from step 3), so schema v1 shouldn't need a migration for Phase 1.
- Type and status are stored as strings (raw values of `ItemType` / `ItemStatus`), so new options never need a migration.
- Original photos are saved as JPEG, longest edge 2048 px, rotation baked in. Grid thumbnails are read from disk at 600 px off the main thread.
- Until the item page exists (step 3), long-press a card to delete it.

## Build step 3 (2026-12-20)

- Colour palette (18 named colours, including Multicolour) and occasion list live in `ItemOptions.swift`. Items store names, so the palette can change without a migration.
- Card tint comes from the item's first colour: 20% mixed into the ground (25% in dark mode); colours lighter than 80% use linen.
- The item page is read-only; an **Edit** button opens a sheet with every field. Cancel restores the values from when the sheet opened.
- Rotate buttons sit either side of the photo (glass circle buttons), not in a menu.
- Size is picked from standard groups (letter XXS–3XL, UK women's 4–20, waist 24"–44", UK shoes 3–13, one size) plus the person's own sizes. Occasions are a person-editable list (add, swipe to remove). Both lists are kept in app settings; removing an option doesn't change items that already use it. They'll be included in backups (step 10).
- Prices are always GBP.
- Purchase date is a plain date picker. It shows today until a date is picked, and only a picked date is saved.
- Each saved photo gets a fresh file name, so rotating refreshes every screen showing it.
- Status (archive/donate) stays out of the item page until step 8, with its filters.
- Typing into the running app needs the hardware keyboard disconnected in Playgrounds (seen on iPadOS 26.6); not an app bug.

## Cloud builds replace Playgrounds (2026-12-20, confirmed by Jehan)

- Swift Playgrounds on iPad is retired: it crashed often and copying files by hand was slow and error-prone.
- The app stays Swift, SwiftUI and SwiftData. The repo now generates a normal Xcode project with **XcodeGen** (`project.yml`); the `.xcodeproj` itself isn't committed.
- **GitHub Actions** (`macos-26` runner, Xcode 26) builds every pull request for the iOS simulator, so compile errors are caught and fixed before Jehan sees the PR. The repo is public, so builds are free.
- Each PR build takes **simulator screenshots** (sample wardrobe, light and dark) and posts them as a PR comment. The images live on the `ci-screenshots` branch, never on `main`.
- Screenshot mode is an `-screenshot <screen>` launch argument that shows sample data in memory; it never touches real data and does nothing in normal launches.
- Bundle ID `com.heysanjeysan.wardrobe`, iPhone only, portrait.
- Next (Phase B): once Jehan joins the Apple Developer Program, merges to `main` upload a build to **TestFlight**, installed on iPhone through the TestFlight app. Needs an App Store Connect API key saved as GitHub secrets.
- The `@available(iOS 26.0, *)` markers from the Playgrounds days stay; they're harmless.

## TestFlight (2026-12-21)

- Jehan is enrolled in the Apple Developer Program (Individual). App record created in App Store Connect for `com.heysanjeysan.wardrobe`.
- Every merge to `main` archives a signed Release build and uploads it to TestFlight (`scripts/testflight.sh`, job "Upload to TestFlight"). Signing is automatic and cloud-managed through an App Store Connect API key (Admin), stored as GitHub secrets `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`, `APPLE_TEAM_ID`. No certificates are kept in the repo.
- The build number is the workflow run number, so it always goes up. The version (`MARKETING_VERSION`) stays 0.1.0 until Phase 1 is done.
- Without the secrets the upload step skips itself, so pull requests and forks still build.
- First app icon: an off-white hanger on the Atelier green. A placeholder until we design a proper one.

## Item page and picker tweaks (2026-12-21)

- Rotate moved from the item page into the Edit sheet. Turns are previewed and only saved on Done, so Cancel undoes them too.
- The item page photo is larger (440 pt card, full width).
- Colour is picked from swatches right in the form (no submenu); several can be picked. Size goes back after one tap; Occasion has a Done button because several can be picked.
- Photo tidy-up direction (for step 4): on-device Vision subject lifting copes with messy backgrounds, plus on-device straighten, crop, light/colour correction and a neutral background. Generative clean-up (creases, reshaping) would need an online AI service and break the on-device rule; that's a separate decision for Phase 3 (flat lay).

## App name (2026-12-21)

- The app is called **Klädd** ("Wardrobe" was taken on App Store Connect). Only the home-screen name changes; the Wardrobe tab and screen titles stay. Bundle ID stays `com.heysanjeysan.wardrobe`.
- Store-link import and photo tidy-up are pencilled into the plan (see plan.md).
