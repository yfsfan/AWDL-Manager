#!/bin/bash
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
DIR=/Library/PrivilegedHelperTools/io.github.awdlmanager
LABEL=io.github.awdlmanager
PLIST="/Library/LaunchDaemons/$LABEL.plist"
AGENT=/Library/LaunchAgents/io.github.awdlmanager.menu.plist
APP="/Applications/AWDL Manager.app"
[[ $(/usr/bin/uname -s) == Darwin && $EUID == 0 ]] || { echo 'Run on macOS with sudo' >&2; exit 1; }
if (( $# >= 3 )); then [[ "$3" == / ]] || { echo 'Only the running startup volume is supported.' >&2; exit 1; }; fi
secure_dir() {
  [[ -d $1 && ! -L $1 ]] || return 1
  local perm
  perm=$(/usr/bin/stat -f '%Lp' "$1")
  [[ $(/usr/bin/stat -f '%u' "$1") == 0 ]] && (( (8#$perm & 022) == 0 ))
}
for p in /Library /Library/LaunchDaemons /Library/LaunchAgents; do secure_dir "$p" || { echo "Unsafe directory: $p" >&2; exit 1; }; done
for p in /Library/PrivilegedHelperTools "$DIR"; do
  if [[ -e $p || -L $p ]]; then secure_dir "$p" || { echo "Unsafe directory: $p" >&2; exit 1; }; fi
done
# Confirm this is our bundle before removing the fixed application path.
if [[ -e $APP || -L $APP ]]; then
  [[ -d $APP && ! -L $APP && $(/usr/bin/stat -f '%u' "$APP") == 0 && ! -L "$APP/Contents" && ! -L "$APP/Contents/Info.plist" ]] || { echo 'Unexpected app ownership or symlink; refusing removal.' >&2; exit 1; }
  [[ $(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Contents/Info.plist") == io.github.awdlmanager.menu ]] || { echo 'Unexpected app identifier; refusing removal.' >&2; exit 1; }
fi
if /bin/launchctl print "system/$LABEL" >/dev/null 2>&1; then /bin/launchctl bootout "system/$LABEL"; fi
if /bin/launchctl print "system/$LABEL" >/dev/null 2>&1; then echo 'Service still registered; aborting removal.' >&2; exit 1; fi
uid=$(/usr/bin/stat -f '%u' /dev/console)
if [[ $uid =~ ^[0-9]+$ ]] && (( uid >= 500 )); then
  /bin/launchctl bootout "gui/$uid/$LABEL.menu" 2>/dev/null || true
fi
/bin/rm -f "$AGENT" "$PLIST" "$DIR/awdl-manager" "$DIR/awdlctl" "$DIR/mode"
if [[ -S "$DIR/control.sock" && ! -L "$DIR/control.sock" ]]; then /bin/rm -f "$DIR/control.sock"; fi
if [[ -d $DIR ]]; then /bin/rmdir "$DIR" || echo 'Unexpected files left in helper directory.' >&2; fi
if [[ -d $APP ]]; then /bin/rm -rf "$APP"; fi
if /usr/sbin/pkgutil --pkg-info io.github.awdlmanager.pkg >/dev/null 2>&1; then /usr/sbin/pkgutil --forget io.github.awdlmanager.pkg >/dev/null || true; fi
if ! /sbin/ifconfig awdl0 up; then echo 'Removed; AWDL restoration failed. macOS may restore it later.' >&2; exit 1; fi
echo 'Uninstalled. AWDL enabled. Quit any separately opened menu instance.'
