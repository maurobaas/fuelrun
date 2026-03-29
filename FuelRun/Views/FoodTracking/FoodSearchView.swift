import SwiftUI

struct FoodSearchView: View {
    @Binding var searchText: String
    let onSelect: (CatalogFood) -> Void

    private var results: [CatalogFood] {
        FoodCatalog.search(searchText)
    }

    private var groupedResults: [(FoodCategory, [CatalogFood])] {
        let grouped = Dictionary(grouping: results) { $0.category }
        return FoodCategory.allCases.compactMap { category in
            guard let foods = grouped[category], !foods.isEmpty else { return nil }
            return (category, foods)
        }
    }

    var body: some View {
        List {
            if searchText.isEmpty {
                Section {
                    Text("Search for foods or browse categories below")
                        .font(FRTypography.body)
                        .foregroundStyle(Color.frTextSecondary)
                }
            }

            ForEach(groupedResults, id: \.0) { category, foods in
                Section {
                    ForEach(foods) { food in
                        Button {
                            onSelect(food)
                        } label: {
                            HStack {
                                Image(systemName: category.icon)
                                    .foregroundStyle(Color.frPrimary)
                                    .frame(width: 28)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(food.name)
                                        .font(FRTypography.callout)
                                        .foregroundStyle(Color.frTextPrimary)
                                    Text(food.servingDescription)
                                        .font(FRTypography.caption)
                                        .foregroundStyle(Color.frTextSecondary)
                                }

                                Spacer()

                                Text(food.carbsPerDefaultServing.carbsWithUnit)
                                    .font(FRTypography.callout)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Color.frPrimary)
                            }
                        }
                    }
                } header: {
                    Text(category.displayName)
                }
            }
        }
    }
}
