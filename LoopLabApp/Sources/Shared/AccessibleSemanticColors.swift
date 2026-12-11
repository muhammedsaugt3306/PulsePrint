import SwiftUI
import UIKit

/// Uses native dynamic UIKit colors so SwiftUI follows the active appearance and accessibility traits.
enum AccessibleSemanticColors {
    static func label(for _: ColorScheme) -> Color {
        Color(uiColor: .label)
    }

    static func secondaryLabel(for _: ColorScheme) -> Color {
        Color(uiColor: .label).opacity(0.72)
    }

    static func background(for _: ColorScheme) -> Color {
        Color(uiColor: .systemBackground)
    }
}