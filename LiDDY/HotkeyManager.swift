import Foundation
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let toggleAwake = Self("toggleAwake", default: .init(.l, modifiers: [.control, .option, .command]))
}

final class HotkeyManager {
    private let awake: AwakeController

    init(awake: AwakeController) {
        self.awake = awake
        KeyboardShortcuts.onKeyUp(for: .toggleAwake) { [weak self] in
            self?.awake.toggle()
        }
    }
}
