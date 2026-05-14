import Foundation
import Combine
import os.log

final class AwakeController: ObservableObject {
    @Published private(set) var isEngaged: Bool = false
    @Published private(set) var lastError: String?

    private let log = OSLog(subsystem: "com.liddy.LiDDY", category: "awake")
    private let assertions = PowerAssertions()
    private let sound = SoundPlayer()
    private let helper = HelperClient.shared
    private let helperManager = HelperManager.shared
    private var heartbeatTimer: DispatchSourceTimer?
    private let queue = DispatchQueue(label: "com.liddy.LiDDY.awake")

    func toggle() {
        if isEngaged { disengage() } else { engage() }
    }

    func engage() {
        guard !isEngaged else { return }

        if !helperManager.isRegistered {
            do {
                try helperManager.register()
            } catch {
                os_log("SMAppService register failed (continuing in case helper was installed manually): %{public}@",
                       log: log, type: .info, "\(error)")
            }
        }

        assertions.acquire()

        helper.engage { [weak self] ok, err in
            guard let self else { return }
            if ok {
                self.isEngaged = true
                self.lastError = nil
                self.sound.playEngage()
                self.startHeartbeat()
            } else {
                self.assertions.release()
                self.lastError = err ?? "Helper engage failed"
                os_log("Helper engage failed: %{public}@", log: self.log, type: .error, self.lastError ?? "")
            }
        }
    }

    func disengage() {
        guard isEngaged else { return }
        stopHeartbeat()
        helper.disengage { [weak self] _, _ in
            guard let self else { return }
            self.assertions.release()
            self.isEngaged = false
            self.sound.playDisengage()
        }
    }

    private func startHeartbeat() {
        stopHeartbeat()
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now() + HelperConstants.heartbeatInterval,
                       repeating: HelperConstants.heartbeatInterval)
        timer.setEventHandler { [weak self] in self?.helper.heartbeat() }
        timer.resume()
        heartbeatTimer = timer
    }

    private func stopHeartbeat() {
        heartbeatTimer?.cancel()
        heartbeatTimer = nil
    }
}
