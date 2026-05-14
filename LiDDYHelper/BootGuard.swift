import Foundation
import os.log

enum BootGuard {
    static let log = OSLog(subsystem: "com.liddy.HelperDaemon", category: "bootguard")

    static func recoverIfStale(state: StateStore, pmset: PMSetController) {
        guard let s = state.load() else { return }
        let age = Date().timeIntervalSince(s.lastHeartbeat)
        if s.engaged && age > HelperConstants.bootStaleAfter {
            os_log("Stale engaged state (age=%{public}.0fs). Restoring disablesleep.", log: log, type: .info, age)
            _ = pmset.setDisableSleep(false)
            state.clear()
        }
    }
}
