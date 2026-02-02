import Foundation

/// Represents sleep data retrieved from HealthKit
struct SleepData: Equatable {
    let date: Date
    let totalSleepDuration: TimeInterval // in seconds
    let inBedDuration: TimeInterval // in seconds
    let sleepStartTime: Date?
    let sleepEndTime: Date?

    // Sleep stages (optional, may not be available on all devices)
    let deepSleepDuration: TimeInterval?
    let lightSleepDuration: TimeInterval?
    let remSleepDuration: TimeInterval?
    let awakeDuration: TimeInterval?

    /// Total sleep in hours
    var sleepHours: Double {
        return totalSleepDuration / 3600
    }

    /// In bed duration in hours
    var inBedHours: Double {
        return inBedDuration / 3600
    }

    /// Sleep efficiency percentage
    var sleepEfficiency: Double? {
        guard inBedDuration > 0 else { return nil }
        return (totalSleepDuration / inBedDuration) * 100
    }

    /// Check if user met their sleep goal
    func metGoal(targetHours: Double) -> Bool {
        return sleepHours >= targetHours
    }

    /// Difference from goal in hours (positive = exceeded, negative = deficit)
    func differenceFromGoal(targetHours: Double) -> Double {
        return sleepHours - targetHours
    }
}

// MARK: - Sleep Quality Rating
extension SleepData {
    enum SleepQuality {
        case excellent
        case good
        case fair
        case poor

        var description: String {
            switch self {
            case .excellent: return "Excellent"
            case .good: return "Good"
            case .fair: return "Fair"
            case .poor: return "Poor"
            }
        }

        var localizedDescription: String {
            switch self {
            case .excellent: return "非常好"
            case .good: return "良好"
            case .fair: return "一般"
            case .poor: return "不佳"
            }
        }

        var emoji: String {
            switch self {
            case .excellent: return "😴"
            case .good: return "😊"
            case .fair: return "😐"
            case .poor: return "😫"
            }
        }
    }

    func quality(targetHours: Double) -> SleepQuality {
        let percentage = sleepHours / targetHours

        switch percentage {
        case 0.95...: return .excellent
        case 0.85..<0.95: return .good
        case 0.70..<0.85: return .fair
        default: return .poor
        }
    }
}

// MARK: - Mock Data for Previews
extension SleepData {
    static let mockGoodSleep = SleepData(
        date: Date(),
        totalSleepDuration: 7.5 * 3600,
        inBedDuration: 8 * 3600,
        sleepStartTime: Calendar.current.date(bySettingHour: 23, minute: 15, second: 0, of: Date()),
        sleepEndTime: Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date()),
        deepSleepDuration: 1.5 * 3600,
        lightSleepDuration: 4 * 3600,
        remSleepDuration: 1.5 * 3600,
        awakeDuration: 0.5 * 3600
    )

    static let mockPoorSleep = SleepData(
        date: Date(),
        totalSleepDuration: 5 * 3600,
        inBedDuration: 6 * 3600,
        sleepStartTime: Calendar.current.date(bySettingHour: 1, minute: 30, second: 0, of: Date()),
        sleepEndTime: Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date()),
        deepSleepDuration: 0.8 * 3600,
        lightSleepDuration: 3 * 3600,
        remSleepDuration: 0.8 * 3600,
        awakeDuration: 0.4 * 3600
    )
}
