import SwiftUI

/// Card showing last night's sleep summary
struct LastNightCard: View {
    let sleepData: SleepData?
    let targetHours: Double
    let isLoading: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            // Header
            HStack {
                Text("Last Night")
                    .font(AppConstants.Typography.headline)
                    .foregroundColor(AppConstants.Colors.textPrimary)

                Spacer()

                if let data = sleepData {
                    let quality = data.quality(targetHours: targetHours)
                    Text(quality.emoji)
                        .font(.title2)
                }
            }

            if isLoading {
                loadingView
            } else if let data = sleepData {
                sleepDataView(data: data)
            } else {
                noDataView
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(AppConstants.Colors.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.large)
    }

    // MARK: - Sleep Data View
    @ViewBuilder
    private func sleepDataView(data: SleepData) -> some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // Main sleep duration
            HStack(alignment: .firstTextBaseline) {
                Text(data.sleepHours.formattedSleepHours)
                    .font(AppConstants.Typography.countdownDisplay)
                    .foregroundColor(goalColor(for: data))

                Text("slept")
                    .font(AppConstants.Typography.body)
                    .foregroundColor(AppConstants.Colors.textSecondary)

                Spacer()

                // Goal comparison
                VStack(alignment: .trailing) {
                    Text("Goal: \(targetHours.formattedSleepHours)")
                        .font(AppConstants.Typography.caption)
                        .foregroundColor(AppConstants.Colors.textTertiary)

                    goalStatusText(for: data)
                }
            }

            // Sleep stages (if available)
            if hasSleepStages(data) {
                Divider()
                    .background(AppConstants.Colors.textTertiary)

                sleepStagesView(data: data)
            }

            // Time info
            Divider()
                .background(AppConstants.Colors.textTertiary)

            HStack {
                if let startTime = data.sleepStartTime {
                    VStack(alignment: .leading) {
                        Text("Fell Asleep")
                            .font(AppConstants.Typography.caption)
                            .foregroundColor(AppConstants.Colors.textTertiary)
                        Text(startTime.time12String)
                            .font(AppConstants.Typography.callout)
                            .foregroundColor(AppConstants.Colors.textSecondary)
                    }
                }

                Spacer()

                if let endTime = data.sleepEndTime {
                    VStack(alignment: .trailing) {
                        Text("Woke Up")
                            .font(AppConstants.Typography.caption)
                            .foregroundColor(AppConstants.Colors.textTertiary)
                        Text(endTime.time12String)
                            .font(AppConstants.Typography.callout)
                            .foregroundColor(AppConstants.Colors.textSecondary)
                    }
                }
            }
        }
    }

    // MARK: - Sleep Stages View
    @ViewBuilder
    private func sleepStagesView(data: SleepData) -> some View {
        HStack(spacing: AppConstants.Spacing.md) {
            if let deep = data.deepSleepDuration {
                sleepStageItem(
                    label: "Deep",
                    duration: deep,
                    color: AppConstants.Colors.primaryLight
                )
            }

            if let light = data.lightSleepDuration {
                sleepStageItem(
                    label: "Light",
                    duration: light,
                    color: AppConstants.Colors.accent.opacity(0.6)
                )
            }

            if let rem = data.remSleepDuration {
                sleepStageItem(
                    label: "REM",
                    duration: rem,
                    color: AppConstants.Colors.accentSecondary
                )
            }

            if let awake = data.awakeDuration {
                sleepStageItem(
                    label: "Awake",
                    duration: awake,
                    color: AppConstants.Colors.error.opacity(0.6)
                )
            }
        }
    }

    private func sleepStageItem(label: String, duration: TimeInterval, color: Color) -> some View {
        VStack(spacing: AppConstants.Spacing.xxs) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text((duration / 3600).formattedSleepHours)
                .font(AppConstants.Typography.caption)
                .fontWeight(.medium)
                .foregroundColor(AppConstants.Colors.textPrimary)

            Text(label)
                .font(.system(size: 10))
                .foregroundColor(AppConstants.Colors.textTertiary)
        }
    }

    // MARK: - Loading View
    private var loadingView: some View {
        HStack {
            Spacer()
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: AppConstants.Colors.accent))
            Spacer()
        }
        .padding(.vertical, AppConstants.Spacing.lg)
    }

    // MARK: - No Data View
    private var noDataView: some View {
        VStack(spacing: AppConstants.Spacing.sm) {
            Image(systemName: "moon.zzz")
                .font(.title)
                .foregroundColor(AppConstants.Colors.textTertiary)

            Text("No sleep data available")
                .font(AppConstants.Typography.body)
                .foregroundColor(AppConstants.Colors.textSecondary)

            Text("Wear your Apple Watch while sleeping to track")
                .font(AppConstants.Typography.caption)
                .foregroundColor(AppConstants.Colors.textTertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppConstants.Spacing.md)
    }

    // MARK: - Helpers
    private func goalColor(for data: SleepData) -> Color {
        if data.metGoal(targetHours: targetHours) {
            return AppConstants.Colors.success
        } else {
            let deficit = abs(data.differenceFromGoal(targetHours: targetHours))
            if deficit < 1 {
                return AppConstants.Colors.warning
            }
            return AppConstants.Colors.error
        }
    }

    @ViewBuilder
    private func goalStatusText(for data: SleepData) -> some View {
        let diff = data.differenceFromGoal(targetHours: targetHours)

        if diff >= 0 {
            Text("+\(diff.formattedSleepHours)")
                .font(AppConstants.Typography.caption)
                .foregroundColor(AppConstants.Colors.success)
        } else {
            Text("\(diff.formattedSleepHours)")
                .font(AppConstants.Typography.caption)
                .foregroundColor(AppConstants.Colors.error)
        }
    }

    private func hasSleepStages(_ data: SleepData) -> Bool {
        return data.deepSleepDuration != nil ||
               data.lightSleepDuration != nil ||
               data.remSleepDuration != nil
    }
}

// MARK: - Preview
#Preview("With Data") {
    ZStack {
        AppConstants.Colors.background.ignoresSafeArea()

        LastNightCard(
            sleepData: .mockGoodSleep,
            targetHours: 7.5,
            isLoading: false
        )
        .padding()
    }
}

#Preview("No Data") {
    ZStack {
        AppConstants.Colors.background.ignoresSafeArea()

        LastNightCard(
            sleepData: nil,
            targetHours: 7.5,
            isLoading: false
        )
        .padding()
    }
}

#Preview("Loading") {
    ZStack {
        AppConstants.Colors.background.ignoresSafeArea()

        LastNightCard(
            sleepData: nil,
            targetHours: 7.5,
            isLoading: true
        )
        .padding()
    }
}
