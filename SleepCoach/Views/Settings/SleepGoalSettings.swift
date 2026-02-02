import SwiftUI

/// Settings view for sleep goals (wake up time, target sleep, fall asleep time)
struct SleepGoalSettings: View {
    @EnvironmentObject var settings: UserSettings

    @State private var wakeUpTime: Date
    @State private var targetSleepHours: Double
    @State private var fallAsleepMinutes: Double

    init() {
        let settings = UserSettings()
        _wakeUpTime = State(initialValue: settings.wakeUpTime)
        _targetSleepHours = State(initialValue: settings.targetSleepHours)
        _fallAsleepMinutes = State(initialValue: settings.fallAsleepMinutes)
    }

    var body: some View {
        List {
            // Wake Up Time
            Section {
                DatePicker(
                    "Wake Up Time",
                    selection: $wakeUpTime,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
            } header: {
                Text("Wake Up Time")
            } footer: {
                Text("When do you need to wake up tomorrow?")
            }

            // Target Sleep Duration
            Section {
                VStack(spacing: AppConstants.Spacing.md) {
                    HStack {
                        Text("Target Sleep")
                        Spacer()
                        Text(targetSleepHours.formattedSleepHours)
                            .foregroundColor(AppConstants.Colors.accent)
                            .fontWeight(.semibold)
                    }

                    Slider(
                        value: $targetSleepHours,
                        in: AppConstants.Limits.minSleepHours...AppConstants.Limits.maxSleepHours,
                        step: 0.5
                    )
                    .tint(AppConstants.Colors.accent)
                }
            } header: {
                Text("Sleep Goal")
            } footer: {
                Text("Most adults need 7-9 hours of sleep per night.")
            }

            // Fall Asleep Time
            Section {
                VStack(spacing: AppConstants.Spacing.md) {
                    HStack {
                        Text("Time to Fall Asleep")
                        Spacer()
                        Text("\(Int(fallAsleepMinutes)) min")
                            .foregroundColor(AppConstants.Colors.accent)
                            .fontWeight(.semibold)
                    }

                    Slider(
                        value: $fallAsleepMinutes,
                        in: AppConstants.Limits.minFallAsleepMinutes...AppConstants.Limits.maxFallAsleepMinutes,
                        step: 5
                    )
                    .tint(AppConstants.Colors.accent)
                }
            } header: {
                Text("Fall Asleep Duration")
            } footer: {
                Text("How long does it typically take you to fall asleep after getting into bed?")
            }

            // Calculated Times Preview
            Section {
                HStack {
                    Text("Target Bedtime")
                    Spacer()
                    Text(calculatedBedtime.time12String)
                        .foregroundColor(AppConstants.Colors.textSecondary)
                }

                HStack {
                    Text("Target Sleep Time")
                    Spacer()
                    Text(calculatedSleepTime.time12String)
                        .foregroundColor(AppConstants.Colors.textSecondary)
                }

                HStack {
                    Text("Wake Up Time")
                    Spacer()
                    Text(wakeUpTime.time12String)
                        .foregroundColor(AppConstants.Colors.textSecondary)
                }
            } header: {
                Text("Tonight's Schedule")
            }
        }
        .navigationTitle("Sleep Goals")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            wakeUpTime = settings.wakeUpTime
            targetSleepHours = settings.targetSleepHours
            fallAsleepMinutes = settings.fallAsleepMinutes
        }
        .onChange(of: wakeUpTime) { _, newValue in
            settings.wakeUpTime = newValue
        }
        .onChange(of: targetSleepHours) { _, newValue in
            settings.targetSleepHours = newValue
        }
        .onChange(of: fallAsleepMinutes) { _, newValue in
            settings.fallAsleepMinutes = newValue
        }
    }

    // MARK: - Computed Properties
    private var calculatedBedtime: Date {
        ScheduleCalculator.calculateBedtime(
            wakeUpTime: wakeUpTime,
            sleepHours: targetSleepHours,
            fallAsleepMinutes: fallAsleepMinutes
        )
    }

    private var calculatedSleepTime: Date {
        ScheduleCalculator.calculateSleepTime(
            wakeUpTime: wakeUpTime,
            sleepHours: targetSleepHours
        )
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        SleepGoalSettings()
            .environmentObject(UserSettings.preview)
    }
}
