import SwiftUI
import UIKit

/// Resolves UIKit's semantic colors against SwiftUI's active appearance before passing them to SwiftUI.
enum AccessibleSemanticColors {
    private static func traits(for colorScheme: ColorScheme) -> UITraitCollection {
        UITraitCollection(
            userInterfaceStyle: colorScheme == .dark ? .dark : .light
        )
    }

    static func label(for colorScheme: ColorScheme) -> Color {
        Color(uiColor: UIColor.label.resolvedColor(with: traits(for: colorScheme)))
    }

    static func secondaryLabel(for colorScheme: ColorScheme) -> Color {
        Color(uiColor: UIColor.secondaryLabel.resolvedColor(with: traits(for: colorScheme)))
    }

    static func background(for colorScheme: ColorScheme) -> Color {
        Color(uiColor: UIColor.systemBackground.resolvedColor(with: traits(for: colorScheme)))
    }
}
