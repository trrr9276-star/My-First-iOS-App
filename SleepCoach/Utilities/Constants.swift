import SwiftUI

/// App-wide constants and configuration
enum AppConstants {

    // MARK: - App Info
    static let appName = "Sleep Coach"
    static let appVersion = "1.0.0"
    static let appBuildNumber = "1"

    // MARK: - Design System Colors
    enum Colors {
        // Primary palette - Night theme
        static let primaryDark = Color(hex: "1a1a2e")
        static let primaryMedium = Color(hex: "16213e")
        static let primaryLight = Color(hex: "0f3460")

        // Accent colors
        static let accent = Color(hex: "f4a261")
        static let accentSecondary = Color(hex: "e9c46a")

        // Semantic colors
        static let success = Color(hex: "2a9d8f")
        static let warning = Color(hex: "e9c46a")
        static let error = Color(hex: "e76f51")

        // Text colors
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.7)
        static let textTertiary = Color.white.opacity(0.5)

        // Background
        static let background = Color(hex: "0d1117")
        static let cardBackground = Color(hex: "161b22")
        static let cardBackgroundLight = Color(hex: "21262d")
    }

    // MARK: - Typography
    enum Typography {
        static let largeTitle: Font = .system(size: 34, weight: .bold, design: .rounded)
        static let title: Font = .system(size: 28, weight: .bold, design: .rounded)
        static let title2: Font = .system(size: 22, weight: .semibold, design: .rounded)
        static let title3: Font = .system(size: 20, weight: .semibold, design: .rounded)
        static let headline: Font = .system(size: 17, weight: .semibold, design: .rounded)
        static let body: Font = .system(size: 17, weight: .regular, design: .rounded)
        static let callout: Font = .system(size: 16, weight: .regular, design: .rounded)
        static let caption: Font = .system(size: 12, weight: .regular, design: .rounded)

        // Special large time display
        static let timeDisplay: Font = .system(size: 48, weight: .bold, design: .rounded)
        static let countdownDisplay: Font = .system(size: 36, weight: .semibold, design: .rounded)
    }

    // MARK: - Spacing
    enum Spacing {
        static let xxxs: CGFloat = 2
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Corner Radius
    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let extraLarge: CGFloat = 24
    }

    // MARK: - Animation
    enum Animation {
        static let quick: SwiftUI.Animation = .easeInOut(duration: 0.2)
        static let standard: SwiftUI.Animation = .easeInOut(duration: 0.3)
        static let slow: SwiftUI.Animation = .easeInOut(duration: 0.5)
        static let spring: SwiftUI.Animation = .spring(response: 0.4, dampingFraction: 0.75)
    }

    // MARK: - Default Values
    enum Defaults {
        static let wakeUpHour = 7
        static let wakeUpMinute = 0
        static let targetSleepHours: Double = 7.5
        static let fallAsleepMinutes: Double = 15

        // Phase defaults (minutes before bed)
        static let stopCaffeineMinutes = 360  // 6 hours
        static let stopExerciseMinutes = 180  // 3 hours
        static let windDownMinutes = 60       // 1 hour
        static let dimLightsMinutes = 30
        static let bedtimeMinutes = 0
    }

    // MARK: - Limits
    enum Limits {
        static let minSleepHours: Double = 4
        static let maxSleepHours: Double = 12
        static let minFallAsleepMinutes: Double = 0
        static let maxFallAsleepMinutes: Double = 120
    }
}

// MARK: - Phase Icons
enum PhaseIcon {
    static let caffeine = "cup.and.saucer.fill"
    static let exercise = "figure.run"
    static let windDown = "moon.stars"
    static let dimLights = "lightbulb.min"
    static let bedtime = "bed.double.fill"
    static let sleep = "zzz"
    static let wake = "sun.horizon.fill"
}

// MARK: - Notification Identifiers
enum NotificationIdentifier {
    static let phasePrefix = "sleep-phase-"
    static let preReminderPrefix = "sleep-pre-"
    static let dailyReminder = "daily-schedule-reminder"
}

// MARK: - UserDefaults Keys
enum UserDefaultsKey {
    static let hasCompletedOnboarding = "hasCompletedOnboarding"
    static let wakeUpTime = "wakeUpTime"
    static let targetSleepHours = "targetSleepHours"
    static let fallAsleepMinutes = "fallAsleepMinutes"
    static let notificationsEnabled = "notificationsEnabled"
    static let customPhases = "customPhases"
}
