import SwiftUI

enum LoopLabTheme {
    static let brandBlue = Color(red: 8.0 / 255.0, green: 102.0 / 255.0, blue: 1)
    static let brandPressed = Color(red: 7.0 / 255.0, green: 86.0 / 255.0, blue: 216.0 / 255.0)

    static func interactive(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color(red: 138.0 / 255.0, green: 180.0 / 255.0, blue: 1)
            : brandBlue
    }

    static func selectedSurface(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color(red: 20.0 / 255.0, green: 42.0 / 255.0, blue: 74.0 / 255.0)
            : Color(red: 234.0 / 255.0, green: 242.0 / 255.0, blue: 1)
    }
}
