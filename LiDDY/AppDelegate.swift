import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBar: StatusBarController?
    private var settingsWindow: SettingsWindowController?
    private var hotkeys: HotkeyManager?
    let awakeController = AwakeController()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        Notifier.shared.requestAuthorization()

        hotkeys = HotkeyManager(awake: awakeController)

        statusBar = StatusBarController(
            awakeController: awakeController,
            onOpenSettings: { [weak self] in self?.openSettings() },
            onQuit: { NSApp.terminate(nil) }
        )
    }

    func applicationWillTerminate(_ notification: Notification) {
        awakeController.disengage()
    }

    private func openSettings() {
        if settingsWindow == nil {
            settingsWindow = SettingsWindowController(awake: awakeController)
        }
        settingsWindow?.show()
    }
}
