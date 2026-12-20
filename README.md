# Wardrobe

A personal wardrobe manager for iPhone, shared with friends and family. Built in SwiftUI with SwiftData, iOS 26 minimum, everything on-device (no accounts, no backend).

This repo is the source of truth. Every pull request is built in the cloud by GitHub Actions (Xcode 26 on macOS), which also posts simulator screenshots to the PR. Once the Apple Developer Program is active, merged changes go to TestFlight for installing on iPhone.

## Layout

| Folder | What goes there |
|---|---|
| `App/` | App entry point (`@main`), root `TabView`, app-wide settings |
| `Models/` | SwiftData `@Model` types and small value types |
| `Views/` | SwiftUI screens and components, grouped by feature |
| `Services/` | Non-UI logic: image storage, Vision cutout/OCR, colour extraction, backup |
| `docs/` | Project docs |
| `scripts/` | CI helper scripts (screenshots) |
| `.github/workflows/` | The cloud build |

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`xcodegen generate`), so `Wardrobe.xcodeproj` isn't committed.

## Docs

- [`docs/brief.md`](docs/brief.md): the product and tech spec
- [`docs/decisions.md`](docs/decisions.md): decisions log, one entry per stage
- [`docs/design.md`](docs/design.md): screens, data model and storage design
- [`docs/plan.md`](docs/plan.md): stage and phase checklist
- [`docs/CHANGELOG.md`](docs/CHANGELOG.md): what each PR changed

## Workflow

Stages: Discuss > Design > Plan > Build > Test > Review > Deploy. One pull request per feature or step. Each PR description lists what changed and how to test it.

## Your steps for each pull request

1. Open the PR link. Wait for the green tick next to the latest commit (the cloud build, about 10 minutes).
2. Scroll to the **Screenshots** comment and check the screens look right. Reply in the project chat with anything to change.
3. Once TestFlight is set up: the build also arrives in the TestFlight app on your iPhone after merging.
4. When you're happy, tap **Merge pull request**, then **Confirm merge**. Don't use "Delete branch" (it's reused).
5. Say "merged" in the chat, and the next step starts.
