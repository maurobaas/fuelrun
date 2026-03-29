import SwiftUI

struct FuelGaugeView: View {
    let current: Double
    let min: Double
    let max: Double
    let label: String

    private var fraction: Double {
        let range = max - 0
        guard range > 0 else { return 0 }
        return Swift.min(current / max, 1.5)
    }

    private var status: FuelGaugeStatus {
        if current < min {
            return .deficit
        } else if current > max {
            return .surplus
        }
        return .optimal
    }

    var body: some View {
        VStack(alignment: .leading, spacing: FRSpacing.sm) {
            HStack {
                Text(label)
                    .font(FRTypography.callout)
                    .foregroundStyle(Color.frTextSecondary)
                Spacer()
                Text(statusText)
                    .font(FRTypography.callout)
                    .fontWeight(.semibold)
                    .foregroundStyle(statusColor)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Track
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.frSurface)
                        .frame(height: 12)

                    // Optimal zone indicator
                    let minFrac = Swift.min(min / (max * 1.5), 1.0)
                    let maxFrac = Swift.min(max / (max * 1.5), 1.0)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.frOptimal.opacity(0.2))
                        .frame(width: geo.size.width * (maxFrac - minFrac), height: 12)
                        .offset(x: geo.size.width * minFrac)

                    // Fill bar
                    RoundedRectangle(cornerRadius: 6)
                        .fill(statusColor)
                        .frame(width: geo.size.width * Swift.min(fraction, 1.0), height: 12)
                }
            }
            .frame(height: 12)

            HStack {
                Text("\(Int(current))g eaten")
                    .font(FRTypography.caption)
                    .foregroundStyle(Color.frTextSecondary)
                Spacer()
                Text("\(Int(min))-\(Int(max))g target")
                    .font(FRTypography.caption)
                    .foregroundStyle(Color.frTextSecondary)
            }
        }
    }

    private var statusText: String {
        switch status {
        case .deficit:
            return "-\(Int(min - current))g deficit"
        case .optimal:
            return "On track"
        case .surplus:
            return "+\(Int(current - max))g surplus"
        }
    }

    private var statusColor: Color {
        switch status {
        case .deficit: return .frDeficit
        case .optimal: return .frOptimal
        case .surplus: return .frSurplus
        }
    }
}

enum FuelGaugeStatus {
    case deficit, optimal, surplus
}

#Preview {
    VStack(spacing: FRSpacing.lg) {
        FuelGaugeView(current: 45, min: 70, max: 120, label: "Pre-Run Carbs")
        FuelGaugeView(current: 90, min: 70, max: 120, label: "Daily Carbs")
        FuelGaugeView(current: 150, min: 70, max: 120, label: "Total Intake")
    }
    .padding()
    .background(Color.frBackground)
}
