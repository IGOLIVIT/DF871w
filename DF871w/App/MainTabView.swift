//
//  MainTabView.swift
//  DF871w
//
//  Main navigation with Today, History, Insights tabs.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var appState: AppState
    @State private var showSettings = false
    
    init(modelContext: ModelContext) {
        _appState = State(initialValue: AppState(modelContext: modelContext))
    }
    
    var body: some View {
        mainContent
            .onAppear { processWidgetPendingAdd() }
    }
    
    private var mainContent: some View {
        Group {
            if UIDevice.current.userInterfaceIdiom == .pad {
                iPadLayout
            } else {
                iPhoneLayout
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }
    
    private var iPhoneLayout: some View {
        TabView {
            TodayView(
                viewModel: TodayViewModel(appState: appState, modelContext: modelContext),
                showSettings: $showSettings
            )
            .tabItem { Label("Today", systemImage: "drop.fill") }
            .onAppear {
                appState.refreshToday(modelContext: modelContext)
                processWidgetPendingAdd()
            }
            HistoryView()
                .tabItem { Label("History", systemImage: "calendar") }
            InsightsView()
                .tabItem { Label("Insights", systemImage: "chart.bar.fill") }
        }
        .tint(Theme.accent)
    }
    
    private var iPadLayout: some View {
        NavigationSplitView {
            HistoryView()
        } detail: {
            TabView {
                TodayView(
                    viewModel: TodayViewModel(appState: appState, modelContext: modelContext),
                    showSettings: $showSettings
                )
                .tabItem { Label("Today", systemImage: "drop.fill") }
                .onAppear {
                    appState.refreshToday(modelContext: modelContext)
                    processWidgetPendingAdd()
                }
                InsightsView()
                    .tabItem { Label("Insights", systemImage: "chart.bar.fill") }
            }
            .tint(Theme.accent)
        }
    }
    
    private func processWidgetPendingAdd() {
        guard let amount = WidgetPendingAdd.consume() else { return }
        guard let prefs = try? modelContext.fetch(FetchDescriptor<Preferences>()).first else { return }
        let log = WaterLog(amount: amount, unit: prefs.unit, source: .widget, note: nil)
        modelContext.insert(log)
        try? modelContext.save()
        appState.refreshToday(modelContext: modelContext)
    }
}
