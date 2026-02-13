//
//  WaterLog.swift
//  DF871w
//
//  SwiftData model for water intake entries.
//

import Foundation
import SwiftData

@Model
final class WaterLog {
    var id: UUID
    var amount: Double
    var unit: String
    var timestamp: Date
    var source: String
    var note: String?
    
    init(
        id: UUID = UUID(),
        amount: Double,
        unit: String,
        timestamp: Date = Date(),
        source: LogSource = .app,
        note: String? = nil
    ) {
        self.id = id
        self.amount = amount
        self.unit = unit
        self.timestamp = timestamp
        self.source = source.rawValue
        self.note = note
    }
    
    var sourceEnum: LogSource {
        LogSource(rawValue: source) ?? .app
    }
}

enum LogSource: String, Codable, CaseIterable {
    case app = "app"
    case widget = "widget"
    case reminder = "reminder"
}
