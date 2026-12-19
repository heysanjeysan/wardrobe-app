# Wardrobe

A personal wardrobe manager for iPhone, shared with friends and family. Built in SwiftUI with SwiftData, iOS 26 minimum, everything on-device (no accounts, no backend).

Development happens in **Swift Playgrounds on iPad** (App project). This repo is the source of truth, and its folders mirror the Playgrounds project exactly, so any file can be copied across 1:1.

## Layout

| Folder | What goes there |
|---|---|
| `App/` | App entry point (`@main`), root `TabView`, app-wide settings |
| `Models/` | SwiftData `@Model` types and small value types |
| `Views/` | SwiftUI screens and components, grouped by feature |
| `Services/` | Non-UI logic: image storage, Vision cutout/OCR, colour extraction, backup |
| `docs/` | Project docs (not copied to Playgrounds) |

`Package.swift` is not kept here. Playgrounds owns it, and capabilities (camera, photo library) are set in Playgrounds' App Settings instead.

## Docs

- [`docs/brief.md`](docs/brief.md): the product and tech spec
- [`docs/decisions.md`](docs/decisions.md): decisions log, one entry per stage
- [`docs/design.md`](docs/design.md): screens, data model and storage design
- [`docs/plan.md`](docs/plan.md): stage and phase checklist
- [`docs/CHANGELOG.md`](docs/CHANGELOG.md): what each PR changed

## Workflow

Stages: Discuss > Design > Plan > Build > Test > Review > Deploy. One pull request per feature or step. Each PR description lists every file to create, replace or delete in Playgrounds, and how to test it.
