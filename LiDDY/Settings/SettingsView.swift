import SwiftUI

struct SettingsView: View {
    @ObservedObject private var store = SettingsStore.shared
    @ObservedObject var awake: AwakeController

    var body: some View {
        Form {
            Section("Status") {
                HStack {
                    Circle()
                        .fill(awake.isEngaged ? .green : .secondary)
                        .frame(width: 10, height: 10)
                    Text(awake.isEngaged ? "Awake" : "Idle")
                    Spacer()
                    Button(awake.isEngaged ? "Disengage" : "Engage") {
                        awake.toggle()
                    }
                    .keyboardShortcut(.defaultAction)
                }
                if let b = awake.lastBattery, b.hasBattery {
                    HStack {
                        Text("Battery")
                        Spacer()
                        Text("\(b.percent)% \(b.isOnAC ? "(AC)" : "(battery)")")
                            .foregroundStyle(.secondary)
                    }
                }
                HStack {
                    Text("Thermal")
                    Spacer()
                    Text(thermalLabel(awake.lastThermal))
                        .foregroundStyle(.secondary)
                }
                if let err = awake.lastError {
                    Text(err)
                        .foregroundStyle(.red)
                        .font(.caption)
                }
                if let msg = awake.lastAutoDisengage {
                    Text(msg)
                        .foregroundStyle(.orange)
                        .font(.caption)
                }
            }

            Section("General") {
                Toggle("Play sound on toggle", isOn: $store.soundEnabled)
                Toggle("Launch at login", isOn: $store.launchAtLogin)
            }

            Section("Safety") {
                Stepper(value: $store.lowBatteryThreshold, in: 5...95, step: 5) {
                    Text("Auto-disengage below \(store.lowBatteryThreshold)% battery")
                }
            }

            Section("Hotkey") {
                Text("Configurable hotkey ships in M4.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 440, height: 480)
    }

    private func thermalLabel(_ s: ProcessInfo.ThermalState) -> String {
        switch s {
        case .nominal: return "Nominal"
        case .fair: return "Fair"
        case .serious: return "Serious"
        case .critical: return "Critical"
        @unknown default: return "?"
        }
    }
}
