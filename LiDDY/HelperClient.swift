import Foundation
import os.log

final class HelperClient {
    static let shared = HelperClient()
    private let log = OSLog(subsystem: "com.liddy.LiDDY", category: "helperClient")
    private var connection: NSXPCConnection?
    private let queue = DispatchQueue(label: "com.liddy.LiDDY.helperClient")

    func engage(_ done: @escaping (Bool, String?) -> Void) {
        call(done) { proxy, reply in proxy.engage(reply: reply) }
    }

    func disengage(_ done: @escaping (Bool, String?) -> Void) {
        call(done) { proxy, reply in proxy.disengage(reply: reply) }
    }

    func heartbeat() {
        call({ _, _ in }) { proxy, reply in
            proxy.heartbeat { engaged in reply(engaged, nil) }
        }
    }

    func status(_ done: @escaping (Bool, String?) -> Void) {
        call(done) { proxy, reply in
            proxy.status(reply: reply)
        }
    }

    private func call(_ done: @escaping (Bool, String?) -> Void,
                      action: @escaping (HelperProtocol, @escaping (Bool, String?) -> Void) -> Void) {
        queue.async {
            let conn = self.ensureConnection()
            let proxy = conn.remoteObjectProxyWithErrorHandler { err in
                os_log("XPC error: %{public}@", log: self.log, type: .error, "\(err)")
                DispatchQueue.main.async { done(false, "\(err.localizedDescription)") }
            }
            guard let helper = proxy as? HelperProtocol else {
                DispatchQueue.main.async { done(false, "proxy cast failed") }
                return
            }
            action(helper) { ok, err in
                DispatchQueue.main.async { done(ok, err) }
            }
        }
    }

    private func ensureConnection() -> NSXPCConnection {
        if let c = connection { return c }
        let c = NSXPCConnection(machServiceName: HelperConstants.machServiceName, options: .privileged)
        c.remoteObjectInterface = NSXPCInterface(with: HelperProtocol.self)
        c.invalidationHandler = { [weak self] in
            self?.queue.async { self?.connection = nil }
        }
        c.interruptionHandler = { [weak self] in
            self?.queue.async { self?.connection = nil }
        }
        c.resume()
        connection = c
        return c
    }

    func invalidate() {
        queue.async {
            self.connection?.invalidate()
            self.connection = nil
        }
    }
}
