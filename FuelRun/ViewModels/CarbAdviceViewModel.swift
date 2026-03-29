import Foundation
import SwiftData
import Observation

@Observable
final class CarbAdviceViewModel {
    var selectedRun: RunEntry?
    var recommendation: CarbRecommendation?
    var fuelSchedule: [FuelReminder] = []
    var preRunComparison: FuelComparison?
    var duringRunComparison: FuelComparison?
    var postRunComparison: FuelComparison?
    var runs: [RunEntry] = []
    var todayCarbs: Double = 0

    func load(modelContext: ModelContext, profile: UserProfile) {
        // Load runs
        let now = Date()
        let descriptor = FetchDescriptor<RunEntry>(
            predicate: #Predicate<RunEntry> { run in
                run.isCompleted == false && run.date >= now
            },
            sortBy: [SortDescriptor(\.date)]
        )
        runs = (try? modelContext.fetch(descriptor)) ?? []
        if selectedRun == nil {
            selectedRun = runs.first
        }

        // Load today's carb total
        let today = Date().startOfDay
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let logDescriptor = FetchDescriptor<FuelLog>(
            predicate: #Predicate<FuelLog> { log in
                log.loggedAt >= today && log.loggedAt < tomorrow
            }
        )
        let logs = (try? modelContext.fetch(logDescriptor)) ?? []
        todayCarbs = logs.reduce(0) { $0 + $1.totalCarbs }

        // Calculate recommendation for selected run
        if let run = selectedRun {
            updateRecommendation(for: run, profile: profile, logs: logs)
        }
    }

    func selectRun(_ run: RunEntry, profile: UserProfile, logs: [FuelLog] = []) {
        selectedRun = run
        updateRecommendation(for: run, profile: profile, logs: logs)
    }

    private func updateRecommendation(for run: RunEntry, profile: UserProfile, logs: [FuelLog]) {
        let rec = CarbRecommendationEngine.recommend(run: run, userWeightKg: profile.weightKg)
        recommendation = rec

        // Fuel schedule
        fuelSchedule = CarbRecommendationEngine.fuelSchedule(
            durationMinutes: run.durationMinutes,
            carbsPerHour: rec.duringRunPerHour.midpoint
        )

        // Comparisons
        let preRunLogs = logs.filter { $0.mealContext == "preRun" }
        let duringLogs = logs.filter { $0.mealContext == "duringRun" }
        let postLogs = logs.filter { $0.mealContext == "postRun" }

        preRunComparison = CarbRecommendationEngine.compare(
            recommended: rec.preRun,
            actualIntake: preRunLogs.reduce(0) { $0 + $1.totalCarbs }
        )
        duringRunComparison = CarbRecommendationEngine.compare(
            recommended: rec.duringRun,
            actualIntake: duringLogs.reduce(0) { $0 + $1.totalCarbs }
        )
        postRunComparison = CarbRecommendationEngine.compare(
            recommended: rec.postRun,
            actualIntake: postLogs.reduce(0) { $0 + $1.totalCarbs }
        )
    }
}
