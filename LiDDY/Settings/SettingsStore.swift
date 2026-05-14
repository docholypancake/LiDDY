import Foundation
import Combine

final class SettingsStore: ObservableObject {
    static let shared = SettingsStore()

    private enum Keys {
        static let soundEnabled = "soundEnabled"
        static let lowBatteryThreshold = "lowBatteryThreshold"
        static let launchAtLogin = "launchAtLogin"
    }

    @Published var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: Keys.soundEnabled) }
    }

    @Published var lowBatteryThreshold: Int {
        didSet { UserDefaults.standard.set(lowBatteryThreshold, forKey: Keys.lowBatteryThreshold) }
    }

    @Published var launchAtLogin: Bool {
        didSet {
            UserDefaults.standard.set(launchAtLogin, forKey: Keys.launchAtLogin)
            LaunchAtLogin.set(launchAtLogin)
        }
    }

    private init() {
        let defaults = UserDefaults.standard
        defaults.register(defaults: [
            Keys.soundEnabled: true,
            Keys.lowBatteryThreshold: 15,
            Keys.launchAtLogin: false
        ])
        self.soundEnabled = defaults.bool(forKey: Keys.soundEnabled)
        self.lowBatteryThreshold = defaults.integer(forKey: Keys.lowBatteryThreshold)
        self.launchAtLogin = LaunchAtLogin.isEnabled
    }
}
