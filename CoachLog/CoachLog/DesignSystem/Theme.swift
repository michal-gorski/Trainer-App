import SwiftUI

/// Central design tokens pulled from the mockups. Tweak the hex values here to
/// re-skin the whole app in one place.
enum Theme {
    static let accent       = Color(hex: 0x2F6BF6)   // primary blue (buttons, selected tab)
    static let positive     = Color(hex: 0x1FA971)   // green "+28 kg" badge
    static let background    = Color(hex: 0xF4F4F6)   // app background
    static let card          = Color.white            // cards / rows
    static let textPrimary   = Color(hex: 0x111114)
    static let textSecondary = Color(hex: 0x8A8A8E)
    static let tabInactive   = Color(hex: 0xC7C7CC)   // light gray for unselected tab icons/labels

    /// Colours cycled through for client avatars.
    static let avatarPalette: [Color] = [
        Color(hex: 0x2F6BF6),  // blue
        Color(hex: 0x1FA971),  // green
        Color(hex: 0xE8913A),  // orange
        Color(hex: 0x8B5CF6),  // purple
        Color(hex: 0xE5556E),  // pink
        Color(hex: 0x14B8C4)   // teal
    ]

    /// Deterministic avatar colour so a given name always gets the same hue.
    static func avatarColor(for key: String) -> Color {
        guard !avatarPalette.isEmpty else { return accent }
        // djb2 hash -> stable index
        let hash = key.unicodeScalars.reduce(UInt64(5381)) { ($0 &* 33) &+ UInt64($1.value) }
        return avatarPalette[Int(hash % UInt64(avatarPalette.count))]
    }

    /// Palette colour at a stored index (wraps safely if out of range).
    /// Used for exercise icon tints chosen in the editor.
    static func iconColor(at index: Int) -> Color {
        guard !avatarPalette.isEmpty else { return accent }
        let count = avatarPalette.count
        return avatarPalette[((index % count) + count) % count]
    }

    enum Spacing {
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
    }

    enum Radius {
        static let card: CGFloat = 16
        static let button: CGFloat = 14
    }
}
