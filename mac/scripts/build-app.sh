#!/bin/bash
# Compila Lippy.app en tu Mac. Uso: bash scripts/build-app.sh [--install]
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v swift >/dev/null 2>&1; then
  echo "Faltan las herramientas de desarrollo de Apple. Ejecuta: xcode-select --install"
  exit 1
fi

swift build -c release
BIN="$(swift build -c release --show-bin-path)/Lippy"
APP="build/Lippy.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Lippy"
cp Resources/Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - --identifier work.aleph0.lippy "$APP"
echo "Lippy.app creada en $(pwd)/$APP"

if [[ "${1:-}" == "--install" ]]; then
  rm -rf /Applications/Lippy.app
  cp -R "$APP" /Applications/
  open /Applications/Lippy.app
  echo "Instalada en /Applications. Busca 👄 en la barra de menús."
fi
