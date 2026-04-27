#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

APP="HapaxCam.app"
BIN="hapaxcam"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
mkdir -p "$APP/Contents/Resources"

swiftc -O main.swift -o "$APP/Contents/MacOS/$BIN"
cp Info.plist "$APP/Contents/Info.plist"

# Ad-hoc codesign so TCC (camera permission) attaches to a stable identity.
codesign --force --deep --sign - "$APP"

echo "Built $APP"
echo "Run with: open $APP"
