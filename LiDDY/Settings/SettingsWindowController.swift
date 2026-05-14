import AppKit
import SwiftUI

final class SettingsWindowController: NSWindowController {
    convenience init(awake: AwakeController) {
        let hosting = NSHostingController(rootView: SettingsView(awake: awake))
        let window = NSWindow(contentViewController: hosting)
        window.title = "LiDDY Settings"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.setContentSize(NSSize(width: 440, height: 480))
        window.center()
        window.isReleasedWhenClosed = false
        self.init(window: window)
    }

    func show() {
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
