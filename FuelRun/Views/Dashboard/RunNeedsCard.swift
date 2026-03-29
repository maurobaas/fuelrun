import SwiftUI

struct RunNeedsCard: View {
    let run: RunEntry
    let recommendation: CarbRecommendation

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: FRSpacing.md) {
                HStack {
                    Image(systemName: "figure.run")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.frSecondary)
                    Text("Next Run")
                        .font(FRTypography.headline)
                        .foregroundStyle(Color.frTextPrimary)
                    Spacer()
                    Text(run.date.relativeString)
                        .font(FRTypography.caption)
                        .foregroundStyle(Color.frTextSecondary)
                }

                HStack(spacing: FRSpacing.lg) {
                    statItem(value: run.distanceFormatted, label: "Distance")
                    statItem(value: run.durationFormatted, label: "Duration")
                    statItem(value: run.paceFormatted, label: "Pace")
                }

                Divider()
                    .background(Color.frSurface)

                Text("Fuel Needs")
                    .font(FRTypography.callout)
                    .foregroundStyle(Color.frTextSecondary)

                HStack(spacing: FRSpacing.md) {
                    fuelBadge(
                        label: "Before",
                        range: recommendation.preRun,
                        color: .frAccent
                    )
                    fuelBadge(
                        label: "During",
                        range: recommendation.duringRun,
                        color: .frSecondary
                    )
                    fuelBadge(
                        label: "After",
                        range: recommendation.postRun,
                        color: .frPrimary
                    )
                }
            }
        }
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(FRTypography.callout)
                .fontWeight(.semibold)
                .foregroundStyle(Color.frTextPrimary)
            Text(label)
                .font(FRTypography.caption)
                .foregroundStyle(Color.frTextSecondary)
        }
    }

    private func fuelBadge(label: String, range: CarbRange, color: Color) -> some View {
        VStack(spacing: FRSpacing.xs) {
            Text(label)
                .font(FRTypography.caption)
                .foregroundStyle(Color.frTextSecondary)
            Text("\(Int(range.min))-\(Int(range.max))g")
                .font(FRTypography.callout)
                .fontWeight(.bold)
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, FRSpacing.sm)
        .background(color.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: FRRadius.sm))
    }
}
