import Foundation

// MARK: - Fuel Products (During-Run)

struct FuelProduct: Identifiable {
    let id = UUID()
    let name: String
    let carbsGrams: Double
    let servingDescription: String
    let emoji: String
    let category: FuelProductCategory
}

enum FuelProductCategory: String, CaseIterable {
    case gel = "gel"
    case chew = "chew"
    case drink = "drink"
    case wholeFood = "whole_food"
    case bar = "bar"

    var displayName: String {
        switch self {
        case .gel: return "Gels"
        case .chew: return "Chews"
        case .drink: return "Drinks"
        case .wholeFood: return "Whole Foods"
        case .bar: return "Bars"
        }
    }
}

struct FuelProductCatalog {
    static let products: [FuelProduct] = [
        // Gels
        FuelProduct(name: "Energy Gel", carbsGrams: 22, servingDescription: "1 packet (32g)", emoji: "💧", category: .gel),
        FuelProduct(name: "Double Caffeine Gel", carbsGrams: 44, servingDescription: "1 large packet", emoji: "⚡", category: .gel),
        FuelProduct(name: "Liquid Energy Gel", carbsGrams: 25, servingDescription: "1 pouch (60ml)", emoji: "💧", category: .gel),

        // Chews
        FuelProduct(name: "Energy Chews (4pc)", carbsGrams: 24, servingDescription: "4 pieces", emoji: "🍬", category: .chew),
        FuelProduct(name: "Gummy Bears (handful)", carbsGrams: 22, servingDescription: "~8 bears", emoji: "🐻", category: .chew),
        FuelProduct(name: "Jelly Beans (10pc)", carbsGrams: 26, servingDescription: "10 pieces", emoji: "🫘", category: .chew),

        // Drinks
        FuelProduct(name: "Sports Drink (500ml)", carbsGrams: 30, servingDescription: "1 bottle", emoji: "🥤", category: .drink),
        FuelProduct(name: "Carb Drink Mix (500ml)", carbsGrams: 45, servingDescription: "1 bottle", emoji: "🧃", category: .drink),
        FuelProduct(name: "Electrolyte + Carb Drink", carbsGrams: 20, servingDescription: "500ml", emoji: "💪", category: .drink),

        // Whole foods
        FuelProduct(name: "Banana (medium)", carbsGrams: 27, servingDescription: "1 medium", emoji: "🍌", category: .wholeFood),
        FuelProduct(name: "Medjool Dates (2)", carbsGrams: 36, servingDescription: "2 dates", emoji: "🌴", category: .wholeFood),
        FuelProduct(name: "Rice Cake", carbsGrams: 15, servingDescription: "1 cake", emoji: "🍘", category: .wholeFood),
        FuelProduct(name: "White Bread + Jam", carbsGrams: 30, servingDescription: "1 slice", emoji: "🍞", category: .wholeFood),
        FuelProduct(name: "Orange Slices", carbsGrams: 12, servingDescription: "1 orange", emoji: "🍊", category: .wholeFood),
        FuelProduct(name: "Raisins (small box)", carbsGrams: 34, servingDescription: "43g box", emoji: "🍇", category: .wholeFood),
        FuelProduct(name: "Honey Packet", carbsGrams: 17, servingDescription: "1 packet (21g)", emoji: "🍯", category: .wholeFood),

        // Bars
        FuelProduct(name: "Energy Bar", carbsGrams: 40, servingDescription: "1 bar (68g)", emoji: "🍫", category: .bar),
        FuelProduct(name: "Granola Bar", carbsGrams: 25, servingDescription: "1 bar (35g)", emoji: "🥜", category: .bar),
        FuelProduct(name: "Fig Bar (2pc)", carbsGrams: 30, servingDescription: "2 cookies", emoji: "🍪", category: .bar),
    ]
}

// MARK: - General Food Catalog (for logging)

struct CatalogFood: Identifiable {
    let id = UUID()
    let name: String
    let carbsPer100g: Double
    let defaultServingG: Double
    let category: FoodCategory

    var carbsPerDefaultServing: Double {
        carbsPer100g * defaultServingG / 100.0
    }

    var servingDescription: String {
        "\(Int(defaultServingG))g"
    }
}

