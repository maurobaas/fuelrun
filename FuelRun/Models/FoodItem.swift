import Foundation
import SwiftData

@Model
final class FoodItem {
    var id: UUID
    var name: String
    var carbsPerServing: Double
    var servingSize: Double
    var servingUnit: String
    var calories: Double?
    var protein: Double?
    var fat: Double?
    var isCustom: Bool
    var category: String
    var barcode: String?
    var timestamp: Date

    @Relationship(deleteRule: .cascade, inverse: \FuelLog.foodItem)
    var fuelLogs: [FuelLog]?

    init(
        name: String,
        carbsPerServing: Double,
        servingSize: Double = 100,
        servingUnit: String = "g",
        calories: Double? = nil,
        protein: Double? = nil,
        fat: Double? = nil,
        isCustom: Bool = true,
        category: String = "other",
        barcode: String? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.carbsPerServing = carbsPerServing
        self.servingSize = servingSize
        self.servingUnit = servingUnit
        self.calories = calories
        self.protein = protein
        self.fat = fat
        self.isCustom = isCustom
        self.category = category
        self.barcode = barcode
        self.timestamp = Date()
        self.fuelLogs = []
    }
}

enum FoodCategory: String, CaseIterable, Identifiable {
    case fruit = "fruit"
    case grain = "grain"
    case gel = "gel"
    case drink = "drink"
    case bar = "bar"
    case candy = "candy"
    case meal = "meal"
    case dairy = "dairy"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        rawValue.capitalized
    }

    var icon: String {
        switch self {
        case .fruit: return "leaf.fill"
        case .grain: return "birthday.cake.fill"
        case .gel: return "drop.fill"
        case .drink: return "cup.and.saucer.fill"
        case .bar: return "rectangle.fill"
        case .candy: return "sparkles"
        case .meal: return "fork.knife"
        case .dairy: return "cup.and.saucer.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}
