import SwiftUI

/// Onboarding flow for first-time users
struct OnboardingView: View {
    @EnvironmentObject var settings: UserSettings
    @StateObject private var healthKitManager = HealthKitManager.shared
    @StateObject private var notificationManager = NotificationManager.shared

    @State private var currentPage = 0
    @State private var wakeUpTime = Date()
    @State private var targetSleepHours: Double = 7.5

    let onComplete: () -> Void

    private let totalPages = 4

    var body: some View {
        ZStack {
            // Background
            AppConstants.Colors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    welcomePage.tag(0)
                    wakeUpTimePage.tag(1)
                    sleepGoalPage.tag(2)
                    permissionsPage.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)

                // Page indicator and button
                VStack(spacing: AppConstants.Spacing.lg) {
                    // Page dots
                    HStack(spacing: AppConstants.Spacing.xs) {
                        ForEach(0..<totalPages, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? AppConstants.Colors.accent : AppConstants.Colors.textTertiary)
                                .frame(width: 8, height: 8)
                        }
                    }

                    // Continue button
                    Button {
                        handleContinue()
                    } label: {
                        Text(currentPage == totalPages - 1 ? "Get Started" : "Continue")
                            .font(AppConstants.Typography.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppConstants.Spacing.md)
                            .background(AppConstants.Colors.accent)
                            .cornerRadius(AppConstants.CornerRadius.medium)
                    }
                    .padding(.horizontal, AppConstants.Spacing.lg)
                }
                .padding(.bottom, AppConstants.Spacing.xl)
            }
        }
        .onAppear {
            wakeUpTime = settings.wakeUpTime
            targetSleepHours = settings.targetSleepHours
        }
    }

    // MARK: - Page 1: Welcome
    private var welcomePage: some View {
        VStack(spacing: AppConstants.Spacing.xl) {
            Spacer()

            Image(systemName: "moon.stars.fill")
                .font(.system(size: 80))
                .foregroundColor(AppConstants.Colors.accent)

            VStack(spacing: AppConstants.Spacing.md) {
                Text("Welcome to Sleep Coach")
                    .font(AppConstants.Typography.largeTitle)
                    .foregroundColor(AppConstants.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("We don't just track your sleep.\nWe help you prepare for it.")
                    .font(AppConstants.Typography.body)
                    .foregroundColor(AppConstants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            // Features preview
            VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
                FeatureRow(
                    icon: "clock.arrow.circlepath",
                    title: "Personalized Timeline",
                    subtitle: "Know exactly when to wind down"
                )
                FeatureRow(
                    icon: "bell.badge",
                    title: "Gentle Reminders",
                    subtitle: "Friendly nudges, not alarms"
                )
                FeatureRow(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Track Progress",
                    subtitle: "See your sleep data from Apple Watch"
                )
            }
            .padding(.horizontal, AppConstants.Spacing.xl)

            Spacer()
        }
        .padding()
    }

    // MARK: - Page 2: Wake Up Time
    private var wakeUpTimePage: some View {
        VStack(spacing: AppConstants.Spacing.xl) {
            Spacer()

            VStack(spacing: AppConstants.Spacing.md) {
                Image(systemName: "sun.horizon.fill")
                    .font(.system(size: 50))
                    .foregroundColor(AppConstants.Colors.accentSecondary)

                Text("When do you wake up?")
                    .font(AppConstants.Typography.title)
                    .foregroundColor(AppConstants.Colors.textPrimary)

                Text("We'll plan your evening around this")
                    .font(AppConstants.Typography.body)
                    .foregroundColor(AppConstants.Colors.textSecondary)
            }

            DatePicker(
                "Wake Up Time",
                selection: $wakeUpTime,
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .colorScheme(.dark)

            Spacer()
        }
        .padding()
    }

    // MARK: - Page 3: Sleep Goal
    private var sleepGoalPage: some View {
        VStack(spacing: AppConstants.Spacing.xl) {
            Spacer()

            VStack(spacing: AppConstants.Spacing.md) {
                Image(systemName: "bed.double.fill")
                    .font(.system(size: 50))
                    .foregroundColor(AppConstants.Colors.accent)

                Text("How much sleep do you need?")
                    .font(AppConstants.Typography.title)
                    .foregroundColor(AppConstants.Colors.textPrimary)

                Text("Most adults need 7-9 hours")
                    .font(AppConstants.Typography.body)
                    .foregroundColor(AppConstants.Colors.textSecondary)
            }

            VStack(spacing: AppConstants.Spacing.lg) {
                Text(targetSleepHours.formattedSleepHours)
                    .font(AppConstants.Typography.timeDisplay)
                    .foregroundColor(AppConstants.Colors.accent)

                Slider(
                    value: $targetSleepHours,
                    in: 5...10,
                    step: 0.5
                )
                .tint(AppConstants.Colors.accent)
                .padding(.horizontal, AppConstants.Spacing.xl)
            }

            // Preview bedtime
            VStack(spacing: AppConstants.Spacing.xs) {
                Text("Your target bedtime would be")
                    .font(AppConstants.Typography.caption)
                    .foregroundColor(AppConstants.Colors.textTertiary)

                Text(calculatedBedtime.time12String)
                    .font(AppConstants.Typography.title2)
                    .foregroundColor(AppConstants.Colors.textPrimary)
            }
            .padding(.top, AppConstants.Spacing.lg)

            Spacer()
        }
        .padding()
    }

    // MARK: - Page 4: Permissions
    private var permissionsPage: some View {
        VStack(spacing: AppConstants.Spacing.xl) {
            Spacer()

            VStack(spacing: AppConstants.Spacing.md) {
                Image(systemName: "hand.raised.fill")
                    .font(.system(size: 50))
                    .foregroundColor(AppConstants.Colors.success)

                Text("One more thing")
                    .font(AppConstants.Typography.title)
                    .foregroundColor(AppConstants.Colors.textPrimary)

                Text("We need a couple of permissions to help you sleep better")
                    .font(AppConstants.Typography.body)
                    .foregroundColor(AppConstants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: AppConstants.Spacing.md) {
                PermissionCard(
                    icon: "bell.badge.fill",
                    iconColor: AppConstants.Colors.accent,
                    title: "Notifications",
                    description: "Get gentle reminders at each phase of your wind-down routine",
                    isGranted: notificationManager.isAuthorized,
                    onRequest: {
                        Task {
                            await notificationManager.requestAuthorization()
                        }
                    }
                )

                PermissionCard(
                    icon: "heart.fill",
                    iconColor: .red,
                    title: "Health Data",
                    description: "See your sleep data from Apple Watch",
                    isGranted: healthKitManager.isAuthorized,
                    onRequest: {
                        Task {
                            await healthKitManager.requestAuthorization()
                        }
                    }
                )
            }
            .padding(.horizontal, AppConstants.Spacing.md)

            Text("You can change these anytime in Settings")
                .font(AppConstants.Typography.caption)
                .foregroundColor(AppConstants.Colors.textTertiary)

            Spacer()
        }
        .padding()
    }

    // MARK: - Computed Properties
    private var calculatedBedtime: Date {
        ScheduleCalculator.calculateBedtime(
            wakeUpTime: wakeUpTime,
            sleepHours: targetSleepHours,
            fallAsleepMinutes: settings.fallAsleepMinutes
        )
    }

    // MARK: - Actions
    private func handleContinue() {
        if currentPage < totalPages - 1 {
            // Save settings as we go
            if currentPage == 1 {
                settings.wakeUpTime = wakeUpTime
            } else if currentPage == 2 {
                settings.targetSleepHours = targetSleepHours
            }

            withAnimation {
                currentPage += 1
            }
        } else {
            // Complete onboarding
            settings.wakeUpTime = wakeUpTime
            settings.targetSleepHours = targetSleepHours
            settings.hasCompletedOnboarding = true
            onComplete()
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(AppConstants.Colors.accent)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppConstants.Typography.callout)
                    .fontWeight(.medium)
                    .foregroundColor(AppConstants.Colors.textPrimary)

                Text(subtitle)
                    .font(AppConstants.Typography.caption)
                    .foregroundColor(AppConstants.Colors.textSecondary)
            }
        }
    }
}

// MARK: - Permission Card
struct PermissionCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let description: String
    let isGranted: Bool
    let onRequest: () -> Void

    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(iconColor)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppConstants.Typography.callout)
                    .fontWeight(.medium)
                    .foregroundColor(AppConstants.Colors.textPrimary)

                Text(description)
                    .font(AppConstants.Typography.caption)
                    .foregroundColor(AppConstants.Colors.textSecondary)
            }

            Spacer()

            if isGranted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(AppConstants.Colors.success)
            } else {
                Button("Allow") {
                    onRequest()
                }
                .font(AppConstants.Typography.caption)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .padding(.horizontal, AppConstants.Spacing.sm)
                .padding(.vertical, AppConstants.Spacing.xs)
                .background(AppConstants.Colors.accent)
                .cornerRadius(AppConstants.CornerRadius.small)
            }
        }
        .padding(AppConstants.Spacing.md)
        .background(AppConstants.Colors.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
}

// MARK: - Preview
#Preview {
    OnboardingView(onComplete: {})
        .environmentObject(UserSettings.preview)
}
