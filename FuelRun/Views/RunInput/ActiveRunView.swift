import SwiftUI

struct ActiveRunView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ActiveRunViewModel
    @State private var showEndConfirm = false

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(distanceKm: Double, plannedDurationMinutes: Double, userWeightKg: Double) {
        _viewModel = State(initialValue: ActiveRunViewModel(
            distanceKm: distanceKm,
            plannedDurationMinutes: plannedDurationMinutes,
            userWeightKg: userWeightKg
        ))
    }

    var body: some View {
        ZStack {
            Color.frBackground.ignoresSafeArea()

            VStack(spacing: FRSpacing.lg) {
                // Top bar
                HStack {
                    Button("End Run") {
                        showEndConfirm = true
                    }
                    .font(FRTypography.callout)
                    .foregroundStyle(Color.frDeficit)

                    Spacer()

                    // Pause/Resume
                    Button {
                        if viewModel.isPaused {
                            viewModel.resume()
                        } else {
                            viewModel.pause()
                        }
                    } label: {
                        Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(Color.frTextPrimary)
                    }
                }
                .padding(.horizontal, FRSpacing.md)

                Spacer()

                // Timer
                VStack(spacing: FRSpacing.sm) {
                    Text(viewModel.elapsedFormatted)
                        .font(FRTypography.runTimer)
                        .foregroundStyle(Color.frTextPrimary)
                        .monospacedDigit()

                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.frSurface)
                                .frame(height: 8)
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.frPrimary)
                                .frame(width: geo.size.width * viewModel.progress, height: 8)
                                .animation(.linear(duration: 1), value: viewModel.progress)
                        }
                    }
                    .frame(height: 8)
                    .padding(.horizontal, FRSpacing.xl)

                    Text("\(Int(viewModel.progress * 100))% complete")
                        .font(FRTypography.caption)
                        .foregroundStyle(Color.frTextSecondary)
                }

                // Stats row
                HStack(spacing: FRSpacing.xl) {
                    runStat(value: "\(viewModel.distanceKm.formatted(decimals: 1))", unit: "km", label: "Distance")
                    runStat(value: viewModel.currentPace, unit: "", label: "Pace")
                    runStat(value: "\(viewModel.fuelsTaken)", unit: "", label: "Fuels")
                }

                Spacer()

                // Next fuel countdown
                if let nextFuel = viewModel.nextFuelIn {
                    CardView {
                        VStack(spacing: FRSpacing.sm) {
                            Text("Next Fuel In")
                                .font(FRTypography.callout)
                                .foregroundStyle(Color.frTextSecondary)
                            Text(nextFuel)
                                .font(FRTypography.title)
                                .foregroundStyle(Color.frSecondary)
                            Text("Target: \(viewModel.carbsPerHourTarget)")
                                .font(FRTypography.caption)
                                .foregroundStyle(Color.frTextSecondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, FRSpacing.md)
                }

                // Quick fuel button
                PillButton(
                    title: "I Took Fuel",
                    icon: "bolt.fill",
                    color: .frSecondary,
                    isLarge: true
                ) {
                    viewModel.fuelsTaken += 1
                }
                .padding(.horizontal, FRSpacing.md)

                Spacer()
                    .frame(height: FRSpacing.lg)
            }

            // Fuel Alert Overlay
            if viewModel.showFuelAlert, let reminder = viewModel.currentReminder {
                fuelAlertOverlay(reminder)
            }
        }
        .onAppear { viewModel.start() }
        .onReceive(timer) { _ in viewModel.tick() }
        .alert("End Run?", isPresented: $showEndConfirm) {
            Button("End Run", role: .destructive) { dismiss() }
            Button("Continue", role: .cancel) {}
        } message: {
            Text("Your run will be saved with the current duration.")
        }
        .statusBarHidden()
    }

    // MARK: - Subviews

    private func runStat(value: String, unit: String, label: String) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                Text(value)
                    .font(FRTypography.title2)
                    .foregroundStyle(Color.frTextPrimary)
                if !unit.isEmpty {
                    Text(unit)
                        .font(FRTypography.caption)
                        .foregroundStyle(Color.frTextSecondary)
                }
            }
            Text(label)
                .font(FRTypography.caption)
                .foregroundStyle(Color.frTextSecondary)
        }
    }

    private func fuelAlertOverlay(_ reminder: FuelReminder) -> some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: FRSpacing.lg) {
                Image(systemName: "bolt.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(Color.frSecondary)

                Text("Time to Fuel!")
                    .font(FRTypography.largeTitle)
                    .foregroundStyle(.white)

                Text("Take ~\(Int(reminder.suggestedCarbs))g carbs")
                    .font(FRTypography.title)
                    .foregroundStyle(.white.opacity(0.9))

                // Product suggestions
                VStack(spacing: FRSpacing.sm) {
                    ForEach(reminder.suggestedProducts) { product in
                        HStack {
                            Text(product.emoji)
                                .font(.title2)
                            Text(product.name)
                                .font(FRTypography.callout)
                                .foregroundStyle(.white)
                            Spacer()
                            Text(product.carbsGrams.carbsWithUnit)
                                .font(FRTypography.callout)
                                .foregroundStyle(Color.frAccent)
                        }
                        .padding(.horizontal, FRSpacing.md)
                    }
                }
                .padding(FRSpacing.md)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: FRRadius.md))

                HStack(spacing: FRSpacing.md) {
                    PillButton(title: "Took It!", icon: "checkmark", color: .frOptimal) {
                        viewModel.acknowledgeFuel()
                    }
                    PillButtonOutline(title: "Skip", color: .white) {
                        viewModel.skipFuel()
                    }
                }
            }
            .padding(FRSpacing.xl)
        }
        .transition(.opacity)
    }
}
