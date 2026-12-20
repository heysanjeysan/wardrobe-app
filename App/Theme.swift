import SwiftUI
import UIKit

/// Atelier look: warm off-white ground, deep green accent, New York serif titles.
/// Every colour has a light and a dark value, so dark mode works everywhere.
@available(iOS 26.0, *)
enum Theme {
    // MARK: Colours

    /// Accent for buttons, selected tabs and toggles.
    static let accent = Color(uiColor: .themeDynamic(light: 0x2F5D50, dark: 0x8CC2AE))
    /// Screen background.
    static let ground = Color(uiColor: .themeDynamic(light: 0xFBFAF8, dark: 0x101412))
    /// Card behind light items (white, cream) so they never blend into the ground.
    static let linen = Color(uiColor: .themeDynamic(light: 0xECE6DC, dark: 0x2A2722))
    /// Main text colour.
    static let ink = Color(uiColor: .themeDynamic(light: 0x1D2B26, dark: 0xF2F4F2))

    /// Card behind an item, tinted from its first colour. Light colours and items with no colour use linen.
    static func cardBackground(forColour name: String?) -> Color {
        guard let name, let colour = ItemColour(rawValue: name) else { return linen }
        return Color(uiColor: UIColor { traits in
            let dark = traits.userInterfaceStyle == .dark
            let hex = colour.hex
            let r = CGFloat((hex >> 16) & 0xFF) / 255
            let g = CGFloat((hex >> 8) & 0xFF) / 255
            let b = CGFloat(hex & 0xFF) / 255
            let lightness = 0.299 * r + 0.587 * g + 0.114 * b
            if lightness > 0.8 {
                return UIColor.themeDynamic(light: 0xECE6DC, dark: 0x2A2722).resolvedColor(with: traits)
            }
            // Mix 20% of the item colour into the ground (light) or 25% into the dark ground.
            let ground: (CGFloat, CGFloat, CGFloat) = dark ? (0.063, 0.078, 0.071) : (0.984, 0.980, 0.973)
            let amount: CGFloat = dark ? 0.25 : 0.2
            return UIColor(
                red: ground.0 + (r - ground.0) * amount,
                green: ground.1 + (g - ground.1) * amount,
                blue: ground.2 + (b - ground.2) * amount,
                alpha: 1
            )
        })
    }

    // MARK: Type

    /// Serif (New York) font for titles, item names and outfit names. Scales with Dynamic Type.
    static func serif(_ style: Font.TextStyle, weight: Font.Weight = .semibold) -> Font {
        .system(style, design: .serif, weight: weight)
    }

    /// Makes navigation bar titles (large and inline) use New York.
    /// Call once at launch, before any view appears.
    @MainActor
    static func applySerifNavigationTitles() {
        let appearance = UINavigationBar.appearance()
        let ink = UIColor.themeDynamic(light: 0x1D2B26, dark: 0xF2F4F2)
        appearance.largeTitleTextAttributes = [
            .font: serifUIFont(.largeTitle, weight: .bold),
            .foregroundColor: ink
        ]
        appearance.titleTextAttributes = [
            .font: serifUIFont(.headline, weight: .semibold),
            .foregroundColor: ink
        ]
    }

    private static func serifUIFont(_ style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.preferredFont(forTextStyle: style)
        let weighted = base.fontDescriptor.addingAttributes([
            .traits: [UIFontDescriptor.TraitKey.weight: weight]
        ])
        guard let serif = weighted.withDesign(.serif) else { return base }
        return UIFont(descriptor: serif, size: 0)
    }
}

extension UIColor {
    /// A colour that switches between two hex values for light and dark mode.
    static func themeDynamic(light: UInt32, dark: UInt32) -> UIColor {
        UIColor { traits in
            UIColor(themeHex: traits.userInterfaceStyle == .dark ? dark : light)
        }
    }

    convenience init(themeHex hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
