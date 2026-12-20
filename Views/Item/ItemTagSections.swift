import SwiftUI

/// The editable tag fields shared by the New Item sheet and the Edit Item sheet.
/// Type is handled by each screen, because it's required when adding.
@available(iOS 26.0, *)
struct ItemTagSections: View {
    @Bindable var item: WardrobeItem

    @AppStorage(TagLists.occasionsKey) private var occasionsStored = TagLists.defaultOccasions

    /// Prices are in pounds sterling.
    static let currencyCode = "GBP"

    /// Price as a plain number for the text field; 0 means "no price".
    private var priceBinding: Binding<Decimal> {
        Binding(
            get: { item.price ?? 0 },
            set: { item.price = $0 == 0 ? nil : $0 }
        )
    }

    /// Shows today until a date is picked; only a picked date is saved.
    private var purchaseDate: Binding<Date> {
        Binding(
            get: { item.purchaseDate ?? .now },
            set: { item.purchaseDate = $0 }
        )
    }

    private var occasionList: Binding<[String]> {
        Binding(
            get: { TagLists.decode(occasionsStored) },
            set: { occasionsStored = TagLists.encode($0) }
        )
    }

    var body: some View {
        Section("Details") {
            TextField("Brand", text: $item.brand, prompt: Text("Brand"))
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()

            NavigationLink {
                SizePicker(selection: $item.size)
            } label: {
                LabeledContent("Size", value: item.size.isEmpty ? "Add" : item.size)
            }

            NavigationLink {
                MultiSelectList(
                    title: "Colour",
                    options: ItemColour.allCases.map {
                        MultiSelectList.Option(label: $0.rawValue, swatch: Color(uiColor: UIColor(themeHex: $0.hex)))
                    },
                    selection: $item.colours
                )
            } label: {
                LabeledContent("Colour", value: summary(item.colours))
            }

            NavigationLink {
                MultiSelectList(
                    title: "Occasion",
                    options: occasionList.wrappedValue.map { MultiSelectList.Option(label: $0) },
                    selection: $item.occasions,
                    editableList: occasionList
                )
            } label: {
                LabeledContent("Occasion", value: summary(item.occasions))
            }
        }

        Section("Purchase") {
            LabeledContent("Price") {
                TextField("Price", value: priceBinding, format: .currency(code: Self.currencyCode), prompt: Text("Add"))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            DatePicker("Purchase date", selection: purchaseDate, in: ...Date.now, displayedComponents: .date)
        }

        Section("Notes") {
            TextField("Notes", text: $item.notes, prompt: Text("Care, fit, where it's from…"), axis: .vertical)
                .lineLimit(3...8)
        }
    }

    private func summary(_ values: [String]) -> String {
        values.isEmpty ? "Add" : values.joined(separator: ", ")
    }
}
