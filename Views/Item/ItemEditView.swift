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

    var body: some View {
        NavigationStack {
            Form {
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
