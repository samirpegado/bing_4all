# Bing 4All

Cliente desktop **Linux e macOS** (não oficial) para wallpapers diários do Bing.

Consulta as imagens do dia, mostra créditos e permite aplicar como papel de parede — sem anúncios, sem telemetria e sem conta.

> Não afiliado à Microsoft. Imagens e marcas do Bing pertencem aos respectivos proprietários.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Linux-FCC624?logo=linux&logoColor=black)
![Platform](https://img.shields.io/badge/platform-macOS-000000?logo=apple&logoColor=white)
![License](https://img.shields.io/badge/license-GPL--3.0--or-later-blue)

## Recursos

- Endpoint principal do Bing + fallback automático
- Galeria das imagens recentes com pré-visualização
- Aplicar / baixar (cache local)
- Linux: GNOME e KDE (fallbacks XFCE / nitrogen)
- macOS: papel de parede nativo, ícone no Dock e atalho na barra de menus
- Atualização automática diária e inicialização com o sistema
- Configurações de mercado, tema, cache e monitores

## Instalação

Baixe os pacotes na [página de Releases](https://github.com/samirpegado/bing_4all/releases).

### Debian / Ubuntu / Mint

```bash
sudo apt install ./bing-4all_*_amd64.deb
```

### Fedora

```bash
sudo dnf install ./bing-4all-*-x86_64.rpm
```

### Tarball (qualquer distro)

```bash
tar -xzf bing-4all-*-linux-x64.tar.gz
cd bing-4all-*-linux-x64
./bing_4all
# ou: ./install.sh   # instala em ~/.local
```

### macOS

O release é **universal** (`arm64` + `x86_64`): Apple Silicon, Mac Intel e Hackintosh AMD (Ryzen usa a fatia x86_64).

```bash
unzip bing-4all-*-macos-universal.zip
# mova "Bing 4All.app" para /Applications
xattr -dr com.apple.quarantine "/Applications/Bing 4All.app"   # se o Gatekeeper bloquear
open "/Applications/Bing 4All.app"
```

O app aparece no **Dock**. Há também um ícone na barra de menus (atalho). Fechar a janela encerra o app.

Na primeira abertura (assinatura ad-hoc), use **clique direito → Abrir**.

## Desenvolvimento

### Pré-requisitos

- [Flutter](https://docs.flutter.dev/get-started/install) (channel stable)
- Linux: GTK 3 — `sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev`
- macOS: Xcode com Command Line Tools

```bash
flutter pub get
flutter run -d linux    # ou: flutter run -d macos
```

### Testes e análise

```bash
flutter analyze
flutter test
```

### Empacotar localmente

```bash
./scripts/build_linux_packages.sh
./scripts/build_macos_package.sh
```

Linux: detalhes em [`linux/packaging/README.md`](linux/packaging/README.md).  
macOS: detalhes em [`macos/packaging/README.md`](macos/packaging/README.md).

### Publicar release

```bash
# atualize version em pubspec.yaml, commit, então:
git tag -a v1.1.0 -m "Bing 4All 1.1.0"
git push origin v1.1.0
```

- [`.github/workflows/release-linux.yml`](.github/workflows/release-linux.yml) publica `.deb` / `.rpm` / `.tar.gz`
- [`.github/workflows/release-macos.yml`](.github/workflows/release-macos.yml) roda analyze + test e **só então** publica o zip macOS

## Arquitetura

```text
lib/
├── app/           # MaterialApp, theme, Riverpod providers
├── core/          # HTTP seguro, storage, logging, erros
├── features/
│   ├── wallpapers/
│   ├── settings/
│   └── tray/
└── platform/      # adapters Linux e macOS (wallpaper, startup, monitors)
```

Spec completa: [`docs/SPEC.md`](docs/SPEC.md).

## Privacidade e segurança

- Apenas HTTPS e hosts permitidos
- Dados só no computador do usuário
- Sem telemetria por padrão

Ver [`PRIVACY.md`](PRIVACY.md) e [`SECURITY.md`](SECURITY.md).

## Contribuindo

Veja [`CONTRIBUTING.md`](CONTRIBUTING.md) e o [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).

## Licença

Código sob [GPL-3.0-or-later](LICENSE).

Wallpapers, fotografias e marcas Bing/Microsoft **não** são cobertos por esta licença.
