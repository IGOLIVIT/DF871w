//
//  AppState.swift
//  DF871w
//
//  Central app state for today's hydration data.
//

import Foundation
import SwiftUI
import SwiftData

@MainActor
@Observable
final class AppState {
    var todayTotal: Double = 0
    var todayLogs: [WaterLog] = []
    var lastUndoLog: WaterLog?
    var showUndoSnackbar: Bool = false
    var goalSuggestion: GoalSuggestionService.Suggestion?
    var showGoalSuggestion: Bool = false
    
    private let modelContext: ModelContext
    private var goalSuggestionService: GoalSuggestionService?
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.goalSuggestionService = GoalSuggestionService(modelContext: modelContext)
    }
    
    func refreshToday(modelContext: ModelContext) {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        
        let descriptor = FetchDescriptor<WaterLog>(
            predicate: #Predicate { $0.timestamp >= start && $0.timestamp < end },
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        todayLogs = logs
        
        let unit = (try? modelContext.fetch(FetchDescriptor<Preferences>()).first)?.unit ?? "ml"
        todayTotal = logs.reduce(0) { sum, log in
            sum + (log.unit == "ml" ? log.amount : log.amount * 29.5735)
        }
        
        WidgetDataProvider.updateWidgetData(
            currentTotal: todayTotal,
            goal: (try? modelContext.fetch(FetchDescriptor<Preferences>()).first)?.dailyGoal ?? 2500,
            unit: unit
        )
    }
    
    func addWater(
        amount: Double,
        unit: VolumeUnit,
        source: LogSource = .app,
        modelContext: ModelContext
    ) {
        let log = WaterLog(
            amount: amount,
            unit: unit.rawValue,
            source: source,
            note: nil
        )
        modelContext.insert(log)
        try? modelContext.save()
        refreshToday(modelContext: modelContext)
        lastUndoLog = log
    }
    
    func undoLast(modelContext: ModelContext) {
        guard let log = todayLogs.first else { return }
        modelContext.delete(log)
        try? modelContext.save()
        refreshToday(modelContext: modelContext)
        showUndoSnackbar = false
    }
    
    func checkGoalSuggestion(modelContext: ModelContext) {
        guard let prefs = try? modelContext.fetch(FetchDescriptor<Preferences>()).first else { return }
        goalSuggestion = goalSuggestionService?.analyzeSuggestion(currentGoal: prefs.dailyGoal)
        showGoalSuggestion = goalSuggestion != nil
    }
    
    func dismissGoalSuggestion() {
        showGoalSuggestion = false
    }
}
