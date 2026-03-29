import Foundation

// MARK: - Open Food Facts API Client

struct BarcodeService {

    struct ScannedProduct {
        let barcode: String
        let name: String
        let carbsPer100g: Double
        let servingSizeG: Double?
        let carbsPerServing: Double?
        let calories: Double?
        let protein: Double?
        let fat: Double?
        let imageURL: String?
    }

    enum BarcodeError: Error, LocalizedError {
        case productNotFound
        case networkError(Error)
        case invalidData

        var errorDescription: String? {
            switch self {
            case .productNotFound:
                return "Product not found. Try manual entry."
            case .networkError(let error):
                return "Network error: \(error.localizedDescription)"
            case .invalidData:
                return "Could not read nutrition data for this product."
            }
        }
    }

    /// Lookup a product by barcode using Open Food Facts API
    static func lookup(barcode: String) async throws -> ScannedProduct {
        let urlString = "https://world.openfoodfacts.org/api/v2/product/\(barcode).json?fields=product_name,nutriments,serving_size,serving_quantity,image_url"

        guard let url = URL(string: urlString) else {
            throw BarcodeError.invalidData
        }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(from: url)
        } catch {
            throw BarcodeError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw BarcodeError.productNotFound
        }

        let json: OFFResponse
        do {
            json = try JSONDecoder().decode(OFFResponse.self, from: data)
        } catch {
            throw BarcodeError.invalidData
        }

        guard json.status == 1, let product = json.product else {
            throw BarcodeError.productNotFound
        }

        let carbsPer100g = product.nutriments?.carbohydrates100g ?? 0

        guard carbsPer100g > 0 || product.nutriments?.carbohydratesServing != nil else {
            throw BarcodeError.invalidData
        }

        let servingG = product.servingQuantity
        let carbsPerServing: Double? = if let s = servingG, s > 0 {
            carbsPer100g * s / 100.0
        } else {
            product.nutriments?.carbohydratesServing
        }

        return ScannedProduct(
            barcode: barcode,
            name: product.productName ?? "Unknown Product",
            carbsPer100g: carbsPer100g,
            servingSizeG: servingG,
            carbsPerServing: carbsPerServing,
            calories: product.nutriments?.energyKcal100g,
            protein: product.nutriments?.proteins100g,
            fat: product.nutriments?.fat100g,
            imageURL: product.imageURL
        )
    }
}

// MARK: - Open Food Facts JSON Models

private struct OFFResponse: Codable {
    let status: Int
    let product: OFFProduct?
}

private struct OFFProduct: Codable {
    let productName: String?
    let nutriments: OFFNutriments?
    let servingSize: String?
    let servingQuantity: Double?
    let imageURL: String?

    enum CodingKeys: String, CodingKey {
        case productName = "product_name"
        case nutriments
        case servingSize = "serving_size"
        case servingQuantity = "serving_quantity"
        case imageURL = "image_url"
    }
}

private struct OFFNutriments: Codable {
    let carbohydrates100g: Double?
    let carbohydratesServing: Double?
    let energyKcal100g: Double?
    let proteins100g: Double?
    let fat100g: Double?

    enum CodingKeys: String, CodingKey {
        case carbohydrates100g = "carbohydrates_100g"
        case carbohydratesServing = "carbohydrates_serving"
        case energyKcal100g = "energy-kcal_100g"
        case proteins100g = "proteins_100g"
        case fat100g = "fat_100g"
    }
}
