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

/// Starter list of occasions. People can add and remove their own (see `TagLists`).
/// Items store occasions as labels.
enum Occasion: String, CaseIterable, Identifiable, Sendable {
    case casual = "Casual"
    case work = "Work"
    case smart = "Smart"
    case formal = "Formal"
    case sport = "Sport"
    case lounge = "Lounge"
    case holiday = "Holiday"
    case party = "Party"

    var id: Self { self }
}

/// The fixed colour palette. Items store the colour names; the hex value drives swatches and card tints.
enum ItemColour: String, CaseIterable, Identifiable, Sendable {
    case black = "Black"
    case white = "White"
    case cream = "Cream"
    case beige = "Beige"
    case camel = "Camel"
    case brown = "Brown"
    case grey = "Grey"
    case navy = "Navy"
    case blue = "Blue"
    case green = "Green"
    case olive = "Olive"
    case red = "Red"
    case burgundy = "Burgundy"
    case pink = "Pink"
    case purple = "Purple"
    case yellow = "Yellow"
    case orange = "Orange"
    case multicolour = "Multicolour"

    var id: Self { self }

    var hex: UInt32 {
        switch self {
        case .black: 0x1C1C1E
        case .white: 0xF5F5F2
        case .cream: 0xEFE6D2
        case .beige: 0xD8C7A8
        case .camel: 0xB08355
        case .brown: 0x6F4A2F
        case .grey: 0x8E8E93
        case .navy: 0x1F2A44
        case .blue: 0x3D6FB6
        case .green: 0x3F7D5A
        case .olive: 0x6B6B3A
        case .red: 0xC0392B
        case .burgundy: 0x7B2D3F
        case .pink: 0xE8A3B5
        case .purple: 0x6E4C9E
        case .yellow: 0xE9C46A
        case .orange: 0xE07A3A
        case .multicolour: 0xB9A6C9
        }
    }
}

/// Standard sizes, grouped for the size picker. People can add their own (see `TagLists`).
enum SizeGroup: String, CaseIterable, Identifiable, Sendable {
    case letter = "Letter"
    case ukClothing = "UK women's"
    case waist = "Waist (inches)"
    case shoes = "Shoes (UK)"
    case other = "Other"

    var id: Self { self }

    /// Written out in full so each row always has a label.
    var sizes: [String] {
        switch self {
        case .letter:
            return ["XXS", "XS", "S", "M", "L", "XL", "XXL", "3XL"]
        case .ukClothing:
            return ["UK 4", "UK 6", "UK 8", "UK 10", "UK 12", "UK 14", "UK 16", "UK 18", "UK 20"]
        case .waist:
            return ["24\"", "26\"", "28\"", "30\"", "32\"", "34\"", "36\"", "38\"", "40\"", "42\"", "44\""]
        case .shoes:
            return ["Shoe UK 3", "Shoe UK 3.5", "Shoe UK 4", "Shoe UK 4.5", "Shoe UK 5", "Shoe UK 5.5", "Shoe UK 6", "Shoe UK 6.5", "Shoe UK 7", "Shoe UK 7.5", "Shoe UK 8", "Shoe UK 8.5", "Shoe UK 9", "Shoe UK 9.5", "Shoe UK 10", "Shoe UK 10.5", "Shoe UK 11", "Shoe UK 11.5", "Shoe UK 12", "Shoe UK 12.5", "Shoe UK 13"]
        case .other:
            return ["One size"]
        }
    }
}
