//
//  InsightsView.swift
//  DF871w
//
//  Calm analytics: overview, trends, consistency, reminder effectiveness.
//

import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WaterLog.timestamp, order: .reverse) private var allLogs: [WaterLog]
    
    @State private var prefs: Preferences?
    @State private var selectedPeriod: InsightsPeriod = .days7
    
    enum InsightsPeriod: String, CaseIterable {
        case days7 = "7 days"
        case days30 = "30 days"
    }
    
    private var filteredLogs: [WaterLog] {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: selectedPeriod == .days7 ? -7 : -30, to: Date()) ?? Date()
        return allLogs.filter { $0.timestamp >= start }
    }
    
    private var dailyData: [(date: Date, total: Double)] {
        let calendar = Calendar.current
        let goal = prefs?.dailyGoal ?? 2500
        let grouped = Dictionary(grouping: filteredLogs) { calendar.startOfDay(for: $0.timestamp) }
        return grouped.map { day, logs in
            let total = logs.reduce(0.0) { $0 + ($1.unit == "ml" ? $1.amount : $1.amount * 29.5735) }
            return (day, total)
        }
        .sorted { $0.date < $1.date }
    }
    
    private var averageIntake: Double {
        guard !dailyData.isEmpty else { return 0 }
        return dailyData.map(\.total).reduce(0, +) / Double(dailyData.count)
    }
    
    private var currentStreak: Int {
        StreakCalculator.currentStreak(dailyTotals: dailyData, goal: prefs?.dailyGoal ?? 2500)
    }
    
    private var bestStreak: Int {
        StreakCalculator.bestStreak(dailyTotals: dailyData, goal: prefs?.dailyGoal ?? 2500)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    periodPicker
                    overviewSection
                    trendsSection
                    consistencySection
                }
                .padding(Spacing.md)
            }
            .background(Theme.primaryBackground)
            .navigationTitle("Insights")
            .onAppear {
                prefs = try? modelContext.fetch(FetchDescriptor<Preferences>()).first
            }
        }
    }
    
    private var periodPicker: some View {
        Picker("Period", selection: $selectedPeriod) {
            ForEach(InsightsPeriod.allCases, id: \.self) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(.segmented)
    }
    
    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Overview")
                .font(Theme.title3())
                .foregroundStyle(Theme.primaryText)
            
            HStack(spacing: Spacing.md) {
                InsightCard(
                    title: "Average",
                    value: formatAmount(averageIntake),
                    subtitle: "daily intake"
                )
                InsightCard(
                    title: "Current streak",
                    value: "\(currentStreak)",
                    subtitle: currentStreak == 1 ? "day" : "days"
                )
                InsightCard(
                    title: "Best streak",
                    value: "\(bestStreak)",
                    subtitle: bestStreak == 1 ? "day" : "days"
                )
            }
        }
    }
    
    private var trendsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Trends")
                .font(Theme.title3())
                .foregroundStyle(Theme.primaryText)
            
            let goal = prefs?.dailyGoal ?? 2500
            let chartData = dailyData.map { (date: $0.date, total: $0.total, goal: goal) }
            
            Chart(chartData, id: \.date) { item in
                BarMark(
                    x: .value("Day", item.date),
                    y: .value("Amount", item.total)
                )
                .foregroundStyle(Theme.waterAccent.gradient)
                RuleMark(y: .value("Goal", goal))
                    .foregroundStyle(Theme.secondaryText.opacity(0.6))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: selectedPeriod == .days7 ? 1 : 5)) { _ in
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                }
            }
            .frame(height: 200)
        }
    }
    
    private var consistencySection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Consistency")
                .font(Theme.title3())
                .foregroundStyle(Theme.primaryText)
            
            let goal = prefs?.dailyGoal ?? 2500
            let metGoalDays = dailyData.filter { $0.total >= goal }.count
            let totalDays = dailyData.count
            let pct = totalDays > 0 ? Double(metGoalDays) / Double(totalDays) * 100 : 0
            
            HStack {
                Text("Goal reached")
                    .font(Theme.body())
                Spacer()
                Text("\(metGoalDays) / \(totalDays) days (\(Int(pct))%)")
                    .font(Theme.callout())
                    .foregroundStyle(Theme.secondaryText)
            }
            .padding()
            .background(Theme.cardSurface, in: RoundedRectangle(cornerRadius: Radius.sm))
        }
    }
    
    private func formatAmount(_ ml: Double) -> String {
        let unit = prefs?.unitEnum ?? .ml
        let val = unit == .ml ? Int(ml) : Int(ml / 29.5735)
        return "\(val) \(unit.rawValue)"
    }
}

struct InsightCard: View {
    let title: String
    let value: String
    let subtitle: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(title)
                .font(Theme.caption2())
                .foregroundStyle(Theme.secondaryText)
            Text(value)
                .font(Theme.headline())
                .foregroundStyle(Theme.primaryText)
            Text(subtitle)
                .font(Theme.caption2())
                .foregroundStyle(Theme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.sm)
        .background(Theme.cardSurface, in: RoundedRectangle(cornerRadius: Radius.sm))
    }
}

#Preview("Insights") {
    InsightsView()
        .modelContainer(ModelContainerProvider.shared)
}
