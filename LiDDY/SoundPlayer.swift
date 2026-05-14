import AppKit

final class SoundPlayer {
    private let engageSound = NSSound(named: NSSound.Name("Pop"))
    private let disengageSound = NSSound(named: NSSound.Name("Bottle"))

    init() {
        engageSound?.volume = 0
        engageSound?.play()
        engageSound?.stop()
        engageSound?.volume = 1
    }

    func playEngage() {
        guard SettingsStore.shared.soundEnabled else { return }
        engageSound?.stop()
        engageSound?.play()
    }

    func playDisengage() {
        guard SettingsStore.shared.soundEnabled else { return }
        disengageSound?.stop()
        disengageSound?.play()
    }
}
