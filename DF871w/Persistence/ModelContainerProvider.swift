//
//  ModelContainerProvider.swift
//  DF871w
//
//  SwiftData model container and schema.
//

import Foundation
import SwiftData

@MainActor
struct ModelContainerProvider {
    static let shared: ModelContainer = {
        let schema = Schema([
            WaterLog.self,
            Preferences.self
        ])
        
        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
}
