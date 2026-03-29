import Foundation

struct NutritionConstants {
    // MARK: - Pre-Run (1-4 hours before)
    static let preRunCarbsPerKgMin: Double = 1.0
    static let preRunCarbsPerKgMax: Double = 4.0
    static let preRunWindowHoursMin: Double = 1.0
    static let preRunWindowHoursMax: Double = 4.0

    // MARK: - During Run
    static let duringRunShortThresholdMin: Double = 60    // < 60 min: no carbs needed
    static let duringRunMediumMaxMin: Double = 150         // 60-150 min: moderate carbs
    static let duringRunMediumCarbsPerHourMin: Double = 30
    static let duringRunMediumCarbsPerHourMax: Double = 60
    static let duringRunLongCarbsPerHourMin: Double = 60   // > 150 min: high carbs
    static let duringRunLongCarbsPerHourMax: Double = 90

    // MARK: - Post-Run (within recovery window)
    static let postRunCarbsPerKgMin: Double = 1.0
    static let postRunCarbsPerKgMax: Double = 1.2
    static let postRunWindowMinutes: Double = 30

    // MARK: - Fueling Intervals
    static let fuelIntervalMinutes: Double = 20  // Suggest fuel every 20 min during long runs

    // MARK: - General Daily
    static let sedentaryDailyCarbsPerKg: Double = 3.0
    static let moderateActivityDailyCarbsPerKg: Double = 5.0
    static let highActivityDailyCarbsPerKg: Double = 7.0
    static let veryHighActivityDailyCarbsPerKg: Double = 10.0
}
