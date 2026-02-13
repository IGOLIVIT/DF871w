//
//  OnboardingView.swift
//  DF871w
//
//  4-screen onboarding: welcome, personal setup, daily goal, reminders.
//

import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var currentPage = 0
    @State private var gender: String = ""
    @State private var weightText: String = ""
    @State private var activityLevel: ActivityLevel = .medium
    @State private var skipPersonal = false
    @State private var goalText: String = "2500"
    @State private var unit: VolumeUnit = .ml
    @State private var remindersEnabled = false
    @State private var reminderInterval: Double = 3
    @State private var useDemoData = false
    
    var onComplete: () -> Void
    
    var body: some View {
        TabView(selection: $currentPage) {
            welcomePage.tag(0)
            personalSetupPage.tag(1)
            dailyGoalPage.tag(2)
            remindersPage.tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(Theme.primaryBackground)
        .overlay(alignment: .bottom) {
            pageIndicator
        }
    }
    
    private var welcomePage: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()
            Image(systemName: "drop.fill")
                .font(.system(size: 80))
                .foregroundStyle(Theme.waterAccent.gradient)
            Text("AquaFlow")
                .font(Theme.largeTitle())
                .foregroundStyle(Theme.primaryText)
            Text("Build a calm hydration habit.")
                .font(Theme.title3())
                .foregroundStyle(Theme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.xl)
            Spacer()
            Button("Get started") {
                withAnimation { currentPage = 1 }
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)
            .padding(.horizontal, Spacing.xl)
            .padding(.bottom, Spacing.xl)
        }
    }
    
    private var personalSetupPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("Personal setup")
                    .font(Theme.title())
                    .foregroundStyle(Theme.primaryText)
                Text("Optional — helps us suggest a daily goal.")
                    .font(Theme.callout())
                    .foregroundStyle(Theme.secondaryText)
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Gender")
                        .font(Theme.headline())
                    Picker("Gender", selection: $gender) {
                        Text("Skip").tag("")
                        Text("Male").tag("male")
                        Text("Female").tag("female")
                    }
                    .pickerStyle(.segmented)
                }
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Weight (kg)")
                        .font(Theme.headline())
                    TextField("e.g. 70", text: $weightText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                }
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Activity level")
                        .font(Theme.headline())
                    Picker("Activity", selection: $activityLevel) {
                        ForEach(ActivityLevel.allCases, id: \.self) { level in
                            Text(level.displayName).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Button("Skip and set manually") {
                    skipPersonal = true
                    withAnimation { currentPage = 2 }
                }
                .font(Theme.callout())
                .foregroundStyle(Theme.secondaryText)
                
                Spacer(minLength: Spacing.xl)
                
                Button("Continue") {
                    withAnimation { currentPage = 2 }
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .frame(maxWidth: .infinity)
            }
            .padding(Spacing.lg)
        }
    }
    
    private var dailyGoalPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("Daily goal")
                    .font(Theme.title())
                    .foregroundStyle(Theme.primaryText)
                Text("We'll suggest a goal based on your profile. You can edit it anytime.")
                    .font(Theme.callout())
                    .foregroundStyle(Theme.secondaryText)
                
                let suggested = HydrationCalculator.suggestedGoal(
                    weightKg: Double(weightText.replacingOccurrences(of: ",", with: ".")),
                    activityLevel: activityLevel,
                    gender: gender.isEmpty ? nil : gender
                )
                
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Goal (\(unit.rawValue))")
                        .font(Theme.headline())
                    TextField("Daily goal", text: $goalText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                        .onAppear {
                            if goalText == "2500" {
                                goalText = "\(Int(unit == .ml ? suggested : suggested / 29.5735))"
                            }
                        }
                }
                
                Picker("Unit", selection: $unit) {
                    Text("ml").tag(VolumeUnit.ml)
                    Text("oz").tag(VolumeUnit.oz)
                }
                .pickerStyle(.segmented)
                
                Toggle("Add demo data", isOn: $useDemoData)
                    .tint(Theme.accent)
                
                Spacer(minLength: Spacing.xl)
                
                Button("Continue") {
                    withAnimation { currentPage = 3 }
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .frame(maxWidth: .infinity)
            }
            .padding(Spacing.lg)
        }
    }
    
    private var remindersPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("Reminders")
                    .font(Theme.title())
                    .foregroundStyle(Theme.primaryText)
                Text("Optional. We'll only ask for notification permission if you enable reminders.")
                    .font(Theme.callout())
                    .foregroundStyle(Theme.secondaryText)
                
                Toggle("Enable reminders", isOn: $remindersEnabled)
                    .tint(Theme.accent)
                
                if remindersEnabled {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Every (hours)")
                            .font(Theme.headline())
                        Picker("Interval", selection: $reminderInterval) {
                            Text("2").tag(2.0)
                            Text("3").tag(3.0)
                            Text("4").tag(4.0)
                        }
                        .pickerStyle(.segmented)
                    }
                }
                
                Spacer(minLength: Spacing.xl)
                
                Button("Start") {
                    completeOnboarding()
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .frame(maxWidth: .infinity)
            }
            .padding(Spacing.lg)
        }
    }
    
    private var pageIndicator: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(0..<4, id: \.self) { i in
                Circle()
                    .fill(i == currentPage ? Theme.accent : Theme.divider)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.bottom, Spacing.lg)
    }
    
    private func completeOnboarding() {
        let goalMl: Double
        if let g = Double(goalText.replacingOccurrences(of: ",", with: ".")), g > 0 {
            goalMl = unit == .ml ? g : g * 29.5735
        } else {
            goalMl = 2500
        }
        
        let prefs = Preferences(
            unit: unit.rawValue,
            dailyGoal: min(5000, max(500, goalMl)),
            themeChoice: "system",
            visualStyle: VisualStyle.softWave.rawValue,
            hapticsEnabled: true,
            remindersEnabled: remindersEnabled,
            sleepStartHour: 22,
            sleepEndHour: 7,
            reminderIntervalHours: remindersEnabled ? reminderInterval : nil,
            customReminderTimes: nil,
            hasCompletedOnboarding: true,
            gender: gender.isEmpty ? nil : gender,
            weightKg: Double(weightText.replacingOccurrences(of: ",", with: ".")),
            activityLevel: activityLevel.rawValue
        )
        modelContext.insert(prefs)
        
        if useDemoData {
            insertDemoData(context: modelContext, goal: prefs.dailyGoal)
        }
        
        if remindersEnabled {
            Task {
                let granted = await NotificationService.shared.requestPermission()
                if granted {
                    await NotificationService.shared.scheduleReminders(
                        intervalHours: reminderInterval,
                        customTimes: nil,
                        sleepStart: 22,
                        sleepEnd: 7
                    )
                }
            }
        }
        
        try? modelContext.save()
        onComplete()
    }
    
    private func insertDemoData(context: ModelContext, goal: Double) {
        let calendar = Calendar.current
        for dayOffset in 0..<14 {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) else { continue }
            let logsPerDay = Int.random(in: 3...8)
            for _ in 0..<logsPerDay {
                let hour = Int.random(in: 7...21)
                let minute = Int.random(in: 0...59)
                var comp = calendar.dateComponents([.year, .month, .day], from: date)
                comp.hour = hour
                comp.minute = minute
                let timestamp = calendar.date(from: comp) ?? date
                let amount = Double([100, 250, 250, 500, 500].randomElement()!)
                let log = WaterLog(amount: amount, unit: "ml", timestamp: timestamp, source: .app)
                context.insert(log)
            }
        }
        try? context.save()
    }
}

#Preview("Onboarding") {
    OnboardingView(onComplete: {})
        .modelContainer(ModelContainerProvider.shared)
}
