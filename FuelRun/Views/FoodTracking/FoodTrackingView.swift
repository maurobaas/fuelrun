import SwiftUI
import SwiftData

struct FoodTrackingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @State private var viewModel = FoodTrackingViewModel()
    @State private var showConfirmScanned = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(spacing: FRSpacing.md) {
                        // Daily total banner
                        dailyTotalBanner

                        // Quick action buttons
                        actionButtons

                        // Today's logs grouped by meal context
                        if viewModel.groupedLogs.isEmpty {
                            emptyState
                        } else {
                            logsSection
                        }
                    }
                    .padding(.horizontal, FRSpacing.md)
                    .padding(.bottom, 100)
                }
                .background(Color.frBackground)
            }
            .navigationTitle("Food Log")
            .searchable(text: $viewModel.searchText, prompt: "Search foods...")
            .onChange(of: viewModel.searchText) { _, _ in
                viewModel.search()
            }
            .sheet(isPresented: $viewModel.isShowingManualEntry) {
                ManualFoodEntryView { name, carbs, context in
                    viewModel.addManualEntry(
                        name: name,
                        totalCarbs: carbs,
                        mealContext: context,
                        modelContext: modelContext
                    )
                }
            }
            .sheet(isPresented: $viewModel.isShowingScanner) {
                BarcodeScannerView { barcode in
                    Task { await viewModel.scanBarcode(barcode) }
                }
            }
            .sheet(isPresented: $showConfirmScanned) {
                if let product = viewModel.scannedProduct {
                    ScannedFoodConfirmView(product: product) { servings, context in
                        viewModel.addFromScan(
                            product: product,
                            servings: servings,
                            mealContext: context,
                            modelContext: modelContext
                        )
                        viewModel.scannedProduct = nil
                    }
                }
            }
            .onChange(of: viewModel.scannedProduct != nil) { _, hasProduct in
                showConfirmScanned = hasProduct
            }
            .overlay {
                if !viewModel.searchText.isEmpty {
                    searchOverlay
                }
            }
            .onAppear { viewModel.load(modelContext: modelContext) }
        }
    }

    // MARK: - Subviews

    private var dailyTotalBanner: some View {
        CardView {
            HStack {
                VStack(alignment: .leading, spacing: FRSpacing.xs) {
                    Text("Today's Carbs")
                        .font(FRTypography.callout)
                        .foregroundStyle(Color.frTextSecondary)
                    Text(viewModel.dailyTotal.carbsWithUnit)
                        .font(FRTypography.title)
                        .foregroundStyle(Color.frPrimary)
                }
                Spacer()
                Text("\(viewModel.todayLogs.count) items")
                    .font(FRTypography.caption)
                    .foregroundStyle(Color.frTextSecondary)
            }
        }
    }

    private var actionButtons: some View {
        HStack(spacing: FRSpacing.sm) {
            PillButton(title: "Scan", icon: "barcode.viewfinder", color: .frSecondary) {
                viewModel.isShowingScanner = true
            }
            PillButton(title: "Manual", icon: "pencil.line", color: .frPrimary) {
                viewModel.isShowingManualEntry = true
            }
        }
    }

    private var logsSection: some View {
        ForEach(viewModel.groupedLogs, id: \.0) { context, logs in
            VStack(alignment: .leading, spacing: FRSpacing.sm) {
                let mc = MealContext(rawValue: context)
                HStack(spacing: FRSpacing.xs) {
                    Image(systemName: mc?.icon ?? "fork.knife")
                        .foregroundStyle(Color.frTextSecondary)
                    Text(mc?.displayName ?? context)
                        .font(FRTypography.headline)
                        .foregroundStyle(Color.frTextPrimary)
                }

                ForEach(logs) { log in
                    foodLogRow(log)
                }
            }
        }
    }

    private func foodLogRow(_ log: FuelLog) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(log.foodName)
                    .font(FRTypography.callout)
                    .foregroundStyle(Color.frTextPrimary)
                Text(log.loggedAt.timeString)
                    .font(FRTypography.caption)
                    .foregroundStyle(Color.frTextSecondary)
            }
            Spacer()
            Text(log.totalCarbs.carbsWithUnit)
                .font(FRTypography.headline)
                .foregroundStyle(Color.frPrimary)
        }
        .padding(FRSpacing.sm)
        .background(Color.frCardBg)
        .clipShape(RoundedRectangle(cornerRadius: FRRadius.sm))
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                viewModel.deleteLog(log, modelContext: modelContext)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: FRSpacing.md) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 56))
                .foregroundStyle(Color.frTextSecondary.opacity(0.4))
            Text("No food logged today")
                .font(FRTypography.headline)
                .foregroundStyle(Color.frTextSecondary)
            Text("Scan a barcode or add food manually to start tracking your carbs")
                .font(FRTypography.body)
                .foregroundStyle(Color.frTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, FRSpacing.xxl)
    }

    private var searchOverlay: some View {
        ScrollView {
            LazyVStack(spacing: FRSpacing.xs) {
                ForEach(viewModel.searchResults) { food in
                    Button {
                        viewModel.addFromCatalog(
                            food,
                            portions: 1.0,
                            mealContext: "general",
                            modelContext: modelContext
                        )
                        viewModel.searchText = ""
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(food.name)
                                    .font(FRTypography.callout)
                                    .foregroundStyle(Color.frTextPrimary)
                                Text("\(food.servingDescription) serving")
                                    .font(FRTypography.caption)
                                    .foregroundStyle(Color.frTextSecondary)
                            }
                            Spacer()
                            Text(food.carbsPerDefaultServing.carbsWithUnit)
                                .font(FRTypography.headline)
                                .foregroundStyle(Color.frPrimary)
                        }
                        .padding(FRSpacing.sm)
                    }
                    Divider()
                }
            }
            .padding(FRSpacing.md)
        }
        .background(Color.frBackground)
    }
}
