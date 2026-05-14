import Foundation

final class ThermalMonitor {
    typealias Handler = (ProcessInfo.ThermalState) -> Void

    private var observer: NSObjectProtocol?
    private var handler: Handler?

    func start(_ handler: @escaping Handler) {
        self.handler = handler
        observer = NotificationCenter.default.addObserver(
            forName: ProcessInfo.thermalStateDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.fire()
        }
        fire()
    }

    func stop() {
        if let observer { NotificationCenter.default.removeObserver(observer) }
        observer = nil
        handler = nil
    }

    var current: ProcessInfo.ThermalState { ProcessInfo.processInfo.thermalState }

    private func fire() {
        let state = current
        DispatchQueue.main.async { [handler] in handler?(state) }
    }

    deinit { stop() }
}
