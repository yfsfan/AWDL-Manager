#!/bin/bash
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
DIR=/Library/PrivilegedHelperTools/io.github.awdlmanager
LABEL=io.github.awdlmanager
PLIST="/Library/LaunchDaemons/$LABEL.plist"
[[ $(/usr/bin/uname -s) == Darwin && $EUID == 0 ]] || { echo 'Run on macOS with sudo' >&2; exit 1; }
if /bin/launchctl print "system/$LABEL" >/dev/null 2>&1; then
  /bin/launchctl bootout "system/$LABEL"
fi
if /bin/launchctl print "system/$LABEL" >/dev/null 2>&1; then echo 'Service still registered; aborting removal' >&2; exit 1; fi
# Never recursively remove a privileged directory.
[[ ! -L $DIR ]] || { echo 'Unexpected symlink; aborting' >&2; exit 1; }
/bin/rm -f "$PLIST" "$DIR/awdl-manager" "$DIR/awdlctl" "$DIR/mode"
if [[ -d $DIR ]]; then /bin/rmdir "$DIR" || echo 'Directory contains unexpected files; left in place.' >&2; fi
if ! /sbin/ifconfig awdl0 up; then echo 'Removed; AWDL restoration failed. macOS may restore it later.' >&2; exit 1; fi
echo 'Uninstalled. AWDL enabled.'
