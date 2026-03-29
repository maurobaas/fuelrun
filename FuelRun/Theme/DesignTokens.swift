import SwiftUI

// MARK: - Colors

extension Color {
    // Primary palette
    static let frPrimary = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.24, green: 0.85, blue: 0.78, alpha: 1) // #3DD8C8
                : UIColor(red: 0.18, green: 0.77, blue: 0.71, alpha: 1) // #2EC4B6
        }
    )

    static let frSecondary = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 1.0, green: 0.52, blue: 0.33, alpha: 1) // #FF8555
                : UIColor(red: 1.0, green: 0.42, blue: 0.21, alpha: 1) // #FF6B35
        }
    )

    static let frAccent = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 1.0, green: 0.85, blue: 0.50, alpha: 1) // #FFD980
                : UIColor(red: 1.0, green: 0.82, blue: 0.40, alpha: 1) // #FFD166
        }
    )

    // Semantic
    static let frDeficit = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 1.0, green: 0.42, blue: 0.42, alpha: 1)
                : UIColor(red: 0.90, green: 0.22, blue: 0.27, alpha: 1) // #E63946
        }
    )

    static let frOptimal = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.10, green: 0.90, blue: 0.68, alpha: 1)
                : UIColor(red: 0.02, green: 0.84, blue: 0.63, alpha: 1) // #06D6A0
        }
    )

    static let frSurplus = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 1.0, green: 0.78, blue: 0.15, alpha: 1)
                : UIColor(red: 1.0, green: 0.72, blue: 0.0, alpha: 1) // #FFB800
        }
    )

    // Backgrounds
    static let frBackground = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.10, green: 0.10, blue: 0.18, alpha: 1) // #1A1A2E
                : UIColor(red: 0.97, green: 0.97, blue: 0.98, alpha: 1) // #F8F9FA
        }
    )

    static let frCardBg = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.09, green: 0.13, blue: 0.24, alpha: 1) // #16213E
                : UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1) // #FFFFFF
        }
    )

    static let frSurface = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.06, green: 0.20, blue: 0.38, alpha: 1) // #0F3460
                : UIColor(red: 0.91, green: 0.93, blue: 0.94, alpha: 1) // #E9ECEF
        }
    )

    // Text
    static let frTextPrimary = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.97, green: 0.97, blue: 0.98, alpha: 1) // #F8F9FA
                : UIColor(red: 0.13, green: 0.15, blue: 0.16, alpha: 1) // #212529
        }
    )

    static let frTextSecondary = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.68, green: 0.71, blue: 0.74, alpha: 1) // #ADB5BD
                : UIColor(red: 0.42, green: 0.46, blue: 0.49, alpha: 1) // #6C757D
        }
    )
}

// MARK: - Typography

struct FRTypography {
    static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
    static let title = Font.system(size: 24, weight: .semibold, design: .rounded)
    static let title2 = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let headline = Font.system(size: 18, weight: .semibold, design: .rounded)
    static let body = Font.system(size: 16, weight: .regular, design: .default)
    static let callout = Font.system(size: 15, weight: .medium, design: .default)
    static let caption = Font.system(size: 13, weight: .regular, design: .default)
    static let bigNumber = Font.system(size: 48, weight: .bold, design: .rounded)
    static let midRunLabel = Font.system(size: 22, weight: .bold, design: .rounded)
    static let runTimer = Font.system(size: 56, weight: .bold, design: .monospaced)
}

// MARK: - Spacing

struct FRSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radii

struct FRRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let pill: CGFloat = 50
}
