#!/bin/bash
# Build a universal, unsigned installer without sudo or network downloads.
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
cd "$(/usr/bin/dirname "$0")/.."
[[ $(/usr/bin/uname -s) == Darwin && $EUID != 0 ]] || { echo 'Build on macOS as an ordinary user.' >&2; exit 1; }
mkdir -p build/dist
work=$(/usr/bin/mktemp -d "$PWD/build/pkg.XXXXXX")
trap '/bin/rm -rf "$work"' EXIT
root="$work/root"
helper="$root/Library/PrivilegedHelperTools/io.github.awdlmanager"
app="$root/Applications/AWDL Manager.app"
mkdir -p "$helper" "$root/Library/LaunchDaemons" "$root/Library/LaunchAgents" "$app/Contents/MacOS" "$app/Contents/Resources" "$work/uninstall"
sdk=$(/usr/bin/xcrun --sdk macosx --show-sdk-path)
for arch in arm64 x86_64; do
  /usr/bin/xcrun --sdk macosx clang -arch "$arch" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Wpedantic -Werror -std=c11 -D_DARWIN_C_SOURCE src/main.c -framework CoreFoundation -framework SystemConfiguration -o "$work/daemon-$arch"
  /usr/bin/xcrun --sdk macosx swiftc -O -swift-version 5 -sdk "$sdk" -target "$arch-apple-macos13.0" menu/LoginPreference.swift menu/main.swift -o "$work/menu-$arch"
done
/usr/bin/lipo -create "$work/daemon-arm64" "$work/daemon-x86_64" -output "$helper/awdl-manager"
/usr/bin/lipo -create "$work/menu-arm64" "$work/menu-x86_64" -output "$app/Contents/MacOS/AWDLManager"
/bin/chmod 755 "$helper/awdl-manager" "$app/Contents/MacOS/AWDLManager"
/usr/bin/install -m 755 awdlctl "$helper/awdlctl"
printf 'auto\n' > "$helper/mode"
/bin/chmod 644 "$helper/mode"
/usr/bin/install -m 644 packaging/io.github.awdlmanager.plist "$root/Library/LaunchDaemons/io.github.awdlmanager.plist"
/usr/bin/install -m 644 packaging/io.github.awdlmanager.menu.plist "$root/Library/LaunchAgents/io.github.awdlmanager.menu.plist"
/usr/bin/install -m 644 menu/Info.plist "$app/Contents/Info.plist"
/bin/cp -R menu/Resources/. "$app/Contents/Resources/"
/usr/bin/xcrun swift packaging/make-icon.swift "$work/AWDLManager.iconset"
/usr/bin/iconutil -c icns "$work/AWDLManager.iconset" -o "$app/Contents/Resources/AWDLManager.icns"
/usr/bin/codesign --force --sign - "$helper/awdl-manager"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --strict "$helper/awdl-manager"
/usr/bin/codesign --verify --strict "$app"
/usr/bin/lipo "$helper/awdl-manager" -verify_arch arm64 x86_64
/usr/bin/lipo "$app/Contents/MacOS/AWDLManager" -verify_arch arm64 x86_64
/usr/bin/plutil -lint "$app/Contents/Info.plist" "$root/Library/LaunchDaemons/io.github.awdlmanager.plist" "$root/Library/LaunchAgents/io.github.awdlmanager.menu.plist"
for f in "$app"/Contents/Resources/*.lproj/Localizable.strings; do /usr/bin/plutil -lint "$f"; done
cat > "$work/components.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><array><dict>
<key>RootRelativeBundlePath</key><string>Applications/AWDL Manager.app</string>
<key>BundleIsRelocatable</key><false/>
<key>BundleIsVersionChecked</key><false/>
<key>BundleHasStrictIdentifier</key><true/>
<key>BundleOverwriteAction</key><string>upgrade</string>
</dict></array></plist>
EOF
/usr/bin/pkgbuild --root "$root" --component-plist "$work/components.plist" --scripts packaging/scripts --identifier io.github.awdlmanager.pkg --version 0.3.3 --install-location / --ownership recommended build/dist/AWDL-Manager-0.3.3-preview.pkg
/usr/bin/install -m 755 uninstall.sh "$work/uninstall/postinstall"
/usr/bin/pkgbuild --nopayload --scripts "$work/uninstall" --identifier io.github.awdlmanager.uninstall --version 0.3.3 build/dist/AWDL-Manager-Uninstall-0.3.3-preview.pkg
# Verify package structure without installing either package.
/usr/sbin/pkgutil --expand build/dist/AWDL-Manager-0.3.3-preview.pkg "$work/expanded"
/usr/sbin/pkgutil --expand build/dist/AWDL-Manager-Uninstall-0.3.3-preview.pkg "$work/expanded-uninstall"
(cd build/dist && /usr/bin/shasum -a 256 ./*.pkg > SHA256SUMS.txt)
printf 'Unsigned preview packages: %s/build/dist\n' "$PWD"
