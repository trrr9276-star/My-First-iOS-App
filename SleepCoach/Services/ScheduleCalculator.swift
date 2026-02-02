import Foundation

/// Utility service for sleep schedule calculations
struct ScheduleCalculator {

    // MARK: - Time Calculations

    /// Calculate the target bedtime from wake up time and sleep goals
    static func calculateBedtime(
        wakeUpTime: Date,
        sleepHours: Double,
        fallAsleepMinutes: Double
    ) -> Date {
        let totalSeconds = (sleepHours * 3600) + (fallAsleepMinutes * 60)
        return wakeUpTime.addingTimeInterval(-totalSeconds)
    }

    /// Calculate the target sleep time (actual falling asleep time)
    static func calculateSleepTime(
        wakeUpTime: Date,
        sleepHours: Double
    ) -> Date {
        return wakeUpTime.addingTimeInterval(-sleepHours * 3600)
    }

    /// Calculate phase trigger times based on bedtime
    static func calculatePhaseTimes(
        phases: [TimelinePhase],
        bedtime: Date
    ) -> [(phase: TimelinePhase, triggerTime: Date)] {
        return phases
            .filter { $0.isEnabled }
            .map { phase in
                (phase, phase.triggerTime(for: bedtime))
            }
            .sorted { $0.triggerTime < $1.triggerTime }
    }

    // MARK: - Status Helpers

    /// Determine current phase status
    static func currentPhaseInfo(
        phases: [TimelinePhase],
        bedtime: Date,
        currentTime: Date = Date()
    ) -> (current: TimelinePhase?, next: TimelinePhase?, timeUntilNext: TimeInterval?) {

        let phaseTimes = calculatePhaseTimes(phases: phases, bedtime: bedtime)

        guard !phaseTimes.isEmpty else {
            return (nil, nil, nil)
        }

        var currentPhase: TimelinePhase?
        var nextPhase: TimelinePhase?

        for (index, phaseTime) in phaseTimes.enumerated() {
            if currentTime >= phaseTime.triggerTime {
                currentPhase = phaseTime.phase
                if index + 1 < phaseTimes.count {
                    nextPhase = phaseTimes[index + 1].phase
                }
            } else if nextPhase == nil {
                nextPhase = phaseTime.phase
                break
            }
        }

        var timeUntilNext: TimeInterval?
        if let next = nextPhase {
            let nextTime = next.triggerTime(for: bedtime)
            if nextTime > currentTime {
                timeUntilNext = nextTime.timeIntervalSince(currentTime)
            }
        }

        return (currentPhase, nextPhase, timeUntilNext)
    }

    // MARK: - Formatting

    /// Format time interval as human-readable string
    static func formatTimeInterval(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60

        if hours > 0 {
            if minutes > 0 {
                return "\(hours)h \(minutes)m"
            }
            return "\(hours)h"
        }
        return "\(minutes)m"
    }

    /// Format time interval in Chinese
    static func formatTimeIntervalChinese(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60

        if hours > 0 {
            if minutes > 0 {
                return "\(hours)小时\(minutes)分钟"
            }
            return "\(hours)小时"
        }
        return "\(minutes)分钟"
    }

    /// Format sleep duration nicely
    static func formatSleepDuration(_ hours: Double) -> String {
        let wholeHours = Int(hours)
        let minutes = Int((hours - Double(wholeHours)) * 60)

        if minutes == 0 {
            return "\(wholeHours)h"
        }
        return "\(wholeHours)h \(minutes)m"
    }

    // MARK: - Validation

    /// Validate sleep settings
    static func validateSettings(
        wakeUpTime: Date,
        sleepHours: Double,
        fallAsleepMinutes: Double
    ) -> [String] {
        var warnings: [String] = []

        if sleepHours < 4 {
            warnings.append("Very short sleep duration. Consider increasing to at least 6 hours.")
        } else if sleepHours > 12 {
            warnings.append("Very long sleep duration. Most adults need 7-9 hours.")
        }

        if fallAsleepMinutes > 60 {
            warnings.append("If it regularly takes over an hour to fall asleep, consider consulting a doctor.")
        }

        // Check if bedtime would be in the past
        let bedtime = calculateBedtime(
            wakeUpTime: wakeUpTime,
            sleepHours: sleepHours,
            fallAsleepMinutes: fallAsleepMinutes
        )

        if bedtime < Date() {
            warnings.append("Your calculated bedtime has already passed for tonight.")
        }

        return warnings
    }

    // MARK: - Week Analysis

    /// Calculate average sleep from multiple nights
    static func calculateAverageSleep(_ sleepData: [SleepData]) -> Double? {
        guard !sleepData.isEmpty else { return nil }
        let total = sleepData.reduce(0.0) { $0 + $1.sleepHours }
        return total / Double(sleepData.count)
    }

    /// Calculate sleep debt
    static func calculateSleepDebt(
        targetHours: Double,
        actualSleepData: [SleepData]
    ) -> Double {
        let totalTarget = targetHours * Double(actualSleepData.count)
        let totalActual = actualSleepData.reduce(0.0) { $0 + $1.sleepHours }
        return max(0, totalTarget - totalActual)
    }
}
