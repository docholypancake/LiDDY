import Foundation
import ServiceManagement
import os.log

enum LaunchAtLogin {
    private static let log = OSLog(subsystem: "com.liddy.LiDDY", category: "launchAtLogin")

    static var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    static func set(_ enabled: Bool) {
        let service = SMAppService.mainApp
        do {
            if enabled {
                if service.status != .enabled { try service.register() }
            } else {
                if service.status == .enabled { try service.unregister() }
            }
            os_log("LaunchAtLogin set: %{public}@", log: log, type: .info, "\(enabled)")
        } catch {
            os_log("LaunchAtLogin error: %{public}@", log: log, type: .error, "\(error)")
        }
    }
}
