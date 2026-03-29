import SwiftUI

struct FuelingStatusCard: View {
    let comparison: FuelComparison

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: FRSpacing.md) {
                HStack {
                    Image(systemName: statusIcon)
                        .font(.system(size: 20))
                        .foregroundStyle(statusColor)
                    Text("Fueling Status")
                        .font(FRTypography.headline)
                        .foregroundStyle(Color.frTextPrimary)
                    Spacer()
                    Text(comparison.status.displayName)
                        .font(FRTypography.callout)
                        .fontWeight(.semibold)
                        .foregroundStyle(statusColor)
                }

                FuelGaugeView(
                    current: comparison.actual,
                    min: comparison.recommended.min,
                    max: comparison.recommended.max,
                    label: "Run fuel progress"
                )

                if comparison.status == .deficit && comparison.deficit > 0 {
                    HStack(spacing: FRSpacing.sm) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(Color.frDeficit)
                        Text("You need \(Int(comparison.deficit))g more carbs for your run")
                            .font(FRTypography.callout)
                            .foregroundStyle(Color.frTextPrimary)
                    }
                    .padding(FRSpacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.frDeficit.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: FRRadius.sm))
                }
            }
        }
    }

    private var statusIcon: String {
        switch comparison.status {
        case .deficit: return "arrow.down.circle.fill"
        case .optimal: return "checkmark.circle.fill"
        case .surplus: return "arrow.up.circle.fill"
        }
    }

    private var statusColor: Color {
        switch comparison.status {
        case .deficit: return .frDeficit
        case .optimal: return .frOptimal
        case .surplus: return .frSurplus
        }
    }
}
