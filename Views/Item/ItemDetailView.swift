import SwiftUI
import SwiftData

/// The item page: large photo with rotate buttons, the name, then every tag.
/// Tap Edit to change the tags.
@available(iOS 26.0, *)
struct ItemDetailView: View {
    @Bindable var item: WardrobeItem

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var showingOriginal = false
    @State private var editing = false
    @State private var confirmingDelete = false
    /// Set when the person confirms delete; the delete runs once the page has closed.
    @State private var deleteOnClose = false

    /// Cutout by default; the original when asked for, or when there's no cutout yet.
    private var shownImage: String? {
        showingOriginal ? item.originalImage : item.displayImage
    }

    var body: some View {
        List {
            Section {
                photo
                if item.cutoutImage != nil {
                    Picker("Image", selection: $showingOriginal) {
                        Text("Cutout").tag(false)
                        Text("Original").tag(true)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section {
                header
            }
            .listRowBackground(Color.clear)

            Section("Details") {
                LabeledContent("Type", value: item.itemType.label)
                LabeledContent("Brand", value: valueOrDash(item.brand))
                LabeledContent("Size", value: valueOrDash(item.size))
                LabeledContent("Colour", value: valueOrDash(item.colours.joined(separator: ", ")))
                LabeledContent("Occasion", value: valueOrDash(item.occasions.joined(separator: ", ")))
            }

            Section("Purchase") {
                LabeledContent("Price", value: priceText)
                LabeledContent("Purchase date", value: item.purchaseDate?.formatted(date: .abbreviated, time: .omitted) ?? "—")
            }

            if !item.notes.isEmpty {
                Section("Notes") {
                    Text(item.notes)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.ground)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { editing = true }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu("More", systemImage: "ellipsis") {
                    Button("Delete Item", systemImage: "trash", role: .destructive) {
                        confirmingDelete = true
                    }
                }
            }
        }
        .sheet(isPresented: $editing) {
            ItemEditView(item: item)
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
            }
        }
    }

    /// The photo on its tinted card, with rotate buttons beside it.
    private var photo: some View {
        HStack(spacing: 12) {
            rotateButton(clockwise: false)
            ItemThumbnail(imageName: shownImage, maxPixels: 1400)
                .clipShape(.rect(cornerRadius: 16))
                .padding(16)
                .frame(maxWidth: .infinity)
                .frame(height: 320)
                .background(Theme.cardBackground(forColour: item.colours.first), in: .rect(cornerRadius: 28))
            rotateButton(clockwise: true)
        }
    }

    private func rotateButton(clockwise: Bool) -> some View {
        Button(clockwise ? "Rotate Right" : "Rotate Left",
               systemImage: clockwise ? "rotate.right" : "rotate.left") {
            showingOriginal = false
            ItemActions.rotateOriginal(of: item, clockwise: clockwise, in: modelContext)
        }
        .labelStyle(.iconOnly)
        .font(.title3)
        .frame(width: 44, height: 44)
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.title)
                .font(Theme.serif(.largeTitle, weight: .bold))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(headerSubtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var headerSubtitle: String {
        var parts = [item.itemType.label]
        if !item.size.isEmpty { parts.append("Size \(item.size)") }
        parts.append("Worn \(item.wearCount)×")
        return parts.joined(separator: " · ")
    }

    private var priceText: String {
        guard let price = item.price else { return "—" }
        return price.formatted(.currency(code: ItemTagSections.currencyCode))
    }

    private func valueOrDash(_ value: String) -> String {
        value.isEmpty ? "—" : value
    }
}
