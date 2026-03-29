import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var name: String
    var weightKg: Double
    var preferredUnits: String // "metric" or "imperial"
    var dailyCarbGoalGrams: Double?
    var weeklyRunGoalCount: Int
    var hasCompletedOnboarding: Bool
    var createdAt: Date

    init(
        name: String = "",
        weightKg: Double = 70.0,
        preferredUnits: String = "metric",
        dailyCarbGoalGrams: Double? = nil,
        weeklyRunGoalCount: Int = 3,
        hasCompletedOnboarding: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.weightKg = weightKg
        self.preferredUnits = preferredUnits
        self.dailyCarbGoalGrams = dailyCarbGoalGrams
        self.weeklyRunGoalCount = weeklyRunGoalCount
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.createdAt = Date()
    }

    var isMetric: Bool {
        preferredUnits == "metric"
    }
}
