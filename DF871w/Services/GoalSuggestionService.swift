//
//  GoalSuggestionService.swift
//  DF871w
//
//  Local heuristics for adaptive goal suggestions.
//

import Foundation
import SwiftData

@MainActor
final class GoalSuggestionService {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    struct Suggestion {
        let newGoal: Double
        let reason: String
        let direction: Direction
        
        enum Direction {
            case increase
            case decrease
        }
    }
    
    /// Analyzes recent behavior and returns optional suggestion
    func analyzeSuggestion(
        currentGoal: Double,
        daysToAnalyze: Int = 7
    ) -> Suggestion? {
        let logs = fetchLogs(days: daysToAnalyze)
        let dailyTotals = groupByDay(logs)
        
        guard dailyTotals.count >= 5 else { return nil }
        
        let amounts = dailyTotals.map { $0.total }
        let avg = amounts.reduce(0, +) / Double(amounts.count)
        let exceedsCount = amounts.filter { $0 >= currentGoal }.count
        let strugglesCount = amounts.filter { $0 < currentGoal * 0.7 }.count
        
        // Consistently exceeds -> suggest increase
        if exceedsCount >= 5 && avg > currentGoal * 1.1 {
            let suggested = min(5000, (currentGoal + 250).rounded())
            return Suggestion(
                newGoal: suggested,
                reason: "You've been drinking more than your goal. Consider a small increase.",
                direction: .increase
            )
        }
        
        // Consistently struggles -> suggest decrease
        if strugglesCount >= 5 && avg < currentGoal * 0.8 {
            let suggested = max(1000, (currentGoal - 250).rounded())
            return Suggestion(
                newGoal: suggested,
                reason: "A slightly lower goal might feel more achievable.",
                direction: .decrease
            )
        }
        
        return nil
    }
    
    private func fetchLogs(days: Int) -> [WaterLog] {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        
        let descriptor = FetchDescriptor<WaterLog>(
            predicate: #Predicate { $0.timestamp >= start },
            sortBy: [SortDescriptor(\.timestamp)]
        )
        
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    private func groupByDay(_ logs: [WaterLog]) -> [(date: Date, total: Double)] {
        let calendar = Calendar.current
        var dict: [Date: Double] = [:]
        
        for log in logs {
            let day = calendar.startOfDay(for: log.timestamp)
            let ml = log.unit == "ml" ? log.amount : log.amount * 29.5735
            dict[day, default: 0] += ml
        }
        
        return dict.map { ($0.key, $0.value) }.sorted { $0.date > $1.date }
    }
}
