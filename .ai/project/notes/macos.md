# macOS (v2)

Integração nativa via Method Channel `bing_4all/macos` (`macos/Runner/MacosBridge.swift`):

- Wallpaper: `NSWorkspace.setDesktopImageURL`
- Monitores: `NSScreen.screens`
- Login: `SMAppService` (macOS 13+) com fallback LaunchAgent
- Dock visível (sem `LSUIElement`); `NSStatusItem` como atalho; fechar a janela encerra o app

Sandbox desabilitado na distribuição GitHub (assinatura ad-hoc) para wallpaper e login item funcionarem fora da App Store.

Release: `.github/workflows/release-macos.yml` só empacota depois de `flutter analyze` e `flutter test`. O zip é **universal** (`arm64` + `x86_64`); o script falha sem a fatia `x86_64` (Mac Intel e Hackintosh AMD / Ryzen).
