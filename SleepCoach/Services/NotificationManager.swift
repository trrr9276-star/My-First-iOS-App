import Foundation
import UserNotifications

/// Manages local notifications for sleep phase reminders
@MainActor
class NotificationManager: ObservableObject {

    static let shared = NotificationManager()

    @Published var isAuthorized = false
    @Published var pendingNotifications: [UNNotificationRequest] = []

    private let notificationCenter = UNUserNotificationCenter.current()

    private init() {
        Task {
            await checkAuthorizationStatus()
        }
    }

    // MARK: - Authorization

    /// Request notification permissions
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await notificationCenter.requestAuthorization(
                options: [.alert, .sound, .badge]
            )
            isAuthorized = granted
            return granted
        } catch {
            print("Failed to request notification authorization: \(error)")
            return false
        }
    }

    /// Check current authorization status
    func checkAuthorizationStatus() async {
        let settings = await notificationCenter.notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    // MARK: - Scheduling

    /// Schedule all notifications for tonight based on the sleep schedule
    func scheduleNotifications(
        for schedule: SleepSchedule,
        settings: UserSettings
    ) async {
        // First, remove all existing sleep-related notifications
        await removeAllScheduledNotifications()

        guard settings.notificationsEnabled else { return }
        guard isAuthorized else {
            print("Notifications not authorized")
            return
        }

        for scheduledPhase in schedule.scheduledPhases {
            // Check if this specific phase has notifications enabled
            guard settings.isNotificationEnabled(for: scheduledPhase.phase.id) else {
                continue
            }

            // Only schedule if the trigger time is in the future
            guard scheduledPhase.triggerTime > Date() else {
                continue
            }

            // Schedule main notification
            await schedulePhaseNotification(
                phase: scheduledPhase.phase,
                triggerTime: scheduledPhase.triggerTime
            )

            // Schedule pre-reminder if enabled
            if settings.preReminderEnabled {
                let preReminderTime = scheduledPhase.triggerTime.addingTimeInterval(
                    -Double(settings.preReminderMinutes) * 60
                )
                if preReminderTime > Date() {
                    await schedulePreReminder(
                        phase: scheduledPhase.phase,
                        triggerTime: preReminderTime
                    )
                }
            }
        }

        // Update pending notifications list
        await fetchPendingNotifications()
    }

    /// Schedule a notification for a specific phase
    private func schedulePhaseNotification(phase: TimelinePhase, triggerTime: Date) async {
        let content = UNMutableNotificationContent()
        content.title = phase.localizedName
        content.body = phase.localizedSuggestion
        content.sound = .default
        content.categoryIdentifier = "SLEEP_PHASE"
        content.userInfo = ["phaseId": phase.id.uuidString]

        let calendar = Calendar.current
        let components = calendar.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: triggerTime
        )

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "phase-\(phase.id.uuidString)",
            content: content,
            trigger: trigger
        )

        do {
            try await notificationCenter.add(request)
        } catch {
            print("Failed to schedule notification: \(error)")
        }
    }

    /// Schedule a pre-reminder notification
    private func schedulePreReminder(phase: TimelinePhase, triggerTime: Date) async {
        let content = UNMutableNotificationContent()
        content.title = "Coming Up"
        content.body = "\(phase.localizedName) in a few minutes"
        content.sound = .default
        content.categoryIdentifier = "SLEEP_PHASE_REMINDER"
        content.userInfo = ["phaseId": phase.id.uuidString, "isPreReminder": true]

        let calendar = Calendar.current
        let components = calendar.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: triggerTime
        )

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "pre-\(phase.id.uuidString)",
            content: content,
            trigger: trigger
        )

        do {
            try await notificationCenter.add(request)
        } catch {
            print("Failed to schedule pre-reminder: \(error)")
        }
    }

    // MARK: - Management

    /// Remove all scheduled notifications
    func removeAllScheduledNotifications() async {
        notificationCenter.removeAllPendingNotificationRequests()
        pendingNotifications = []
    }

    /// Fetch list of pending notifications
    func fetchPendingNotifications() async {
        pendingNotifications = await notificationCenter.pendingNotificationRequests()
    }

    /// Remove notification for a specific phase
    func removeNotification(for phaseId: UUID) {
        notificationCenter.removePendingNotificationRequests(
            withIdentifiers: [
                "phase-\(phaseId.uuidString)",
                "pre-\(phaseId.uuidString)"
            ]
        )
    }
}

// MARK: - Notification Content Templates
extension NotificationManager {

    /// Get friendly notification content for a phase
    static func friendlyContent(for phaseName: String) -> (title: String, body: String) {
        switch phaseName {
        case "Stop Caffeine", "停止咖啡因":
            return (
                "Time to Switch Drinks",
                "Good afternoon! Avoid caffeine from now on for better sleep tonight."
            )
        case "Stop Exercise", "停止剧烈运动":
            return (
                "Wind Down Activities",
                "Time to ease off intense exercise. A gentle walk is still fine."
            )
        case "Wind Down", "放松时间":
            return (
                "Wind-down Time",
                "Even the busiest day needs an ending. Let your mind slowly relax."
            )
        case "Dim Lights", "调暗灯光":
            return (
                "Prepare for Sleep",
                "Time to freshen up. Dim the lights to help your body produce melatonin."
            )
        case "Bedtime", "上床休息":
            return (
                "Bedtime",
                "You've worked hard today. Time to rest. See you tomorrow!"
            )
        default:
            return (phaseName, "Time for the next step in your sleep routine.")
        }
    }
}
