import Foundation
import Combine
import os.log

final class AwakeController: ObservableObject {
    enum DisengageReason {
        case user, lowBattery(Int), thermal(ProcessInfo.ThermalState)
    }

    @Published private(set) var isEngaged: Bool = false
    @Published private(set) var lastError: String?
    @Published private(set) var lastBattery: BatterySnapshot?
    @Published private(set) var lastThermal: ProcessInfo.ThermalState = .nominal
    @Published private(set) var lastAutoDisengage: String?

    private let log = OSLog(subsystem: "com.liddy.LiDDY", category: "awake")
    private let assertions = PowerAssertions()
    private let sound = SoundPlayer()
    private let helper = HelperClient.shared
    private let helperManager = HelperManager.shared
    private let battery = BatteryMonitor()
    private let thermal = ThermalMonitor()
    private let notifier = Notifier.shared
    private var heartbeatTimer: DispatchSourceTimer?
    private let queue = DispatchQueue(label: "com.liddy.LiDDY.awake")

    init() {
        battery.start { [weak self] snap in
            self?.lastBattery = snap
            self?.evaluateBattery(snap)
        }
        thermal.start { [weak self] state in
            self?.lastThermal = state
            self?.evaluateThermal(state)
        }
    }

    func toggle() {
        if isEngaged { disengage(.user) } else { engage() }
    }

    func engage() {
        guard !isEngaged else { return }

        if let snap = lastBattery,
           snap.hasBattery, !snap.isOnAC,
           snap.percent <= SettingsStore.shared.lowBatteryThreshold {
            notifier.notify(
                title: "LiDDY can't engage",
                body: "Battery at \(snap.percent)% — below \(SettingsStore.shared.lowBatteryThreshold)% threshold."
            )
            return
        }

        if lastThermal == .critical {
            notifier.notify(title: "LiDDY can't engage", body: "Mac is critically hot.")
            return
        }

        if !helperManager.isRegistered {
            do {
                try helperManager.register()
            } catch {
                os_log("SMAppService register failed (continuing): %{public}@",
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
                os_log("Engaged.", log: self.log, type: .info)
            } else {
                self.assertions.release()
                self.lastError = err ?? "Helper engage failed"
                os_log("Helper engage failed: %{public}@", log: self.log, type: .error, self.lastError ?? "")
            }
        }
    }

    func disengage(_ reason: DisengageReason = .user) {
        guard isEngaged else { return }
        stopHeartbeat()
        helper.disengage { [weak self] _, _ in
            guard let self else { return }
            self.assertions.release()
            self.isEngaged = false
            self.sound.playDisengage()
            switch reason {
            case .user:
                self.lastAutoDisengage = nil
                os_log("Disengaged by user.", log: self.log, type: .info)
            case .lowBattery(let pct):
                let msg = "Auto-disengaged: battery dropped to \(pct)%."
                self.lastAutoDisengage = msg
                os_log("%{public}@", log: self.log, type: .info, msg)
                self.notifier.notify(title: "LiDDY auto-disengaged", body: msg)
            case .thermal:
                let msg = "Auto-disengaged: Mac critically hot."
                self.lastAutoDisengage = msg
                os_log("%{public}@", log: self.log, type: .info, msg)
                self.notifier.notify(title: "LiDDY auto-disengaged", body: msg)
            }
        }
    }

    private func evaluateBattery(_ snap: BatterySnapshot) {
        guard isEngaged, snap.hasBattery, !snap.isOnAC else { return }
        if snap.percent <= SettingsStore.shared.lowBatteryThreshold {
            disengage(.lowBattery(snap.percent))
        }
    }

    private func evaluateThermal(_ state: ProcessInfo.ThermalState) {
        guard isEngaged else { return }
        if state == .critical {
            disengage(.thermal(state))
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