struct FoodCatalog {
    static let items: [CatalogFood] = [
        // Fruits
        CatalogFood(name: "Banana (medium)", carbsPer100g: 23, defaultServingG: 120, category: .fruit),
        CatalogFood(name: "Apple (medium)", carbsPer100g: 14, defaultServingG: 180, category: .fruit),
        CatalogFood(name: "Orange (medium)", carbsPer100g: 12, defaultServingG: 150, category: .fruit),
        CatalogFood(name: "Grapes (1 cup)", carbsPer100g: 18, defaultServingG: 150, category: .fruit),
        CatalogFood(name: "Blueberries (1 cup)", carbsPer100g: 14, defaultServingG: 150, category: .fruit),
        CatalogFood(name: "Strawberries (1 cup)", carbsPer100g: 8, defaultServingG: 150, category: .fruit),
        CatalogFood(name: "Medjool Dates (2)", carbsPer100g: 75, defaultServingG: 48, category: .fruit),
        CatalogFood(name: "Raisins (small box)", carbsPer100g: 79, defaultServingG: 43, category: .fruit),
        CatalogFood(name: "Watermelon (1 cup)", carbsPer100g: 8, defaultServingG: 150, category: .fruit),
        CatalogFood(name: "Mango (1 cup)", carbsPer100g: 15, defaultServingG: 165, category: .fruit),

        // Grains & Starches
        CatalogFood(name: "Oatmeal (cooked, 1 cup)", carbsPer100g: 12, defaultServingG: 250, category: .grain),
        CatalogFood(name: "White Rice (cooked, 1 cup)", carbsPer100g: 28, defaultServingG: 200, category: .grain),
        CatalogFood(name: "Brown Rice (cooked, 1 cup)", carbsPer100g: 26, defaultServingG: 200, category: .grain),
        CatalogFood(name: "Whole Wheat Bread (1 slice)", carbsPer100g: 43, defaultServingG: 30, category: .grain),
        CatalogFood(name: "White Bread (1 slice)", carbsPer100g: 49, defaultServingG: 30, category: .grain),
        CatalogFood(name: "Pasta (cooked, 1 cup)", carbsPer100g: 25, defaultServingG: 200, category: .grain),
        CatalogFood(name: "Sweet Potato (baked, medium)", carbsPer100g: 20, defaultServingG: 150, category: .grain),
        CatalogFood(name: "Potato (baked, medium)", carbsPer100g: 17, defaultServingG: 170, category: .grain),
        CatalogFood(name: "Bagel (plain)", carbsPer100g: 50, defaultServingG: 100, category: .grain),
        CatalogFood(name: "Pancakes (2 medium)", carbsPer100g: 35, defaultServingG: 150, category: .grain),
        CatalogFood(name: "Tortilla (flour, 1 large)", carbsPer100g: 48, defaultServingG: 64, category: .grain),
        CatalogFood(name: "Granola (1/2 cup)", carbsPer100g: 64, defaultServingG: 60, category: .grain),
        CatalogFood(name: "Cornflakes (1 cup)", carbsPer100g: 84, defaultServingG: 30, category: .grain),

        // Gels & Sports Foods
        CatalogFood(name: "Energy Gel", carbsPer100g: 65, defaultServingG: 34, category: .gel),
        CatalogFood(name: "Energy Chews (packet)", carbsPer100g: 80, defaultServingG: 50, category: .gel),

        // Drinks
        CatalogFood(name: "Orange Juice (1 cup)", carbsPer100g: 10, defaultServingG: 250, category: .drink),
        CatalogFood(name: "Apple Juice (1 cup)", carbsPer100g: 11, defaultServingG: 250, category: .drink),
        CatalogFood(name: "Sports Drink (500ml)", carbsPer100g: 6, defaultServingG: 500, category: .drink),
        CatalogFood(name: "Chocolate Milk (1 cup)", carbsPer100g: 10, defaultServingG: 250, category: .drink),
        CatalogFood(name: "Smoothie (fruit, 1 cup)", carbsPer100g: 14, defaultServingG: 250, category: .drink),
        CatalogFood(name: "Coconut Water (1 cup)", carbsPer100g: 4, defaultServingG: 250, category: .drink),

        // Bars
        CatalogFood(name: "Energy Bar", carbsPer100g: 59, defaultServingG: 68, category: .bar),
        CatalogFood(name: "Granola Bar", carbsPer100g: 71, defaultServingG: 35, category: .bar),
        CatalogFood(name: "Protein Bar", carbsPer100g: 35, defaultServingG: 60, category: .bar),

        // Candy / Quick Sugar
        CatalogFood(name: "Gummy Bears (handful)", carbsPer100g: 77, defaultServingG: 30, category: .candy),
        CatalogFood(name: "Jelly Beans (10pc)", carbsPer100g: 93, defaultServingG: 28, category: .candy),
        CatalogFood(name: "Honey (1 tbsp)", carbsPer100g: 82, defaultServingG: 21, category: .candy),
        CatalogFood(name: "Maple Syrup (1 tbsp)", carbsPer100g: 67, defaultServingG: 20, category: .candy),
        CatalogFood(name: "Jam / Jelly (1 tbsp)", carbsPer100g: 69, defaultServingG: 20, category: .candy),

        // Meals
        CatalogFood(name: "PB&J Sandwich", carbsPer100g: 40, defaultServingG: 150, category: .meal),
        CatalogFood(name: "Chicken & Rice Bowl", carbsPer100g: 20, defaultServingG: 350, category: .meal),
        CatalogFood(name: "Pasta with Tomato Sauce", carbsPer100g: 22, defaultServingG: 350, category: .meal),
        CatalogFood(name: "Bean & Rice Burrito", carbsPer100g: 25, defaultServingG: 300, category: .meal),
        CatalogFood(name: "Turkey Sandwich", carbsPer100g: 24, defaultServingG: 200, category: .meal),
        CatalogFood(name: "Overnight Oats", carbsPer100g: 18, defaultServingG: 300, category: .meal),

        // Dairy
        CatalogFood(name: "Greek Yogurt (plain, 1 cup)", carbsPer100g: 4, defaultServingG: 245, category: .dairy),
        CatalogFood(name: "Yogurt (fruit, 1 cup)", carbsPer100g: 14, defaultServingG: 245, category: .dairy),
        CatalogFood(name: "Milk (whole, 1 cup)", carbsPer100g: 5, defaultServingG: 250, category: .dairy),

        // Other
        CatalogFood(name: "Trail Mix (1/4 cup)", carbsPer100g: 45, defaultServingG: 40, category: .other),
        CatalogFood(name: "Pretzels (1 oz)", carbsPer100g: 79, defaultServingG: 28, category: .other),
        CatalogFood(name: "Rice Cakes (2)", carbsPer100g: 82, defaultServingG: 18, category: .other),
        CatalogFood(name: "Crackers (6 saltines)", carbsPer100g: 74, defaultServingG: 18, category: .other),
    ]

    static func search(_ query: String) -> [CatalogFood] {
        guard !query.isEmpty else { return items }
        let lowered = query.lowercased()
        return items.filter { $0.name.lowercased().contains(lowered) }
    }
}
