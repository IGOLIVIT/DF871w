//
//  SettingsView.swift
//  DF871w
//
//  Settings: units, goal, theme, reminders, export/import, reset.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var prefs: Preferences?
    @State private var showExportSheet = false
    @State private var showImportPicker = false
    @State private var showResetAlert = false
    @State private var showGoalEditor = false
    @State private var editedGoal: String = ""
    @State private var importError: String?
    @State private var showImportError = false
    
    var body: some View {
        NavigationStack {
            Form {
                unitsSection
                goalSection
                appearanceSection
                remindersSection
                exportImportSection
                dangerZoneSection
                privacySection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear { loadPreferences() }
            .sheet(isPresented: $showExportSheet) {
                ExportSheet(modelContext: modelContext)
            }
            .fileImporter(
                isPresented: $showImportPicker,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                handleImport(result: result)
            }
            .alert("Reset all data", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    resetAllData()
                    dismiss()
                }
            } message: {
                Text("This will delete all your hydration logs and reset preferences. This cannot be undone.")
            }
            .alert("Import failed", isPresented: $showImportError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(importError ?? "The file could not be imported.")
            }
            .sheet(isPresented: $showGoalEditor) {
                GoalEditorSheet(
                    currentGoal: prefs?.dailyGoal ?? 2500,
                    unit: prefs?.unitEnum ?? .ml,
                    onSave: { newGoal in
                        prefs?.dailyGoal = newGoal
                        try? modelContext.save()
                        showGoalEditor = false
                    },
                    onCancel: { showGoalEditor = false }
                )
            }
        }
    }
    
    private var unitsSection: some View {
        Section("Units") {
            Picker("Volume", selection: binding(\.unit, defaultValue: "ml")) {
                Text("ml").tag("ml")
                Text("oz").tag("oz")
            }
        }
    }
    
    private var goalSection: some View {
        Section("Daily goal") {
            HStack {
                Text("Goal")
                Spacer()
                Text("\(Int(prefs?.unitEnum == .oz ? (prefs?.dailyGoal ?? 2500) / 29.5735 : (prefs?.dailyGoal ?? 2500))) \(prefs?.unit ?? "ml")")
                    .foregroundStyle(Theme.secondaryText)
                Button("Edit") { showGoalEditor = true }
            }
        }
    }
    
    private var appearanceSection: some View {
        Section("Appearance") {
            Picker("Theme", selection: binding(\.themeChoice, defaultValue: "system")) {
                Text("System").tag("system")
                Text("Light").tag("light")
                Text("Dark").tag("dark")
            }
            Picker("Visual style", selection: binding(\.visualStyle, defaultValue: VisualStyle.softWave.rawValue)) {
                Text("Glass").tag(VisualStyle.glass.rawValue)
                Text("Soft Wave").tag(VisualStyle.softWave.rawValue)
                Text("Minimal Ring").tag(VisualStyle.minimalRing.rawValue)
            }
            Toggle("Haptic feedback", isOn: binding(\.hapticsEnabled, defaultValue: true))
        }
    }
    
    private var remindersSection: some View {
        Section("Reminders") {
            Toggle("Enable reminders", isOn: binding(\.remindersEnabled, defaultValue: false))
        }
    }
    
    private var exportImportSection: some View {
        Section("Data") {
            Button("Export data") {
                showExportSheet = true
            }
            Button("Import data") {
                showImportPicker = true
            }
        }
    }
    
    private var dangerZoneSection: some View {
        Section {
            Button(role: .destructive) {
                showResetAlert = true
            } label: {
                Text("Reset all data")
            }
        }
    }
    
    private var privacySection: some View {
        Section {
            Text("Your data stays on your device. We don't collect or share any personal information.")
                .font(Theme.caption())
                .foregroundStyle(Theme.secondaryText)
        }
    }
    
    private func binding<T>(_ keyPath: ReferenceWritableKeyPath<Preferences, T>, defaultValue: T) -> Binding<T> {
        Binding(
            get: { prefs?[keyPath: keyPath] ?? defaultValue },
            set: { prefs?[keyPath: keyPath] = $0; try? modelContext.save() }
        )
    }
    
    private func loadPreferences() {
        prefs = try? modelContext.fetch(FetchDescriptor<Preferences>()).first
    }
    
    private func handleImport(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            guard url.startAccessingSecurityScopedResource() else {
                importError = "Could not access the file."
                showImportError = true
                return
            }
            defer { url.stopAccessingSecurityScopedResource() }
            do {
                let data = try Data(contentsOf: url)
                let (count, _) = try ExportImportService.importData(data, into: modelContext)
                dismiss()
            } catch {
                importError = error.localizedDescription
                showImportError = true
            }
        case .failure(let error):
            importError = error.localizedDescription
            showImportError = true
        }
    }
    
    private func resetAllData() {
        do {
            try modelContext.delete(model: WaterLog.self)
            let prefsList = try modelContext.fetch(FetchDescriptor<Preferences>())
            for p in prefsList {
                modelContext.delete(p)
            }
            let defaultPrefs = Preferences(hasCompletedOnboarding: true)
            modelContext.insert(defaultPrefs)
            try modelContext.save()
        } catch {}
    }
}

struct GoalEditorSheet: View {
    let currentGoal: Double
    let unit: VolumeUnit
    let onSave: (Double) -> Void
    let onCancel: () -> Void
    
    @State private var goalText: String = ""
    @FocusState private var focused: Bool
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Daily goal (\(unit.rawValue))", text: $goalText)
                        .keyboardType(.decimalPad)
                        .focused($focused)
                }
            }
            .navigationTitle("Daily goal")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                let val = unit == .ml ? Int(currentGoal) : Int(currentGoal / 29.5735)
                goalText = "\(val)"
                focused = true
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onCancel() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let val = Double(goalText), val > 0 {
                            let ml = unit == .ml ? val : val * 29.5735
                            onSave(min(5000, max(500, ml)))
                        }
                    }
                    .disabled(Double(goalText) == nil || (Double(goalText) ?? 0) <= 0)
                }
            }
        }
    }
}

struct ExportSheet: View {
    let modelContext: ModelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var exportURL: URL?
    
    var body: some View {
        NavigationStack {
            Group {
                if let url = exportURL {
                    VStack(spacing: Spacing.md) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(Theme.success)
                        Text("Export ready")
                            .font(Theme.title3())
                        Text("Saved to Files")
                            .font(Theme.body())
                            .foregroundStyle(Theme.secondaryText)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ProgressView("Exporting…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Export")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                performExport()
            }
        }
    }
    
    private func performExport() {
        let logs = (try? modelContext.fetch(FetchDescriptor<WaterLog>())) ?? []
        let prefs = try? modelContext.fetch(FetchDescriptor<Preferences>()).first
        do {
            let data = try ExportImportService.exportData(logs: logs, preferences: prefs)
            let fileName = "AquaFlow_Export_\(dateString()).json"
            let temp = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
            try data.write(to: temp)
            exportURL = temp
        } catch {}
    }
    
    private func dateString() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd_HHmm"
        return f.string(from: Date())
    }
}

#Preview("Settings") {
    SettingsView()
        .modelContainer(ModelContainerProvider.shared)
}
