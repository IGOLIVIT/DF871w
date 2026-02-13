//
//  AquaFlowWidget.swift
//  AquaFlowWidget
//
//  Widget Extension: Quick Add, Hydration Ring, Minimal Text.
//  Add this file to a Widget Extension target.
//  Configure App Group "group.ioi.DF871w" for both app and widget.
//

import WidgetKit
import SwiftUI

// MARK: - Widget Bundle

@main
struct AquaFlowWidgetBundle: WidgetBundle {
    var body: some Widget {
        QuickAddWidget()
        HydrationRingWidget()
        MinimalTextWidget()
    }
}

// MARK: - Timeline Provider

struct AquaFlowProvider: TimelineProvider {
    func placeholder(in context: Context) -> AquaFlowEntry {
        AquaFlowEntry(total: 1200, goal: 2500, unit: "ml")
    }
    
    func getSnapshot(in context: Context, completion: @escaping (AquaFlowEntry) -> Void) {
        let entry = currentEntry()
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<AquaFlowEntry>) -> Void) {
        let entry = currentEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
    
    private func currentEntry() -> AquaFlowEntry {
        if let data = WidgetDataProvider.getWidgetData() {
            return AquaFlowEntry(total: data.total, goal: data.goal, unit: data.unit)
        }
        return AquaFlowEntry(total: 0, goal: 2500, unit: "ml")
    }
}

// MARK: - Entry

struct AquaFlowEntry: TimelineEntry {
    let date: Date
    let total: Double
    let goal: Double
    let unit: String
    
    init(total: Double, goal: Double, unit: String, date: Date = Date()) {
        self.date = date
        self.total = total
        self.goal = goal
        self.unit = unit
    }
    
    var progress: Double {
        guard goal > 0 else { return 0 }
        return min(1, total / goal)
    }
    
    var displayTotal: String {
        let val = unit == "oz" ? Int(total / 29.5735) : Int(total)
        return "\(val) \(unit)"
    }
    
    var displayGoal: String {
        let val = unit == "oz" ? Int(goal / 29.5735) : Int(goal)
        return "\(val) \(unit)"
    }
}

// MARK: - Widget Data Provider (shared - copy to widget target)

struct WidgetDataProvider {
    private static let appGroupID = "group.ioi.DF871w"
    
    static var sharedUserDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }
    
    static func getWidgetData() -> (total: Double, goal: Double, unit: String)? {
        let defaults = sharedUserDefaults ?? UserDefaults.standard
        let total = defaults.double(forKey: "widget.currentTotal")
        let goal = defaults.double(forKey: "widget.goal")
        let unit = defaults.string(forKey: "widget.unit") ?? "ml"
        guard goal > 0 else { return nil }
        return (total, goal, unit)
    }
    
    static func logWater(amount: Double) {
        guard let data = getWidgetData() else { return }
        let newTotal = data.total + amount
        let defaults = sharedUserDefaults ?? UserDefaults.standard
        defaults.set(newTotal, forKey: "widget.currentTotal")
        defaults.set(Date(), forKey: "widget.lastUpdate")
    }
}

// MARK: - Quick Add Widget

struct QuickAddWidget: Widget {
    let kind: String = "AquaFlowQuickAdd"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AquaFlowProvider()) { entry in
            QuickAddWidgetView(entry: entry)
        }
        .configurationDisplayName("Quick Add")
        .description("Add water with one tap.")
        .supportedFamilies([.systemMedium])
    }
}

struct QuickAddWidgetView: View {
    let entry: AquaFlowEntry
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("AquaFlow")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(entry.displayTotal) / \(entry.displayGoal)")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(spacing: 8) {
                    Link(destination: URL(string: "aquaflow://add/250")!) {
                        Text("+250")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: 60, height: 44)
                            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 12))
                    }
                    Link(destination: URL(string: "aquaflow://add/500")!) {
                        Text("+500")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: 60, height: 44)
                            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Hydration Ring Widget

struct HydrationRingWidget: Widget {
    let kind: String = "AquaFlowRing"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AquaFlowProvider()) { entry in
            HydrationRingWidgetView(entry: entry)
        }
        .configurationDisplayName("Hydration Ring")
        .description("Your daily progress at a glance.")
        .supportedFamilies([.systemSmall])
    }
}

struct HydrationRingWidgetView: View {
    let entry: AquaFlowEntry
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: entry.progress)
                        .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                .frame(width: 80, height: 80)
                Text("\(entry.displayTotal)")
                    .font(.caption)
            }
        }
    }
}

// MARK: - Minimal Text Widget

struct MinimalTextWidget: Widget {
    let kind: String = "AquaFlowMinimal"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AquaFlowProvider()) { entry in
            MinimalTextWidgetView(entry: entry)
        }
        .configurationDisplayName("Minimal")
        .description("Simple progress display.")
        .supportedFamilies([.systemSmall])
    }
}

struct MinimalTextWidgetView: View {
    let entry: AquaFlowEntry
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
            Text("\(entry.displayTotal) / \(entry.displayGoal)")
                .font(.headline)
                .multilineTextAlignment(.center)
        }
    }
}
