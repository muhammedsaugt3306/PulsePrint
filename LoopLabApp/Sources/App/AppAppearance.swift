import SwiftUI

enum AppAppearance: String, CaseIterable, Identifiable {
    static let storageKey = "looplab.appearance"

    case light
    case system
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .light: return "Light"
        case .system: return "System"
        case .dark: return "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .light: return .light
        case .system: return nil
        case .dark: return .dark
        }
    }
}
