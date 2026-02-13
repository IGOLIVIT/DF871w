//
//  HistoryView.swift
//  DF871w
//
//  Day-by-day hydration history with detail view.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WaterLog.timestamp, order: .reverse) private var allLogs: [WaterLog]
    
    @State private var selectedDay: DaySelection?
    @State private var prefs: Preferences?
    
    private var daySummaries: [(date: Date, total: Double, goal: Double)] {
        let calendar = Calendar.current
        let goal = prefs?.dailyGoal ?? 2500
        let grouped = Dictionary(grouping: allLogs) { calendar.startOfDay(for: $0.timestamp) }
        
        return grouped.map { day, logs in
            let total = logs.reduce(0.0) { $0 + ($1.unit == "ml" ? $1.amount : $1.amount * 29.5735) }
            return (day, total, goal)
        }
        .sorted { $0.date > $1.date }
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(daySummaries, id: \.date) { summary in
                    DayCard(
                        date: summary.date,
                        total: summary.total,
                        goal: summary.goal,
                        unit: prefs?.unitEnum ?? .ml
                    ) {
                        selectedDay = DaySelection(id: summary.date)
                    }
                }
            }
            .background(Theme.primaryBackground)
            .navigationTitle("History")
            .onAppear {
                prefs = try? modelContext.fetch(FetchDescriptor<Preferences>()).first
            }
            .sheet(item: $selectedDay) { day in
                DayDetailSheet(
                    date: day.date,
                    logs: logsFor(day.date),
                    goal: prefs?.dailyGoal ?? 2500,
                    unit: prefs?.unitEnum ?? .ml,
                    modelContext: modelContext
                )
            }
        }
    }
    
    private func logsFor(_ date: Date) -> [WaterLog] {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        return allLogs.filter { $0.timestamp >= start && $0.timestamp < end }
            .sorted { $0.timestamp > $1.timestamp }
    }
}

struct DaySelection: Identifiable {
    let id: Date
    var date: Date { id }
}

struct DayCard: View {
    let date: Date
    let total: Double
    let goal: Double
    let unit: VolumeUnit
    let onTap: () -> Void
    
    private var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: date)
    }
    
    private var displayTotal: String {
        let val = unit == .ml ? Int(total) : Int(total / 29.5735)
        return "\(val) \(unit.rawValue)"
    }
    
    private var progress: Double {
        guard goal > 0 else { return 0 }
        return min(1, total / goal)
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack {
                    Text(formattedDate)
                        .font(Theme.headline())
                        .foregroundStyle(Theme.primaryText)
                    Spacer()
                    Text(displayTotal)
                        .font(Theme.callout())
                        .foregroundStyle(Theme.secondaryText)
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Theme.divider.opacity(0.3))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Theme.waterAccent)
                            .frame(width: geo.size.width * progress)
                    }
                }
                .frame(height: 6)
            }
            .padding(.vertical, Spacing.xs)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(formattedDate), \(displayTotal)")
    }
}

struct DayDetailSheet: View {
    let date: Date
    let logs: [WaterLog]
    let goal: Double
    let unit: VolumeUnit
    let modelContext: ModelContext
    @Environment(\.dismiss) private var dismiss
    
    private var total: Double {
        logs.reduce(0) { $0 + ($1.unit == "ml" ? $1.amount : $1.amount * 29.5735) }
    }
    
    private var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .long
        return f.string(from: date)
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Text("Total")
                        Spacer()
                        Text("\(Int(unit == .ml ? total : total / 29.5735)) \(unit.rawValue)")
                    }
                    HStack {
                        Text("Goal")
                        Spacer()
                        Text("\(Int(unit == .ml ? goal : goal / 29.5735)) \(unit.rawValue)")
                    }
                }
                
                Section("Logs") {
                    ForEach(logs) { log in
                        LogRow(log: log, unit: unit)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    modelContext.delete(log)
                                    try? modelContext.save()
                                    dismiss()
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
            .navigationTitle(formattedDate)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct LogRow: View {
    let log: WaterLog
    let unit: VolumeUnit
    
    private var displayAmount: String {
        let val = log.unit == "ml" ? log.amount : log.amount * 29.5735
        let display = unit == .ml ? Int(val) : Int(val / 29.5735)
        return "\(display) \(unit.rawValue)"
    }
    
    private var timeString: String {
        let f = DateFormatter()
        f.timeStyle = .short
        return f.string(from: log.timestamp)
    }
    
    var body: some View {
        HStack {
            Text(timeString)
                .font(Theme.caption())
                .foregroundStyle(Theme.secondaryText)
            Spacer()
            Text(displayAmount)
                .font(Theme.callout())
        }
        .accessibilityLabel("\(displayAmount) at \(timeString)")
    }
}

#Preview("History") {
    HistoryView()
        .modelContainer(ModelContainerProvider.shared)
}
