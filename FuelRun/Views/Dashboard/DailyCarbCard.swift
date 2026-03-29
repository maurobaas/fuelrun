import SwiftUI

struct DailyCarbCard: View {
    let current: Double
    let target: CarbRange

    private var progress: Double {
        guard target.midpoint > 0 else { return 0 }
        return min(current / target.midpoint, 1.0)
    }

    private var statusColor: Color {
        if current < target.min { return .frDeficit }
        if current > target.max { return .frSurplus }
        return .frOptimal
    }

    var body: some View {
        CardView {
            VStack(spacing: FRSpacing.md) {
                HStack {
                    Text("Daily Carbs")
                        .font(FRTypography.headline)
                        .foregroundStyle(Color.frTextPrimary)
                    Spacer()
                    Text("\(Int(target.min))-\(Int(target.max))g goal")
                        .font(FRTypography.caption)
                        .foregroundStyle(Color.frTextSecondary)
                }

                ZStack {
                    // Background ring
                    Circle()
                        .stroke(Color.frSurface, lineWidth: 14)
                        .frame(width: 140, height: 140)

                    // Progress ring
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            statusColor,
                            style: StrokeStyle(lineWidth: 14, lineCap: .round)
                        )
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(duration: 0.8), value: progress)

                    // Center text
                    VStack(spacing: 2) {
                        Text("\(Int(current))")
                            .font(FRTypography.bigNumber)
                            .foregroundStyle(Color.frTextPrimary)
                        Text("grams")
                            .font(FRTypography.caption)
                            .foregroundStyle(Color.frTextSecondary)
                    }
                }

                // Status label
                HStack(spacing: FRSpacing.xs) {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 8, height: 8)
                    Text(statusLabel)
                        .font(FRTypography.callout)
                        .foregroundStyle(statusColor)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var statusLabel: String {
        if current < target.min {
            return "\(Int(target.min - current))g below target"
        }
        if current > target.max {
            return "\(Int(current - target.max))g above target"
        }
        return "On track!"
    }
}

#Preview {
    VStack {
        DailyCarbCard(current: 145, target: CarbRange(min: 200, max: 350))
        DailyCarbCard(current: 280, target: CarbRange(min: 200, max: 350))
        DailyCarbCard(current: 400, target: CarbRange(min: 200, max: 350))
    }
    .padding()
    .background(Color.frBackground)
}
