//
//  StreakCalculator.swift
//  DF871w
//
//  Calculates hydration streaks (consecutive days meeting goal).
//

import Foundation
import SwiftData

struct StreakCalculator {
    
    /// Current streak: consecutive days up to today
    static func currentStreak(
        dailyTotals: [(date: Date, total: Double)],
        goal: Double
    ) -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        var streak = 0
        var checkDate = today
        
        for entry in dailyTotals.sorted(by: { $0.date > $1.date }) {
            let entryDay = calendar.startOfDay(for: entry.date)
            if entryDay == checkDate && entry.total >= goal {
                streak += 1
                guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
                checkDate = prev
            } else if entryDay < checkDate {
                break
            } else if entryDay == checkDate && entry.total < goal {
                break
            }
        }
        
        return streak
    }
    
    /// Best streak in the given data
    static func bestStreak(
        dailyTotals: [(date: Date, total: Double)],
        goal: Double
    ) -> Int {
        let calendar = Calendar.current
        let sorted = dailyTotals
            .map { (calendar.startOfDay(for: $0.date), $0.total) }
            .sorted { $0.0 < $1.0 }
        
        var best = 0
        var current = 0
        var lastDate: Date?
        
        for (date, total) in sorted where total >= goal {
            if let last = lastDate {
                let diff = calendar.dateComponents([.day], from: last, to: date).day ?? 0
                if diff == 1 {
                    current += 1
                } else {
                    best = max(best, current)
                    current = 1
                }
            } else {
                current = 1
            }
            lastDate = date
        }
        best = max(best, current)
        return best
    }
}
