#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

pubspec_version="$(grep -E '^version:' pubspec.yaml | head -1 | awk '{print $2}')"
version="${pubspec_version%%+*}"

# Release deve ser universal (arm64 + x86_64): Apple Silicon, Mac Intel e
# Hackintosh AMD (Ryzen etc. usam a fatia x86_64 — não existe binário "amd64 macOS").
if flutter config --list 2>/dev/null | grep -q 'enable-macos-arm64-only: true'; then
  echo "Desabilitando enable-macos-arm64-only (precisa de x86_64 no release)." >&2
  flutter config --no-enable-macos-arm64-only
fi

flutter config --enable-macos-desktop
flutter pub get

# Release no Flutter usa destination generic/platform=macOS → fat binary,
# desde que macos-arm64-only esteja off e Release.xcconfig não exclua x86_64.
flutter build macos --release

app_path="build/macos/Build/Products/Release/Bing 4All.app"
binary="$app_path/Contents/MacOS/Bing 4All"
if [[ ! -d "$app_path" || ! -f "$binary" ]]; then
  # Fallback se PRODUCT_NAME antigo ainda estiver no projeto local.
  if [[ -d "build/macos/Build/Products/Release/bing_4all.app" ]]; then
    app_path="build/macos/Build/Products/Release/bing_4all.app"
    binary="$app_path/Contents/MacOS/bing_4all"
  else
    echo "Build não gerou $app_path" >&2
    exit 1
  fi
fi

archs="$(lipo -archs "$binary" 2>/dev/null || true)"
echo "Arquiteturas em $binary: ${archs:-desconhecido}"

if [[ "$archs" != *x86_64* ]]; then
  echo "ERRO: falta fatia x86_64 (necessário para Mac Intel e Hackintosh AMD)." >&2
  echo "Arquiteturas encontradas: $archs" >&2
  echo "Confira: flutter config --no-enable-macos-arm64-only" >&2
  echo "e macos/Runner/Configs/Release.xcconfig (ARCHS / EXCLUDED_ARCHS)." >&2
  exit 1
fi

if [[ "$archs" == *arm64* && "$archs" == *x86_64* ]]; then
  arch_label="universal"
elif [[ "$archs" == *x86_64* ]]; then
  arch_label="x86_64"
else
  arch_label="$(echo "$archs" | tr ' ' '-')"
fi

mkdir -p dist
zip_name="bing-4all-${version}-macos-${arch_label}.zip"
zip_path="dist/${zip_name}"
rm -f "$zip_path"
# Remove zips macOS antigos desta versão para não misturar arch no SHA256SUMS.
find dist -maxdepth 1 -type f -name "bing-4all-${version}-macos-*.zip" ! -name "$zip_name" -delete
ditto -c -k --keepParent "$app_path" "$zip_path"

(
  cd dist
  shasum -a 256 "$zip_name" > SHA256SUMS-macos
)

echo "Gerado:"
echo "  $zip_path  ($archs)"
echo "  dist/SHA256SUMS-macos"
