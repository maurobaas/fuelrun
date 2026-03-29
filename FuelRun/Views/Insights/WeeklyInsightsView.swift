import SwiftUI
import SwiftData
import Charts

struct WeeklyInsightsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var dailyData: [DailyInsight] = []
    @State private var weeklyAvgCarbs: Double = 0
    @State private var totalRuns: Int = 0
    @State private var totalDistance: Double = 0

    var body: some View {
        ScrollView {
            VStack(spacing: FRSpacing.lg) {
                // Summary stats
                HStack(spacing: FRSpacing.md) {
                    statCard(value: "\(Int(weeklyAvgCarbs))g", label: "Avg Daily\nCarbs", color: .frPrimary)
                    statCard(value: "\(totalRuns)", label: "Runs This\nWeek", color: .frSecondary)
                    statCard(value: "\(totalDistance.formatted(decimals: 1))km", label: "Total\nDistance", color: .frAccent)
                }

                // Carb trend chart
                CardView {
                    VStack(alignment: .leading, spacing: FRSpacing.md) {
                        Text("7-Day Carb Intake")
                            .font(FRTypography.headline)
                            .foregroundStyle(Color.frTextPrimary)

                        if dailyData.isEmpty {
                            Text("No data yet. Start logging to see trends!")
                                .font(FRTypography.body)
                                .foregroundStyle(Color.frTextSecondary)
                                .frame(height: 200)
                        } else {
                            Chart(dailyData) { day in
                                BarMark(
                                    x: .value("Day", day.dayLabel),
                                    y: .value("Carbs", day.totalCarbs)
                                )
                                .foregroundStyle(
                                    day.hasRun ? Color.frSecondary : Color.frPrimary
                                )
                                .cornerRadius(4)
                            }
                            .chartYAxis {
                                AxisMarks(position: .leading) { value in
                                    AxisValueLabel {
                                        if let v = value.as(Double.self) {
                                            Text("\(Int(v))g")
                                                .font(FRTypography.caption)
                                        }
                                    }
                                    AxisGridLine()
                                }
                            }
                            .frame(height: 200)
                        }

                        HStack(spacing: FRSpacing.md) {
                            legendItem(color: .frPrimary, label: "Rest day")
                            legendItem(color: .frSecondary, label: "Run day")
                        }
                    }
                }

                // Daily breakdown
                if !dailyData.isEmpty {
                    CardView {
                        VStack(alignment: .leading, spacing: FRSpacing.sm) {
                            Text("Daily Breakdown")
                                .font(FRTypography.headline)
                                .foregroundStyle(Color.frTextPrimary)

                            ForEach(dailyData) { day in
                                HStack {
                                    Text(day.dayLabel)
                                        .font(FRTypography.callout)
                                        .foregroundStyle(Color.frTextPrimary)
                                        .frame(width: 50, alignment: .leading)

                                    if day.hasRun {
                                        Image(systemName: "figure.run")
                                            .font(.caption)
                                            .foregroundStyle(Color.frSecondary)
                                    }

                                    Spacer()

                                    // Mini bar
                                    GeometryReader { geo in
                                        let maxCarbs = dailyData.map(\.totalCarbs).max() ?? 1
                                        let width = geo.size.width * (day.totalCarbs / maxCarbs)
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(day.hasRun ? Color.frSecondary : Color.frPrimary)
                                            .frame(width: max(width, 2), height: 16)
                                    }
                                    .frame(height: 16)

                                    Text(day.totalCarbs.carbsWithUnit)
                                        .font(FRTypography.callout)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(Color.frTextPrimary)
                                        .frame(width: 60, alignment: .trailing)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, FRSpacing.md)
            .padding(.bottom, FRSpacing.xl)
        }
        .background(Color.frBackground)
        .navigationTitle("Weekly Insights")
        .onAppear { loadData() }
    }

    // MARK: - Components

    private func statCard(value: String, label: String, color: Color) -> some View {
        CardView {
            VStack(spacing: FRSpacing.xs) {
                Text(value)
                    .font(FRTypography.title2)
                    .foregroundStyle(color)
                Text(label)
                    .font(FRTypography.caption)
                    .foregroundStyle(Color.frTextSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: FRSpacing.xs) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(FRTypography.caption)
                .foregroundStyle(Color.frTextSecondary)
        }
    }

    // MARK: - Data Loading

    private func loadData() {
        let calendar = Calendar.current
        let today = Date().startOfDay
        var data: [DailyInsight] = []

        for i in (0..<7).reversed() {
            guard let dayStart = calendar.date(byAdding: .day, value: -i, to: today),
                  let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { continue }

            // Get logs for this day
            let logDescriptor = FetchDescriptor<FuelLog>(
                predicate: #Predicate<FuelLog> { log in
                    log.loggedAt >= dayStart && log.loggedAt < dayEnd
                }
            )
            let logs = (try? modelContext.fetch(logDescriptor)) ?? []
            let totalCarbs = logs.reduce(0.0) { $0 + $1.totalCarbs }

            // Check if there was a run
            let runDescriptor = FetchDescriptor<RunEntry>(
                predicate: #Predicate<RunEntry> { run in
                    run.date >= dayStart && run.date < dayEnd && run.isCompleted == true
                }
            )
            let runs = (try? modelContext.fetch(runDescriptor)) ?? []

            let formatter = DateFormatter()
            formatter.dateFormat = "EEE"
            let label = formatter.string(from: dayStart)

            data.append(DailyInsight(
                date: dayStart,
                dayLabel: label,
                totalCarbs: totalCarbs,
                hasRun: !runs.isEmpty,
                runDistance: runs.reduce(0) { $0 + $1.distanceKm }
            ))
        }

        dailyData = data
        weeklyAvgCarbs = data.isEmpty ? 0 : data.reduce(0) { $0 + $1.totalCarbs } / Double(data.count)
        let runDays = data.filter(\.hasRun)
        totalRuns = runDays.count
        totalDistance = runDays.reduce(0) { $0 + $1.runDistance }
    }
}

struct DailyInsight: Identifiable {
    let id = UUID()
    let date: Date
    let dayLabel: String
    let totalCarbs: Double
    let hasRun: Bool
    let runDistance: Double
}
