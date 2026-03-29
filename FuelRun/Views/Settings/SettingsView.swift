import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var weightText: String = ""
    @State private var notificationsEnabled = false
    @State private var showResetConfirm = false

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            Form {
                // Profile
                Section {
                    if let profile {
                        HStack {
                            Text("Name")
                            Spacer()
                            TextField("Name", text: Binding(
                                get: { profile.name },
                                set: { profile.name = $0 }
                            ))
                            .multilineTextAlignment(.trailing)
                            .foregroundStyle(Color.frTextSecondary)
                        }

                        HStack {
                            Text("Weight")
                            Spacer()
                            TextField("kg", text: $weightText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 60)
                                .onChange(of: weightText) { _, newVal in
                                    if let w = Double(newVal) {
                                        profile.weightKg = w
                                    }
                                }
                            Text(profile.isMetric ? "kg" : "lbs")
                                .foregroundStyle(Color.frTextSecondary)
                        }

                        Picker("Units", selection: Binding(
                            get: { profile.preferredUnits },
                            set: { profile.preferredUnits = $0 }
                        )) {
                            Text("Metric (km, kg)").tag("metric")
                            Text("Imperial (mi, lbs)").tag("imperial")
                        }

                        Stepper("Weekly run goal: \(profile.weeklyRunGoalCount)", value: Binding(
                            get: { profile.weeklyRunGoalCount },
                            set: { profile.weeklyRunGoalCount = $0 }
                        ), in: 1...14)
                    }
                } header: {
                    Text("Profile")
                }

                // Notifications
                Section {
                    Toggle("Fuel Reminders", isOn: $notificationsEnabled)
                        .tint(Color.frPrimary)
                        .onChange(of: notificationsEnabled) { _, enabled in
                            if enabled {
                                Task {
                                    notificationsEnabled = await NotificationManager.shared.requestPermission()
                                }
                            }
                        }

                    if notificationsEnabled {
                        Text("You'll get reminders to fuel during runs and before scheduled runs")
                            .font(FRTypography.caption)
                            .foregroundStyle(Color.frTextSecondary)
                    }
                } header: {
                    Text("Notifications")
                }

                // Insights
                Section {
                    NavigationLink("Weekly Insights") {
                        WeeklyInsightsView()
                    }
                } header: {
                    Text("Reports")
                }

                // About
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(Color.frTextSecondary)
                    }

                    HStack {
                        Text("Nutrition Data")
                        Spacer()
                        Text("ACSM / ISSN Guidelines")
                            .foregroundStyle(Color.frTextSecondary)
                            .font(FRTypography.caption)
                    }
                } header: {
                    Text("About")
                }

                // Data
                Section {
                    Button("Load Sample Data") {
                        SampleData.populateSampleData(context: modelContext)
                    }
                    .foregroundStyle(Color.frPrimary)

                    Button("Reset All Data") {
                        showResetConfirm = true
                    }
                    .foregroundStyle(Color.frDeficit)
                } header: {
                    Text("Data")
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                if let profile {
                    weightText = profile.weightKg.formatted(decimals: 1)
                }
                Task {
                    notificationsEnabled = await NotificationManager.shared.checkPermission()
                }
            }
            .alert("Reset All Data?", isPresented: $showResetConfirm) {
                Button("Reset", role: .destructive) {
                    resetAllData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will delete all food logs, runs, and your profile. This cannot be undone.")
            }
        }
    }

    private func resetAllData() {
        do {
            try modelContext.delete(model: FuelLog.self)
            try modelContext.delete(model: FoodItem.self)
            try modelContext.delete(model: RunEntry.self)
            try modelContext.delete(model: UserProfile.self)
            try modelContext.save()
        } catch {
            print("Failed to reset data: \(error)")
        }
    }
}
