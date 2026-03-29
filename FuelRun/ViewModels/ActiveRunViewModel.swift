import Foundation
import Observation

@Observable
final class ActiveRunViewModel {
    var elapsedSeconds: Double = 0
    var isRunning: Bool = false
    var isPaused: Bool = false
    var fuelReminders: [FuelReminder] = []
    var nextReminderIndex: Int = 0
    var showFuelAlert: Bool = false
    var currentReminder: FuelReminder?
    var fuelsTaken: Int = 0

    let distanceKm: Double
    let plannedDurationMinutes: Double
    let userWeightKg: Double

    private var recommendation: CarbRecommendation

    init(distanceKm: Double, plannedDurationMinutes: Double, userWeightKg: Double) {
        self.distanceKm = distanceKm
        self.plannedDurationMinutes = plannedDurationMinutes
        self.userWeightKg = userWeightKg

        let tempRun = RunEntry(
            distanceKm: distanceKm,
            durationMinutes: plannedDurationMinutes
        )
        self.recommendation = CarbRecommendationEngine.recommend(
            run: tempRun,
            userWeightKg: userWeightKg
        )
        self.fuelReminders = CarbRecommendationEngine.fuelSchedule(
            durationMinutes: plannedDurationMinutes,
            carbsPerHour: recommendation.duringRunPerHour.midpoint
        )
    }

    var elapsedFormatted: String {
        elapsedSeconds.timerString
    }

    var elapsedMinutes: Double {
        elapsedSeconds / 60.0
    }

    var progress: Double {
        guard plannedDurationMinutes > 0 else { return 0 }
        return min(elapsedMinutes / plannedDurationMinutes, 1.0)
    }

    var currentPace: String {
        guard distanceKm > 0, elapsedMinutes > 0 else { return "--:--" }
        let pace = elapsedMinutes / (distanceKm * progress)
        return pace.paceString + " /km"
    }

    var nextFuelIn: String? {
        guard nextReminderIndex < fuelReminders.count else { return nil }
        let nextMinute = fuelReminders[nextReminderIndex].minutesMark
        let remaining = (nextMinute * 60) - elapsedSeconds
        guard remaining > 0 else { return "Now!" }
        return remaining.timerString
    }

    var carbsPerHourTarget: String {
        "\(Int(recommendation.duringRunPerHour.min))-\(Int(recommendation.duringRunPerHour.max))g/hr"
    }

    func start() {
        isRunning = true
        isPaused = false
    }

    func pause() {
        isPaused = true
    }

    func resume() {
        isPaused = false
    }

    func tick() {
        guard isRunning, !isPaused else { return }
        elapsedSeconds += 1

        // Check fuel reminders
        if nextReminderIndex < fuelReminders.count {
            let nextMinute = fuelReminders[nextReminderIndex].minutesMark
            if elapsedMinutes >= nextMinute {
                currentReminder = fuelReminders[nextReminderIndex]
                showFuelAlert = true
                nextReminderIndex += 1
            }
        }
    }

    func acknowledgeFuel() {
        showFuelAlert = false
        fuelsTaken += 1
    }

    func skipFuel() {
        showFuelAlert = false
    }
}
