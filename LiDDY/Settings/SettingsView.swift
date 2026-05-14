import SwiftUI
import KeyboardShortcuts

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
                    Text(err).foregroundStyle(.red).font(.caption)
                }
                if let msg = awake.lastAutoDisengage {
                    Text(msg).foregroundStyle(.orange).font(.caption)
                }
            }

            Section("General") {
                Toggle("Play sound on toggle", isOn: $store.soundEnabled)
                Toggle("Launch at login", isOn: $store.launchAtLogin)
            }

            Section("Hotkey") {
                KeyboardShortcuts.Recorder("Toggle awake", name: .toggleAwake)
            }

            Section("Safety") {
                Stepper(value: $store.lowBatteryThreshold, in: 5...95, step: 5) {
                    Text("Auto-disengage below \(store.lowBatteryThreshold)% battery")
                }
                Text("System notifications require Developer ID signed build. In-app messages above are the dev fallback.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Support") {
                HStack {
                    Text("Like LiDDY? Help development.")
                    Spacer()
                    Link("Donate via Monobank", destination: URL(string: "https://send.monobank.ua/jar/AX6HhKEeUs")!)
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 460, height: 560)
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
