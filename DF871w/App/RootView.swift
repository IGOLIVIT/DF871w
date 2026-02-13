//
//  RootView.swift
//  DF871w
//
//  Root view: onboarding or main tabs.
//

import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var prefsList: [Preferences]
    
    private var hasCompletedOnboarding: Bool {
        prefsList.first?.hasCompletedOnboarding ?? false
    }
    
    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabView(modelContext: modelContext)
            } else {
                OnboardingView {
                    ensurePreferences()
                }
            }
        }
        .preferredColorScheme(colorScheme)
    }
    
    private var colorScheme: ColorScheme? {
        guard let choice = prefsList.first?.themeEnum else { return nil }
        switch choice {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }
    
    private func ensurePreferences() {
        if (try? modelContext.fetch(FetchDescriptor<Preferences>())).flatMap({ $0.isEmpty }) ?? true {
            let p = Preferences(hasCompletedOnboarding: true)
            modelContext.insert(p)
            try? modelContext.save()
        }
    }
}
