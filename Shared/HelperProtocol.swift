import Foundation

public enum HelperConstants {
    public static let machServiceName = "com.liddy.HelperDaemon"
    public static let plistName = "com.liddy.HelperDaemon.plist"
    public static let heartbeatInterval: TimeInterval = 30
    public static let heartbeatTimeout: TimeInterval = 90
    public static let bootStaleAfter: TimeInterval = 300
    public static let stateFilePath = "/var/db/liddy/state.plist"
}

@objc public protocol HelperProtocol {
    func engage(reply: @escaping (Bool, String?) -> Void)
    func disengage(reply: @escaping (Bool, String?) -> Void)
    func heartbeat(reply: @escaping (Bool) -> Void)
    func status(reply: @escaping (Bool, String?) -> Void)
    func version(reply: @escaping (String) -> Void)
}
