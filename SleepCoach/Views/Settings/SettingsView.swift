import SwiftUI

/// Main settings screen
struct SettingsView: View {
    @EnvironmentObject var settings: UserSettings
    @Environment(\.dismiss) private var dismiss
    @StateObject private var healthKitManager = HealthKitManager.shared

    var body: some View {
        NavigationStack {
            List {
                // Sleep Goals
                Section {
                    NavigationLink {
                        SleepGoalSettings()
                    } label: {
                        SettingsRow(
                            icon: "moon.fill",
                            iconColor: AppConstants.Colors.accent,
                            title: "Sleep Goals",
                            subtitle: "Wake up: \(settings.wakeUpTime.time12String), Target: \(settings.targetSleepHours.formattedSleepHours)"
                        )
                    }
                }

                // Timeline Customization
                Section {
                    NavigationLink {
                        TimelineSettings()
                    } label: {
                        SettingsRow(
                            icon: "list.bullet.indent",
                            iconColor: AppConstants.Colors.accentSecondary,
                            title: "Timeline Phases",
                            subtitle: "\(settings.timelinePhases.filter { $0.isEnabled }.count) phases enabled"
                        )
                    }
                }

                // Notifications
                Section {
                    NavigationLink {
                        NotificationSettings()
                    } label: {
                        SettingsRow(
                            icon: "bell.fill",
                            iconColor: AppConstants.Colors.success,
                            title: "Notifications",
                            subtitle: settings.notificationsEnabled ? "On" : "Off"
                        )
                    }
                }

                // Health Data
                Section {
                    if healthKitManager.isAuthorized {
                        SettingsRow(
                            icon: "heart.fill",
                            iconColor: .red,
                            title: "Health Data",
                            subtitle: "Connected to Apple Health"
                        )
                    } else {
                        Button {
                            Task {
                                await healthKitManager.requestAuthorization()
                            }
                        } label: {
                            SettingsRow(
                                icon: "heart.fill",
                                iconColor: .red,
                                title: "Health Data",
                                subtitle: "Tap to connect Apple Health"
                            )
                        }
                    }
                } footer: {
                    Text("Sleep Coach reads your sleep data from Apple Watch to show how well you slept.")
                }

                // About
                Section {
                    NavigationLink {
                        AboutView()
                    } label: {
                        SettingsRow(
                            icon: "info.circle.fill",
                            iconColor: AppConstants.Colors.primaryLight,
                            title: "About",
                            subtitle: "Version \(AppConstants.appVersion)"
                        )
                    }
                }

                // Reset
                Section {
                    Button(role: .destructive) {
                        settings.resetToDefaults()
                    } label: {
                        Label("Reset All Settings", systemImage: "arrow.counterclockwise")
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(iconColor)
                .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppConstants.Typography.callout)

                Text(subtitle)
                    .font(AppConstants.Typography.caption)
                    .foregroundColor(AppConstants.Colors.textSecondary)
            }
        }
    }
}

// MARK: - About View
struct AboutView: View {
    var body: some View {
        List {
            Section {
                VStack(spacing: AppConstants.Spacing.md) {
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 60))
                        .foregroundColor(AppConstants.Colors.accent)

                    Text(AppConstants.appName)
                        .font(AppConstants.Typography.title)

                    Text("Version \(AppConstants.appVersion)")
                        .font(AppConstants.Typography.caption)
                        .foregroundColor(AppConstants.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppConstants.Spacing.lg)
            }

            Section {
                Text("Sleep Coach helps you prepare for better sleep by creating a personalized wind-down routine. Unlike sleep trackers that tell you how you slept, Sleep Coach tells you what to do tonight to sleep better.")
                    .font(AppConstants.Typography.body)
                    .foregroundColor(AppConstants.Colors.textSecondary)
            }

            Section {
                Link(destination: URL(string: "https://example.com/privacy")!) {
                    Label("Privacy Policy", systemImage: "hand.raised.fill")
                }

                Link(destination: URL(string: "https://example.com/terms")!) {
                    Label("Terms of Service", systemImage: "doc.text.fill")
                }
            }

            Section {
                HStack {
                    Text("Made with")
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                    Text("for better sleep")
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .font(AppConstants.Typography.caption)
                .foregroundColor(AppConstants.Colors.textTertiary)
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview
#Preview {
    SettingsView()
        .environmentObject(UserSettings.preview)
}
