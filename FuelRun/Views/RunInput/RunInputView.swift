import SwiftUI
import SwiftData

struct RunInputView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var viewModel = RunInputViewModel()
    @State private var showActiveRun = false

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: FRSpacing.lg) {
                    // New Run Form
                    newRunForm

                    // Fuel Preview
                    if let rec = viewModel.previewRecommendation {
                        fuelPreview(rec)
                    }

                    // Action Buttons
                    actionButtons

                    // Upcoming Runs
                    if !viewModel.upcomingRuns.isEmpty {
                        runSection(title: "Upcoming Runs", runs: viewModel.upcomingRuns, showComplete: true)
                    }

                    // Run History
                    if !viewModel.completedRuns.isEmpty {
                        runSection(title: "Run History", runs: Array(viewModel.completedRuns.prefix(10)), showComplete: false)
                    }
                }
                .padding(.horizontal, FRSpacing.md)
                .padding(.bottom, FRSpacing.xl)
            }
            .background(Color.frBackground)
            .navigationTitle("Runs")
            .fullScreenCover(isPresented: $showActiveRun) {
                ActiveRunView(
                    distanceKm: viewModel.distanceKm,
                    plannedDurationMinutes: viewModel.totalDurationMinutes,
                    userWeightKg: profile?.weightKg ?? 70
                )
            }
            .onAppear {
                if let profile { viewModel.load(modelContext: modelContext, profile: profile) }
            }
        }
    }

    // MARK: - New Run Form

    private var newRunForm: some View {
        CardView {
            VStack(alignment: .leading, spacing: FRSpacing.md) {
                Text("New Run")
                    .font(FRTypography.title2)
                    .foregroundStyle(Color.frTextPrimary)

                // Distance
                VStack(alignment: .leading, spacing: FRSpacing.xs) {
                    Text("Distance")
                        .font(FRTypography.callout)
                        .foregroundStyle(Color.frTextSecondary)
                    HStack {
                        Slider(value: $viewModel.distanceKm, in: 1...50, step: 0.5)
                            .tint(Color.frPrimary)
                        Text("\(viewModel.distanceKm, specifier: "%.1f") km")
                            .font(FRTypography.headline)
                            .foregroundStyle(Color.frPrimary)
                            .frame(width: 80, alignment: .trailing)
                    }
                }

                // Duration
                VStack(alignment: .leading, spacing: FRSpacing.xs) {
                    Text("Duration")
                        .font(FRTypography.callout)
                        .foregroundStyle(Color.frTextSecondary)
                    HStack(spacing: FRSpacing.md) {
                        HStack {
                            Picker("Hours", selection: $viewModel.durationHours) {
                                ForEach(0...6, id: \.self) { h in
                                    Text("\(h)h").tag(h)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 70, height: 100)
                            .clipped()
                        }

                        HStack {
                            Picker("Minutes", selection: $viewModel.durationMinutes) {
                                ForEach(Array(stride(from: 0, through: 55, by: 5)), id: \.self) { m in
                                    Text("\(m)m").tag(m)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 70, height: 100)
                            .clipped()
                        }

                        Spacer()

                        // Pace display
                        VStack(spacing: 2) {
                            Text(viewModel.estimatedPace)
                                .font(FRTypography.headline)
                                .foregroundStyle(Color.frSecondary)
                            Text("Pace")
                                .font(FRTypography.caption)
                                .foregroundStyle(Color.frTextSecondary)
                        }
                    }
                }

                // Date
                DatePicker("Date", selection: $viewModel.runDate, displayedComponents: [.date, .hourAndMinute])
                    .font(FRTypography.body)

                // Planned toggle
                Toggle(isOn: $viewModel.isPlanned) {
                    Text("Planned run")
                        .font(FRTypography.callout)
                        .foregroundStyle(Color.frTextPrimary)
                }
                .tint(Color.frPrimary)
            }
        }
    }

    // MARK: - Fuel Preview

    private func fuelPreview(_ rec: CarbRecommendation) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: FRSpacing.md) {
                HStack {
                    Image(systemName: "bolt.fill")
                        .foregroundStyle(Color.frAccent)
                    Text("Fuel Preview")
                        .font(FRTypography.headline)
                        .foregroundStyle(Color.frTextPrimary)
                }

                HStack(spacing: FRSpacing.md) {
                    fuelPreviewItem("Before", rec.preRun, .frAccent)
                    fuelPreviewItem("During", rec.duringRun, .frSecondary)
                    fuelPreviewItem("After", rec.postRun, .frPrimary)
                }

                if rec.duringRunPerHour.max > 0 {
                    HStack(spacing: FRSpacing.xs) {
                        Image(systemName: "info.circle")
                            .foregroundStyle(Color.frTextSecondary)
                        Text("\(Int(rec.duringRunPerHour.min))-\(Int(rec.duringRunPerHour.max))g/hour during run")
                            .font(FRTypography.caption)
                            .foregroundStyle(Color.frTextSecondary)
                    }
                }
            }
        }
    }

    private func fuelPreviewItem(_ label: String, _ range: CarbRange, _ color: Color) -> some View {
        VStack(spacing: FRSpacing.xs) {
            Text(label)
                .font(FRTypography.caption)
                .foregroundStyle(Color.frTextSecondary)
            Text("\(Int(range.midpoint))g")
                .font(FRTypography.title2)
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, FRSpacing.sm)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: FRRadius.sm))
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        VStack(spacing: FRSpacing.sm) {
            PillButton(title: "Save Run", icon: "checkmark.circle.fill", color: .frPrimary) {
                viewModel.saveRun(modelContext: modelContext)
                if let profile { viewModel.load(modelContext: modelContext, profile: profile) }
            }

            if viewModel.isPlanned {
                PillButton(title: "Start Run Now", icon: "play.fill", color: .frSecondary, isLarge: true) {
                    showActiveRun = true
                }
            }
        }
    }

    // MARK: - Run Lists

    private func runSection(title: String, runs: [RunEntry], showComplete: Bool) -> some View {
        VStack(alignment: .leading, spacing: FRSpacing.sm) {
            Text(title)
                .font(FRTypography.headline)
                .foregroundStyle(Color.frTextPrimary)

            ForEach(runs) { run in
                NavigationLink {
                    RunDetailView(run: run)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(run.distanceFormatted)
                                .font(FRTypography.callout)
                                .fontWeight(.semibold)
                                .foregroundStyle(Color.frTextPrimary)
                            Text("\(run.durationFormatted) - \(run.paceFormatted)")
                                .font(FRTypography.caption)
                                .foregroundStyle(Color.frTextSecondary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text(run.date.relativeString)
                                .font(FRTypography.caption)
                                .foregroundStyle(Color.frTextSecondary)
                            if showComplete {
                                Button("Complete") {
                                    viewModel.completeRun(run, modelContext: modelContext)
                                    if let profile { viewModel.load(modelContext: modelContext, profile: profile) }
                                }
                                .font(FRTypography.caption)
                                .foregroundStyle(Color.frPrimary)
                            }
                        }
                    }
                    .padding(FRSpacing.sm)
                    .background(Color.frCardBg)
                    .clipShape(RoundedRectangle(cornerRadius: FRRadius.sm))
                }
            }
        }
    }
}
