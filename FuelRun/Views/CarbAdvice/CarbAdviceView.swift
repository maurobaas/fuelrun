import SwiftUI
import SwiftData

struct CarbAdviceView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var viewModel = CarbAdviceViewModel()

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: FRSpacing.md) {
                    if viewModel.runs.isEmpty {
                        noRunsView
                    } else {
                        // Run picker
                        if viewModel.runs.count > 1 {
                            runPicker
                        }

                        if let run = viewModel.selectedRun, let rec = viewModel.recommendation {
                            runHeader(run)

                            // Pre-run advice
                            preRunCard(rec)

                            // During-run advice
                            if rec.duringRunPerHour.max > 0 {
                                duringRunCard(rec)
                            }

                            // Post-run advice
                            postRunCard(rec)

                            // Total comparison
                            totalComparisonCard(rec)
                        }
                    }
                }
                .padding(.horizontal, FRSpacing.md)
                .padding(.bottom, FRSpacing.xl)
            }
            .background(Color.frBackground)
            .navigationTitle("Fuel Advice")
            .onAppear { refresh() }
        }
    }

    // MARK: - Sections

    private var noRunsView: some View {
        VStack(spacing: FRSpacing.md) {
            Image(systemName: "figure.run.circle")
                .font(.system(size: 56))
                .foregroundStyle(Color.frTextSecondary.opacity(0.4))
            Text("No upcoming runs")
                .font(FRTypography.headline)
                .foregroundStyle(Color.frTextSecondary)
            Text("Add a planned run to get personalized fuel advice")
                .font(FRTypography.body)
                .foregroundStyle(Color.frTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, FRSpacing.xxl)
    }

    private var runPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: FRSpacing.sm) {
                ForEach(viewModel.runs) { run in
                    Button {
                        if let profile {
                            viewModel.selectRun(run, profile: profile)
                        }
                    } label: {
                        VStack(spacing: 2) {
                            Text(run.distanceFormatted)
                                .font(FRTypography.callout)
                                .fontWeight(.semibold)
                            Text(run.date.relativeString)
                                .font(FRTypography.caption)
                        }
                        .foregroundStyle(
                            viewModel.selectedRun?.id == run.id ? .white : Color.frTextPrimary
                        )
                        .padding(.horizontal, FRSpacing.md)
                        .padding(.vertical, FRSpacing.sm)
                        .background(
                            viewModel.selectedRun?.id == run.id ? Color.frPrimary : Color.frCardBg
                        )
                        .clipShape(Capsule())
                    }
                }
            }
        }
    }

    private func runHeader(_ run: RunEntry) -> some View {
        CardView {
            HStack {
                VStack(alignment: .leading, spacing: FRSpacing.xs) {
                    Text(run.distanceFormatted)
                        .font(FRTypography.title)
                        .foregroundStyle(Color.frTextPrimary)
                    Text("\(run.durationFormatted) at \(run.paceFormatted)")
                        .font(FRTypography.body)
                        .foregroundStyle(Color.frTextSecondary)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text(run.date.relativeString)
                        .font(FRTypography.callout)
                        .foregroundStyle(Color.frTextSecondary)
                }
            }
        }
    }

    private func preRunCard(_ rec: CarbRecommendation) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: FRSpacing.md) {
                HStack {
                    Image(systemName: "sunrise.fill")
                        .foregroundStyle(Color.frAccent)
                    Text("Before Your Run")
                        .font(FRTypography.headline)
                        .foregroundStyle(Color.frTextPrimary)
                }

                Text("Eat \(Int(rec.preRun.min))-\(Int(rec.preRun.max))g carbs 1-4 hours before")
                    .font(FRTypography.body)
                    .foregroundStyle(Color.frTextSecondary)

                if let comp = viewModel.preRunComparison {
                    FuelGaugeView(
                        current: comp.actual,
                        min: rec.preRun.min,
                        max: rec.preRun.max,
                        label: "Pre-run intake"
                    )
                }

                // Suggestions
                Text("Good options:")
                    .font(FRTypography.callout)
                    .foregroundStyle(Color.frTextSecondary)
                preRunSuggestions
            }
        }
    }

    private var preRunSuggestions: some View {
        VStack(spacing: FRSpacing.xs) {
            suggestionRow("Oatmeal with banana", "30g", "🥣")
            suggestionRow("Toast with honey", "35g", "🍞")
            suggestionRow("Pasta with light sauce", "50g", "🍝")
            suggestionRow("Bagel with jam", "55g", "🥯")
        }
    }

    private func duringRunCard(_ rec: CarbRecommendation) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: FRSpacing.md) {
                HStack {
                    Image(systemName: "figure.run")
                        .foregroundStyle(Color.frSecondary)
                    Text("During Your Run")
                        .font(FRTypography.headline)
                        .foregroundStyle(Color.frTextPrimary)
                }

                Text("Target \(Int(rec.duringRunPerHour.min))-\(Int(rec.duringRunPerHour.max))g/hour")
                    .font(FRTypography.title2)
                    .foregroundStyle(Color.frSecondary)

                if let comp = viewModel.duringRunComparison {
                    FuelGaugeView(
                        current: comp.actual,
                        min: rec.duringRun.min,
                        max: rec.duringRun.max,
                        label: "During-run intake"
                    )
                }

                // Fuel schedule
                if !viewModel.fuelSchedule.isEmpty {
                    Text("Fueling Schedule")
                        .font(FRTypography.callout)
                        .foregroundStyle(Color.frTextSecondary)

                    ForEach(viewModel.fuelSchedule) { reminder in
                        HStack {
                            Text(reminder.timeLabel)
                                .font(FRTypography.callout)
                                .fontWeight(.semibold)
                                .foregroundStyle(Color.frSecondary)
                                .frame(width: 50, alignment: .leading)

                            Text("~\(Int(reminder.suggestedCarbs))g")
                                .font(FRTypography.callout)
                                .foregroundStyle(Color.frTextPrimary)

                            Spacer()

                            if let product = reminder.suggestedProducts.first {
                                Text("\(product.emoji) \(product.name)")
                                    .font(FRTypography.caption)
                                    .foregroundStyle(Color.frTextSecondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                Divider()

                // Quick product suggestions
                Text("Fuel Options")
                    .font(FRTypography.callout)
                    .foregroundStyle(Color.frTextSecondary)

                fuelProductGrid
            }
        }
    }

    private var fuelProductGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: FRSpacing.sm) {
            ForEach(FuelProductCatalog.products.prefix(6)) { product in
                FuelProductCard(product: product)
            }
        }
    }

    private func postRunCard(_ rec: CarbRecommendation) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: FRSpacing.md) {
                HStack {
                    Image(systemName: "sunset.fill")
                        .foregroundStyle(Color.frPrimary)
                    Text("After Your Run")
                        .font(FRTypography.headline)
                        .foregroundStyle(Color.frTextPrimary)
                }

                Text("Eat \(Int(rec.postRun.min))-\(Int(rec.postRun.max))g carbs within 30 minutes")
                    .font(FRTypography.body)
                    .foregroundStyle(Color.frTextSecondary)

                if let comp = viewModel.postRunComparison {
                    FuelGaugeView(
                        current: comp.actual,
                        min: rec.postRun.min,
                        max: rec.postRun.max,
                        label: "Post-run intake"
                    )
                }

                Text("Recovery options:")
                    .font(FRTypography.callout)
                    .foregroundStyle(Color.frTextSecondary)

                VStack(spacing: FRSpacing.xs) {
                    suggestionRow("Chocolate milk (500ml)", "50g", "🥛")
                    suggestionRow("Rice with chicken", "70g", "🍚")
                    suggestionRow("Smoothie with banana & oats", "55g", "🥤")
                    suggestionRow("Recovery shake", "40g", "💪")
                }
            }
        }
    }

    private func totalComparisonCard(_ rec: CarbRecommendation) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: FRSpacing.md) {
                Text("Total Fuel Summary")
                    .font(FRTypography.headline)
                    .foregroundStyle(Color.frTextPrimary)

                FuelGaugeView(
                    current: viewModel.todayCarbs,
                    min: rec.totalRecommended.min,
                    max: rec.totalRecommended.max,
                    label: "Total carbs for run day"
                )
            }
        }
    }

    // MARK: - Helpers

    private func suggestionRow(_ name: String, _ carbs: String, _ emoji: String) -> some View {
        HStack(spacing: FRSpacing.sm) {
            Text(emoji)
            Text(name)
                .font(FRTypography.callout)
                .foregroundStyle(Color.frTextPrimary)
            Spacer()
            Text(carbs)
                .font(FRTypography.callout)
                .fontWeight(.semibold)
                .foregroundStyle(Color.frPrimary)
        }
        .padding(.vertical, 2)
    }

    private func refresh() {
        guard let profile else { return }
        viewModel.load(modelContext: modelContext, profile: profile)
    }
}
