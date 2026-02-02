import SwiftUI

/// Main home screen showing tonight's sleep plan
struct HomeView: View {
    @EnvironmentObject var settings: UserSettings
    @StateObject private var healthKitManager = HealthKitManager.shared

    @State private var showingSettings = false
    @State private var schedule: SleepSchedule?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppConstants.Spacing.lg) {
                    // Current status card (most prominent)
                    if let schedule = schedule {
                        CurrentStatusCard(schedule: schedule)
                    } else {
                        loadingCard
                    }

                    // Tonight's timeline
                    if let schedule = schedule {
                        TimelineView(schedule: schedule)
                    }

                    // Last night's sleep
                    LastNightCard(
                        sleepData: healthKitManager.lastNightSleep,
                        targetHours: settings.targetSleepHours,
                        isLoading: healthKitManager.isLoading
                    )
                }
                .padding(AppConstants.Spacing.md)
            }
            .background(AppConstants.Colors.background.ignoresSafeArea())
            .navigationTitle("Sleep Coach")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(AppConstants.Colors.accent)
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .onAppear {
                refreshSchedule()
                Task {
                    await healthKitManager.fetchLastNightSleep()
                }
            }
            .onChange(of: settings.wakeUpTime) { _, _ in
                refreshSchedule()
            }
            .onChange(of: settings.targetSleepHours) { _, _ in
                refreshSchedule()
            }
            .onChange(of: settings.fallAsleepMinutes) { _, _ in
                refreshSchedule()
            }
            .refreshable {
                refreshSchedule()
                await healthKitManager.fetchLastNightSleep()
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Loading Card
    private var loadingCard: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: AppConstants.Colors.accent))

            Text("Loading tonight's plan...")
                .font(AppConstants.Typography.body)
                .foregroundColor(AppConstants.Colors.textSecondary)
        }
        .padding(AppConstants.Spacing.xl)
        .frame(maxWidth: .infinity)
        .background(AppConstants.Colors.cardBackground)
        .cornerRadius(AppConstants.CornerRadius.extraLarge)
    }

    // MARK: - Methods
    private func refreshSchedule() {
        schedule = settings.createTonightSchedule()

        // Also reschedule notifications
        Task {
            if let schedule = schedule {
                await NotificationManager.shared.scheduleNotifications(
                    for: schedule,
                    settings: settings
                )
            }
        }
    }
}

// MARK: - Preview
#Preview {
    HomeView()
        .environmentObject(UserSettings.preview)
}
