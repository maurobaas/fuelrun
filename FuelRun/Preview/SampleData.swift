import Foundation
import SwiftData

struct SampleData {

    @MainActor
    static var previewContainer: ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(
            for: UserProfile.self, FoodItem.self, FuelLog.self, RunEntry.self,
            configurations: config
        )
        populateSampleData(context: container.mainContext)
        return container
    }

    static func populateIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<UserProfile>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        if count == 0 {
            // Don't auto-populate - let onboarding handle profile creation
            // Sample data can be loaded from Settings
        }
    }

    static func populateSampleData(context: ModelContext) {
        // Profile
        let existingProfiles = (try? context.fetch(FetchDescriptor<UserProfile>())) ?? []
        let profile: UserProfile
        if let existing = existingProfiles.first {
            profile = existing
        } else {
            profile = UserProfile(
                name: "Runner",
                weightKg: 70.0,
                preferredUnits: "metric",
                weeklyRunGoalCount: 4,
                hasCompletedOnboarding: true
            )
            context.insert(profile)
        }

        // Sample food items and logs for today
        let today = Date()
        let calendar = Calendar.current

        let sampleFoods: [(String, Double, String, String)] = [
            ("Oatmeal with banana", 52, "grain", "preRun"),
            ("Toast with honey", 35, "grain", "preRun"),
            ("Energy Gel", 22, "gel", "duringRun"),
            ("Sports Drink (500ml)", 30, "drink", "duringRun"),
            ("Banana (medium)", 27, "fruit", "postRun"),
            ("Chocolate Milk (500ml)", 50, "drink", "postRun"),
            ("Pasta with sauce", 65, "meal", "general"),
            ("Apple", 25, "fruit", "general"),
        ]

        for (i, (name, carbs, category, context_)) in sampleFoods.enumerated() {
            let foodItem = FoodItem(
                name: name,
                carbsPerServing: carbs,
                isCustom: false,
                category: category
            )
            context.insert(foodItem)

            let logTime = calendar.date(byAdding: .hour, value: 6 + i, to: today.startOfDay) ?? today
            let log = FuelLog(
                foodItem: foodItem,
                foodName: name,
                portionMultiplier: 1.0,
                totalCarbs: carbs,
                mealContext: context_
            )
            log.loggedAt = logTime
            context.insert(log)
        }

        // Yesterday's completed run
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let completedRun = RunEntry(
            distanceKm: 10.0,
            durationMinutes: 55,
            date: yesterday,
            isCompleted: true,
            notes: "Felt strong, good pacing"
        )
        context.insert(completedRun)

        // Tomorrow's planned run
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        let plannedRun = RunEntry(
            distanceKm: 15.0,
            durationMinutes: 90,
            date: calendar.date(bySettingHour: 7, minute: 0, second: 0, of: tomorrow)!,
            isCompleted: false,
            notes: "Long run - bring gels"
        )
        context.insert(plannedRun)

        // Weekend planned run
        let inThreeDays = calendar.date(byAdding: .day, value: 3, to: today)!
        let weekendRun = RunEntry(
            distanceKm: 21.1,
            durationMinutes: 120,
            date: calendar.date(bySettingHour: 8, minute: 0, second: 0, of: inThreeDays)!,
            isCompleted: false,
            notes: "Half marathon distance"
        )
        context.insert(weekendRun)

        // Past week's logs for insights
        for day in 1...6 {
            guard let pastDay = calendar.date(byAdding: .day, value: -day, to: today) else { continue }
            let dailyCarbs = Double.random(in: 180...380)
            let portions = Int.random(in: 3...6)
            let carbsPer = dailyCarbs / Double(portions)

            for p in 0..<portions {
                let names = ["Oatmeal", "Rice", "Banana", "Pasta", "Bread", "Smoothie", "Energy Bar"]
                let food = FoodItem(
                    name: names[p % names.count],
                    carbsPerServing: carbsPer,
                    isCustom: false,
                    category: "meal"
                )
                context.insert(food)

                let logTime = calendar.date(byAdding: .hour, value: 7 + p * 3, to: pastDay.startOfDay) ?? pastDay
                let log = FuelLog(
                    foodItem: food,
                    foodName: names[p % names.count],
                    totalCarbs: carbsPer,
                    mealContext: "general"
                )
                log.loggedAt = logTime
                context.insert(log)
            }

            // Some past runs
            if day % 2 == 0 {
                let pastRun = RunEntry(
                    distanceKm: Double.random(in: 5...15),
                    durationMinutes: Double.random(in: 25...80),
                    date: pastDay,
                    isCompleted: true
                )
                context.insert(pastRun)
            }
        }

        try? context.save()
    }
}
