import SwiftUI
import UIKit

/// Central dynamic colour tokens for the Loop Lab blue-and-white visual direction.
/// System semantic colours remain responsible for text and native surfaces.
enum LoopLabTheme {
    /// Filled primary action. White text maintains strong contrast in both appearances.
    static let actionBlue = Color(
        uiColor: UIColor(
            red: 8.0 / 255.0,
            green: 102.0 / 255.0,
            blue: 255.0 / 255.0,
            alpha: 1
        )
    )

    static let pressedBlue = Color(
        uiColor: UIColor(
            red: 7.0 / 255.0,
            green: 86.0 / 255.0,
            blue: 216.0 / 255.0,
            alpha: 1
        )
    )

    /// Blue for links and selected symbols; brighter in dark appearance.
    static let interactiveBlue = Color(
        uiColor: UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor(
                    red: 138.0 / 255.0,
                    green: 180.0 / 255.0,
                    blue: 255.0 / 255.0,
                    alpha: 1
                )
            }

            return UIColor(
                red: 8.0 / 255.0,
                green: 102.0 / 255.0,
                blue: 255.0 / 255.0,
                alpha: 1
            )
        }
    )

    /// Restrained selected/illustrative surface; not a generic card background.
    static let brandTint = Color(
        uiColor: UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor(
                    red: 20.0 / 255.0,
                    green: 42.0 / 255.0,
                    blue: 74.0 / 255.0,
                    alpha: 1
                )
            }

            return UIColor(
                red: 234.0 / 255.0,
                green: 242.0 / 255.0,
                blue: 255.0 / 255.0,
                alpha: 1
            )
        }
    )

    static let canvas = Color(uiColor: .systemBackground)
    static let secondarySurface = Color(uiColor: .secondarySystemBackground)
    static let primaryText = Color(uiColor: .label)
    static let secondaryText = Color(uiColor: .secondaryLabel)
}
