#!/bin/sh
# Builds "Blood File Manager.app" for Apple silicon and Intel Macs, macOS 14.4 and newer.
# usage: scripts/build-mac.sh [output folder]      (default: dist)
# BLOOD_REPO is a copy of github.com/anomalyco/blood (default: ~/blood).
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
blood_repo=${BLOOD_REPO:-$HOME/blood}
out=${1:-$here/dist}
export MACOSX_DEPLOYMENT_TARGET=14.4   # the oldest macOS that Blood's runtime supports
export PATH="$HOME/.blood/bin:$PATH"

mkdir -p "$out"; out=$(cd "$out" && pwd)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
mkdir -p "$blood_repo/apps/fileman"
cp "$here"/fileman/*.blood "$blood_repo/apps/fileman/"

cd "$blood_repo"
blood build --release --target aarch64-apple-darwin fileman.main -o "$work/arm64" & arm=$!
blood build --release --target x86_64-apple-darwin fileman.main -o "$work/x86_64" & intel=$!
wait $arm; wait $intel

app="$work/Blood File Manager.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
lipo -create "$work/arm64" "$work/x86_64" -output "$app/Contents/MacOS/blood-file-manager"
cp "$here/assets/AppIcon.icns" "$app/Contents/Resources/"
cp -R "$here/assets/fonts" "$app/Contents/Resources/fonts"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>ATSApplicationFontsPath</key><string>fonts</string>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleExecutable</key><string>blood-file-manager</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleIdentifier</key><string>io.github.phcodesage.blood-file-manager</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>Blood File Manager</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.3.0</string>
  <key>CFBundleVersion</key><string>3</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.utilities</string>
  <key>LSMinimumSystemVersion</key><string>$MACOSX_DEPLOYMENT_TARGET</string>
  <key>NSAppleEventsUsageDescription</key><string>Used to move items to the Trash through Finder, so Put Back works.</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
plutil -lint -s "$app/Contents/Info.plist"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
rm -rf "$out/Blood File Manager.app"
mv "$app" "$out/"
echo "built: $out/Blood File Manager.app"
