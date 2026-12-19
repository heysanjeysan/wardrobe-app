# Design: Phase 1 (Wardrobe + Backup)

Confirmed by Jehan on 2026-12-19. The headline decisions are also in `decisions.md`.

## Visual style

Atelier look with New York titles. See the visual design entry in `decisions.md` and the [mockup](https://claude.ai/artifact/WE1EdVwa3BVSGL2kuqCnqL).

## Navigation

A system `TabView` (Liquid Glass tab bar for free). Tabs are added as phases ship:

| Tab | SF Symbol | Phase |
|---|---|---|
| Wardrobe | `tshirt` | 1 |
| Outfits | `photo.on.rectangle` | 2 |
| Studio (flat lay) | `square.on.square` | 3 |
| Trial Room | `bag` | 4 |
| Search (`role: .search`) | `magnifyingglass` | 1 |

Settings (backup, "Also save to Photos") opens as a sheet from a gear button in the Wardrobe toolbar, not as its own tab.

## Screens

**Wardrobe** (`NavigationStack`)
- Adaptive grid of item cutouts on plain cards (2 columns on iPhone, more on iPad). No glass on cards.
- Toolbar: filter menu (type, occasion, colour, frequency, status, "Not worn in 6 months"), sort menu (recent, most worn, least worn, cost per wear), `+` menu with **Take Photo** and **Choose from Library**.
- Archived and donated items are hidden by default and shown through the status filter.
- Empty state: `ContentUnavailableView` with an Add button.

**Add item** (sheet)
1. Pick or take a photo.
2. Cutout runs in the background (Vision foreground mask). A spinner shows on the image until it finishes. The original is always kept.
3. A tag form opens straight away with the suggested colour pre-selected. Only **type** is required; everything else is optional.

**Item detail**
- Large image with a Cutout / Original segmented toggle. **Cutout is the default**; the original shows only while the cutout is still processing or if it failed.
- Stats row: wears, cost per wear, frequency category, last worn.
- Tags in a grouped `Form`, edited in place.
- **Worn today** is a floating Liquid Glass button at the bottom. Tapping it again on the same day undoes it.
- `…` menu: Archive, Mark donated, Delete.
- A worn-days list (Phase 2 adds the outfits each wear came from).

**Search tab**
- `.searchable` across brand, type, notes, colour, occasion and size, with scope chips for status.

**Settings** (sheet)
- Also save camera photos to Photos (toggle).
- Backup: **Export backup**, **Restore from backup**, "Last backed up" date.
- Reminder: a banner on Wardrobe when the last backup is over 14 days old (or never). No notifications, so no extra permission.

## Data model (SwiftData, versioned schema from v1)

`WardrobeItem`
- `id: UUID`, `createdAt: Date`
- `type: String` (from a starter list: Top, T-shirt, Shirt, Knitwear, Jacket, Coat, Trousers, Jeans, Shorts, Skirt, Dress, Suit, Shoes, Bag, Accessory, Other)
- `brand`, `size`, `notes: String`
- `occasions: [String]` (starter list: Casual, Work, Smart, Formal, Sport, Lounge, Holiday, Party)
- `colours: [String]` (a fixed named palette of about 16 colours; the suggestion picks the nearest)
- `price: Decimal?` in the device currency, `purchaseDate: Date?`
- `status: String` (active, archived, donated)
- `originalImage`, `cutoutImage: String?` (file names, not data)
- `wornDays: [Date]` (start of day, unique; see wear rules in `decisions.md`)

Derived, not stored: wear count, last worn, cost per wear, frequency category.

## Image storage

- `Documents/Images/<uuid>-original.jpg` (JPEG, max 2048 px long edge)
- `Documents/Images/<uuid>-cutout.png` (PNG for transparency)
- Thumbnails made on the fly and cached in memory.

## Backup

- One `.aar` file (Apple Archive, built into iOS) holding `data.json` (all items as Codable) and the `Images/` folder.
- Exported with `fileExporter` to Files or iCloud Drive, restored with `fileImporter`.
- Restore replaces everything after a confirmation alert.

## Liquid Glass

- System tab bar, toolbars and sheets give glass automatically.
- Custom glass only on floating controls: the **Worn today** button and, later, flat-lay tools, grouped in a `GlassEffectContainer`.
- Never on grid cards, images or forms.

## Accessibility

- Dynamic Type everywhere (no fixed font sizes), SF Symbols with labels, grid cards read as "Brand Type, colour, worn N times".
- Colour is never the only signal: colour chips always have names.
