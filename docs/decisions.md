# Decisions log

Newest stage at the bottom. Each entry records what was decided, why, and when it was confirmed.

## Setup (2026-12-19)

- Repo mirrors the Playgrounds App project: `App/`, `Models/`, `Views/`, `Services/`, plus `docs/`.
- `Package.swift` stays out of the repo. Playgrounds manages it; capabilities are set in App Settings.
- Toolchain: Swift Playgrounds 4.7 or later (first version with Swift 6 and the iOS 26 SDK).

## Discuss (2026-12-19, awaiting confirmation)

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
