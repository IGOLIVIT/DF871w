//
//  DF871wApp.swift
//  DF871w
//
//  AquaFlow - Hydration tracker
//

import SwiftUI
import SwiftData

enum WidgetPendingAdd {
    private static let key = "aquaflow.pendingWidgetAdd"
    static func store(_ amount: Double) {
        UserDefaults.standard.set(amount, forKey: key)
    }
    static func consume() -> Double? {
        let val = UserDefaults.standard.double(forKey: key)
        UserDefaults.standard.removeObject(forKey: key)
        return val > 0 ? val : nil
    }
}

@main
struct DF871wApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .onOpenURL { url in
                    guard url.scheme == "aquaflow", url.host == "add",
                          let amountStr = url.pathComponents.dropFirst().first,
                          let amount = Double(amountStr), amount > 0 else { return }
                    WidgetPendingAdd.store(amount)
                }
        }
        .modelContainer(ModelContainerProvider.shared)
    }
}
