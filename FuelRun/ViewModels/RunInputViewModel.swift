import Foundation
import SwiftData
import Observation

@Observable
final class RunInputViewModel {
    var distanceKm: Double = 10.0
    var durationHours: Int = 0
    var durationMinutes: Int = 50
    var runDate: Date = Date()
    var isPlanned: Bool = true
    var notes: String = ""

    var runs: [RunEntry] = []
    var upcomingRuns: [RunEntry] = []
    var completedRuns: [RunEntry] = []

    var totalDurationMinutes: Double {
        Double(durationHours * 60 + durationMinutes)
    }

    var estimatedPace: String {
        guard distanceKm > 0, totalDurationMinutes > 0 else { return "--:--" }
        let pace = totalDurationMinutes / distanceKm
        return pace.paceString + " /km"
    }

    var previewRecommendation: CarbRecommendation? {
        guard totalDurationMinutes > 0 else { return nil }
        let tempRun = RunEntry(
            distanceKm: distanceKm,
            durationMinutes: totalDurationMinutes,
            date: runDate,
            isCompleted: !isPlanned
        )
        return CarbRecommendationEngine.recommend(run: tempRun, userWeightKg: userWeightKg)
    }

    private var userWeightKg: Double = 70.0

    func load(modelContext: ModelContext, profile: UserProfile) {
        userWeightKg = profile.weightKg
        let descriptor = FetchDescriptor<RunEntry>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        runs = (try? modelContext.fetch(descriptor)) ?? []
        upcomingRuns = runs.filter { !$0.isCompleted && $0.date >= Date().startOfDay }
        completedRuns = runs.filter { $0.isCompleted }
    }

    func saveRun(modelContext: ModelContext) {
        let run = RunEntry(
            distanceKm: distanceKm,
            durationMinutes: totalDurationMinutes,
            date: runDate,
            isCompleted: !isPlanned,
            notes: notes.isEmpty ? nil : notes
        )
        modelContext.insert(run)
        try? modelContext.save()
        resetForm()
    }

    func deleteRun(_ run: RunEntry, modelContext: ModelContext) {
        modelContext.delete(run)
        try? modelContext.save()
    }

    func completeRun(_ run: RunEntry, modelContext: ModelContext) {
        run.isCompleted = true
        try? modelContext.save()
    }

    private func resetForm() {
        distanceKm = 10.0
        durationHours = 0
        durationMinutes = 50
        runDate = Date()
        isPlanned = true
        notes = ""
    }
}
