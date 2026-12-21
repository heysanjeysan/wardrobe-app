# Plan

## Stages

- [x] Repo skeleton
- [x] Discuss
- [x] Design (Phase 1, including visual design)
- [x] Plan (Phase 1)
- [ ] Build
- [ ] Test
- [ ] Review
- [ ] Deploy (TestFlight, needs the paid Apple Developer Program)

## Phases

- [ ] Phase 1: Wardrobe + Backup
- [ ] Phase 2: Outfit log
- [ ] Phase 3: Flat lay
- [ ] Phase 4: Trial Room
- [ ] Phase 5: Care labels

## Phase 1 build steps (confirmed 2026-12-19)

One PR each. Every step builds on its own in CI.

- [x] **Cloud builds** (2026-12-20): Xcode project via XcodeGen, CI build and screenshots on every PR. 
- [ ] **TestFlight** (2026-12-21): signed upload on every merge to `main`.

1. [x] **App shell**: `TabView` with Wardrobe and Search, empty state, Settings sheet stub.
2. [x] **Items from the photo library**: `WardrobeItem` model (versioned schema v1), image file storage, `PhotosPicker`, grid of items, type picker.
3. [x] **Item page and tags**: detail screen, full tag form with starter lists, edit and delete.
4. [ ] **Background cutout**: Vision cutout service, Cutout / Original toggle (cutout by default).
5. [ ] **Colour suggestion**: dominant-colour extraction mapped to the named palette.
6. [ ] **System camera**: Take Photo, "Also save to Photos" setting. Needs Camera and Photo Library Add capabilities in App Settings.
7. [ ] **Wear tracking**: floating "Worn today" button, stats row, frequency category, cost per wear.
8. [ ] **Status, filter and sort**: archive and donate, filter and sort menus, "Not worn in 6 months".
9. [ ] **Search tab**: search across all tags with status scopes.
10. [ ] **Backup**: export and restore `.aar`, "Last backed up" date, reminder banner.

### Pencilled in (not scheduled yet)

- [ ] **Add from a store link**: paste a product link, or use **Share to Wardrobe** from Safari's share sheet (a share extension). The phone fetches the page itself (no server), offers the page's images plus name, brand and price to pre-fill the item, and runs the on-device cutout on the chosen image. Sits beside Take Photo and Choose from Library.
- [ ] **Photo tidy-up**: on-device by default (cutout, straighten, crop, light and colour), plus a capture guide when taking photos. Maybe an optional online "Enhance" later (needs its own decision, as it sends a photo off the phone).

Later phases get their steps when we reach them.
