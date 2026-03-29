import Foundation
import SwiftData

@Model
final class FuelLog {
    var id: UUID
    var foodItem: FoodItem?
    var foodName: String
    var portionMultiplier: Double
    var totalCarbs: Double
    var loggedAt: Date
    var mealContext: String // "preRun", "duringRun", "postRun", "general"
    var associatedRun: RunEntry?

    init(
        foodItem: FoodItem? = nil,
        foodName: String,
        portionMultiplier: Double = 1.0,
        totalCarbs: Double,
        mealContext: String = "general",
        associatedRun: RunEntry? = nil
    ) {
        self.id = UUID()
        self.foodItem = foodItem
        self.foodName = foodName
        self.portionMultiplier = portionMultiplier
        self.totalCarbs = totalCarbs
        self.loggedAt = Date()
        self.mealContext = mealContext
        self.associatedRun = associatedRun
    }
}

enum MealContext: String, CaseIterable, Identifiable {
    case preRun = "preRun"
    case duringRun = "duringRun"
    case postRun = "postRun"
    case general = "general"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .preRun: return "Pre-Run"
        case .duringRun: return "During Run"
        case .postRun: return "Post-Run"
        case .general: return "General"
        }
    }

    var icon: String {
        switch self {
        case .preRun: return "sunrise.fill"
        case .duringRun: return "figure.run"
        case .postRun: return "sunset.fill"
        case .general: return "fork.knife"
        }
    }

    var color: String {
        switch self {
        case .preRun: return "frAccent"
        case .duringRun: return "frSecondary"
        case .postRun: return "frPrimary"
        case .general: return "frTextSecondary"
        }
    }
}
