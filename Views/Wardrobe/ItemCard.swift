import SwiftUI

/// One item in the Wardrobe grid: the photo on its own tinted card, then the name and wear count.
@available(iOS 26.0, *)
struct ItemCard: View {
    let item: WardrobeItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ItemThumbnail(imageName: item.displayImage)
                .clipShape(.rect(cornerRadius: 16))
                .padding(16)
                .frame(maxWidth: .infinity)
                .frame(height: 196)
                .background(Theme.cardBackground(forColour: item.colours.first), in: .rect(cornerRadius: 28))

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(Theme.serif(.headline))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(item.subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 4)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
