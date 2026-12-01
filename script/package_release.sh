#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="KeyCastr Liquid Glass"
DERIVED_DATA="$ROOT_DIR/build/ReleaseDerivedData"
APP_BUNDLE="$DERIVED_DATA/Build/Products/Release/$APP_NAME.app"
OUTPUT_DIR="$ROOT_DIR/dist"

# Build both architectures, including all bundled frameworks and plugins.
xcodebuild \
  -project "$ROOT_DIR/keycastr/KeyCastr.xcodeproj" \
  -scheme KeyCastr \
  -configuration Release \
  -derivedDataPath "$DERIVED_DATA" \
  -destination 'generic/platform=macOS' \
  ARCHS='arm64 x86_64' ONLY_ACTIVE_ARCH=NO \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  MACOSX_DEPLOYMENT_TARGET=12.0 build

# Ad hoc signing permits local execution; it is not Developer ID signing or notarization.
/usr/bin/codesign --force --deep --sign - "$APP_BUNDLE"
/usr/bin/codesign --verify --deep --strict "$APP_BUNDLE"
mkdir -p "$OUTPUT_DIR"
STAGING_DIR="$(mktemp -d "$OUTPUT_DIR/package.XXXXXX")"
trap 'rm -rf "$STAGING_DIR"' EXIT
/usr/bin/ditto "$APP_BUNDLE" "$STAGING_DIR/$APP_NAME.app"
cp "$ROOT_DIR/LICENSE.md" "$STAGING_DIR/LICENSE.md"
cp "$ROOT_DIR/README.md" "$STAGING_DIR/README.md"
cp "$ROOT_DIR/THIRD_PARTY_NOTICES.md" "$STAGING_DIR/THIRD_PARTY_NOTICES.md"
mkdir -p "$STAGING_DIR/Licenses"
cp "$ROOT_DIR/keycastr/Externals/ShortcutRecorder/LICENSE.txt" "$STAGING_DIR/Licenses/ShortcutRecorder.txt"
cp "$ROOT_DIR/keycastr/Externals/ShortcutRecorder/ATTRIBUTION.md" "$STAGING_DIR/Licenses/ShortcutRecorder-Attribution.md"
cp "$ROOT_DIR/keycastr/Externals/Sparkle/LICENSE" "$STAGING_DIR/Licenses/Sparkle.txt"
ARCHIVE="$OUTPUT_DIR/KeyCastr-Liquid-Glass-macOS-universal.zip"
/usr/bin/ditto -c -k --sequesterRsrc "$STAGING_DIR" "$ARCHIVE"
(cd "$OUTPUT_DIR" && /usr/bin/shasum -a 256 "$(basename "$ARCHIVE")" > SHA256SUMS.txt)
printf '\nRelease archive: %s\n' "$ARCHIVE"
