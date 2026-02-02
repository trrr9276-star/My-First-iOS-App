import SwiftUI

/// The main status card showing current phase and countdown
struct CurrentStatusCard: View {
    let schedule: SleepSchedule
    @State private var currentTime = Date()

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // Current phase info
            if let currentPhase = schedule.currentPhase(at: currentTime) {
                currentPhaseView(phase: currentPhase)
            } else if let nextPhase = schedule.nextPhase(at: currentTime) {
                upcomingPhaseView(phase: nextPhase)
            } else {
                allPhasesCompleteView
            }
        }
        .padding(AppConstants.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [
                    AppConstants.Colors.primaryLight,
                    AppConstants.Colors.primaryMedium
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(AppConstants.CornerRadius.extraLarge)
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }

    // MARK: - Current Phase View
    @ViewBuilder
    private func currentPhaseView(phase: ScheduledPhase) -> some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            // Phase icon and name
            HStack(spacing: AppConstants.Spacing.sm) {
                Image(systemName: phase.phase.icon)
                    .font(.title2)
                    .foregroundColor(AppConstants.Colors.accent)

                Text(phase.phase.localizedName)
                    .font(AppConstants.Typography.title2)
                    .foregroundColor(AppConstants.Colors.textPrimary)
            }

            // Suggestion text
            Text(phase.phase.localizedSuggestion)
                .font(AppConstants.Typography.body)
                .foregroundColor(AppConstants.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppConstants.Spacing.md)

            Divider()
                .background(AppConstants.Colors.textTertiary)
                .padding(.vertical, AppConstants.Spacing.xs)

            // Next phase countdown
            if let nextPhase = schedule.nextPhase(at: currentTime),
               let timeUntil = schedule.timeUntilNextPhase(at: currentTime) {
                nextPhaseCountdown(phase: nextPhase.phase, timeRemaining: timeUntil)
            } else {
                bedtimeInfo
            }
        }
    }

    // MARK: - Upcoming Phase View (before any phase starts)
    @ViewBuilder
    private func upcomingPhaseView(phase: ScheduledPhase) -> some View {
        VStack(spacing: AppConstants.Spacing.md) {
            Text("Good Evening")
                .font(AppConstants.Typography.title2)
                .foregroundColor(AppConstants.Colors.textPrimary)

            if let timeUntil = schedule.timeUntilNextPhase(at: currentTime) {
                Text("Your wind-down routine starts in")
                    .font(AppConstants.Typography.body)
                    .foregroundColor(AppConstants.Colors.textSecondary)

                Text(timeUntil.formattedDuration)
                    .font(AppConstants.Typography.countdownDisplay)
                    .foregroundColor(AppConstants.Colors.accent)

                Text("Until then, enjoy your evening!")
                    .font(AppConstants.Typography.callout)
                    .foregroundColor(AppConstants.Colors.textSecondary)
                    .padding(.top, AppConstants.Spacing.xs)
            }
        }
    }

    // MARK: - Next Phase Countdown
    @ViewBuilder
    private func nextPhaseCountdown(phase: TimelinePhase, timeRemaining: TimeInterval) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: AppConstants.Spacing.xxs) {
                Text("Next")
                    .font(AppConstants.Typography.caption)
                    .foregroundColor(AppConstants.Colors.textTertiary)

                HStack(spacing: AppConstants.Spacing.xs) {
                    Image(systemName: phase.icon)
                        .font(.caption)
                    Text(phase.localizedName)
                        .font(AppConstants.Typography.callout)
                }
                .foregroundColor(AppConstants.Colors.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: AppConstants.Spacing.xxs) {
                Text("in")
                    .font(AppConstants.Typography.caption)
                    .foregroundColor(AppConstants.Colors.textTertiary)

                Text(timeRemaining.formattedDuration)
                    .font(AppConstants.Typography.headline)
                    .foregroundColor(AppConstants.Colors.accent)
            }
        }
    }

    // MARK: - Bedtime Info
    private var bedtimeInfo: some View {
        HStack {
            VStack(alignment: .leading, spacing: AppConstants.Spacing.xxs) {
                Text("Target Bedtime")
                    .font(AppConstants.Typography.caption)
                    .foregroundColor(AppConstants.Colors.textTertiary)

                Text(schedule.targetBedTime.time12String)
                    .font(AppConstants.Typography.headline)
                    .foregroundColor(AppConstants.Colors.textPrimary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: AppConstants.Spacing.xxs) {
                Text("Wake Up")
                    .font(AppConstants.Typography.caption)
                    .foregroundColor(AppConstants.Colors.textTertiary)

                Text(schedule.wakeUpTime.time12String)
                    .font(AppConstants.Typography.headline)
                    .foregroundColor(AppConstants.Colors.textPrimary)
            }
        }
    }

    // MARK: - All Complete View
    private var allPhasesCompleteView: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: "moon.zzz.fill")
                .font(.system(size: 48))
                .foregroundColor(AppConstants.Colors.accent)

            Text("Time to Sleep")
                .font(AppConstants.Typography.title2)
                .foregroundColor(AppConstants.Colors.textPrimary)

            Text("Sweet dreams! See you tomorrow.")
                .font(AppConstants.Typography.body)
                .foregroundColor(AppConstants.Colors.textSecondary)
        }
    }
}

// MARK: - Preview
#Preview {
    let settings = UserSettings()
    let schedule = settings.createTonightSchedule()

    return ZStack {
        AppConstants.Colors.background.ignoresSafeArea()

        CurrentStatusCard(schedule: schedule)
            .padding()
    }
}
