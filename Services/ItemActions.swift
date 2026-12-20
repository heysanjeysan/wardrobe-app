import SwiftUI
import SwiftData

/// Changes to an item that touch both the database and its photo files.
@available(iOS 26.0, *)
@MainActor
enum ItemActions {
    /// Deletes the item and saves straight away, then removes its photo files.
    static func delete(_ item: WardrobeItem, in context: ModelContext) {
        let files = [item.originalImage, item.cutoutImage]
        context.delete(item)
        do {
            try context.save()
        } catch {
            return // Keep the photos if the delete didn't save.
        }
        for file in files {
            ImageStore.delete(file)
        }
    }

    /// Turns the item's original photo a quarter turn and saves it under a new file name.
    /// Returns false if the photo couldn't be loaded or saved.
    @discardableResult
    static func rotateOriginal(of item: WardrobeItem, clockwise: Bool, in context: ModelContext) -> Bool {
        guard
            let oldName = item.originalImage,
            let image = ImageStore.load(named: oldName)
        else { return false }

        let rotated = ImageStore.rotatedQuarterTurn(image, clockwise: clockwise)
        guard let newName = try? ImageStore.saveOriginal(rotated, id: item.id) else { return false }

        item.originalImage = newName
        try? context.save()
        ImageStore.delete(oldName)
        return true
    }
}
