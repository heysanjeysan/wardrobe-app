import Foundation
import SwiftData

/// One piece of clothing. Photos are stored as files (see `ImageStore`); only their file names live here.
@available(iOS 26.0, *)
@Model
final class WardrobeItem {
    var id: UUID = UUID()
    var createdAt: Date = Date.now

    // Tags
    var type: String = ItemType.other.rawValue
    var brand: String = ""
    var size: String = ""
    var notes: String = ""
    var occasions: [String] = []
    var colours: [String] = []
    var price: Decimal? = nil
    var purchaseDate: Date? = nil
    var status: String = ItemStatus.active.rawValue

    // Photos (file names inside the app's Images folder)
    var originalImage: String? = nil
    var cutoutImage: String? = nil

    /// Days this item was worn, each stored as the start of that day. One wear per day.
    var wornDays: [Date] = []

    init(type: ItemType, brand: String = "") {
        self.type = type.rawValue
        self.brand = brand
    }

    var itemType: ItemType { ItemType(rawValue: type) ?? .other }
    var itemStatus: ItemStatus { ItemStatus(rawValue: status) ?? .active }
    var wearCount: Int { wornDays.count }

    /// Brand if there is one, otherwise the type.
    var title: String { brand.isEmpty ? itemType.label : brand }

    /// Second line on the wardrobe card.
    var subtitle: String {
        let worn = "Worn \(wearCount)×"
        return brand.isEmpty ? worn : "\(itemType.label) · \(worn)"
    }

    /// Best image to show: the cutout when it exists, otherwise the original photo.
    var displayImage: String? { cutoutImage ?? originalImage }
}
