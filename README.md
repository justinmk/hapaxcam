# HapaxCam

A tiny always-on-top camera window for macOS. Pins your webcam to the bottom-right corner so it stays visible while you use other apps.

## Requirements

- macOS 13+
- Xcode Command Line Tools (provides `swiftc` and `codesign`)

No other toolchains, package managers, or downloads.

## Build

```sh
./build.sh
```

Produces `HapaxCam.app` in the project directory. The script compiles `main.swift`, assembles a minimal `.app` bundle, and ad-hoc codesigns it so the camera (TCC) permission attaches to a stable identity across runs.

## Run

```sh
open HapaxCam.app
```

First launch triggers the macOS camera permission prompt. Grant it once.

## Controls

- **Drag** anywhere on the video to move the window
- **Click** the video → toggle a big red X, to mark a stretch of the screencast to cut later
- **Right-click** the video → Quit
- **Menu bar** 📷 icon → Quit

## Files

- `main.swift` — app source (AppKit + AVFoundation)
- `Info.plist` — bundle metadata, including `NSCameraUsageDescription` and `LSUIElement` (no Dock icon)
- `build.sh` — compile + bundle + sign

## License

Apache License 2.0 — see [LICENSE](LICENSE).

## Credits

Vibe-coded with Claude.
