//
//  HydrationCalculator.swift
//  DF871w
//
//  Calculates recommended daily water intake from personal factors.
//

import Foundation

struct HydrationCalculator {
    
    /// Base ml per kg of body weight by activity level
    private static let baseMlPerKg: [ActivityLevel: Double] = [
        .low: 30,
        .medium: 35,
        .high: 40
    ]
    
    /// Gender multiplier (approximate, for estimation)
    private static let genderMultiplier: [String: Double] = [
        "male": 1.0,
        "female": 0.9,
        "": 1.0
    ]
    
    /// Calculates suggested daily goal in ml
    static func suggestedGoal(
        weightKg: Double?,
        activityLevel: ActivityLevel,
        gender: String? = nil
    ) -> Double {
        let base: Double
        if let w = weightKg, w > 0 {
            let mlPerKg = baseMlPerKg[activityLevel] ?? 35
            base = w * mlPerKg
        } else {
            base = 2500 // Default when no weight
        }
        
        let mult = genderMultiplier[gender ?? ""] ?? 1.0
        let result = base * mult
        
        return max(1000, min(5000, result.rounded()))
    }
    
    /// Converts amount between units
    static func convert(_ amount: Double, from: VolumeUnit, to: VolumeUnit) -> Double {
        if from == to { return amount }
        let ml = amount * from.conversionToMl
        return ml / to.conversionToMl
    }
    
    /// Formats amount for display
    static func format(amount: Double, unit: VolumeUnit) -> String {
        let rounded = unit == .oz ? Int(amount.rounded()) : Int(amount.rounded())
        return "\(rounded) \(unit.rawValue)"
    }
}
