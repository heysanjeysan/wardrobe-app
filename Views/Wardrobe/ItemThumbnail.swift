import SwiftUI

/// Loads a saved photo off the main thread and shows it scaled to fit.
@available(iOS 26.0, *)
struct ItemThumbnail: View {
    let imageName: String?
    var maxPixels: CGFloat = 600

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: "tshirt")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityHidden(true)
        .task(id: imageName) {
            guard let name = imageName else {
                image = nil
                return
            }
            let pixels = maxPixels
            image = await Task.detached(priority: .userInitiated) {
                ImageStore.thumbnail(named: name, maxPixels: pixels)
            }.value
        }
    }
}
