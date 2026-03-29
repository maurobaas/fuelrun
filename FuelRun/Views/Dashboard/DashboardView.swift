import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var viewModel = DashboardViewModel()

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: FRSpacing.md) {
                    // Greeting
                    headerSection

                    // Daily Carb Progress
                    DailyCarbCard(
                        current: viewModel.dailyCarbs,
                        target: viewModel.dailyCarbTarget
                    )

                    // Next Run Needs
                    if let run = viewModel.nextRun,
                       let rec = viewModel.nextRunRecommendation {
                        RunNeedsCard(run: run, recommendation: rec)
                    }

                    // Fueling Status
                    if let status = viewModel.fuelStatus {
                        FuelingStatusCard(comparison: status)
                    }

                    // Quick Actions
                    quickActions

                    // Recent Activity
                    if !viewModel.todayLogs.isEmpty {
                        recentLogsSection
                    }
                }
                .padding(.horizontal, FRSpacing.md)
                .padding(.bottom, FRSpacing.xl)
            }
            .background(Color.frBackground)
            .navigationTitle("FuelRun")
            .onAppear { refresh() }
            .refreshable { refresh() }
        }
    }

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: FRSpacing.xs) {
                Text(greeting)
                    .font(FRTypography.title)
                    .foregroundStyle(Color.frTextPrimary)
                Text(Date().shortDateString)
                    .font(FRTypography.body)
                    .foregroundStyle(Color.frTextSecondary)
            }
            Spacer()
            Image(systemName: "flame.fill")
                .font(.system(size: 32))
                .foregroundStyle(Color.frSecondary)
        }
        .padding(.top, FRSpacing.sm)
    }

    private var quickActions: some View {
        HStack(spacing: FRSpacing.md) {
            NavigationLink {
                FoodTrackingView()
            } label: {
                quickActionTile(icon: "plus.circle.fill", title: "Log Food", color: .frPrimary)
            }

            NavigationLink {
                RunInputView()
            } label: {
                quickActionTile(icon: "figure.run", title: "New Run", color: .frSecondary)
            }
        }
    }

    private func quickActionTile(icon: String, title: String, color: Color) -> some View {
        CardView {
            VStack(spacing: FRSpacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundStyle(color)
                Text(title)
                    .font(FRTypography.callout)
                    .foregroundStyle(Color.frTextPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, FRSpacing.sm)
        }
    }

    private var recentLogsSection: some View {
        VStack(alignment: .leading, spacing: FRSpacing.sm) {
            Text("Recent Logs")
                .font(FRTypography.headline)
                .foregroundStyle(Color.frTextPrimary)

            ForEach(viewModel.todayLogs.prefix(3)) { log in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(log.foodName)
                            .font(FRTypography.callout)
                            .foregroundStyle(Color.frTextPrimary)
                        Text(log.loggedAt.timeString)
                            .font(FRTypography.caption)
                            .foregroundStyle(Color.frTextSecondary)
                    }
                    Spacer()
                    Text(log.totalCarbs.carbsWithUnit)
                        .font(FRTypography.headline)
                        .foregroundStyle(Color.frPrimary)
                }
                .padding(FRSpacing.sm)
                .background(Color.frCardBg)
                .clipShape(RoundedRectangle(cornerRadius: FRRadius.sm))
            }
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let name = profile?.name.isEmpty == false ? ", \(profile!.name)" : ""
        switch hour {
        case 5..<12: return "Good morning\(name)"
        case 12..<17: return "Good afternoon\(name)"
        default: return "Good evening\(name)"
        }
    }

    private func refresh() {
        guard let profile else { return }
        viewModel.load(modelContext: modelContext, profile: profile)
    }
}
