//
//  Preferences.swift
//  DF871w
//
//  User preferences stored in SwiftData.
//

import Foundation
import SwiftData

@Model
final class Preferences {
    var unit: String
    var dailyGoal: Double
    var themeChoice: String
    var visualStyle: String
    var hapticsEnabled: Bool
    var remindersEnabled: Bool
    var sleepStartHour: Int
    var sleepEndHour: Int
    var reminderIntervalHours: Double?
    var customReminderTimes: [Double]? // Stored as hour fractions, e.g. 9.5 = 9:30
    var hasCompletedOnboarding: Bool
    var gender: String?
    var weightKg: Double?
    var activityLevel: String?
    var healthKitEnabled: Bool
    
    init(
        unit: String = "ml",
        dailyGoal: Double = 2500,
        themeChoice: String = "system",
        visualStyle: String = VisualStyle.softWave.rawValue,
        hapticsEnabled: Bool = true,
        remindersEnabled: Bool = false,
        sleepStartHour: Int = 22,
        sleepEndHour: Int = 7,
        reminderIntervalHours: Double? = nil,
        customReminderTimes: [Double]? = nil,
        hasCompletedOnboarding: Bool = false,
        gender: String? = nil,
        weightKg: Double? = nil,
        activityLevel: String? = nil,
        healthKitEnabled: Bool = false
    ) {
        self.unit = unit
        self.dailyGoal = dailyGoal
        self.themeChoice = themeChoice
        self.visualStyle = visualStyle
        self.hapticsEnabled = hapticsEnabled
        self.remindersEnabled = remindersEnabled
        self.sleepStartHour = sleepStartHour
        self.sleepEndHour = sleepEndHour
        self.reminderIntervalHours = reminderIntervalHours
        self.customReminderTimes = customReminderTimes
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.gender = gender
        self.weightKg = weightKg
        self.activityLevel = activityLevel
        self.healthKitEnabled = healthKitEnabled
    }
    
    var unitEnum: VolumeUnit {
        VolumeUnit(rawValue: unit) ?? .ml
    }
    
    var themeEnum: ThemeChoice {
        ThemeChoice(rawValue: themeChoice) ?? .system
    }
    
    var visualStyleEnum: VisualStyle {
        VisualStyle(rawValue: visualStyle) ?? .softWave
    }
    
    func setVisualStyle(_ style: VisualStyle) {
        visualStyle = style.rawValue
    }
    
    var activityLevelEnum: ActivityLevel {
        ActivityLevel(rawValue: activityLevel ?? "") ?? .medium
    }
}

enum VolumeUnit: String, CaseIterable, Codable {
    case ml = "ml"
    case oz = "oz"
    
    var displayName: String { rawValue }
    
    var conversionToMl: Double {
        switch self {
        case .ml: return 1
        case .oz: return 29.5735
        }
    }
}

enum ThemeChoice: String, CaseIterable, Codable {
    case system = "system"
    case light = "light"
    case dark = "dark"
}

enum ActivityLevel: String, CaseIterable, Codable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
}
