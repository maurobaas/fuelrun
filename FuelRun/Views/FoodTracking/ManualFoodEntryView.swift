import SwiftUI

struct ManualFoodEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var carbsText: String = ""
    @State private var selectedContext: MealContext = .general

    let onSave: (String, Double, String) -> Void

    private var carbsValue: Double {
        Double(carbsText) ?? 0
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && carbsValue > 0
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Food name", text: $name)
                        .font(FRTypography.body)

                    HStack {
                        TextField("Carbs (grams)", text: $carbsText)
                            .keyboardType(.decimalPad)
                            .font(FRTypography.body)
                        Text("g")
                            .foregroundStyle(Color.frTextSecondary)
                    }
                } header: {
                    Text("Food Details")
                }

                Section {
                    Picker("Meal Context", selection: $selectedContext) {
                        ForEach(MealContext.allCases) { context in
                            Label(context.displayName, systemImage: context.icon)
                                .tag(context)
                        }
                    }
                    .pickerStyle(.menu)
                } header: {
                    Text("When")
                }

                if carbsValue > 0 {
                    Section {
                        HStack {
                            Text("Total Carbs")
                                .foregroundStyle(Color.frTextPrimary)
                            Spacer()
                            Text(carbsValue.carbsWithUnit)
                                .font(FRTypography.headline)
                                .foregroundStyle(Color.frPrimary)
                        }
                    }
                }
            }
            .navigationTitle("Add Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name.trimmingCharacters(in: .whitespaces), carbsValue, selectedContext.rawValue)
                        dismiss()
                    }
                    .disabled(!isValid)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    ManualFoodEntryView { name, carbs, context in
        print("Saved: \(name), \(carbs)g, \(context)")
    }
}
