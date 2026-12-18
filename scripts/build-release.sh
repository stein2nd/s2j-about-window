#!/usr/bin/env bash
# Release で macOS Framework を build/DerivedData にビルドする。
# derivedDataPath をリポジトリ直下に固定 (S2J Cozy Brew の install-applications.sh --build-only と同型)。
#
# Usage:
#   ./scripts/build-release.sh
#   ./scripts/build-release.sh --clean
#
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PROJECT="s2j-about-window.xcodeproj"
SCHEME="S2JAboutWindow-macOS"
CONFIGURATION="Release"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/build/DerivedData}"
FRAMEWORK_NAME="S2JAboutWindow.framework"
PRODUCT_PATH="$DERIVED_DATA/Build/Products/$CONFIGURATION/$FRAMEWORK_NAME"
DO_CLEAN=false

usage() {
  sed -n '3,7p' "$0" | sed 's/^# \{0,1\}//'
  echo ""
  echo "環境変数: DERIVED_DATA (既定: リポジトリ直下 build/DerivedData)"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --clean)
      DO_CLEAN=true
      ;;
    -h | --help | help)
      usage
      exit 0
      ;;
    *)
      echo "不明な引数: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

if [[ -f "$ROOT/project.yml" ]] && command -v xcodegen &>/dev/null; then
  echo "== xcodegen generate =="
  xcodegen generate
elif [[ -f "$ROOT/project.yml" ]]; then
  echo "warn: xcodegen が見つかりません。既存の .xcodeproj を使います。" >&2
fi

if [[ "$DO_CLEAN" == true ]]; then
  echo "== clean (derivedDataPath: $DERIVED_DATA) =="
  rm -rf "$DERIVED_DATA"
fi

echo "== Release ビルド (scheme: $SCHEME, derivedDataPath: $DERIVED_DATA) =="
xcodebuild build \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -destination 'platform=macOS' \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO

if [[ -f "$ROOT/scripts/refresh-committed-xcodeproj.sh" ]]; then
  "$ROOT/scripts/refresh-committed-xcodeproj.sh"
fi

if [[ ! -d "$PRODUCT_PATH" ]]; then
  echo "エラー: Framework が見つかりません: $PRODUCT_PATH" >&2
  exit 1
fi

echo "OK: Release 成果物: $PRODUCT_PATH"