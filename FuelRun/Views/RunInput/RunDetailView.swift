import SwiftUI
import SwiftData

struct RunDetailView: View {
    let run: RunEntry
    @Query private var profiles: [UserProfile]

    private var profile: UserProfile? { profiles.first }

    private var recommendation: CarbRecommendation? {
        guard let profile else { return nil }
        return CarbRecommendationEngine.recommend(run: run, userWeightKg: profile.weightKg)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: FRSpacing.lg) {
                // Run stats
                CardView {
                    VStack(spacing: FRSpacing.md) {
                        HStack {
                            Image(systemName: run.isCompleted ? "checkmark.circle.fill" : "clock.fill")
                                .foregroundStyle(run.isCompleted ? Color.frOptimal : Color.frAccent)
                            Text(run.isCompleted ? "Completed" : "Planned")
                                .font(FRTypography.callout)
                                .foregroundStyle(Color.frTextSecondary)
                            Spacer()
                            Text(run.date.shortDateString)
                                .font(FRTypography.caption)
                                .foregroundStyle(Color.frTextSecondary)
                        }

                        HStack(spacing: FRSpacing.xl) {
                            statBlock(value: run.distanceFormatted, label: "Distance")
                            statBlock(value: run.durationFormatted, label: "Duration")
                            statBlock(value: run.paceFormatted, label: "Pace")
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                // Fuel recommendations
                if let rec = recommendation {
                    CardView {
                        VStack(alignment: .leading, spacing: FRSpacing.md) {
                            Text("Fuel Recommendations")
                                .font(FRTypography.headline)
                                .foregroundStyle(Color.frTextPrimary)

                            fuelRow("Pre-Run", rec.preRun, .frAccent)
                            fuelRow("During Run", rec.duringRun, .frSecondary)
                            fuelRow("Post-Run", rec.postRun, .frPrimary)

                            Divider()

                            fuelRow("Total", rec.totalRecommended, .frTextPrimary)
                        }
                    }

                    // During-run rate
                    if rec.duringRunPerHour.max > 0 {
                        CardView {
                            VStack(alignment: .leading, spacing: FRSpacing.sm) {
                                Text("During-Run Fueling Rate")
                                    .font(FRTypography.headline)
                                    .foregroundStyle(Color.frTextPrimary)
                                Text("\(Int(rec.duringRunPerHour.min))-\(Int(rec.duringRunPerHour.max)) g/hour")
                                    .font(FRTypography.title)
                                    .foregroundStyle(Color.frSecondary)
                                Text("Take \(Int(rec.duringRunPerHour.midpoint / 3))g every 20 minutes")
                                    .font(FRTypography.body)
                                    .foregroundStyle(Color.frTextSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }

                // Logged fuel for this run
                if let logs = run.fuelLogs, !logs.isEmpty {
                    CardView {
                        VStack(alignment: .leading, spacing: FRSpacing.sm) {
                            Text("Logged Fuel")
                                .font(FRTypography.headline)
                                .foregroundStyle(Color.frTextPrimary)

                            ForEach(logs) { log in
                                HStack {
                                    Text(log.foodName)
                                        .font(FRTypography.callout)
                                        .foregroundStyle(Color.frTextPrimary)
                                    Spacer()
                                    Text(log.totalCarbs.carbsWithUnit)
                                        .font(FRTypography.callout)
                                        .foregroundStyle(Color.frPrimary)
                                }
                            }

                            Divider()

                            HStack {
                                Text("Total Logged")
                                    .font(FRTypography.callout)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Color.frTextPrimary)
                                Spacer()
                                Text(run.totalLoggedCarbs.carbsWithUnit)
                                    .font(FRTypography.headline)
                                    .foregroundStyle(Color.frPrimary)
                            }
                        }
                    }
                }

                // Notes
                if let notes = run.notes, !notes.isEmpty {
                    CardView {
                        VStack(alignment: .leading, spacing: FRSpacing.sm) {
                            Text("Notes")
                                .font(FRTypography.headline)
                                .foregroundStyle(Color.frTextPrimary)
                            Text(notes)
                                .font(FRTypography.body)
                                .foregroundStyle(Color.frTextSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.horizontal, FRSpacing.md)
            .padding(.bottom, FRSpacing.xl)
        }
        .background(Color.frBackground)
        .navigationTitle("Run Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func statBlock(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(FRTypography.title2)
                .foregroundStyle(Color.frTextPrimary)
            Text(label)
                .font(FRTypography.caption)
                .foregroundStyle(Color.frTextSecondary)
        }
    }

    private func fuelRow(_ label: String, _ range: CarbRange, _ color: Color) -> some View {
        HStack {
            Text(label)
                .font(FRTypography.callout)
                .foregroundStyle(Color.frTextSecondary)
            Spacer()
            Text("\(Int(range.min))-\(Int(range.max))g")
                .font(FRTypography.callout)
                .fontWeight(.semibold)
                .foregroundStyle(color)
        }
    }
}
