import SwiftUI

/// App entry point.
/// Replaces the `MyApp.swift` file that Swift Playgrounds creates for a new App project.
@main
struct WardrobeApp: App {
    init() {
        if #available(iOS 26.0, *) {
            Theme.applySerifNavigationTitles()
        }
    }

    var body: some Scene {
        WindowGroup {
            if #available(iOS 26.0, *) {
                if let screen = ScreenshotMode.screen {
                    ScreenshotRootView(screen: screen)
                } else {
                    RootView()
                        .modelContainer(WardrobeStore.container)
                }
            } else {
                Text("Wardrobe needs iOS or iPadOS 26.")
                    .padding()
            }
        }
    }
}
