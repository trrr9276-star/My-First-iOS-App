import SwiftUI

/// Settings view for customizing timeline phases
struct TimelineSettings: View {
    @EnvironmentObject var settings: UserSettings
    @State private var phases: [TimelinePhase] = []
    @State private var editingPhase: TimelinePhase?

    var body: some View {
        List {
            ForEach($phases) { $phase in
                PhaseSettingsRow(
                    phase: $phase,
                    onTap: {
                        editingPhase = phase
                    }
                )
            }
            .onMove(perform: movePhase)

            Section {
                Button {
                    resetToDefaults()
                } label: {
                    Label("Reset to Defaults", systemImage: "arrow.counterclockwise")
                        .foregroundColor(AppConstants.Colors.warning)
                }
            }
        }
        .navigationTitle("Timeline Phases")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            EditButton()
        }
        .sheet(item: $editingPhase) { phase in
            PhaseEditSheet(
                phase: phase,
                onSave: { updatedPhase in
                    if let index = phases.firstIndex(where: { $0.id == updatedPhase.id }) {
                        phases[index] = updatedPhase
                        settings.timelinePhases = phases
                    }
                    editingPhase = nil
                },
                onCancel: {
                    editingPhase = nil
                }
            )
        }
        .onAppear {
            phases = settings.timelinePhases
        }
        .onChange(of: phases) { _, newValue in
            settings.timelinePhases = newValue
        }
    }

    private func movePhase(from source: IndexSet, to destination: Int) {
        phases.move(fromOffsets: source, toOffset: destination)
    }

    private func resetToDefaults() {
        phases = TimelinePhase.defaultPhases
        settings.timelinePhases = phases
    }
}

// MARK: - Phase Settings Row
struct PhaseSettingsRow: View {
    @Binding var phase: TimelinePhase
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: AppConstants.Spacing.md) {
            // Icon
            Image(systemName: phase.icon)
                .font(.title3)
                .foregroundColor(phase.isEnabled ? AppConstants.Colors.accent : AppConstants.Colors.textTertiary)
                .frame(width: 32)

            // Info
            VStack(alignment: .leading, spacing: AppConstants.Spacing.xxs) {
                Text(phase.localizedName)
                    .font(AppConstants.Typography.callout)
                    .foregroundColor(phase.isEnabled ? AppConstants.Colors.textPrimary : AppConstants.Colors.textTertiary)

                Text("\(phase.minutesBeforeBed) min before bed")
                    .font(AppConstants.Typography.caption)
                    .foregroundColor(AppConstants.Colors.textTertiary)
            }

            Spacer()

            // Toggle
            Toggle("", isOn: $phase.isEnabled)
                .labelsHidden()
                .tint(AppConstants.Colors.accent)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
    }
}

// MARK: - Phase Edit Sheet
struct PhaseEditSheet: View {
    let phase: TimelinePhase
    let onSave: (TimelinePhase) -> Void
    let onCancel: () -> Void

    @State private var name: String
    @State private var minutesBeforeBed: Double
    @State private var suggestion: String

    init(phase: TimelinePhase, onSave: @escaping (TimelinePhase) -> Void, onCancel: @escaping () -> Void) {
        self.phase = phase
        self.onSave = onSave
        self.onCancel = onCancel
        _name = State(initialValue: phase.localizedName)
        _minutesBeforeBed = State(initialValue: Double(phase.minutesBeforeBed))
        _suggestion = State(initialValue: phase.localizedSuggestion)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Phase Name") {
                    TextField("Name", text: $name)
                }

                Section {
                    VStack(alignment: .leading, spacing: AppConstants.Spacing.sm) {
                        HStack {
                            Text("Time Before Bed")
                            Spacer()
                            Text(formatMinutes(Int(minutesBeforeBed)))
                                .foregroundColor(AppConstants.Colors.accent)
                        }

                        Slider(value: $minutesBeforeBed, in: 0...480, step: 15)
                            .tint(AppConstants.Colors.accent)
                    }
                } header: {
                    Text("Timing")
                } footer: {
                    Text("How long before bedtime should this phase start?")
                }

                Section("Notification Message") {
                    TextEditor(text: $suggestion)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle("Edit Phase")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onCancel()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var updated = phase
                        updated.localizedName = name
                        updated.name = name
                        updated.minutesBeforeBed = Int(minutesBeforeBed)
                        updated.localizedSuggestion = suggestion
                        updated.suggestion = suggestion
                        onSave(updated)
                    }
                }
            }
        }
    }

    private func formatMinutes(_ minutes: Int) -> String {
        if minutes >= 60 {
            let hours = minutes / 60
            let mins = minutes % 60
            if mins > 0 {
                return "\(hours)h \(mins)m"
            }
            return "\(hours)h"
        }
        return "\(minutes)m"
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        TimelineSettings()
            .environmentObject(UserSettings.preview)
    }
}
