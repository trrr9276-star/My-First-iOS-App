import Foundation

/// Core model representing the user's sleep schedule for tonight
struct SleepSchedule {
    let wakeUpTime: Date
    let sleepDuration: TimeInterval // in seconds
    let fallAsleepDuration: TimeInterval // in seconds
    let phases: [TimelinePhase]

    /// The time user should actually fall asleep
    var targetSleepTime: Date {
        return wakeUpTime.addingTimeInterval(-sleepDuration)
    }

    /// The time user should get into bed
    var targetBedTime: Date {
        return targetSleepTime.addingTimeInterval(-fallAsleepDuration)
    }

    /// Get all phases with their calculated trigger times, sorted chronologically
    var scheduledPhases: [ScheduledPhase] {
        return phases
            .filter { $0.isEnabled }
            .map { phase in
                ScheduledPhase(
                    phase: phase,
                    triggerTime: phase.triggerTime(for: targetBedTime)
                )
            }
            .sorted { $0.triggerTime < $1.triggerTime }
    }

    /// Find the current phase based on current time
    func currentPhase(at date: Date = Date()) -> ScheduledPhase? {
        let scheduled = scheduledPhases

        // Find the last phase that has already started
        for (index, phase) in scheduled.enumerated().reversed() {
            if date >= phase.triggerTime {
                return phase
            }
        }

        return nil
    }

    /// Find the next upcoming phase
    func nextPhase(at date: Date = Date()) -> ScheduledPhase? {
        return scheduledPhases.first { $0.triggerTime > date }
    }

    /// Get the status of a specific phase
    func status(for phase: TimelinePhase, at date: Date = Date()) -> PhaseStatus {
        let triggerTime = phase.triggerTime(for: targetBedTime)

        if date < triggerTime {
            return .upcoming
        }

        // Check if this is the current phase
        if let next = nextPhase(at: date) {
            if date >= triggerTime && date < next.triggerTime {
                return .current
            }
        } else if date >= triggerTime {
            // This is the last phase and we've passed its trigger time
            return .current
        }

        return .passed
    }

    /// Time remaining until the next phase
    func timeUntilNextPhase(at date: Date = Date()) -> TimeInterval? {
        guard let next = nextPhase(at: date) else { return nil }
        return next.triggerTime.timeIntervalSince(date)
    }
}

/// A phase with its calculated trigger time
struct ScheduledPhase: Identifiable {
    let phase: TimelinePhase
    let triggerTime: Date

    var id: UUID { phase.id }
}

// MARK: - Convenience Initializers
extension SleepSchedule {
    /// Create a schedule from user settings
    init(settings: UserSettings, phases: [TimelinePhase]) {
        // Calculate wake up time for tomorrow (or today if before bedtime)
        let calendar = Calendar.current
        let now = Date()

        var wakeComponents = calendar.dateComponents([.year, .month, .day], from: now)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: settings.wakeUpTime)
        wakeComponents.hour = timeComponents.hour
        wakeComponents.minute = timeComponents.minute

        var wakeUpDate = calendar.date(from: wakeComponents)!

        // If wake up time has passed today, schedule for tomorrow
        if wakeUpDate <= now {
            wakeUpDate = calendar.date(byAdding: .day, value: 1, to: wakeUpDate)!
        }

        self.wakeUpTime = wakeUpDate
        self.sleepDuration = settings.targetSleepHours * 3600
        self.fallAsleepDuration = settings.fallAsleepMinutes * 60
        self.phases = phases
    }
}
