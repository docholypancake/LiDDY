import AppKit
import Combine

final class StatusBarController {
    private let statusItem: NSStatusItem
    private let awakeController: AwakeController
    private let onOpenSettings: () -> Void
    private let onQuit: () -> Void
    private var cancellable: AnyCancellable?

    init(awakeController: AwakeController,
         onOpenSettings: @escaping () -> Void,
         onQuit: @escaping () -> Void) {
        self.awakeController = awakeController
        self.onOpenSettings = onOpenSettings
        self.onQuit = onQuit
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        configureButton()
        buildMenu()

        cancellable = awakeController.$isEngaged.sink { [weak self] engaged in
            self?.updateIcon(engaged: engaged)
        }
    }

    private func configureButton() {
        guard let button = statusItem.button else { return }
        button.image = icon(forEngaged: false)
        button.image?.isTemplate = true
        button.action = #selector(handleClick)
        button.target = self
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    private func buildMenu() {
        let menu = NSMenu()
        let toggleItem = NSMenuItem(title: "Toggle Awake", action: #selector(toggle), keyEquivalent: "")
        toggleItem.target = self
        menu.addItem(toggleItem)
        menu.addItem(.separator())
        let settingsItem = NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)
        menu.addItem(.separator())
        let quitItem = NSMenuItem(title: "Quit LiDDY", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        statusItem.menu = menu
    }

    private func updateIcon(engaged: Bool) {
        statusItem.button?.image = icon(forEngaged: engaged)
        statusItem.button?.image?.isTemplate = true
    }

    private func icon(forEngaged engaged: Bool) -> NSImage? {
        let name = engaged ? "cup.and.saucer.fill" : "cup.and.saucer"
        return NSImage(systemSymbolName: name, accessibilityDescription: engaged ? "Awake" : "Idle")
    }

    @objc private func handleClick(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || (event?.modifierFlags.contains(.control) ?? false) {
            statusItem.menu?.popUp(positioning: nil, at: NSPoint(x: 0, y: sender.bounds.height), in: sender)
        } else {
            awakeController.toggle()
        }
    }

    @objc private func toggle() { awakeController.toggle() }
    @objc private func openSettings() { onOpenSettings() }
    @objc private func quit() { onQuit() }
}
