import Foundation

// MARK: - Data Types

struct CarbRange {
    let min: Double
    let max: Double

    var midpoint: Double { (min + max) / 2.0 }

    static let zero = CarbRange(min: 0, max: 0)
}

struct CarbRecommendation {
    let preRun: CarbRange
    let duringRun: CarbRange
    let duringRunPerHour: CarbRange
    let postRun: CarbRange
    let totalRecommended: CarbRange
}

struct FuelComparison {
    let recommended: CarbRange
    let actual: Double
    let deficit: Double
    let surplus: Double
    let status: FuelStatus
}

enum FuelStatus: String {
    case deficit = "deficit"
    case optimal = "optimal"
    case surplus = "surplus"

    var displayName: String {
        rawValue.capitalized
    }
}

struct FuelReminder: Identifiable {
    let id = UUID()
    let minutesMark: Double
    let suggestedCarbs: Double
    let suggestedProducts: [FuelProduct]

    var timeLabel: String {
        let mins = Int(minutesMark)
        if mins >= 60 {
            let h = mins / 60
            let m = mins % 60
            return m > 0 ? "\(h)h \(m)m" : "\(h)h"
        }
        return "\(mins)m"
    }
}

// MARK: - Engine

struct CarbRecommendationEngine {

    /// Calculate full carb recommendations for a run
    static func recommend(
        run: RunEntry,
        userWeightKg: Double
    ) -> CarbRecommendation {
        let preRun = preRunRecommendation(weightKg: userWeightKg)
        let duringPerHour = duringRunPerHourRecommendation(durationMinutes: run.durationMinutes)
        let durationHours = run.durationMinutes / 60.0
        let duringTotal = CarbRange(
            min: duringPerHour.min * durationHours,
            max: duringPerHour.max * durationHours
        )
        let postRun = postRunRecommendation(weightKg: userWeightKg)

        let totalMin = preRun.min + duringTotal.min + postRun.min
        let totalMax = preRun.max + duringTotal.max + postRun.max

        return CarbRecommendation(
            preRun: preRun,
            duringRun: duringTotal,
            duringRunPerHour: duringPerHour,
            postRun: postRun,
            totalRecommended: CarbRange(min: totalMin, max: totalMax)
        )
    }

    /// Pre-run carb recommendation based on body weight
    static func preRunRecommendation(weightKg: Double) -> CarbRange {
        CarbRange(
            min: weightKg * NutritionConstants.preRunCarbsPerKgMin,
            max: weightKg * NutritionConstants.preRunCarbsPerKgMax
        )
    }

    /// During-run carbs per hour based on duration
    static func duringRunPerHourRecommendation(durationMinutes: Double) -> CarbRange {
        if durationMinutes < NutritionConstants.duringRunShortThresholdMin {
            return .zero
        } else if durationMinutes <= NutritionConstants.duringRunMediumMaxMin {
            return CarbRange(
                min: NutritionConstants.duringRunMediumCarbsPerHourMin,
                max: NutritionConstants.duringRunMediumCarbsPerHourMax
            )
        } else {
            return CarbRange(
                min: NutritionConstants.duringRunLongCarbsPerHourMin,
                max: NutritionConstants.duringRunLongCarbsPerHourMax
            )
        }
    }

    /// Post-run carb recommendation based on body weight
    static func postRunRecommendation(weightKg: Double) -> CarbRange {
        CarbRange(
            min: weightKg * NutritionConstants.postRunCarbsPerKgMin,
            max: weightKg * NutritionConstants.postRunCarbsPerKgMax
        )
    }

    /// Compare actual intake against recommended range
    static func compare(
        recommended: CarbRange,
        actualIntake: Double
    ) -> FuelComparison {
        let deficit = Swift.max(0, recommended.min - actualIntake)
        let surplus = Swift.max(0, actualIntake - recommended.max)
        let status: FuelStatus
        if actualIntake < recommended.min {
            status = .deficit
        } else if actualIntake > recommended.max {
            status = .surplus
        } else {
            status = .optimal
        }
        return FuelComparison(
            recommended: recommended,
            actual: actualIntake,
            deficit: deficit,
            surplus: surplus,
            status: status
        )
    }

    /// Generate fuel reminders for during-run intervals
    static func fuelSchedule(
        durationMinutes: Double,
        carbsPerHour: Double
    ) -> [FuelReminder] {
        guard durationMinutes >= NutritionConstants.duringRunShortThresholdMin else {
            return []
        }

        let interval = NutritionConstants.fuelIntervalMinutes
        let carbsPerInterval = carbsPerHour * (interval / 60.0)
        var reminders: [FuelReminder] = []
        var t = interval

        while t < durationMinutes {
            reminders.append(FuelReminder(
                minutesMark: t,
                suggestedCarbs: carbsPerInterval,
                suggestedProducts: suggestProducts(carbsNeeded: carbsPerInterval)
            ))
            t += interval
        }
        return reminders
    }

    /// Suggest practical fuel products for a given carb target
    static func suggestProducts(carbsNeeded: Double) -> [FuelProduct] {
        Array(
            FuelProductCatalog.products
                .sorted { abs($0.carbsGrams - carbsNeeded) < abs($1.carbsGrams - carbsNeeded) }
                .prefix(3)
        )
    }

    /// Quick daily carb target for general activity level
    static func dailyCarbTarget(weightKg: Double, runsPerWeek: Int) -> CarbRange {
        let perKg: Double
        switch runsPerWeek {
        case 0: perKg = NutritionConstants.sedentaryDailyCarbsPerKg
        case 1...3: perKg = NutritionConstants.moderateActivityDailyCarbsPerKg
        case 4...6: perKg = NutritionConstants.highActivityDailyCarbsPerKg
        default: perKg = NutritionConstants.veryHighActivityDailyCarbsPerKg
        }
        return CarbRange(
            min: weightKg * (perKg - 1),
            max: weightKg * (perKg + 1)
        )
    }
}
