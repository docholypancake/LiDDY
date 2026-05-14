import Foundation
import UserNotifications
import os.log

final class Notifier {
    static let shared = Notifier()
    private let log = OSLog(subsystem: "com.liddy.LiDDY", category: "notifier")
    private var authorized = false

    // Notifications require Developer ID signing on macOS Sonoma+ (ad-hoc rejected
    // with UNErrorCode 1). Auth request runs anyway so the signed ship build picks
    // it up automatically; failures are swallowed in dev to keep logs clean.

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, _ in
            self?.authorized = granted
        }
    }

    func notify(title: String, body: String, identifier: String = UUID().uuidString) {
        guard authorized else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let req = UNNotificationRequest(identifier: identifier, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req) { _ in }
    }
}
