import SwiftUI

struct ScannedFoodConfirmView: View {
    @Environment(\.dismiss) private var dismiss
    let product: BarcodeService.ScannedProduct
    let onConfirm: (Double, String) -> Void

    @State private var servings: Double = 1.0
    @State private var selectedContext: MealContext = .general

    private var carbsPerServing: Double {
        product.carbsPerServing ?? product.carbsPer100g
    }

    private var totalCarbs: Double {
        carbsPerServing * servings
    }

    private var servingLabel: String {
        if let size = product.servingSizeG {
            return "\(Int(size))g serving"
        }
        return "100g serving"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: FRSpacing.lg) {
                    // Product header
                    CardView {
                        VStack(spacing: FRSpacing.md) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 44))
                                .foregroundStyle(Color.frOptimal)

                            Text(product.name)
                                .font(FRTypography.title2)
                                .foregroundStyle(Color.frTextPrimary)
                                .multilineTextAlignment(.center)

                            Text("Barcode: \(product.barcode)")
                                .font(FRTypography.caption)
                                .foregroundStyle(Color.frTextSecondary)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    // Nutrition info
                    CardView {
                        VStack(spacing: FRSpacing.md) {
                            Text("Nutrition per \(servingLabel)")
                                .font(FRTypography.callout)
                                .foregroundStyle(Color.frTextSecondary)

                            HStack(spacing: FRSpacing.lg) {
                                nutritionItem(
                                    value: "\(Int(carbsPerServing))g",
                                    label: "Carbs",
                                    color: .frPrimary
                                )
                                if let cal = product.calories {
                                    nutritionItem(
                                        value: "\(Int(cal))",
                                        label: "kcal",
                                        color: .frSecondary
                                    )
                                }
                                if let protein = product.protein {
                                    nutritionItem(
                                        value: "\(Int(protein))g",
                                        label: "Protein",
                                        color: .frAccent
                                    )
                                }
                                if let fat = product.fat {
                                    nutritionItem(
                                        value: "\(Int(fat))g",
                                        label: "Fat",
                                        color: .frTextSecondary
                                    )
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }

                    // Servings picker
                    CardView {
                        VStack(spacing: FRSpacing.md) {
                            Text("How many servings?")
                                .font(FRTypography.headline)
                                .foregroundStyle(Color.frTextPrimary)

                            HStack(spacing: FRSpacing.lg) {
                                Button {
                                    if servings > 0.5 { servings -= 0.5 }
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .font(.system(size: 36))
                                        .foregroundStyle(Color.frSecondary)
                                }

                                Text(servings.cleanCarbs)
                                    .font(FRTypography.bigNumber)
                                    .foregroundStyle(Color.frTextPrimary)
                                    .frame(minWidth: 60)

                                Button {
                                    servings += 0.5
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 36))
                                        .foregroundStyle(Color.frPrimary)
                                }
                            }

                            Text("Total: \(totalCarbs.carbsWithUnit) carbs")
                                .font(FRTypography.title2)
                                .foregroundStyle(Color.frPrimary)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    // Meal context picker
                    CardView {
                        VStack(alignment: .leading, spacing: FRSpacing.sm) {
                            Text("When are you eating this?")
                                .font(FRTypography.headline)
                                .foregroundStyle(Color.frTextPrimary)

                            ForEach(MealContext.allCases) { context in
                                Button {
                                    selectedContext = context
                                } label: {
                                    HStack {
                                        Image(systemName: context.icon)
                                            .frame(width: 24)
                                        Text(context.displayName)
                                            .font(FRTypography.callout)
                                        Spacer()
                                        if selectedContext == context {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundStyle(Color.frPrimary)
                                        }
                                    }
                                    .foregroundStyle(
                                        selectedContext == context ? Color.frPrimary : Color.frTextPrimary
                                    )
                                    .padding(.vertical, FRSpacing.xs)
                                }
                            }
                        }
                    }

                    // Save button
                    PillButton(title: "Add to Log", icon: "plus.circle.fill", color: .frPrimary, isLarge: true) {
                        onConfirm(servings, selectedContext.rawValue)
                        dismiss()
                    }
                    .padding(.horizontal, FRSpacing.md)
                }
                .padding(FRSpacing.md)
            }
            .background(Color.frBackground)
            .navigationTitle("Confirm Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func nutritionItem(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(FRTypography.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)
            Text(label)
                .font(FRTypography.caption)
                .foregroundStyle(Color.frTextSecondary)
        }
    }
}
