//
//  WidgetDataProvider.swift
//  DF871w
//
//  Provides shared data for widgets via App Group (when configured).
//  Falls back to in-memory for main app when no App Group.
//

import Foundation
import SwiftData

struct WidgetDataProvider {
    
    private static let appGroupID = "group.ioi.DF871w"
    
    static var sharedUserDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }
    
    /// Saves today's summary for widget consumption
    static func updateWidgetData(
        currentTotal: Double,
        goal: Double,
        unit: String
    ) {
        let defaults = sharedUserDefaults ?? UserDefaults.standard
        defaults.set(currentTotal, forKey: "widget.currentTotal")
        defaults.set(goal, forKey: "widget.goal")
        defaults.set(unit, forKey: "widget.unit")
        defaults.set(Date(), forKey: "widget.lastUpdate")
    }
    
    /// Fetches widget data (used by widget extension)
    static func getWidgetData() -> (total: Double, goal: Double, unit: String)? {
        let defaults = sharedUserDefaults ?? UserDefaults.standard
        let total = defaults.double(forKey: "widget.currentTotal")
        let goal = defaults.double(forKey: "widget.goal")
        let unit = defaults.string(forKey: "widget.unit") ?? "ml"
        
        guard goal > 0 else { return nil }
        return (total, goal, unit)
    }
}
