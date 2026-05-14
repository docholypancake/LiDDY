import Foundation
import ServiceManagement
import os.log

final class HelperManager {
    static let shared = HelperManager()
    private let log = OSLog(subsystem: "com.liddy.LiDDY", category: "helperManager")
    private let service = SMAppService.daemon(plistName: HelperConstants.plistName)

    var status: SMAppService.Status { service.status }

    var isRegistered: Bool {
        switch status {
        case .enabled: return true
        default: return false
        }
    }

    func register() throws {
        os_log("Registering helper daemon.", log: log, type: .info)
        try service.register()
    }

    func unregister() throws {
        os_log("Unregistering helper daemon.", log: log, type: .info)
        try service.unregister()
    }

    func openSystemSettingsIfNeeded() {
        if status == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
        }
    }
}
