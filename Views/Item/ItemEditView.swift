import SwiftUI
import SwiftData

/// The Edit Item sheet: every field at once. Cancel puts everything back as it was.
@available(iOS 26.0, *)
struct ItemEditView: View {
    @Bindable var item: WardrobeItem

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    /// The item's fields when the sheet opened, for Cancel.
    @State private var original: ItemSnapshot?
    /// Quarter turns to apply to the photo when Done is tapped (negative is left).
    @State private var quarterTurns = 0

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ItemThumbnail(imageName: item.originalImage, maxPixels: 1000)
                        .rotationEffect(.degrees(Double(quarterTurns) * 90))
                        .animation(.snappy, value: quarterTurns)
                        .frame(width: 240, height: 240)
                        .frame(maxWidth: .infinity)

                    HStack {
                        Button("Rotate Left", systemImage: "rotate.left") { quarterTurns -= 1 }
                        Spacer()
                        Button("Rotate Right", systemImage: "rotate.right") { quarterTurns += 1 }
                    }
                    .buttonStyle(.bordered)
                    .disabled(item.originalImage == nil)
                }
                .listRowBackground(Color.clear)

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
            .navigationTitle("Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") {
                        original?.restore(into: item)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") {
                        item.brand = item.brand.trimmingCharacters(in: .whitespacesAndNewlines)
                        applyRotation()
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
            .interactiveDismissDisabled()
            .onAppear {
                if original == nil {
                    original = ItemSnapshot(item)
                }
            }
        }
    }

    /// Turns the saved photo by the net number of quarter turns (one file rewrite at most twice).
    private func applyRotation() {
        let turns = ((quarterTurns % 4) + 4) % 4
        switch turns {
        case 1: ItemActions.rotateOriginal(of: item, clockwise: true, in: modelContext)
        case 2:
            ItemActions.rotateOriginal(of: item, clockwise: true, in: modelContext)
            ItemActions.rotateOriginal(of: item, clockwise: true, in: modelContext)
        case 3: ItemActions.rotateOriginal(of: item, clockwise: false, in: modelContext)
        default: break
        }
        quarterTurns = 0
    }
}

/// A copy of an item's editable fields, so an edit can be cancelled.
@available(iOS 26.0, *)
struct ItemSnapshot {
    let type: String
    let brand: String
    let size: String
    let notes: String
    let occasions: [String]
    let colours: [String]
    let price: Decimal?
    let purchaseDate: Date?

    init(_ item: WardrobeItem) {
        type = item.type
        brand = item.brand
        size = item.size
        notes = item.notes
        occasions = item.occasions
        colours = item.colours
        price = item.price
        purchaseDate = item.purchaseDate
    }

    func restore(into item: WardrobeItem) {
        item.type = type
        item.brand = brand
        item.size = size
        item.notes = notes
        item.occasions = occasions
        item.colours = colours
        item.price = price
        item.purchaseDate = purchaseDate
    }
}
