//
//  ExportImportService.swift
//  DF871w
//
//  Export and import hydration data as JSON.
//

import Foundation
import SwiftData

struct ExportImportService {
    
    struct ExportData: Codable {
        let version: Int
        let exportDate: Date
        let logs: [ExportLog]
        let preferences: ExportPreferences?
    }
    
    struct ExportLog: Codable {
        let id: String
        let amount: Double
        let unit: String
        let timestamp: Date
        let source: String
        let note: String?
    }
    
    struct ExportPreferences: Codable {
        let unit: String
        let dailyGoal: Double
        let visualStyle: String
    }
    
    static func exportData(logs: [WaterLog], preferences: Preferences?) throws -> Data {
        let exportLogs = logs.map { log in
            ExportLog(
                id: log.id.uuidString,
                amount: log.amount,
                unit: log.unit,
                timestamp: log.timestamp,
                source: log.source,
                note: log.note
            )
        }
        
        let prefs: ExportPreferences? = preferences.map {
            ExportPreferences(
                unit: $0.unit,
                dailyGoal: $0.dailyGoal,
                visualStyle: $0.visualStyle
            )
        }
        
        let data = ExportData(
            version: 1,
            exportDate: Date(),
            logs: exportLogs,
            preferences: prefs
        )
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(data)
    }
    
    static func importData(
        _ data: Data,
        into context: ModelContext
    ) throws -> (importedCount: Int, preferencesApplied: Bool) {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        let exportData = try decoder.decode(ExportData.self, from: data)
        
        var count = 0
        for exportLog in exportData.logs {
            let log = WaterLog(
                id: UUID(uuidString: exportLog.id) ?? UUID(),
                amount: exportLog.amount,
                unit: exportLog.unit,
                timestamp: exportLog.timestamp,
                source: LogSource(rawValue: exportLog.source) ?? .app,
                note: exportLog.note
            )
            context.insert(log)
            count += 1
        }
        
        var prefsApplied = false
        if let prefs = exportData.preferences {
            let descriptor = FetchDescriptor<Preferences>()
            if let existing = try context.fetch(descriptor).first {
                existing.unit = prefs.unit
                existing.dailyGoal = prefs.dailyGoal
                existing.visualStyle = prefs.visualStyle
                prefsApplied = true
            }
        }
        
        try context.save()
        return (count, prefsApplied)
    }
    
    static func validateImportData(_ data: Data) -> Bool {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode(ExportData.self, from: data)) != nil
    }
}
