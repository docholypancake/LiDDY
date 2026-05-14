import Foundation
import os.log

final class HelperService: NSObject, HelperProtocol {
    static let version = "0.1.0"
    private let log = OSLog(subsystem: "com.liddy.HelperDaemon", category: "service")
    private let pmset = PMSetController()
    private let state = StateStore()
    private let queue = DispatchQueue(label: "com.liddy.HelperDaemon.service")
    private var watchdog: DispatchSourceTimer?
    private var lastHeartbeat: Date = .distantPast
    private var engaged: Bool = false

    override init() {
        super.init()
        BootGuard.recoverIfStale(state: state, pmset: pmset)
        if let s = state.load(), s.engaged {
            engaged = true
            lastHeartbeat = s.lastHeartbeat
            startWatchdog()
        }
    }

    func engage(reply: @escaping (Bool, String?) -> Void) {
        queue.async {
            let result = self.pmset.setDisableSleep(true)
            if result.ok {
                self.engaged = true
                self.lastHeartbeat = Date()
                self.persist()
                self.startWatchdog()
                os_log("Engaged.", log: self.log, type: .info)
                reply(true, nil)
            } else {
                os_log("Engage failed: %{public}@", log: self.log, type: .error, result.output)
                reply(false, result.output)
            }
        }
    }

    func disengage(reply: @escaping (Bool, String?) -> Void) {
        queue.async {
            let result = self.pmset.setDisableSleep(false)
            self.engaged = false
            self.state.clear()
            self.stopWatchdog()
            if result.ok {
                os_log("Disengaged.", log: self.log, type: .info)
                reply(true, nil)
            } else {
                os_log("Disengage pmset returned error: %{public}@", log: self.log, type: .error, result.output)
                reply(false, result.output)
            }
        }
    }

    func heartbeat(reply: @escaping (Bool) -> Void) {
        queue.async {
            self.lastHeartbeat = Date()
            if self.engaged { self.persist() }
            reply(self.engaged)
        }
    }

    func status(reply: @escaping (Bool, String?) -> Void) {
        queue.async {
            reply(self.engaged, nil)
        }
    }

    func version(reply: @escaping (String) -> Void) {
        reply(HelperService.version)
    }

    private func persist() {
        state.save(HelperState(engaged: engaged, lastHeartbeat: lastHeartbeat))
    }

    private func startWatchdog() {
        stopWatchdog()
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now() + 10, repeating: 10)
        timer.setEventHandler { [weak self] in self?.checkHeartbeat() }
        timer.resume()
        watchdog = timer
    }

    private func stopWatchdog() {
        watchdog?.cancel()
        watchdog = nil
    }

    private func checkHeartbeat() {
        guard engaged else { return }
        let age = Date().timeIntervalSince(lastHeartbeat)
        if age > HelperConstants.heartbeatTimeout {
            os_log("Heartbeat stale (%{public}.0fs). Auto-disengaging.", log: log, type: .info, age)
            _ = pmset.setDisableSleep(false)
            engaged = false
            state.clear()
            stopWatchdog()
        }
    }
}
