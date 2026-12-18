#!/usr/bin/env bash
# Build a portable AppImage for AppImage Downloader (staging in build/, output in dist/).
#
# Requires: meson, ninja, valac, linuxdeploy, linuxdeploy-plugin-gtk.sh, appimagetool
set -euo pipefail

# Run linuxdeploy/appimagetool without FUSE (CI runners and containers lack libfuse2).
export APPIMAGE_EXTRACT_AND_RUN=1

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
VERSION="$(grep "version:" "$ROOT/meson.build" | head -1 | sed "s/.*'\\([^']*\\)'.*/\\1/")"
DIST="$ROOT/dist"
BUILD_DIR="$ROOT/build"
MESON_BUILD="$BUILD_DIR/meson-appimage"
APPDIR="$BUILD_DIR/AppDir"
ARCH="$(uname -m)"
OUTPUT="$DIST/AppImageDownloader-${VERSION}-${ARCH}.AppImage"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required tool: $1" >&2
    exit 1
  }
}

need meson
need ninja
need valac
need linuxdeploy
need appimagetool
if ! command -v linuxdeploy-plugin-gtk.sh >/dev/null 2>&1; then
  echo "Missing linuxdeploy-plugin-gtk.sh (run scripts/install-appimage-tools.sh)" >&2
  exit 1
fi
export LINUXDEPLOY="$(command -v linuxdeploy)"

rm -rf "$MESON_BUILD" "$APPDIR" "$OUTPUT"
mkdir -p "$BUILD_DIR" "$DIST"

echo "==> Configure and install into AppDir"
meson setup "$MESON_BUILD" --prefix=/usr
meson compile -C "$MESON_BUILD"
DESTDIR="$APPDIR" meson install -C "$MESON_BUILD"

DESKTOP="$APPDIR/usr/share/applications/com.github.AppImageDownloader.desktop"
ICON="$APPDIR/usr/share/icons/hicolor/scalable/apps/com.github.AppImageDownloader.svg"

if [[ ! -f "$DESKTOP" ]]; then
  echo "Desktop file not found at $DESKTOP" >&2
  exit 1
fi

# linuxdeploy expects a bare command name in Exec=, not an absolute /usr/bin path.
sed -i 's|^Exec=/usr/bin/appimage-downloader|Exec=appimage-downloader|; s|^TryExec=/usr/bin/appimage-downloader|TryExec=appimage-downloader|' \
  "$DESKTOP"

echo "==> Bundle GTK and dependencies with linuxdeploy"
cd "$BUILD_DIR"
# Clear OWD so appimagetool writes to explicit LDAI_OUTPUT even inside an AppImage terminal (e.g. Cursor).
unset OWD
linuxdeploy \
  --appdir="$APPDIR" \
  --desktop-file="$DESKTOP" \
  --icon-file="$ICON" \
  --executable="$APPDIR/usr/bin/appimage-downloader" \
  --plugin gtk

# Remove forced GTK_THEME and GDK_BACKEND=x11 from linuxdeploy-plugin-gtk hook
# so Libadwaita keeps its native stylesheet and Wayland backend.
GTK_HOOK="$APPDIR/apprun-hooks/linuxdeploy-plugin-gtk.sh"
if [[ ! -f "$GTK_HOOK" ]]; then
  echo "Expected GTK AppRun hook not found at $GTK_HOOK" >&2
  exit 1
fi
sed -i '/^export GTK_THEME=/d; /^export GDK_BACKEND=/d' "$GTK_HOOK"
if grep -qE '^export (GTK_THEME|GDK_BACKEND)=' "$GTK_HOOK"; then
  echo "Failed to remove GTK_THEME/GDK_BACKEND from $GTK_HOOK" >&2
  exit 1
fi

echo "==> Pack AppImage"
LDAI_OUTPUT="$OUTPUT" linuxdeploy --appdir="$APPDIR" --output appimage
if [[ ! -f "$OUTPUT" ]]; then
  echo "linuxdeploy did not produce $OUTPUT" >&2
  exit 1
fi

chmod +x "$OUTPUT"
echo "==> Built $OUTPUT"
