//
//  HydrationCalculatorTests.swift
//  DF871wTests
//

import Testing
@testable import DF871w

struct HydrationCalculatorTests {
    
    @Test func suggestedGoalWithWeight() {
        let goal = HydrationCalculator.suggestedGoal(
            weightKg: 70,
            activityLevel: .medium,
            gender: nil
        )
        #expect(goal >= 2000)
        #expect(goal <= 3500)
    }
    
    @Test func suggestedGoalWithoutWeight() {
        let goal = HydrationCalculator.suggestedGoal(
            weightKg: nil,
            activityLevel: .medium,
            gender: nil
        )
        #expect(goal == 2500)
    }
    
    @Test func unitConversionMlToOz() {
        let ml = 295.735
        let oz = HydrationCalculator.convert(ml, from: .ml, to: .oz)
        #expect(oz > 9.9)
        #expect(oz < 10.1)
    }
    
    @Test func unitConversionOzToMl() {
        let oz = 10.0
        let ml = HydrationCalculator.convert(oz, from: .oz, to: .ml)
        #expect(ml > 295)
        #expect(ml < 296)
    }
    
    @Test func unitConversionSameUnit() {
        let amount = 500.0
        let result = HydrationCalculator.convert(amount, from: .ml, to: .ml)
        #expect(result == 500)
    }
}
