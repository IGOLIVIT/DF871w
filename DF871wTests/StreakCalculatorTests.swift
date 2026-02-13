//
//  StreakCalculatorTests.swift
//  DF871wTests
//

import Testing
import Foundation
@testable import DF871w

struct StreakCalculatorTests {
    
    @Test func currentStreakWithNoData() {
        let streak = StreakCalculator.currentStreak(
            dailyTotals: [],
            goal: 2000
        )
        #expect(streak == 0)
    }
    
    @Test func currentStreakWithTodayOnly() {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let totals = [(today, 2500.0)]
        let streak = StreakCalculator.currentStreak(
            dailyTotals: totals,
            goal: 2000
        )
        #expect(streak == 1)
    }
    
    @Test func currentStreakWithConsecutiveDays() {
        let cal = Calendar.current
        var totals: [(Date, Double)] = []
        for offset in 0..<5 {
            guard let d = cal.date(byAdding: .day, value: -offset, to: Date()) else { continue }
            totals.append((cal.startOfDay(for: d), 2500.0))
        }
        let streak = StreakCalculator.currentStreak(
            dailyTotals: totals,
            goal: 2000
        )
        #expect(streak == 5)
    }
    
    @Test func bestStreakCalculation() {
        let cal = Calendar.current
        var totals: [(Date, Double)] = []
        for offset in [3, 2, 1, 0, 5, 4] {
            guard let d = cal.date(byAdding: .day, value: -offset, to: Date()) else { continue }
            totals.append((cal.startOfDay(for: d), 2500.0))
        }
        let best = StreakCalculator.bestStreak(
            dailyTotals: totals,
            goal: 2000
        )
        #expect(best >= 2)
    }
}
