#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$PROJECT_ROOT"

APK_OUTPUT="build/app/outputs/flutter-apk/app-release.apk"
AAB_OUTPUT="build/app/outputs/bundle/release/app-release.aab"

log() {
  echo ""
  echo "==> $1"
}

fail() {
  echo ""
  echo "ERROR: $1" >&2
  exit 1
}

command -v flutter >/dev/null 2>&1 || fail "Flutter is not installed or not in PATH."

log "Installing dependencies"
flutter pub get

log "Running tests"
flutter test || fail "Tests failed. APK/AAB build skipped."

log "Running static analysis"
flutter analyze || fail "Analysis failed. APK/AAB build skipped."

log "Building release APK"
flutter build apk --release

log "Building release AAB"
flutter build appbundle --release

[[ -f "$APK_OUTPUT" ]] || fail "APK was not generated at $APK_OUTPUT"
[[ -f "$AAB_OUTPUT" ]] || fail "AAB was not generated at $AAB_OUTPUT"

echo ""
echo "All checks passed and release artifacts are ready:"
echo "  APK: $PROJECT_ROOT/$APK_OUTPUT"
echo "  AAB: $PROJECT_ROOT/$AAB_OUTPUT"
