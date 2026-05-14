#!/usr/bin/env bash
# Install LiDDY's closed-lid helper daemon as root.
#
# Works in two contexts:
#   1. Repo dev build:  scripts/install-helper.sh install
#      → reads helper from ../build/LiDDY.app
#   2. Shipped app:     sudo /Applications/LiDDY.app/Contents/Resources/install-helper.sh install
#      → reads helper from the bundle that contains this script
#
# Without notarization, SMAppService.daemon.register() refuses to load the helper,
# so we install the LaunchDaemon manually under /Library/LaunchDaemons.

set -euo pipefail

LABEL="com.liddy.HelperDaemon"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
case "$SCRIPT_DIR" in
  */Contents/Resources)
    APP_BUNDLE_DEFAULT="$(cd "$SCRIPT_DIR/../.." && pwd)"
    ;;
  *)
    APP_BUNDLE_DEFAULT="$(cd "$SCRIPT_DIR/.." && pwd)/build/LiDDY.app"
    ;;
esac
APP_BUNDLE="${APP_BUNDLE:-$APP_BUNDLE_DEFAULT}"

DAEMON_SRC="${APP_BUNDLE}/Contents/MacOS/${LABEL}"
PLIST_SRC="${APP_BUNDLE}/Contents/Library/LaunchDaemons/${LABEL}.plist"

DAEMON_DST="/Library/PrivilegedHelperTools/${LABEL}"
PLIST_DST="/Library/LaunchDaemons/${LABEL}.plist"

require_root() {
  if [[ $EUID -ne 0 ]]; then
    echo "Re-running with sudo..."
    exec sudo -E "$0" "$@"
  fi
}

install_helper() {
  require_root "$@"
  if [[ ! -x "$DAEMON_SRC" ]]; then
    echo "Helper not found at $DAEMON_SRC"
    echo "Set APP_BUNDLE=/path/to/LiDDY.app or build first."
    exit 1
  fi

  mkdir -p /Library/PrivilegedHelperTools
  cp -f "$DAEMON_SRC" "$DAEMON_DST"
  chmod 755 "$DAEMON_DST"
  chown root:wheel "$DAEMON_DST"

  # Build dev plist (BundleProgram + AssociatedBundleIdentifiers are for SMAppService;
  # manual launchctl needs absolute Program path instead).
  cp -f "$PLIST_SRC" "$PLIST_DST"
  /usr/bin/plutil -remove BundleProgram "$PLIST_DST" 2>/dev/null || true
  /usr/bin/plutil -remove AssociatedBundleIdentifiers "$PLIST_DST" 2>/dev/null || true
  /usr/bin/plutil -replace Program -string "$DAEMON_DST" "$PLIST_DST" 2>/dev/null \
    || /usr/bin/plutil -insert Program -string "$DAEMON_DST" "$PLIST_DST"

  chmod 644 "$PLIST_DST"
  chown root:wheel "$PLIST_DST"

  /usr/bin/plutil -lint "$PLIST_DST"

  launchctl bootout system "$PLIST_DST" 2>/dev/null || true
  launchctl bootstrap system "$PLIST_DST"
  launchctl enable "system/${LABEL}"
  echo "Installed and bootstrapped $LABEL."
}

uninstall_helper() {
  require_root "$@"
  launchctl bootout system "$PLIST_DST" 2>/dev/null || true
  /usr/bin/pmset -a disablesleep 0 || true
  rm -f "$PLIST_DST" "$DAEMON_DST"
  rm -rf /var/db/liddy
  echo "Uninstalled $LABEL and cleared disablesleep."
}

status_helper() {
  launchctl print "system/${LABEL}" 2>/dev/null | head -20 || echo "Not loaded."
  echo "---"
  /usr/bin/pmset -g | grep disablesleep || true
}

cmd="${1:-status}"
case "$cmd" in
  install)   install_helper "$@" ;;
  uninstall) uninstall_helper "$@" ;;
  status)    status_helper ;;
  *) echo "Usage: $0 {install|uninstall|status}"; exit 1 ;;
esac
