import SwiftUI

/// Settings view for notification preferences
struct NotificationSettings: View {
    @EnvironmentObject var settings: UserSettings
    @StateObject private var notificationManager = NotificationManager.shared

    var body: some View {
        List {
            // Main toggle
            Section {
                Toggle("Enable Notifications", isOn: $settings.notificationsEnabled)
                    .tint(AppConstants.Colors.accent)
            } footer: {
                Text("Get reminders at each phase of your wind-down routine.")
            }

            // Pre-reminder
            if settings.notificationsEnabled {
                Section {
                    Toggle("Pre-reminder", isOn: $settings.preReminderEnabled)
                        .tint(AppConstants.Colors.accent)

                    if settings.preReminderEnabled {
                        Picker("Remind me", selection: $settings.preReminderMinutes) {
                            Text("5 minutes before").tag(5)
                            Text("10 minutes before").tag(10)
                            Text("15 minutes before").tag(15)
                        }
                    }
                } header: {
                    Text("Pre-reminder")
                } footer: {
                    Text("Get an extra heads-up before each phase starts.")
                }

                // Per-phase notifications
                Section {
                    ForEach(settings.timelinePhases) { phase in
                        Toggle(isOn: Binding(
                            get: { settings.isNotificationEnabled(for: phase.id) },
                            set: { settings.setNotificationEnabled($0, for: phase.id) }
                        )) {
                            HStack {
                                Image(systemName: phase.icon)
                                    .foregroundColor(AppConstants.Colors.accent)
                                    .frame(width: 24)
                                Text(phase.localizedName)
                            }
                        }
                        .tint(AppConstants.Colors.accent)
                    }
                } header: {
                    Text("Phase Notifications")
                } footer: {
                    Text("Choose which phases you want to be reminded about.")
                }
            }

            // System settings
            Section {
                if notificationManager.isAuthorized {
                    Label {
                        Text("Notifications Enabled")
                            .foregroundColor(AppConstants.Colors.success)
                    } icon: {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(AppConstants.Colors.success)
                    }
                } else {
                    Button {
                        openNotificationSettings()
                    } label: {
                        Label {
                            Text("Enable in Settings")
                                .foregroundColor(AppConstants.Colors.warning)
                        } icon: {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(AppConstants.Colors.warning)
                        }
                    }
                }
            } header: {
                Text("System Permissions")
            } footer: {
                if !notificationManager.isAuthorized {
                    Text("Notifications are disabled in system settings. Tap to open Settings and enable them.")
                }
            }

            // Scheduled notifications info
            if settings.notificationsEnabled && !notificationManager.pendingNotifications.isEmpty {
                Section {
                    ForEach(notificationManager.pendingNotifications.prefix(5), id: \.identifier) { request in
                        if let trigger = request.trigger as? UNCalendarNotificationTrigger,
                           let nextDate = trigger.nextTriggerDate() {
                            HStack {
                                Text(request.content.title)
                                    .font(AppConstants.Typography.callout)
                                Spacer()
                                Text(nextDate.time12String)
                                    .font(AppConstants.Typography.caption)
                                    .foregroundColor(AppConstants.Colors.textSecondary)
                            }
                        }
                    }
                } header: {
                    Text("Upcoming Notifications")
                }
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task {
                await notificationManager.fetchPendingNotifications()
            }
        }
    }

    private func openNotificationSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        NotificationSettings()
            .environmentObject(UserSettings.preview)
    }
}
