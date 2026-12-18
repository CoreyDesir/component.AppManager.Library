#!/usr/bin/env bash
# Create appimage-downloader-VERSION.tar.gz for RPM and other distros.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="$(grep "version:" "$ROOT/meson.build" | head -1 | sed "s/.*'\\([^']*\\)'.*/\\1/")"
NAME="appimage-downloader-${VERSION}"
STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT

mkdir -p "$STAGING/$NAME"
tar -C "$ROOT" \
  --exclude=.git \
  --exclude=build \
  --exclude=dist \
  --exclude='*.AppImage' \
  -cf - . | tar -C "$STAGING/$NAME" -xf -

mkdir -p "$ROOT/dist"
tar -C "$STAGING" -czf "$ROOT/dist/${NAME}.tar.gz" "$NAME"
echo "Created $ROOT/dist/${NAME}.tar.gz"
