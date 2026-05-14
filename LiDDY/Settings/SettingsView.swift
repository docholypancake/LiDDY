import SwiftUI

struct SettingsView: View {
    @ObservedObject private var store = SettingsStore.shared

    var body: some View {
        Form {
            Section("General") {
                Toggle("Play sound on toggle", isOn: $store.soundEnabled)
                Toggle("Launch at login", isOn: $store.launchAtLogin)
            }
            Section("Safety") {
                Stepper(value: $store.lowBatteryThreshold, in: 5...50, step: 5) {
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
        .frame(width: 420, height: 320)
    }
}

#Preview {
    SettingsView()
}
