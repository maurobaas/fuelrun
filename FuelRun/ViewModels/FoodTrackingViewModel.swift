import Foundation
import SwiftData
import Observation

@Observable
final class FoodTrackingViewModel {
    var todayLogs: [FuelLog] = []
    var dailyTotal: Double = 0
    var searchText: String = ""
    var searchResults: [CatalogFood] = []
    var isShowingScanner: Bool = false
    var isShowingManualEntry: Bool = false
    var scannedProduct: BarcodeService.ScannedProduct?
    var scanError: String?
    var isScanning: Bool = false

    var groupedLogs: [(String, [FuelLog])] {
        let groups = Dictionary(grouping: todayLogs) { $0.mealContext }
        let order = ["preRun", "duringRun", "postRun", "general"]
        return order.compactMap { key in
            guard let logs = groups[key], !logs.isEmpty else { return nil }
            return (key, logs)
        }
    }

    func load(modelContext: ModelContext) {
        let today = Date().startOfDay
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let descriptor = FetchDescriptor<FuelLog>(
            predicate: #Predicate<FuelLog> { log in
                log.loggedAt >= today && log.loggedAt < tomorrow
            },
            sortBy: [SortDescriptor(\.loggedAt, order: .reverse)]
        )
        todayLogs = (try? modelContext.fetch(descriptor)) ?? []
        dailyTotal = todayLogs.reduce(0) { $0 + $1.totalCarbs }
    }

    func search() {
        searchResults = FoodCatalog.search(searchText)
    }

    func addFromCatalog(
        _ food: CatalogFood,
        portions: Double,
        mealContext: String,
        modelContext: ModelContext
    ) {
        let foodItem = FoodItem(
            name: food.name,
            carbsPerServing: food.carbsPerDefaultServing,
            servingSize: food.defaultServingG,
            servingUnit: "g",
            isCustom: false,
            category: food.category.rawValue
        )
        modelContext.insert(foodItem)

        let log = FuelLog(
            foodItem: foodItem,
            foodName: food.name,
            portionMultiplier: portions,
            totalCarbs: food.carbsPerDefaultServing * portions,
            mealContext: mealContext
        )
        modelContext.insert(log)
        try? modelContext.save()
        load(modelContext: modelContext)
    }

    func addManualEntry(
        name: String,
        totalCarbs: Double,
        mealContext: String,
        modelContext: ModelContext
    ) {
        let foodItem = FoodItem(
            name: name,
            carbsPerServing: totalCarbs,
            isCustom: true
        )
        modelContext.insert(foodItem)

        let log = FuelLog(
            foodItem: foodItem,
            foodName: name,
            portionMultiplier: 1.0,
            totalCarbs: totalCarbs,
            mealContext: mealContext
        )
        modelContext.insert(log)
        try? modelContext.save()
        load(modelContext: modelContext)
    }

    func addFromScan(
        product: BarcodeService.ScannedProduct,
        servings: Double,
        mealContext: String,
        modelContext: ModelContext
    ) {
        let carbsPerServing = product.carbsPerServing ?? product.carbsPer100g
        let foodItem = FoodItem(
            name: product.name,
            carbsPerServing: carbsPerServing,
            servingSize: product.servingSizeG ?? 100,
            servingUnit: "g",
            calories: product.calories,
            protein: product.protein,
            fat: product.fat,
            isCustom: false,
            category: "other",
            barcode: product.barcode
        )
        modelContext.insert(foodItem)

        let log = FuelLog(
            foodItem: foodItem,
            foodName: product.name,
            portionMultiplier: servings,
            totalCarbs: carbsPerServing * servings,
            mealContext: mealContext
        )
        modelContext.insert(log)
        try? modelContext.save()
        load(modelContext: modelContext)
    }

    func deleteLog(_ log: FuelLog, modelContext: ModelContext) {
        modelContext.delete(log)
        try? modelContext.save()
        load(modelContext: modelContext)
    }

    func scanBarcode(_ barcode: String) async {
        isScanning = true
        scanError = nil
        do {
            let product = try await BarcodeService.lookup(barcode: barcode)
            await MainActor.run {
                self.scannedProduct = product
                self.isScanning = false
                self.isShowingScanner = false
            }
        } catch {
            await MainActor.run {
                self.scanError = error.localizedDescription
                self.isScanning = false
            }
        }
    }
}
