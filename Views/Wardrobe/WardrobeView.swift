import SwiftUI

/// The Wardrobe tab. In this step it only shows the empty state and the toolbar.
/// The item grid arrives in Build step 2.
@available(iOS 26.0, *)
struct WardrobeView: View {
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("No items yet", systemImage: "tshirt")
            } description: {
                Text("Add your first piece by taking a photo or choosing one from your library.")
            } actions: {
                Menu {
                    addItemMenuItems
                } label: {
                    Text("Add Item")
                        .fontWeight(.semibold)
                }
                .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.ground)
            .navigationTitle("Wardrobe")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Settings", systemImage: "gearshape") {
                        showingSettings = true
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("Add Item", systemImage: "plus") {
                        addItemMenuItems
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
    }

    /// Shared by the toolbar + button and the empty-state button. Wired up in steps 2 and 6.
    @ViewBuilder
    private var addItemMenuItems: some View {
        Button("Take Photo", systemImage: "camera") {}
            .disabled(true)
        Button("Choose from Library", systemImage: "photo.on.rectangle") {}
            .disabled(true)
    }
}

#Preview {
    if #available(iOS 26.0, *) {
        WardrobeView()
    }
}
