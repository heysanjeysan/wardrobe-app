import UIKit
import ImageIO

/// Saves, loads and deletes item photos in the app's Documents/Images folder.
/// SwiftData only stores the file names this returns.
enum ImageStore {
    enum StoreError: Error {
        case encodingFailed
    }

    /// Longest edge, in pixels, of a saved original photo.
    nonisolated static var maxOriginalPixels: CGFloat { 2048 }

    nonisolated static var directory: URL {
        URL.documentsDirectory.appending(path: "Images", directoryHint: .isDirectory)
    }

    nonisolated static func url(for name: String) -> URL {
        directory.appending(path: name)
    }

    /// Saves the photo as a JPEG (max 2048 px) and returns its file name.
    /// Each save gets a new file name, so screens showing the old photo refresh.
    nonisolated static func saveOriginal(_ image: UIImage, id: UUID) throws -> String {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let resized = downscaled(image, maxPixels: maxOriginalPixels)
        guard let data = resized.jpegData(compressionQuality: 0.85) else {
            throw StoreError.encodingFailed
        }
        let name = "\(id.uuidString)-original-\(UUID().uuidString.prefix(8)).jpg"
        try data.write(to: url(for: name), options: .atomic)
        return name
    }

    /// Loads a saved photo at full size.
    nonisolated static func load(named name: String) -> UIImage? {
        UIImage(contentsOfFile: url(for: name).path(percentEncoded: false))
    }

    /// Removes a saved photo. Does nothing if the name is nil or the file is already gone.
    nonisolated static func delete(_ name: String?) {
        guard let name else { return }
        try? FileManager.default.removeItem(at: url(for: name))
    }

    /// A small version of a saved photo for grids and lists. Reads only what it needs from disk.
    nonisolated static func thumbnail(named name: String, maxPixels: CGFloat) -> UIImage? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithURL(url(for: name) as CFURL, sourceOptions) else {
            return nil
        }
        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixels
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions as CFDictionary) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }

    /// Turns an image a quarter turn (90°) clockwise or anticlockwise.
    nonisolated static func rotatedQuarterTurn(_ image: UIImage, clockwise: Bool) -> UIImage {
        let size = image.size
        let newSize = CGSize(width: size.height, height: size.width)
        let format = UIGraphicsImageRendererFormat()
        format.scale = image.scale
        format.opaque = true
        let angle: CGFloat = clockwise ? CGFloat.pi / 2 : -CGFloat.pi / 2
        return UIGraphicsImageRenderer(size: newSize, format: format).image { context in
            let cg = context.cgContext
            cg.translateBy(x: newSize.width / 2, y: newSize.height / 2)
            cg.rotate(by: angle)
            image.draw(in: CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height))
        }
    }

    /// Shrinks an image so its longest edge is at most `maxPixels`. Also bakes in the photo's rotation.
    nonisolated private static func downscaled(_ image: UIImage, maxPixels: CGFloat) -> UIImage {
        let width = image.size.width * image.scale
        let height = image.size.height * image.scale
        let longest = max(width, height)
        let factor = longest > maxPixels ? maxPixels / longest : 1
        let target = CGSize(width: (width * factor).rounded(), height: (height * factor).rounded())

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }
}
