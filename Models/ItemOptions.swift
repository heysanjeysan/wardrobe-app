import Foundation

/// Starter list of clothing types. Stored on the item as the raw value, so the list can grow later.
enum ItemType: String, CaseIterable, Identifiable, Codable, Sendable {
    case top, tshirt, shirt, knitwear, jacket, coat, trousers, jeans, shorts, skirt, dress, suit, shoes, bag, accessory, other

    var id: Self { self }

    var label: String {
        switch self {
        case .top: "Top"
        case .tshirt: "T-shirt"
        case .shirt: "Shirt"
        case .knitwear: "Knitwear"
        case .jacket: "Jacket"
        case .coat: "Coat"
        case .trousers: "Trousers"
        case .jeans: "Jeans"
        case .shorts: "Shorts"
        case .skirt: "Skirt"
        case .dress: "Dress"
        case .suit: "Suit"
        case .shoes: "Shoes"
        case .bag: "Bag"
        case .accessory: "Accessory"
        case .other: "Other"
        }
    }
}

/// Whether an item is still in the wardrobe.
enum ItemStatus: String, CaseIterable, Identifiable, Codable, Sendable {
    case active, archived, donated

    var id: Self { self }

    var label: String {
        switch self {
        case .active: "Active"
        case .archived: "Archived"
        case .donated: "Donated"
        }
    }
}
