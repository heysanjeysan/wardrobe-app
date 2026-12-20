import SwiftUI

/// The tag fields shared by the New Item sheet and the item page.
/// Type is handled by each screen, because it's required when adding.
@available(iOS 26.0, *)
struct ItemTagSections: View {
    @Bindable var item: WardrobeItem

    private var currencyCode: String {
        Locale.current.currency?.identifier ?? "GBP"
    }

    /// Price as a plain number for the text field; 0 means "no price".
    private var priceBinding: Binding<Decimal> {
        Binding(
            get: { item.price ?? 0 },
            set: { item.price = $0 == 0 ? nil : $0 }
        )
    }

    private var hasPurchaseDate: Binding<Bool> {
        Binding(
            get: { item.purchaseDate != nil },
            set: { item.purchaseDate = $0 ? (item.purchaseDate ?? .now) : nil }
        )
    }

    private var purchaseDate: Binding<Date> {
        Binding(
            get: { item.purchaseDate ?? .now },
            set: { item.purchaseDate = $0 }
        )
    }

    var body: some View {
        Section("Details") {
            TextField("Brand", text: $item.brand, prompt: Text("Brand"))
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
            TextField("Size", text: $item.size, prompt: Text("Size"))
                .autocorrectionDisabled()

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
                    options: Occasion.allCases.map { MultiSelectList.Option(label: $0.rawValue) },
                    selection: $item.occasions
                )
            } label: {
                LabeledContent("Occasion", value: summary(item.occasions))
            }
        }

        Section("Purchase") {
            LabeledContent("Price") {
                TextField("Price", value: priceBinding, format: .currency(code: currencyCode), prompt: Text("Add"))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            Toggle("Purchase date", isOn: hasPurchaseDate)
            if item.purchaseDate != nil {
                DatePicker("Date", selection: purchaseDate, in: ...Date.now, displayedComponents: .date)
            }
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
