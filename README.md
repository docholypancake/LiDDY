# LiDDY

[![release](https://img.shields.io/github/v/release/docholypancake/LiDDY?label=release)](https://github.com/docholypancake/LiDDY/releases/latest)
[![license](https://img.shields.io/github/license/docholypancake/LiDDY)](LICENSE)
![platform](https://img.shields.io/badge/platform-macOS%2014%2B-blue)

LiDDY is a macOS menu bar app that keeps your Mac awake — including when the lid is closed — with a hotkey, a sound chime, and a clear on/off mug in your menu bar.

Built for situations where macOS's default sleep behaviour gets in the way: long downloads, builds, renders, streams, or carrying a closed laptop between rooms without dropping a call.

## Why LiDDY

The built-in `caffeinate` command and most menu bar tools block idle sleep, but they don't keep the Mac running when you close the lid. macOS treats lid-close as a hard sleep signal.

LiDDY bundles a small privileged helper that overrides that signal, so closing the lid no longer puts the machine to sleep.

When LiDDY is **engaged**, the menu bar icon switches to a filled mug. When it's **idle**, it's empty. One click toggles.

## Features

- **Menu bar toggle.** Empty mug = idle. Filled mug = awake. Click toggles. Right-click opens menu.
- **Configurable global hotkey.** Default `⌃⌥⌘L`. Change in Settings → Hotkey.
- **Closed-lid override.** Close the lid, walk to another room, keep your work alive.
- **Idle sleep + display sleep blocked.** Holds IOKit power assertions while engaged.
- **Sound feedback.** Distinct chimes for engage and disengage. Toggle in Settings.
- **Auto-disengage safety net.**
  - Battery below your threshold (default 15%, range 5–95%) → auto-disengage.
  - Critical thermal state → auto-disengage.
- **Launch at login.** Optional, in Settings.
- **No telemetry, no analytics, no account, no network calls.**

## Requirements

- macOS 14 (Sonoma) or later
- Apple Silicon or Intel Mac
- Administrator password once, to install the closed-lid helper daemon

## Install

```sh
brew install --cask docholypancake/liddy/liddy
```

After install, run once to enable closed-lid mode:

```sh
sudo /Applications/LiDDY.app/Contents/Resources/install-helper.sh install
```

You'll be prompted for your admin password. The helper runs as a `launchd` system daemon, survives reboot, and self-disengages if LiDDY ever crashes.

To uninstall:

```sh
sudo /Applications/LiDDY.app/Contents/Resources/install-helper.sh uninstall
brew uninstall --cask liddy
```

## Usage

1. **Engage.** Click the mug in the menu bar, or press `⌃⌥⌘L`, or click **Engage** in Settings. The mug fills, a chime plays.
2. **Walk away.** Close the lid if you want. The Mac keeps running.
3. **Disengage.** Click the mug again, press the hotkey, or click **Disengage**. The mug empties, a different chime plays.

The Settings window shows live battery and thermal status. A coloured note appears if LiDDY auto-disengaged itself.

## How it works

LiDDY does two things in parallel while engaged:

1. **User-space assertions.** It creates `kIOPMAssertionTypePreventUserIdleSystemSleep` and `kIOPMAssertionTypePreventUserIdleDisplaySleep` IOKit assertions. Same mechanism the built-in `caffeinate` tool uses. Visible in `pmset -g assertions`.
2. **Closed-lid helper.** A small root-privileged LaunchDaemon (`com.liddy.HelperDaemon`) is contacted over XPC and instructed to keep the Mac running through lid-close. The app sends a heartbeat every 30 seconds; if it lapses for more than 90 seconds (crash, force-quit, kernel panic), the helper rolls back automatically. A boot-time guard also rolls state back if the helper finds a stale "engaged" flag on disk.

The helper writes state to `/var/db/liddy/state.plist` so it can recover safely after a reboot or kill. It never opens a network socket and never executes anything other than `pmset`.

## Privacy and safety

- No data leaves your Mac. LiDDY makes no network calls.
- The helper runs only while engaged. Disengage releases the hold immediately.
- If LiDDY crashes while engaged, the helper notices the missed heartbeats within 90 seconds and disengages on its own.
- LiDDY auto-disengages when battery drops below your threshold or when the system enters a critical thermal state, so it won't run your Mac into the ground unattended.

## Help development

LiDDY is free and open source. If it earns its keep on your Mac, you can drop a coffee in the jar:

- Monobank: <https://send.monobank.ua/jar/AX6HhKEeUs>

There's also a **Donate via Monobank** link inside Settings → Support.

## Build from source

```sh
git clone https://github.com/docholypancake/LiDDY
cd LiDDY
brew install xcodegen
scripts/build-release.sh
```

Output lands at `dist/LiDDY-v<version>.zip`. To install the dev build into `/Applications`:

```sh
ditto -x -k dist/LiDDY-v0.1.0.zip /Applications
xattr -dr com.apple.quarantine /Applications/LiDDY.app
sudo /Applications/LiDDY.app/Contents/Resources/install-helper.sh install
```

## License

[MIT](LICENSE).
