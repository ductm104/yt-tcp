#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
VERSION="$(sed -n 's/.*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$ROOT_DIR/manifest.json" | head -n 1)"

if [[ -z "$VERSION" ]]; then
  echo "Failed to read version from manifest.json" >&2
  exit 1
fi

mkdir -p "$DIST_DIR"

ZIP_PATH="$DIST_DIR/yt-tcp-v$VERSION.zip"

rm -f "$ZIP_PATH"

cd "$ROOT_DIR"

zip -r "$ZIP_PATH" \
  manifest.json \
  background.js \
  content.js \
  page-bridge.js \
  popup.html \
  popup.css \
  popup.js

echo "Created $ZIP_PATH"
