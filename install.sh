#!/bin/bash
# Run make as your ordinary user BEFORE running this script as root.
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 022
BASE=/Library/PrivilegedHelperTools
DIR="$BASE/io.github.awdlmanager"
LABEL=io.github.awdlmanager
PLIST="/Library/LaunchDaemons/$LABEL.plist"
if [[ $(/usr/bin/uname -s) != Darwin ]]; then echo 'macOS required' >&2; exit 1; fi
if [[ $EUID != 0 || ( $# != 0 && $# != 3 ) ]]; then
  echo 'Usage: sudo /bin/bash install.sh [LAN-IPv4 Wi-Fi-interface wired-interfaces-or--]' >&2; exit 2
fi
cd -- "$(/usr/bin/dirname -- "$0")"
# Default to automatic discovery; retain explicit configuration for unusual networks.
ARGS_XML='<string>--auto-detect</string>'
if (( $# == 3 )); then
  TARGET=$1 WIFI=$2 WIRED=$3
  [[ $TARGET =~ ^[0-9.]+$ && $WIFI =~ ^[a-zA-Z0-9]+$ && ( $WIRED == '-' || $WIRED =~ ^[a-zA-Z0-9]+(,[a-zA-Z0-9]+)*$ ) ]] || { echo 'Invalid configuration' >&2; exit 2; }
  ARGS_XML="<string>$TARGET</string><string>$WIFI</string><string>$WIRED</string>"
fi
[[ -f build/awdl-manager && ! -L build/awdl-manager ]] || { echo 'Run make as a normal user first' >&2; exit 1; }
# Check each existing privileged parent; do not change ownership/permissions of an existing directory.
secure_dir() {
  [[ -d $1 && ! -L $1 ]] || return 1
  local uid perm
  uid=$(/usr/bin/stat -f '%u' "$1"); perm=$(/usr/bin/stat -f '%Lp' "$1")
  [[ $uid == 0 ]] && (( (8#$perm & 022) == 0 ))
}
secure_dir /Library/LaunchDaemons || { echo 'Unsafe LaunchDaemons directory' >&2; exit 1; }
secure_dir /Library || { echo 'Unsafe /Library permissions; refusing installation' >&2; exit 1; }
# Require root-owned, non-group/world-writable privileged directories.
if [[ ! -e $BASE && ! -L $BASE ]]; then /usr/bin/install -d -o root -g wheel -m 755 "$BASE"; fi
secure_dir "$BASE" || { echo 'Unsafe PrivilegedHelperTools directory' >&2; exit 1; }
if [[ -e $DIR || -L $DIR || -e $PLIST || -L $PLIST ]] || /bin/launchctl print "system/$LABEL" >/dev/null 2>&1; then
  echo 'Existing installation detected; uninstall it first.' >&2; exit 1
fi
# Compile and review first: installing an untrusted local binary as root is unsafe.
/usr/bin/install -d -o root -g wheel -m 755 "$DIR"
cleanup() {
  local code=$?
  if (( code != 0 )); then
    /bin/launchctl bootout "system/$LABEL" 2>/dev/null || true
    /bin/rm -f "$PLIST" "$DIR/awdl-manager" "$DIR/awdlctl" "$DIR/mode"
    if [[ -S "$DIR/control.sock" && ! -L "$DIR/control.sock" ]]; then /bin/rm -f "$DIR/control.sock"; fi
    /bin/rmdir "$DIR" 2>/dev/null || true
    echo 'Installation failed; attempted rollback.' >&2
  fi
}
trap cleanup EXIT
/usr/bin/install -o root -g wheel -m 755 build/awdl-manager "$DIR/awdl-manager"
/usr/bin/install -o root -g wheel -m 755 awdlctl "$DIR/awdlctl"
if (( $# == 3 )); then "$DIR/awdl-manager" --validate "$TARGET" "$WIFI" "$WIRED"; fi
printf 'auto\n' > "$DIR/mode"
/bin/chmod 644 "$DIR/mode"
cat > "$PLIST" <<PLIST_EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$LABEL</string>
<key>ProgramArguments</key><array>
<string>$DIR/awdl-manager</string>$ARGS_XML
</array>
<key>RunAtLoad</key><true/>
<key>KeepAlive</key><true/>
<key>ThrottleInterval</key><integer>10</integer>
<key>ProcessType</key><string>Background</string>
<key>Sockets</key><dict><key>Control</key><dict>
<key>SockPathName</key><string>/Library/PrivilegedHelperTools/io.github.awdlmanager/control.sock</string>
<key>SockPathMode</key><integer>438</integer>
</dict></dict>
</dict></plist>
PLIST_EOF
/usr/sbin/chown root:wheel "$PLIST" "$DIR/mode"
/bin/chmod 644 "$PLIST"
/usr/bin/plutil -lint "$PLIST"
/bin/launchctl enable "system/$LABEL"
/bin/launchctl bootstrap system "$PLIST"
/bin/launchctl print "system/$LABEL" >/dev/null
trap - EXIT
printf 'Installed. Status: %s/awdlctl status\n' "$DIR"
