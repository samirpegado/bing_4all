# Empacotamento macOS e GitHub Releases

## Artefato gerado

```bash
./scripts/build_macos_package.sh
```

Em `dist/`:

| Arquivo | Uso |
|---------|-----|
| `bing-4all-<ver>-macos-universal.zip` | Fat binary `arm64` + `x86_64` (macOS 12+) |
| `SHA256SUMS-macos` | Checksum SHA-256 |

O script **exige** a fatia `x86_64` no executável (Intel e Hackintosh AMD). Sem ela, o build falha.

### Quem roda o quê

| Hardware | Fatia usada |
|----------|-------------|
| Apple Silicon (M1/M2/…) | `arm64` |
| Mac Intel | `x86_64` |
| Hackintosh AMD (ex. Ryzen 5600X) | `x86_64` (mesmo código dos Macs Intel) |

Não existe binário “AMD macOS” separado: no Hackintosh o sistema é x86_64.

O zip é assinado de forma ad-hoc (identidade `-`). O Gatekeeper pode exigir **clique direito → Abrir** na primeira vez.

## Release no GitHub

O workflow [`.github/workflows/release-macos.yml`](../../.github/workflows/release-macos.yml):

1. Roda `flutter analyze` e `flutter test`
2. Gera o zip universal e valida `lipo` (`x86_64` obrigatório)
3. Publica na GitHub Release da tag `v*` (anexa à mesma release Linux, se ela já existir)

```bash
git tag -a v1.1.0 -m "Bing 4All 1.1.0"
git push origin v1.1.0
```

### Manual (sem publicar)

No GitHub: Actions → **Release macOS** → *Run workflow* com `skip_publish`.

Ou localmente (com Xcode):

```bash
./scripts/build_macos_package.sh
lipo -archs "build/macos/Build/Products/Release/Bing 4All.app/Contents/MacOS/Bing 4All"
# esperado: x86_64 arm64
```

## Instalação

```bash
unzip bing-4all-*-macos-universal.zip
# arraste "Bing 4All.app" para /Applications
xattr -dr com.apple.quarantine "/Applications/Bing 4All.app"   # se o Gatekeeper bloquear
open "/Applications/Bing 4All.app"
```

O app vive na barra de menus. Clique no ícone para mostrar ou ocultar o painel; clique com o botão direito para sair.
