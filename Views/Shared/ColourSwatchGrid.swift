import SwiftUI

/// Colour swatches to tap on and off, shown right in the form. Several can be picked.
/// Picked colours are kept in palette order.
@available(iOS 26.0, *)
struct ColourSwatchGrid: View {
    @Binding var selection: [String]

    private let columns = [GridItem(.adaptive(minimum: 52), spacing: 8)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(ItemColour.allCases) { colour in
                swatch(colour)
            }
        }
        .padding(.vertical, 6)
    }

    private func swatch(_ colour: ItemColour) -> some View {
        let isSelected = selection.contains(colour.rawValue)
        return Button {
            toggle(colour)
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    fill(for: colour)
                        .frame(width: 34, height: 34)
                        .overlay(Circle().strokeBorder(Color.secondary.opacity(0.35), lineWidth: 1))
                    if isSelected {
                        Circle()
                            .strokeBorder(Theme.accent, lineWidth: 2.5)
                            .frame(width: 44, height: 44)
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(checkColour(for: colour))
                    }
                }
                .frame(width: 44, height: 44)
                Text(colour.rawValue)
                    .font(.caption2)
                    .foregroundStyle(isSelected ? Theme.ink : .secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(colour.rawValue)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private func fill(for colour: ItemColour) -> some View {
        if colour == .multicolour {
            Circle().fill(AngularGradient(
                colors: [.red, .orange, .yellow, .green, .blue, .purple, .red],
                center: .center
            ))
        } else {
            Circle().fill(Color(uiColor: UIColor(themeHex: colour.hex)))
        }
    }

    /// A checkmark that stays visible on light and dark swatches.
    private func checkColour(for colour: ItemColour) -> Color {
        switch colour {
        case .white, .cream, .beige, .yellow: Color(white: 0.15)
        default: .white
        }
    }

    private func toggle(_ colour: ItemColour) {
        let label = colour.rawValue
        if selection.contains(label) {
            selection.removeAll { $0 == label }
        } else {
            let updated = selection + [label]
            let paletteOrder = ItemColour.allCases.map(\.rawValue)
            // Palette colours first, in order, then any older labels no longer in the palette.
            selection = paletteOrder.filter { updated.contains($0) } + updated.filter { !paletteOrder.contains($0) }
        }
    }
}
