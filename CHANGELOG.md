# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Planned
- System tray (AppIndicator) on Linux

## [1.1.2] - 2026-11-29

### Changed
- macOS shows in the Dock again; closing the window quits the app (menu bar icon kept as shortcut)

## [1.1.1] - 2026-11-29

### Fixed
- macOS display name is now `Bing 4All` (was `bing_4all`)
- macOS app icon uses the brand asset (was Flutter default)

## [1.1.0] - 2026-11-29

### Added
- macOS app: wallpaper via `NSWorkspace`, menu bar status item, login item (`SMAppService` + LaunchAgent)
- Universal macOS package (`arm64` + `x86_64`) for Apple Silicon, Intel, and AMD Hackintosh
- GitHub Actions workflow `release-macos.yml` (analyze + test, then zip / GitHub Release)
- CI job de analyze/test/compile no runner macOS

## [1.0.0] - 2026-08-10

First stable Linux release.

### Added
- Linux desktop client (Flutter) for daily Bing wallpapers
- Primary Bing API + HPImageArchive fallback
- Local image cache with configurable size limit
- Apply wallpaper on GNOME and KDE (XFCE/nitrogen fallbacks)
- Compact UI with gallery, apply/download, and settings
- XDG autostart and automatic daily update while the app is running
- Packaging for `.deb`, `.rpm`, and portable `.tar.gz`
- GitHub Actions release workflow for `v*` tags

### Fixed
- App menu and taskbar icons on Cinnamon / Papirus (multi-size hicolor icons, icon cache, absolute `Icon=` path)
- Autostart `.desktop` icon name and `StartupWMClass` matching the GTK application id
- Analyzer infos that caused CI `flutter analyze` to fail

## [0.1.0] - 2026-08-09

Initial public scaffold and packaging pipeline (superseded by 1.0.0).

[Unreleased]: https://github.com/samirpegado/bing_4all/compare/v1.1.2...HEAD
[1.1.2]: https://github.com/samirpegado/bing_4all/releases/tag/v1.1.2
[1.1.1]: https://github.com/samirpegado/bing_4all/releases/tag/v1.1.1
[1.1.0]: https://github.com/samirpegado/bing_4all/releases/tag/v1.1.0
[1.0.0]: https://github.com/samirpegado/bing_4all/releases/tag/v1.0.0
[0.1.0]: https://github.com/samirpegado/bing_4all/releases/tag/v0.1.0
