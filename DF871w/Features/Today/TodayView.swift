//
//  TodayView.swift
//  DF871w
//
//  Main Today screen with hydration progress and quick add.
//

import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var viewModel: TodayViewModel
    @Binding var showSettings: Bool
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {
                    headerSection
                    mainVisualSection
                    progressTextSection
                    quickAddSection
                    bottomSection
                }
                .padding(.horizontal, Spacing.md)
                .padding(.bottom, Spacing.xl)
            }
            .background(Theme.primaryBackground)
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $viewModel.isShowingCustomSheet) {
                CustomAmountSheet(viewModel: viewModel)
            }
            .overlay(alignment: .bottom) {
                undoSnackbar
            }
        }
    }
    
    private var headerSection: some View {
        HStack {
            if let prefs = viewModel.preferences, prefs.hasCompletedOnboarding {
                streakBadge
            }
            Spacer()
        }
        .padding(.top, Spacing.xs)
    }
    
    private var streakBadge: some View {
        Text("Streak: \(currentStreak)")
            .font(Theme.caption())
            .foregroundStyle(Theme.secondaryText)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xxs)
            .background(Theme.secondaryBackground, in: Capsule())
    }
    
    private var currentStreak: Int {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        let descriptor = FetchDescriptor<WaterLog>(
            predicate: #Predicate { $0.timestamp >= start },
            sortBy: [SortDescriptor(\.timestamp)]
        )
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        let goal = viewModel.dailyGoal
        let grouped = Dictionary(grouping: logs) { log in
            calendar.startOfDay(for: log.timestamp)
        }
        let dailyTotals = grouped.map { day, dayLogs in
            (day, dayLogs.reduce(0.0) { $0 + ($1.unit == "ml" ? $1.amount : $1.amount * 29.5735) })
        }
        return StreakCalculator.currentStreak(
            dailyTotals: dailyTotals,
            goal: goal
        )
    }
    
    private var mainVisualSection: some View {
        LiquidFillView(
            progress: viewModel.progress,
            style: viewModel.preferences?.visualStyleEnum ?? .softWave
        )
        .frame(height: 220)
        .padding(.vertical, Spacing.lg)
    }
    
    private var progressTextSection: some View {
        Text("\(viewModel.displayTotal) / \(viewModel.displayGoal)")
            .font(Theme.title())
            .foregroundStyle(Theme.primaryText)
    }
    
    private var quickAddSection: some View {
        VStack(spacing: Spacing.sm) {
            Text("Quick add")
                .font(Theme.headline())
                .foregroundStyle(Theme.secondaryText)
            
            HStack(spacing: Spacing.sm) {
                QuickAddButton(amount: 100, viewModel: viewModel)
                QuickAddButton(amount: 250, viewModel: viewModel)
                QuickAddButton(amount: 500, viewModel: viewModel)
                Button {
                    viewModel.isShowingCustomSheet = true
                } label: {
                    Text("Custom")
                        .font(Theme.callout().weight(.medium))
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.md)
                        .background(Theme.cardSurface, in: RoundedRectangle(cornerRadius: Radius.sm))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add custom amount")
            }
        }
    }
    
    private var bottomSection: some View {
        VStack(spacing: Spacing.sm) {
            if viewModel.preferences?.remindersEnabled == true {
                Text("Next reminder in …")
                    .font(Theme.caption())
                    .foregroundStyle(Theme.secondaryText)
            }
        }
        .padding(.top, Spacing.lg)
    }
    
    @ViewBuilder
    private var undoSnackbar: some View {
        if viewModel.appState.showUndoSnackbar {
            HStack {
                Text("Water added")
                    .font(Theme.callout())
                    .foregroundStyle(Theme.primaryText)
                Spacer()
                Button("Undo") {
                    viewModel.undoLast()
                }
                .font(Theme.callout().weight(.semibold))
                .foregroundStyle(Theme.accent)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(Theme.cardSurface, in: RoundedRectangle(cornerRadius: Radius.sm))
            .shadow(color: .black.opacity(0.1), radius: 8)
            .padding(.horizontal, Spacing.md)
            .padding(.bottom, Spacing.lg)
            .transition(.move(edge: .bottom))
        }
    }
}

struct QuickAddButton: View {
    let amount: Double
    @Bindable var viewModel: TodayViewModel
    
    var body: some View {
        Button {
            viewModel.addWater(amount: amount, haptics: viewModel.preferences?.hapticsEnabled ?? true)
        } label: {
            Text("+\(Int(amount))")
                .font(Theme.callout().weight(.medium))
                .foregroundStyle(Theme.accent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.md)
                .background(Theme.cardSurface, in: RoundedRectangle(cornerRadius: Radius.sm))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add \(Int(amount)) \(viewModel.unit.rawValue)")
        .accessibilityIdentifier("add\(Int(amount))")
    }
}

struct CustomAmountSheet: View {
    @Bindable var viewModel: TodayViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Amount", text: $viewModel.customAmountText)
                        .keyboardType(.decimalPad)
                        .accessibilityLabel("Custom amount in \(viewModel.unit.rawValue)")
                } header: {
                    Text("Amount (\(viewModel.unit.rawValue))")
                }
            }
            .navigationTitle("Custom amount")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if let amount = viewModel.parseCustomAmount(), amount > 0 {
                            viewModel.addWater(amount: amount, haptics: viewModel.preferences?.hapticsEnabled ?? true)
                            dismiss()
                        }
                    }
                    .disabled(viewModel.parseCustomAmount() == nil || (viewModel.parseCustomAmount() ?? 0) <= 0)
                }
            }
        }
    }
}

#Preview("Today") {
    TodayView(
        viewModel: TodayViewModel(
            appState: AppState(modelContext: ModelContainerProvider.shared.mainContext),
            modelContext: ModelContainerProvider.shared.mainContext
        ),
        showSettings: .constant(false)
    )
    .modelContainer(ModelContainerProvider.shared)
}
