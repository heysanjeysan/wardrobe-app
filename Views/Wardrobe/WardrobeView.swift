import SwiftUI
import SwiftData
import PhotosUI

/// The Wardrobe tab: a grid of every item, newest first.
@available(iOS 26.0, *)
struct WardrobeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WardrobeItem.createdAt, order: .reverse) private var items: [WardrobeItem]

    @State private var showingSettings = false
    @State private var showingPhotoPicker = false
    @State private var pickedPhoto: PhotosPickerItem?
    @State private var pendingPhoto: PendingPhoto?
    @State private var loadFailed = false

    private let columns = [GridItem(.adaptive(minimum: 160), spacing: 12)]

    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    emptyState
                } else {
                    grid
                }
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
            .photosPicker(isPresented: $showingPhotoPicker, selection: $pickedPhoto, matching: .images)
            .onChange(of: pickedPhoto) { _, newValue in
                guard let newValue else { return }
                Task { await loadPhoto(newValue) }
            }
            .sheet(item: $pendingPhoto) { photo in
                AddItemView(photo: photo)
            }
            .alert("Couldn't open that photo", isPresented: $loadFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Try a different photo.")
            }
        }
    }

    private var grid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(items) { item in
                    ItemCard(item: item)
                        .contextMenu {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                delete(item)
                            }
                        }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
    }

    private var emptyState: some View {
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
    }

    /// Shared by the toolbar + button and the empty-state button. Take Photo is wired up in Build step 6.
    @ViewBuilder
    private var addItemMenuItems: some View {
        Button("Take Photo", systemImage: "camera") {}
            .disabled(true)
        Button("Choose from Library", systemImage: "photo.on.rectangle") {
            showingPhotoPicker = true
        }
    }

    private func loadPhoto(_ selection: PhotosPickerItem) async {
        defer { pickedPhoto = nil }
        guard
            let data = try? await selection.loadTransferable(type: Data.self),
            let image = UIImage(data: data)
        else {
            loadFailed = true
            return
        }
        pendingPhoto = PendingPhoto(image: image)
    }

    /// Deletes the item and saves straight away, then removes its photo files.
    private func delete(_ item: WardrobeItem) {
        let files = [item.originalImage, item.cutoutImage]
        modelContext.delete(item)
        do {
            try modelContext.save()
        } catch {
            return // Keep the photos if the delete didn't save.
        }
        for file in files {
            ImageStore.delete(file)
        }
    }
}
