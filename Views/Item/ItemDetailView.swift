import SwiftUI
import SwiftData

/// The item page: large photo, then every tag, edited in place.
@available(iOS 26.0, *)
struct ItemDetailView: View {
    @Bindable var item: WardrobeItem

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var showingOriginal = false
    @State private var confirmingDelete = false
    /// Set when the person confirms delete; the delete runs once the page has closed.
    @State private var deleteOnClose = false

    /// Cutout by default; the original when asked for, or when there's no cutout yet.
    private var shownImage: String? {
        showingOriginal ? item.originalImage : item.displayImage
    }

    var body: some View {
        Form {
            Section {
                ItemThumbnail(imageName: shownImage, maxPixels: 1400)
                    .clipShape(.rect(cornerRadius: 16))
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .frame(height: 340)
                    .background(Theme.cardBackground(forColour: item.colours.first), in: .rect(cornerRadius: 28))

                if item.cutoutImage != nil {
                    Picker("Image", selection: $showingOriginal) {
                        Text("Cutout").tag(false)
                        Text("Original").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(Theme.serif(.largeTitle, weight: .bold))
                        .foregroundStyle(Theme.ink)
                    Text(headerSubtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 4)
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))

            Section {
                Picker("Type", selection: $item.type) {
                    ForEach(ItemType.allCases) { option in
                        Text(option.label).tag(option.rawValue)
                    }
                }
            }

            ItemTagSections(item: item)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.ground)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu("More", systemImage: "ellipsis") {
                    Button("Rotate Left", systemImage: "rotate.left") {
                        rotate(clockwise: false)
                    }
                    Button("Rotate Right", systemImage: "rotate.right") {
                        rotate(clockwise: true)
                    }
                    Divider()
                    Button("Delete Item", systemImage: "trash", role: .destructive) {
                        confirmingDelete = true
                    }
                }
            }
        }
        .confirmationDialog("Delete this item?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete Item", role: .destructive) {
                deleteOnClose = true
                dismiss()
            }
        } message: {
            Text("Its photos and tags are removed from this device. This can't be undone.")
        }
        .onDisappear {
            if deleteOnClose {
                ItemActions.delete(item, in: modelContext)
            } else {
                try? modelContext.save()
            }
        }
    }

    private var headerSubtitle: String {
        var parts = [item.itemType.label]
        if !item.size.isEmpty { parts.append("Size \(item.size)") }
        parts.append("Worn \(item.wearCount)×")
        return parts.joined(separator: " · ")
    }

    private func rotate(clockwise: Bool) {
        showingOriginal = false
        ItemActions.rotateOriginal(of: item, clockwise: clockwise, in: modelContext)
    }
}
