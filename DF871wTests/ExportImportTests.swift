//
//  ExportImportTests.swift
//  DF871wTests
//

import Foundation
import Testing
import SwiftData
@testable import DF871w

struct ExportImportTests {
    
    @Test func exportImportRoundTrip() throws {
        let schema = Schema([WaterLog.self, Preferences.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        
        let log = WaterLog(amount: 250, unit: "ml", source: .app, note: nil)
        context.insert(log)
        try context.save()
        
        let logs = try context.fetch(FetchDescriptor<WaterLog>())
        let prefs = try context.fetch(FetchDescriptor<Preferences>()).first
        
        let data = try ExportImportService.exportData(logs: logs, preferences: prefs)
        #expect(data.count > 0)
        
        let container2 = try ModelContainer(for: schema, configurations: [ModelConfiguration(isStoredInMemoryOnly: true)])
        let context2 = ModelContext(container2)
        
        let (importedCount, _) = try ExportImportService.importData(data, into: context2)
        #expect(importedCount == 1)
        
        let imported = try context2.fetch(FetchDescriptor<WaterLog>())
        #expect(imported.count == 1)
        #expect(imported[0].amount == 250)
    }
    
    @Test func validateImportData() {
        let valid = """
        {"version":1,"exportDate":"2024-01-01T00:00:00Z","logs":[{"id":"uuid","amount":100,"unit":"ml","timestamp":"2024-01-01T12:00:00Z","source":"app","note":null}],"preferences":null}
        """.data(using: .utf8)!
        
        #expect(ExportImportService.validateImportData(valid) == true)
        
        let invalid = "not json".data(using: .utf8)!
        #expect(ExportImportService.validateImportData(invalid) == false)
    }
}
