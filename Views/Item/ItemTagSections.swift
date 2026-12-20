import SwiftUI

/// The editable tag fields shared by the New Item sheet and the Edit Item sheet.
/// Type is handled by each screen, because it's required when adding.
@available(iOS 26.0, *)
struct ItemTagSections: View {
    @Bindable var item: WardrobeItem

    @AppStorage(TagLists.occasionsKey) private var occasionsStored = TagLists.defaultOccasions

    /// Prices are in pounds sterling.
    static let currencyCode = "GBP"

    /// What's typed in the price box. Kept as text so typing "12." doesn't jump around;
    /// converted to a number on every change.
    @State private var priceText = ""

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
            HStack(spacing: 6) {
                Text("£")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                TextField("Price in pounds", text: $priceText, prompt: Text("Price"))
                    .keyboardType(.decimalPad)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .onAppear {
                        priceText = item.price.map { "\($0)" } ?? ""
                    }
                    .onChange(of: priceText) { _, newValue in
                        item.price = Self.parsePrice(newValue)
                    }
            }
            .contentShape(.rect)
            DatePicker("Purchase date", selection: purchaseDate, in: ...Date.now, displayedComponents: .date)
        }

        Section("Notes") {
            TextField("Notes", text: $item.notes, prompt: Text("Care, fit, where it's from…"), axis: .vertical)
                .lineLimit(3...8)
        }
    }

    /// Turns typed text like "45", "45.5" or "£1,200.00" into a price. Empty or invalid means no price.
    static func parsePrice(_ text: String) -> Decimal? {
        let cleaned = text
            .replacingOccurrences(of: "£", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespaces)
        guard let value = Decimal(string: cleaned, locale: Locale(identifier: "en_GB")), value > 0 else {
            return nil
        }
        return value
    }

    private func summary(_ values: [String]) -> String {
        values.isEmpty ? "Add" : values.joined(separator: ", ")
    }
}
