//
//  NotificationService.swift
//  DF871w
//
//  Handles hydration reminders with calm, encouraging messages.
//

import Foundation
import UserNotifications

@MainActor
final class NotificationService {
    static let shared = NotificationService()
    
    private let center = UNUserNotificationCenter.current()
    
    private static let reminderMessages = [
        "A gentle nudge to take a sip.",
        "Your body will thank you for some water.",
        "Time for a refreshing pause.",
        "Stay hydrated, stay calm."
    ]
    
    func requestPermission() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            return false
        }
    }
    
    func checkAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await center.notificationSettings()
        return settings.authorizationStatus
    }
    
    func scheduleReminders(
        intervalHours: Double?,
        customTimes: [Double]?,
        sleepStart: Int,
        sleepEnd: Int
    ) async {
        await cancelAllReminders()
        
        if let interval = intervalHours, interval > 0 {
            await scheduleIntervalReminders(
                every: interval,
                sleepStart: sleepStart,
                sleepEnd: sleepEnd
            )
        } else if let times = customTimes, !times.isEmpty {
            await scheduleCustomTimeReminders(
                times: times,
                sleepStart: sleepStart,
                sleepEnd: sleepEnd
            )
        }
    }
    
    func cancelAllReminders() async {
        center.removePendingNotificationRequests(withIdentifiers: ["aquaflow.reminder"])
    }
    
    private func scheduleIntervalReminders(
        every hours: Double,
        sleepStart: Int,
        sleepEnd: Int
    ) async {
        let content = UNMutableNotificationContent()
        content.title = "AquaFlow"
        content.body = Self.reminderMessages.randomElement() ?? Self.reminderMessages[0]
        content.sound = .default
        
        let calendar = Calendar.current
        var date = calendar.startOfDay(for: Date())
        date = calendar.date(byAdding: .hour, value: sleepEnd, to: date) ?? date
        
        for i in 0..<min(8, Int(16 / hours)) {
            guard let triggerDate = calendar.date(byAdding: .hour, value: Int(hours) * i, to: date) else { continue }
            let comp = calendar.dateComponents([.hour, .minute], from: triggerDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comp, repeats: true)
            let request = UNNotificationRequest(
                identifier: "aquaflow.reminder.\(i)",
                content: content,
                trigger: trigger
            )
            try? await center.add(request)
        }
    }
    
    private func scheduleCustomTimeReminders(
        times: [Double],
        sleepStart: Int,
        sleepEnd: Int
    ) async {
        let content = UNMutableNotificationContent()
        content.title = "AquaFlow"
        content.body = Self.reminderMessages.randomElement() ?? Self.reminderMessages[0]
        content.sound = .default
        
        for (i, hourFraction) in times.enumerated() {
            let hour = Int(hourFraction)
            let minute = Int((hourFraction - Double(hour)) * 60)
            
            var comp = DateComponents()
            comp.hour = hour
            comp.minute = minute
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: comp, repeats: true)
            let request = UNNotificationRequest(
                identifier: "aquaflow.reminder.custom.\(i)",
                content: content,
                trigger: trigger
            )
            try? await center.add(request)
        }
    }
}
