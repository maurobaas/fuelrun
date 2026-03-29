import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var currentPage = 0
    @State private var name: String = ""
    @State private var weightText: String = "70"
    @State private var useMetric = true
    @State private var weeklyRuns: Int = 3

    var body: some View {
        ZStack {
            Color.frBackground.ignoresSafeArea()

            TabView(selection: $currentPage) {
                welcomePage.tag(0)
                profilePage.tag(1)
                goalsPage.tag(2)
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        }
    }

    // MARK: - Page 1: Welcome

    private var welcomePage: some View {
        VStack(spacing: FRSpacing.xl) {
            Spacer()

            Image(systemName: "flame.fill")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.frSecondary, .frAccent],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: FRSpacing.sm) {
                Text("FuelRun")
                    .font(FRTypography.largeTitle)
                    .foregroundStyle(Color.frTextPrimary)

                Text("Fuel smarter. Run stronger.")
                    .font(FRTypography.title2)
                    .foregroundStyle(Color.frTextSecondary)
            }

            VStack(alignment: .leading, spacing: FRSpacing.md) {
                featureRow(icon: "fork.knife", title: "Track your carbs", subtitle: "Log food easily with barcode scanning")
                featureRow(icon: "figure.run", title: "Plan your runs", subtitle: "Get science-based fuel recommendations")
                featureRow(icon: "bolt.fill", title: "Fuel in real-time", subtitle: "Mid-run reminders so you never bonk")
            }
            .padding(.horizontal, FRSpacing.lg)

            Spacer()

            PillButton(title: "Get Started", icon: "arrow.right", color: .frPrimary, isLarge: true) {
                withAnimation { currentPage = 1 }
            }
            .padding(.horizontal, FRSpacing.lg)
            .padding(.bottom, FRSpacing.xl)
        }
    }

    // MARK: - Page 2: Profile Setup

    private var profilePage: some View {
        VStack(spacing: FRSpacing.xl) {
            Spacer()

            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(Color.frPrimary)

            Text("About You")
                .font(FRTypography.title)
                .foregroundStyle(Color.frTextPrimary)

            Text("We'll use this to personalize your fuel recommendations")
                .font(FRTypography.body)
                .foregroundStyle(Color.frTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, FRSpacing.lg)

            VStack(spacing: FRSpacing.lg) {
                // Name
                VStack(alignment: .leading, spacing: FRSpacing.xs) {
                    Text("Your Name")
                        .font(FRTypography.callout)
                        .foregroundStyle(Color.frTextSecondary)
                    TextField("Name (optional)", text: $name)
                        .font(FRTypography.body)
                        .padding(FRSpacing.md)
                        .background(Color.frCardBg)
                        .clipShape(RoundedRectangle(cornerRadius: FRRadius.sm))
                }

                // Weight
                VStack(alignment: .leading, spacing: FRSpacing.xs) {
                    Text("Body Weight")
                        .font(FRTypography.callout)
                        .foregroundStyle(Color.frTextSecondary)
                    HStack {
                        TextField("Weight", text: $weightText)
                            .keyboardType(.decimalPad)
                            .font(FRTypography.body)
                            .padding(FRSpacing.md)
                            .background(Color.frCardBg)
                            .clipShape(RoundedRectangle(cornerRadius: FRRadius.sm))

                        Picker("Units", selection: $useMetric) {
                            Text("kg").tag(true)
                            Text("lbs").tag(false)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 100)
                    }
                    Text("Used to calculate carb needs per kg body weight")
                        .font(FRTypography.caption)
                        .foregroundStyle(Color.frTextSecondary)
                }
            }
            .padding(.horizontal, FRSpacing.lg)

            Spacer()

            PillButton(title: "Continue", icon: "arrow.right", color: .frPrimary, isLarge: true) {
                withAnimation { currentPage = 2 }
            }
            .padding(.horizontal, FRSpacing.lg)
            .padding(.bottom, FRSpacing.xl)
        }
    }

    // MARK: - Page 3: Goals

    private var goalsPage: some View {
        VStack(spacing: FRSpacing.xl) {
            Spacer()

            Image(systemName: "target")
                .font(.system(size: 60))
                .foregroundStyle(Color.frSecondary)

            Text("Your Running Goals")
                .font(FRTypography.title)
                .foregroundStyle(Color.frTextPrimary)

            VStack(spacing: FRSpacing.lg) {
                Text("How often do you run per week?")
                    .font(FRTypography.body)
                    .foregroundStyle(Color.frTextSecondary)

                HStack(spacing: FRSpacing.sm) {
                    ForEach([1, 2, 3, 4, 5, 6, 7], id: \.self) { count in
                        Button {
                            weeklyRuns = count
                        } label: {
                            Text("\(count)")
                                .font(FRTypography.headline)
                                .frame(width: 44, height: 44)
                                .background(weeklyRuns == count ? Color.frPrimary : Color.frCardBg)
                                .foregroundStyle(weeklyRuns == count ? .white : Color.frTextPrimary)
                                .clipShape(Circle())
                        }
                    }
                }

                Text("\(weeklyRuns) runs per week")
                    .font(FRTypography.callout)
                    .foregroundStyle(Color.frPrimary)
            }
            .padding(.horizontal, FRSpacing.lg)

            Spacer()

            PillButton(title: "Start Fueling!", icon: "flame.fill", color: .frSecondary, isLarge: true) {
                completeOnboarding()
            }
            .padding(.horizontal, FRSpacing.lg)
            .padding(.bottom, FRSpacing.xl)
        }
    }

    // MARK: - Helpers

    private func featureRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: FRSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundStyle(Color.frPrimary)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(FRTypography.callout)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.frTextPrimary)
                Text(subtitle)
                    .font(FRTypography.caption)
                    .foregroundStyle(Color.frTextSecondary)
            }
        }
    }

    private func completeOnboarding() {
        var weightKg = Double(weightText) ?? 70.0
        if !useMetric {
            weightKg = weightKg * 0.453592 // lbs to kg
        }

        let profile = UserProfile(
            name: name,
            weightKg: weightKg,
            preferredUnits: useMetric ? "metric" : "imperial",
            weeklyRunGoalCount: weeklyRuns,
            hasCompletedOnboarding: true
        )
        modelContext.insert(profile)
        try? modelContext.save()
    }
}

#Preview {
    OnboardingView()
        .modelContainer(SampleData.previewContainer)
}
