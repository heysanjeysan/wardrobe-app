import SwiftUI

/// The Search tab. Search results arrive in Build step 9.
@available(iOS 26.0, *)
struct SearchView: View {
    @State private var query = ""

    var body: some View {
        NavigationStack {
            Group {
                if query.isEmpty {
                    ContentUnavailableView(
                        "Search your wardrobe",
                        systemImage: "magnifyingglass",
                        description: Text("Find items by brand, type, colour, size, occasion or notes.")
                    )
                } else {
                    ContentUnavailableView.search(text: query)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.ground)
            .navigationTitle("Search")
        }
        .searchable(text: $query, prompt: "Brand, colour, type…")
    }
}

#Preview {
    if #available(iOS 26.0, *) {
        SearchView()
    }
}
