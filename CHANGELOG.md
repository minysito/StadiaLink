# Changelog

## 1.0.4

- Detect the Windows display language on first launch, with English as the fallback. Added Simplified Chinese, contributed by Kanadeforever (#6).
- Added a language picker to the installer, updater and uninstaller. An explicit choice carries over to StadiaLink after successful installation or update.
- Moved the language selector to the top of Settings and added an offline export of the Stadia controller preset for OBS Input Overlay by steb-git (CC0 1.0).

## 1.0.3

- Fixed Bluetooth rumble on Windows 11 24H2 (build 26100) by probing its GATT device interface IID, with fallback to the existing interface (#3).
- Added a Windows build workflow that compiles the driver and installers, runs tests and saves build artifacts. Install the full Setup package to apply the driver fix; the app-only updater cannot replace the driver.

## 1.0.2

- Improved vibration gain, live adjustments and full-range tests.
- Added slider track clicks, update notifications and an app-only updater.

## 1.0.1

- Fixed incomplete translations in English, French and German.

## 1.0.0

- Initial release.
