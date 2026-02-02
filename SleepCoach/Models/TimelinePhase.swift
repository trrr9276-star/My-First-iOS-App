import Foundation

/// Represents a phase in the sleep preparation timeline
struct TimelinePhase: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var localizedName: String
    var minutesBeforeBed: Int
    var suggestion: String
    var localizedSuggestion: String
    var isEnabled: Bool
    var icon: String

    init(
        id: UUID = UUID(),
        name: String,
        localizedName: String,
        minutesBeforeBed: Int,
        suggestion: String,
        localizedSuggestion: String,
        isEnabled: Bool = true,
        icon: String
    ) {
        self.id = id
        self.name = name
        self.localizedName = localizedName
        self.minutesBeforeBed = minutesBeforeBed
        self.suggestion = suggestion
        self.localizedSuggestion = localizedSuggestion
        self.isEnabled = isEnabled
        self.icon = icon
    }

    /// Calculate the trigger time for this phase based on target bedtime
    func triggerTime(for bedtime: Date) -> Date {
        return bedtime.addingTimeInterval(-Double(minutesBeforeBed) * 60)
    }
}

// MARK: - Default Phases
extension TimelinePhase {
    static let defaultPhases: [TimelinePhase] = [
        TimelinePhase(
            name: "Stop Caffeine",
            localizedName: "停止咖啡因",
            minutesBeforeBed: 360, // 6 hours
            suggestion: "Good afternoon! Avoid caffeine from now on for better sleep tonight.",
            localizedSuggestion: "下午好，从现在开始避免咖啡因，今晚会睡得更好",
            icon: "cup.and.saucer.fill"
        ),
        TimelinePhase(
            name: "Stop Exercise",
            localizedName: "停止剧烈运动",
            minutesBeforeBed: 180, // 3 hours
            suggestion: "Time to wind down from intense activities. Light walking is still okay.",
            localizedSuggestion: "是时候结束剧烈运动了。轻松散步还是可以的",
            icon: "figure.run"
        ),
        TimelinePhase(
            name: "Wind Down",
            localizedName: "放松时间",
            minutesBeforeBed: 60, // 1 hour
            suggestion: "Even the busiest day needs an ending. Let your mind slowly relax over the next hour.",
            localizedSuggestion: "再忙的一天也要画上句号。接下来 1 小时，让大脑慢慢放松",
            icon: "moon.stars"
        ),
        TimelinePhase(
            name: "Dim Lights",
            localizedName: "调暗灯光",
            minutesBeforeBed: 30,
            suggestion: "Time to freshen up. Dim the lights and your body will start producing melatonin.",
            localizedSuggestion: "洗漱时间到，把灯光调暗，身体会开始分泌褪黑素",
            icon: "lightbulb.min"
        ),
        TimelinePhase(
            name: "Bedtime",
            localizedName: "上床休息",
            minutesBeforeBed: 0,
            suggestion: "You've worked hard today. Time to rest. See you tomorrow!",
            localizedSuggestion: "今天辛苦了，上床休息吧。明天见",
            icon: "bed.double.fill"
        )
    ]
}

// MARK: - Phase Status
enum PhaseStatus: Equatable {
    case upcoming
    case current
    case passed
}
