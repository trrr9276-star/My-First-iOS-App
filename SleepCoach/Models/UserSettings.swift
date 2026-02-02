import Foundation
import SwiftUI

/// User's sleep preferences and settings
class UserSettings: ObservableObject {

    // MARK: - Sleep Goals
    @AppStorage("wakeUpHour") private var wakeUpHour: Int = 7
    @AppStorage("wakeUpMinute") private var wakeUpMinute: Int = 0
    @AppStorage("targetSleepHours") var targetSleepHours: Double = 7.5
    @AppStorage("fallAsleepMinutes") var fallAsleepMinutes: Double = 15

    // MARK: - Notification Settings
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @AppStorage("preReminderEnabled") var preReminderEnabled: Bool = false
    @AppStorage("preReminderMinutes") var preReminderMinutes: Int = 5

    // MARK: - App State
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("hasRequestedHealthKit") var hasRequestedHealthKit: Bool = false
    @AppStorage("hasRequestedNotifications") var hasRequestedNotifications: Bool = false

    // MARK: - Timeline Phase Settings (stored as JSON)
    @AppStorage("customPhases") private var customPhasesData: Data = Data()

    /// Wake up time as a Date (using today's date as base)
    var wakeUpTime: Date {
        get {
            var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            components.hour = wakeUpHour
            components.minute = wakeUpMinute
            return Calendar.current.date(from: components) ?? Date()
        }
        set {
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            wakeUpHour = components.hour ?? 7
            wakeUpMinute = components.minute ?? 0
        }
    }

    /// Target bedtime calculated from wake up time and sleep goals
    var targetBedTime: Date {
        let sleepSeconds = targetSleepHours * 3600
        let fallAsleepSeconds = fallAsleepMinutes * 60
        return wakeUpTime.addingTimeInterval(-(sleepSeconds + fallAsleepSeconds))
    }

    /// Target sleep time (when to actually fall asleep)
    var targetSleepTime: Date {
        let sleepSeconds = targetSleepHours * 3600
        return wakeUpTime.addingTimeInterval(-sleepSeconds)
    }

    /// Custom timeline phases
    var timelinePhases: [TimelinePhase] {
        get {
            if customPhasesData.isEmpty {
                return TimelinePhase.defaultPhases
            }
            do {
                return try JSONDecoder().decode([TimelinePhase].self, from: customPhasesData)
            } catch {
                return TimelinePhase.defaultPhases
            }
        }
        set {
            do {
                customPhasesData = try JSONEncoder().encode(newValue)
                objectWillChange.send()
            } catch {
                print("Failed to encode phases: \(error)")
            }
        }
    }

    /// Notification settings per phase
    @AppStorage("phaseNotificationSettings") private var phaseNotificationData: Data = Data()

    var phaseNotificationSettings: [UUID: Bool] {
        get {
            guard !phaseNotificationData.isEmpty else { return [:] }
            do {
                // Decode as [String: Bool] since UUID is not directly Codable as key
                let stringDict = try JSONDecoder().decode([String: Bool].self, from: phaseNotificationData)
                var result: [UUID: Bool] = [:]
                for (key, value) in stringDict {
                    if let uuid = UUID(uuidString: key) {
                        result[uuid] = value
                    }
                }
                return result
            } catch {
                return [:]
            }
        }
        set {
            do {
                // Encode as [String: Bool]
                let stringDict = Dictionary(uniqueKeysWithValues: newValue.map { ($0.key.uuidString, $0.value) })
                phaseNotificationData = try JSONEncoder().encode(stringDict)
            } catch {
                print("Failed to encode notification settings: \(error)")
            }
        }
    }

    /// Check if notifications are enabled for a specific phase
    func isNotificationEnabled(for phaseId: UUID) -> Bool {
        return phaseNotificationSettings[phaseId] ?? true // Default to enabled
    }

    /// Toggle notification for a specific phase
    func setNotificationEnabled(_ enabled: Bool, for phaseId: UUID) {
        var settings = phaseNotificationSettings
        settings[phaseId] = enabled
        phaseNotificationSettings = settings
    }

    /// Reset all settings to defaults
    func resetToDefaults() {
        wakeUpHour = 7
        wakeUpMinute = 0
        targetSleepHours = 7.5
        fallAsleepMinutes = 15
        notificationsEnabled = true
        preReminderEnabled = false
        preReminderMinutes = 5
        customPhasesData = Data()
        phaseNotificationData = Data()
    }

    /// Create a sleep schedule for tonight
    func createTonightSchedule() -> SleepSchedule {
        return SleepSchedule(settings: self, phases: timelinePhases)
    }
}

// MARK: - Preview Helper
extension UserSettings {
    static var preview: UserSettings {
        let settings = UserSettings()
        return settings
    }
}
