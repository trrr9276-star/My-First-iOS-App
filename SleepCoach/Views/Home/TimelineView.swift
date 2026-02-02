import SwiftUI

/// Vertical timeline showing all phases for tonight
struct TimelineView: View {
    let schedule: SleepSchedule
    @State private var currentTime = Date()

    private let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            Text("Tonight's Timeline")
                .font(AppConstants.Typography.headline)
                .foregroundColor(AppConstants.Colors.textPrimary)
                .padding(.bottom, AppConstants.Spacing.md)

            // Timeline
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(schedule.scheduledPhases.enumerated()), id: \.element.id) { index, scheduledPhase in
                    TimelinePhaseRow(
                        phase: scheduledPhase.phase,
                        triggerTime: scheduledPhase.triggerTime,
                        status: schedule.status(for: scheduledPhase.phase, at: currentTime),
                        isLast: index == schedule.scheduledPhases.count - 1
                    )
                }
            }

            // Bedtime and wake up summary
            Divider()
                .background(AppConstants.Colors.textTertiary)
                .padding(.vertical, AppConstants.Spacing.md)

            HStack {
                Label {
                    VStack(alignment: .leading) {
                        Text("Bedtime")
                            .font(AppConstants.Typography.caption)
                            .foregroundColor(AppConstants.Colors.textTertiary)
                        Text(schedule.targetBedTime.time12String)
                            .font(AppConstants.Typography.headline)
                            .foregroundColor(AppConstants.Colors.textPrimary)
                    }
                } icon: {
                    Image(systemName: "bed.double.fill")
                        .foregroundColor(AppConstants.Colors.accent)
                }

                Spacer()

                Label {
                    VStack(alignment: .trailing) {
                        Text("Wake Up")
                            .font(AppConstants.Typography.caption)
                            .foregroundColor(AppConstants.Colors.textTertiary)
                        Text(schedule.wakeUpTime.time12String)
                            .font(AppConstants.Typography.headline)
                            .foregroundColor(AppConstants.Colors.textPrimary)
                    }
                } icon: {
                    Image(systemName: "sun.horizon.fill")
                        .foregroundColor(AppConstants.Colors.accentSecondary)
                }
                .labelStyle(.trailingIcon)
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(AppConstants.Colors.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }
}

// MARK: - Timeline Phase Row
struct TimelinePhaseRow: View {
    let phase: TimelinePhase
    let triggerTime: Date
    let status: PhaseStatus
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: AppConstants.Spacing.md) {
            // Timeline indicator
            VStack(spacing: 0) {
                // Dot
                Circle()
                    .fill(dotColor)
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .stroke(dotBorderColor, lineWidth: 2)
                    )

                // Line (if not last)
                if !isLast {
                    Rectangle()
                        .fill(lineColor)
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: 12)

            // Phase content
            VStack(alignment: .leading, spacing: AppConstants.Spacing.xxs) {
                HStack {
                    Image(systemName: phase.icon)
                        .font(.caption)
                        .foregroundColor(iconColor)

                    Text(phase.localizedName)
                        .font(AppConstants.Typography.callout)
                        .fontWeight(status == .current ? .semibold : .regular)
                        .foregroundColor(textColor)

                    Spacer()

                    Text(triggerTime.time12String)
                        .font(AppConstants.Typography.caption)
                        .foregroundColor(timeColor)
                }

                if status == .current {
                    Text(phase.localizedSuggestion)
                        .font(AppConstants.Typography.caption)
                        .foregroundColor(AppConstants.Colors.textSecondary)
                        .padding(.trailing, AppConstants.Spacing.lg)
                }
            }
            .padding(.bottom, isLast ? 0 : AppConstants.Spacing.md)
        }
    }

    // MARK: - Computed Colors
    private var dotColor: Color {
        switch status {
        case .current: return AppConstants.Colors.accent
        case .passed: return AppConstants.Colors.success.opacity(0.5)
        case .upcoming: return AppConstants.Colors.cardBackgroundLight
        }
    }

    private var dotBorderColor: Color {
        switch status {
        case .current: return AppConstants.Colors.accent
        case .passed: return AppConstants.Colors.success.opacity(0.3)
        case .upcoming: return AppConstants.Colors.textTertiary
        }
    }

    private var lineColor: Color {
        switch status {
        case .current, .passed: return AppConstants.Colors.success.opacity(0.3)
        case .upcoming: return AppConstants.Colors.textTertiary.opacity(0.3)
        }
    }

    private var iconColor: Color {
        switch status {
        case .current: return AppConstants.Colors.accent
        case .passed: return AppConstants.Colors.textTertiary
        case .upcoming: return AppConstants.Colors.textSecondary
        }
    }

    private var textColor: Color {
        switch status {
        case .current: return AppConstants.Colors.textPrimary
        case .passed: return AppConstants.Colors.textTertiary
        case .upcoming: return AppConstants.Colors.textSecondary
        }
    }

    private var timeColor: Color {
        switch status {
        case .current: return AppConstants.Colors.accent
        case .passed: return AppConstants.Colors.textTertiary
        case .upcoming: return AppConstants.Colors.textSecondary
        }
    }
}

// MARK: - Trailing Icon Label Style
struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.title
            configuration.icon
        }
    }
}

extension LabelStyle where Self == TrailingIconLabelStyle {
    static var trailingIcon: TrailingIconLabelStyle { TrailingIconLabelStyle() }
}

// MARK: - Preview
#Preview {
    let settings = UserSettings()
    let schedule = settings.createTonightSchedule()

    return ZStack {
        AppConstants.Colors.background.ignoresSafeArea()

        TimelineView(schedule: schedule)
            .padding()
    }
}
