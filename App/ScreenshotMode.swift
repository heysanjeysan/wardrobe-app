import SwiftUI
import SwiftData

/// Used by CI to take screenshots: launching with `-screenshot <screen>` opens one screen
/// with a sample wardrobe kept in memory (your real data is never touched).
@available(iOS 26.0, *)
enum ScreenshotMode {
    /// The screen asked for on launch, if any.
    static let screen: String? = {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-screenshot"), index + 1 < arguments.count else {
            return nil
        }
        return arguments[index + 1]
    }()
}

/// Shows the screen named in `ScreenshotMode.screen`.
@available(iOS 26.0, *)
struct ScreenshotRootView: View {
    let screen: String

    @State private var container: ModelContainer?
    @State private var firstItem: WardrobeItem?

    var body: some View {
        Group {
            if let container {
                content
                    .tint(Theme.accent)
                    .modelContainer(container)
            } else {
                Color.clear
            }
        }
        .task {
            let made = SampleWardrobe.makeContainer(withItems: screen != "empty")
            firstItem = try? made.mainContext.fetch(
                FetchDescriptor<WardrobeItem>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
            ).first
            container = made
        }
    }

    @ViewBuilder
    private var content: some View {
        switch screen {
        case "item":
            if let firstItem {
                NavigationStack { ItemDetailView(item: firstItem) }
            }
        case "edit":
            if let firstItem {
                ItemEditView(item: firstItem)
            }
        case "size":
            NavigationStack { SizePicker(selection: .constant("M")) }
        case "add":
            AddItemView(photo: PendingPhoto(image: SampleWardrobe.photo(symbol: "tshirt.fill", colour: .blue)))
        case "settings":
            SettingsView()
        default:
            RootView()
        }
    }
}

/// A small made-up wardrobe for screenshots.
@available(iOS 26.0, *)
@MainActor
enum SampleWardrobe {
    private struct Sample {
        let type: ItemType
        let brand: String
        let size: String
        let colour: ItemColour
        let occasions: [String]
        let price: Decimal
        let symbol: String
        let wears: Int
    }

    private static let samples: [Sample] = [
        Sample(type: .skirt, brand: "Arket", size: "UK 10", colour: .black, occasions: ["Work"], price: 69, symbol: "hanger", wears: 0),
        Sample(type: .bag, brand: "Polène", size: "One size", colour: .brown, occasions: ["Work", "Smart"], price: 390, symbol: "handbag.fill", wears: 18),
        Sample(type: .knitwear, brand: "Uniqlo", size: "M", colour: .green, occasions: ["Casual"], price: 40, symbol: "tshirt.fill", wears: 9),
        Sample(type: .shoes, brand: "Veja", size: "Shoe UK 6", colour: .white, occasions: ["Casual", "Holiday"], price: 120, symbol: "shoe.fill", wears: 40),
        Sample(type: .dress, brand: "& Other Stories", size: "UK 8", colour: .burgundy, occasions: ["Party"], price: 95, symbol: "hanger", wears: 3),
        Sample(type: .jeans, brand: "Levi's", size: "28\"", colour: .navy, occasions: ["Casual"], price: 100, symbol: "tshirt", wears: 22),
        Sample(type: .tshirt, brand: "COS", size: "S", colour: .white, occasions: ["Casual"], price: 25, symbol: "tshirt.fill", wears: 31),
        Sample(type: .coat, brand: "Max Mara", size: "UK 10", colour: .camel, occasions: ["Work", "Smart"], price: 420, symbol: "coat.fill", wears: 14)
    ]

    static func makeContainer(withItems: Bool) -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        guard let container = try? ModelContainer(for: WardrobeItem.self, configurations: configuration) else {
            fatalError("Could not create the sample wardrobe")
        }
        guard withItems else { return container }

        let context = container.mainContext
        let today = Calendar.current.startOfDay(for: .now)
        for (index, sample) in samples.enumerated() {
            let item = WardrobeItem(type: sample.type, brand: sample.brand)
            item.size = sample.size
            item.colours = [sample.colour.rawValue]
            item.occasions = sample.occasions
            item.price = sample.price
            item.createdAt = today.addingTimeInterval(Double(index) * 60)
            item.purchaseDate = Calendar.current.date(byAdding: .month, value: -(index + 2), to: today)
            item.wornDays = (0..<sample.wears).compactMap {
                Calendar.current.date(byAdding: .day, value: -($0 * 5 + 1), to: today)
            }
            item.originalImage = try? ImageStore.saveOriginal(photo(symbol: sample.symbol, colour: sample.colour), id: item.id)
            context.insert(item)
        }
        try? context.save()
        return container
    }

    /// A stand-in "photo": the garment symbol in the item's colour on a soft studio background.
    static func photo(symbol: String, colour: ItemColour) -> UIImage {
        let size = CGSize(width: 900, height: 1100)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let configuration = UIImage.SymbolConfiguration(pointSize: 520, weight: .regular)
        let symbolImage = (UIImage(systemName: symbol, withConfiguration: configuration)
            ?? UIImage(systemName: "tshirt.fill", withConfiguration: configuration))?
            .withTintColor(UIColor(themeHex: colour.hex), renderingMode: .alwaysOriginal)
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor(themeHex: 0xE9E5DE).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            if let symbolImage {
                let fitted = symbolImage.size
                let origin = CGPoint(x: (size.width - fitted.width) / 2, y: (size.height - fitted.height) / 2)
                symbolImage.draw(in: CGRect(origin: origin, size: fitted))
            }
        }
    }
}
