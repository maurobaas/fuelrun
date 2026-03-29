import SwiftUI

struct PillButton: View {
    let title: String
    var icon: String? = nil
    var color: Color = .frPrimary
    var textColor: Color = .white
    var isLarge: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: FRSpacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: isLarge ? 22 : 18, weight: .semibold))
                }
                Text(title)
                    .font(isLarge ? FRTypography.midRunLabel : FRTypography.headline)
            }
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity, minHeight: isLarge ? 64 : 52)
            .background(color)
            .clipShape(Capsule())
        }
    }
}

struct PillButtonOutline: View {
    let title: String
    var icon: String? = nil
    var color: Color = .frPrimary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: FRSpacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                }
                Text(title)
                    .font(FRTypography.headline)
            }
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(
                Capsule()
                    .strokeBorder(color, lineWidth: 2)
            )
        }
    }
}

#Preview {
    VStack(spacing: FRSpacing.md) {
        PillButton(title: "Log Food", icon: "plus.circle.fill", color: .frPrimary) {}
        PillButton(title: "Take Fuel Now", icon: "bolt.fill", color: .frSecondary, isLarge: true) {}
        PillButtonOutline(title: "View Details", icon: "chevron.right", color: .frPrimary) {}
    }
    .padding()
    .background(Color.frBackground)
}
