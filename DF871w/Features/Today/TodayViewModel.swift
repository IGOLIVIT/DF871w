//
//  TodayViewModel.swift
//  DF871w
//
//  ViewModel for the Today screen.
//

import Foundation
import SwiftUI
import SwiftData

@MainActor
@Observable
final class TodayViewModel {
    var customAmountText: String = ""
    var isShowingCustomSheet: Bool = false
    
    var preferences: Preferences?
    var nextReminderDate: Date?
    
    let appState: AppState
    private let modelContext: ModelContext
    
    init(appState: AppState, modelContext: ModelContext) {
        self.appState = appState
        self.modelContext = modelContext
        loadPreferences()
    }
    
    func loadPreferences() {
        preferences = try? modelContext.fetch(FetchDescriptor<Preferences>()).first
    }
    
    var dailyGoal: Double {
        preferences?.dailyGoal ?? 2500
    }
    
    var unit: VolumeUnit {
        preferences?.unitEnum ?? .ml
    }
    
    var progress: Double {
        guard dailyGoal > 0 else { return 0 }
        return min(1, appState.todayTotal / dailyGoal)
    }
    
    var displayTotal: String {
        let total = appState.todayTotal
        let display = unit == .ml ? Int(total) : Int(total / 29.5735)
        return "\(display) \(unit.rawValue)"
    }
    
    var displayGoal: String {
        let g = dailyGoal
        let display = unit == .ml ? Int(g) : Int(g / 29.5735)
        return "\(display) \(unit.rawValue)"
    }
    
    func addWater(amount: Double, haptics: Bool) {
        if haptics {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }
        appState.addWater(amount: amount, unit: unit, modelContext: modelContext)
        appState.showUndoSnackbar = true
    }
    
    func undoLast() {
        appState.undoLast(modelContext: modelContext)
    }
    
    func parseCustomAmount() -> Double? {
        let trimmed = customAmountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let value = Double(trimmed.replacingOccurrences(of: ",", with: "."))
        return value.map { max(0, $0) }
    }
}
