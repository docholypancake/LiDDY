# LiDDY

LiDDY is a macOS menu bar app that keeps your Mac awake — including when the lid is closed — with a hotkey, a sound chime, and a clear on/off jar in your menu bar.

It is built for situations where macOS's default behaviour gets in the way: long downloads, builds, renders, streaming sessions, or carrying a closed laptop between rooms without dropping a video call.

## Why LiDDY

The built-in `caffeinate` command and many menu bar tools block idle sleep, but they don't keep the Mac running when you close the lid. macOS treats lid-close as a hard sleep signal. LiDDY bundles a small privileged helper that overrides that signal, so closing the lid no longer puts the machine to sleep.

When LiDDY is **engaged**, the menu bar icon switches to a filled jar. When it's **idle**, it's an empty jar. One click toggles it.

## Features

- **Menu bar toggle.** Empty jar = idle. Filled jar = awake. Click toggles. Right-click opens the menu.
- **Configurable global hotkey.** Default `⌃⌥⌘L`. Change it in Settings → Hotkey.
- **Closed-lid override.** Close the lid, walk to another room, keep your download / call / build alive.
- **Idle sleep + display sleep blocked.** Holds IOKit power assertions while engaged.
- **Sound feedback.** Distinct chimes for engage and disengage. Toggle off in Settings.
- **Auto-disengage safety net.**
  - Battery drops below your threshold (default 15%, configurable 5–95%) → LiDDY disengages itself.
  - Critical thermal state → LiDDY disengages itself.
- **Launch at login.** Toggle in Settings.
- **No telemetry, no analytics, no account, no network calls.**

## Requirements

- macOS 14 (Sonoma) or later
- Apple Silicon or Intel Mac
- Administrator password once, during initial install of the closed-lid helper daemon

## Install

LiDDY is distributed through a personal Homebrew Cask tap. (Pre-tap-launch: install from the release zip; see the bottom of this file.)

```sh
brew install --cask blazhkooleh/liddy/liddy
```

After installing the app, run the helper installer once to enable closed-lid mode:

```sh
sudo /Applications/LiDDY.app/Contents/Resources/install-helper.sh install
```

You'll be prompted for your admin password. The helper runs as a `launchd` system daemon, restarts automatically on reboot, and self-disengages if LiDDY ever crashes.

To uninstall the helper:

```sh
sudo /Applications/LiDDY.app/Contents/Resources/install-helper.sh uninstall
```

To uninstall the app:

```sh
brew uninstall --cask liddy
```

## Usage

1. **Engage.** Click the jar in the menu bar, or press `⌃⌥⌘L`, or open Settings and click **Engage**. The jar fills, a chime plays.
2. **Walk away.** Close the lid if you want; the Mac keeps running.
3. **Disengage.** Click the jar again, press the hotkey, or click **Disengage** in Settings. The jar empties, a different chime plays.

The Settings window also shows live battery and thermal status, and a coloured note appears if LiDDY auto-disengaged itself.

## How it works

LiDDY does two things in parallel while engaged:

1. **User-space assertions.** It creates `kIOPMAssertionTypePreventUserIdleSystemSleep` and `kIOPMAssertionTypePreventUserIdleDisplaySleep` IOKit assertions. These block idle sleep — same mechanism the built-in `caffeinate` tool uses. You can see them in `pmset -g assertions`.
2. **Closed-lid helper.** A small root-privileged LaunchDaemon (`com.liddy.HelperDaemon`) is contacted over XPC and instructed to keep the Mac running through lid-close. The app sends a heartbeat every 30 seconds; if the heartbeat lapses for more than 90 seconds (crash, force-quit, kernel panic), the helper rolls back automatically. There is also a boot-time guard that rolls state back if the helper ever starts up to find a stale "engaged" flag on disk.

The helper writes state to `/var/db/liddy/state.plist` so it can recover safely after a reboot or kill. It never opens a network socket and never executes anything other than `pmset`.

## Privacy and safety

- No data leaves your Mac. LiDDY makes no network calls.
- The helper runs only while you're engaged. When you disengage, the helper releases its hold immediately.
- If LiDDY crashes while engaged, the helper notices the missed heartbeats within 90 seconds and disengages on its own.
- LiDDY auto-disengages when battery drops below your threshold or when the system enters a critical thermal state, so it won't run your Mac into the ground unattended.

## Help development

LiDDY is free and open source. If it earns its keep on your Mac, you can drop a coffee in the jar:

- Monobank: [https://send.monobank.ua/jar/AX6HhKEeUs](https://send.monobank.ua/jar/AX6HhKEeUs)

There's also a `Donate via Monobank` link inside Settings → Support.

## License

MIT — see [LICENSE](LICENSE).

## Pre-release install (from zip)

Until the Cask tap is published, you can install LiDDY directly from the release zip:

```sh
# Download and unzip
curl -L -o LiDDY.zip "https://github.com/docholypancake/LiDDY/releases/download/v0.1.0/LiDDY-v0.1.0.zip"
unzip LiDDY.zip
mv LiDDY.app /Applications/

# Clear Gatekeeper quarantine (unsigned build)
xattr -dr com.apple.quarantine /Applications/LiDDY.app

# Install helper daemon for closed-lid support
sudo /Applications/LiDDY.app/Contents/Resources/install-helper.sh install

# Launch
open /Applications/LiDDY.app
```
