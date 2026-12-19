import SwiftUI

/// The app's top-level tabs. More tabs (Outfits, Studio, Trial Room) are added as their phases ship.
@available(iOS 26.0, *)
struct RootView: View {
    var body: some View {
        TabView {
            Tab("Wardrobe", systemImage: "tshirt") {
                WardrobeView()
            }
            Tab("Search", systemImage: "magnifyingglass", role: .search) {
                SearchView()
            }
        }
        .tint(Theme.accent)
    }
}
