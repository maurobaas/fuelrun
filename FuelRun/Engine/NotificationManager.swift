import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()

    private init() {}

    // MARK: - Permission

    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            return false
        }
    }

    func checkPermission() async -> Bool {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus == .authorized
    }

    // MARK: - Fuel Reminders During Run

    func scheduleFuelReminders(for run: RunEntry, userWeightKg: Double) {
        let rec = CarbRecommendationEngine.recommend(run: run, userWeightKg: userWeightKg)
        let reminders = CarbRecommendationEngine.fuelSchedule(
            durationMinutes: run.durationMinutes,
            carbsPerHour: rec.duringRunPerHour.midpoint
        )

        for reminder in reminders {
            let content = UNMutableNotificationContent()
            content.title = "Time to Fuel!"
            content.body = "Take ~\(Int(reminder.suggestedCarbs))g carbs. Try: \(reminder.suggestedProducts.first?.name ?? "an energy gel")"
            content.sound = .default
            content.categoryIdentifier = "FUEL_REMINDER"
            content.interruptionLevel = .timeSensitive

            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: reminder.minutesMark * 60,
                repeats: false
            )

            let request = UNNotificationRequest(
                identifier: "fuel-\(reminder.id)",
                content: content,
                trigger: trigger
            )

            UNUserNotificationCenter.current().add(request)
        }
    }

    // MARK: - Pre-Run Reminder

    func schedulePreRunReminder(for run: RunEntry, hoursBefore: Double = 3) {
        let content = UNMutableNotificationContent()
        content.title = "Run in \(Int(hoursBefore)) hours"
        content.body = "Time to start fueling! Have a carb-rich meal or snack."
        content.sound = .default

        let triggerDate = run.date.addingTimeInterval(-hoursBefore * 3600)
        guard triggerDate > Date() else { return }

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: triggerDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "prerun-\(run.id)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Post-Run Reminder

    func schedulePostRunReminder(for run: RunEntry) {
        let content = UNMutableNotificationContent()
        content.title = "Recovery Time!"
        content.body = "Eat 1-1.2g/kg of carbs within 30 minutes for optimal recovery."
        content.sound = .default

        let endTime = run.date.addingTimeInterval(run.durationMinutes * 60)
        guard endTime > Date() else { return }

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: endTime.timeIntervalSinceNow + 60, // 1 min after expected end
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "postrun-\(run.id)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Cancel

    func cancelAllFuelReminders() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    func cancelReminders(for runId: UUID) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let ids = requests
                .filter { $0.identifier.contains(runId.uuidString) }
                .map(\.identifier)
            center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }
}
