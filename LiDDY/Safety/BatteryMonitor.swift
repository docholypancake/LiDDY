import Foundation
import IOKit.ps

struct BatterySnapshot {
    let percent: Int
    let isCharging: Bool
    let isOnAC: Bool
    let hasBattery: Bool
}

final class BatteryMonitor {
    typealias Handler = (BatterySnapshot) -> Void

    private var source: CFRunLoopSource?
    private var handler: Handler?

    func start(_ handler: @escaping Handler) {
        self.handler = handler
        let context = Unmanaged.passUnretained(self).toOpaque()
        let cb: IOPowerSourceCallbackType = { ctx in
            guard let ctx else { return }
            let mon = Unmanaged<BatteryMonitor>.fromOpaque(ctx).takeUnretainedValue()
            mon.fire()
        }
        guard let src = IOPSNotificationCreateRunLoopSource(cb, context)?.takeRetainedValue() else { return }
        source = src
        CFRunLoopAddSource(CFRunLoopGetMain(), src, .defaultMode)
        fire()
    }

    func stop() {
        if let src = source {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), src, .defaultMode)
        }
        source = nil
        handler = nil
    }

    func currentSnapshot() -> BatterySnapshot {
        guard let blob = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let list = IOPSCopyPowerSourcesList(blob)?.takeRetainedValue() as? [CFTypeRef] else {
            return BatterySnapshot(percent: 100, isCharging: false, isOnAC: true, hasBattery: false)
        }
        for ps in list {
            guard let info = IOPSGetPowerSourceDescription(blob, ps)?.takeUnretainedValue() as? [String: Any] else { continue }
            if (info[kIOPSTypeKey] as? String) == kIOPSInternalBatteryType {
                let cur = info[kIOPSCurrentCapacityKey] as? Int ?? 100
                let max = info[kIOPSMaxCapacityKey] as? Int ?? 100
                let state = info[kIOPSPowerSourceStateKey] as? String ?? kIOPSACPowerValue
                let charging = info[kIOPSIsChargingKey] as? Bool ?? false
                let percent = max > 0 ? Int((Double(cur) / Double(max)) * 100.0) : 0
                let onAC = state == kIOPSACPowerValue
                return BatterySnapshot(percent: percent, isCharging: charging, isOnAC: onAC, hasBattery: true)
            }
        }
        return BatterySnapshot(percent: 100, isCharging: false, isOnAC: true, hasBattery: false)
    }

    private func fire() {
        let snap = currentSnapshot()
        DispatchQueue.main.async { [handler] in handler?(snap) }
    }

    deinit { stop() }
}
