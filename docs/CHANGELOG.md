# Changelog

## Unreleased

- Home-screen name is now Klädd. Store-link import and photo tidy-up pencilled into the plan.

- Rotate moved into Edit (Cancel undoes it), bigger photo on the item page, colour swatches in the form, Done button on Occasion.

- TestFlight: merges to `main` upload a build to TestFlight. First app icon.

- Cloud builds: `project.yml` (XcodeGen), GitHub Actions build on every PR with simulator screenshots posted to the PR. Playgrounds retired.

- Build step 3: item page (tap a card). Edit every tag in place: type, brand, size, colour, occasion, price, purchase date, notes. Rotate or delete from the ⋯ menu. Cards are tinted from the item's first colour. The New Item sheet uses the same full tag form. Item page is read-only with an Edit sheet (Cancel undoes), rotate buttons beside the photo, size picker with standard and custom sizes, editable occasion list, prices in GBP.

- Build step 2: add items from the photo library. `WardrobeItem` model (schema v1), photo files in Documents/Images, New Item sheet (type and brand), Wardrobe grid, long-press to delete. Rotate photos before saving; deletes and new items save straight away.

- Build step 1: app shell. Wardrobe and Search tabs, empty state, Settings sheet, Atelier colours with dark mode, New York navigation titles.

- Repo skeleton: README, docs (brief, decisions, plan, changelog) and the Playgrounds folder layout (`App/`, `Models/`, `Views/`, `Services/`).
- Discuss stage decisions logged in `docs/decisions.md`.
- Phase 1 Design in `docs/design.md`, decisions logged.
- Visual design (Atelier look, New York titles) and Phase 1 build plan confirmed.
