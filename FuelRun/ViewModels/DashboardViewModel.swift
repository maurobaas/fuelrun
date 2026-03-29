import Foundation
import SwiftData
import Observation

@Observable
final class DashboardViewModel {
    var dailyCarbs: Double = 0
    var dailyCarbTarget: CarbRange = .zero
    var nextRun: RunEntry?
    var nextRunRecommendation: CarbRecommendation?
    var fuelStatus: FuelComparison?
    var todayLogs: [FuelLog] = []
    var recentRuns: [RunEntry] = []

    func load(modelContext: ModelContext, profile: UserProfile) {
        loadTodayLogs(modelContext: modelContext)
        loadNextRun(modelContext: modelContext, profile: profile)
        loadRecentRuns(modelContext: modelContext)
        dailyCarbTarget = CarbRecommendationEngine.dailyCarbTarget(
            weightKg: profile.weightKg,
            runsPerWeek: profile.weeklyRunGoalCount
        )
    }

    private func loadTodayLogs(modelContext: ModelContext) {
        let today = Date().startOfDay
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let descriptor = FetchDescriptor<FuelLog>(
            predicate: #Predicate<FuelLog> { log in
                log.loggedAt >= today && log.loggedAt < tomorrow
            },
            sortBy: [SortDescriptor(\.loggedAt, order: .reverse)]
        )
        todayLogs = (try? modelContext.fetch(descriptor)) ?? []
        dailyCarbs = todayLogs.reduce(0) { $0 + $1.totalCarbs }
    }

    private func loadNextRun(modelContext: ModelContext, profile: UserProfile) {
        let now = Date()
        let descriptor = FetchDescriptor<RunEntry>(
            predicate: #Predicate<RunEntry> { run in
                run.isCompleted == false && run.date >= now
            },
            sortBy: [SortDescriptor(\.date)]
        )
        nextRun = try? modelContext.fetch(descriptor).first

        if let run = nextRun {
            let rec = CarbRecommendationEngine.recommend(run: run, userWeightKg: profile.weightKg)
            nextRunRecommendation = rec
            fuelStatus = CarbRecommendationEngine.compare(
                recommended: rec.totalRecommended,
                actualIntake: dailyCarbs
            )
        }
    }

    private func loadRecentRuns(modelContext: ModelContext) {
        let descriptor = FetchDescriptor<RunEntry>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        recentRuns = Array((try? modelContext.fetch(descriptor))?.prefix(5) ?? [])
    }
}
