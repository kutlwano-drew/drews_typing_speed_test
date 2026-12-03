#!/usr/bin/env bash

set -euo pipefail

APP_NAME="drews_typing_speed_test"
DISPLAY_NAME="Drew's Typing Speed Test"

VERSION="${APP_VERSION:-1.0.0}"
RELEASE_TAG="${RELEASE_TAG:-v1.0.0}"

BUILD_DIR="build/linux/x64/release/bundle"
DIST_DIR="dist/linux"

export APPIMAGE_EXTRACT_AND_RUN=1

echo "=========================================="
echo "Drew's Typing Speed Test Linux Packaging"
echo "=========================================="

echo ""
echo "Build directory:"
echo "  $BUILD_DIR"

echo ""
echo "Distribution directory:"
echo "  $DIST_DIR"

# ---------------------------------------------------------
# Verify Flutter bundle
# ---------------------------------------------------------

if [ ! -d "$BUILD_DIR" ]; then
  echo "ERROR: Linux Flutter build directory not found:"
  echo "$BUILD_DIR"
  exit 1
fi

if [ ! -f "$BUILD_DIR/$APP_NAME" ]; then
  echo "ERROR: Linux executable not found:"
  echo "$BUILD_DIR/$APP_NAME"
  exit 1
fi

# ---------------------------------------------------------
# Clean packaging directories only
# ---------------------------------------------------------

rm -rf "$DIST_DIR"
rm -rf build/packaging

mkdir -p "$DIST_DIR"
mkdir -p build/packaging

# ---------------------------------------------------------
# 1. TAR.GZ
# ---------------------------------------------------------

echo ""
echo "=========================================="
echo "1. Building TAR.GZ"
echo "=========================================="

tar -czf \
  "$DIST_DIR/${APP_NAME}-${RELEASE_TAG}-linux-x64.tar.gz" \
  -C "$BUILD_DIR" .

echo "Created:"
echo "  $DIST_DIR/${APP_NAME}-${RELEASE_TAG}-linux-x64.tar.gz"

# ---------------------------------------------------------
# 2. DEB
# ---------------------------------------------------------

echo ""
echo "=========================================="
echo "2. Building DEB"
echo "=========================================="

DEB_ROOT="build/packaging/deb"

rm -rf "$DEB_ROOT"

mkdir -p \
  "$DEB_ROOT/usr/lib/$APP_NAME" \
  "$DEB_ROOT/usr/share/applications" \
  "$DEB_ROOT/usr/share/icons/hicolor/256x256/apps"

# Copy the complete Flutter bundle.
cp -a "$BUILD_DIR"/. "$DEB_ROOT/usr/lib/$APP_NAME/"

# Create the desktop launcher.
cat > "$DEB_ROOT/usr/share/applications/$APP_NAME.desktop" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$DISPLAY_NAME
Comment=A desktop typing speed test application built with Flutter.
Exec=/usr/lib/$APP_NAME/$APP_NAME
Icon=$APP_NAME
Terminal=false
Categories=Utility;Education;
StartupWMClass=$APP_NAME
EOF

chmod 644 "$DEB_ROOT/usr/share/applications/$APP_NAME.desktop"

# Install the application icon.
if [ -f "assets/logolinux.png" ]; then
  cp "assets/logolinux.png" \
    "$DEB_ROOT/usr/share/icons/hicolor/256x256/apps/$APP_NAME.png"
elif [ -f "assets/logo.png" ]; then
  cp "assets/logo.png" \
    "$DEB_ROOT/usr/share/icons/hicolor/256x256/apps/$APP_NAME.png"
else
  echo "WARNING: No Linux application icon found."
fi

# Build the DEB from the prepared filesystem tree.
fpm \
  -s dir \
  -t deb \
  -p "$DIST_DIR/${APP_NAME}_${VERSION}_amd64.deb" \
  -n "$APP_NAME" \
  -v "$VERSION" \
  --architecture amd64 \
  --description "Drew's Typing Speed Test desktop application built with Flutter." \
  -C "$DEB_ROOT" \
  .

echo "Created:"
echo "  $DIST_DIR/${APP_NAME}_${VERSION}_amd64.deb"

# ---------------------------------------------------------
# 3. RPM
# ---------------------------------------------------------

echo ""
echo "=========================================="
echo "3. Building RPM"
echo "=========================================="

fpm \
  -s dir \
  -t rpm \
  -p "$DIST_DIR/${APP_NAME}-${VERSION}-1.x86_64.rpm" \
  -n "$APP_NAME" \
  -v "$VERSION" \
  --architecture x86_64 \
  --description "Drew's Typing Speed Test desktop application built with Flutter." \
  -d "gtk3" \
  -d "libblkid" \
  -d "xz-libs" \
  --prefix "/usr/lib/$APP_NAME" \
  -C "$BUILD_DIR" .

echo "Created:"
echo "  $DIST_DIR/${APP_NAME}-${VERSION}-1.x86_64.rpm"

# ---------------------------------------------------------
# 4. APPIMAGE
# ---------------------------------------------------------

echo ""
echo "=========================================="
echo "4. Building AppImage"
echo "=========================================="

APPIMAGETOOL="$PWD/appimagetool"

if [ ! -f "$APPIMAGETOOL" ]; then
  wget -q \
    "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage" \
    -O "$APPIMAGETOOL"
fi

if [ ! -s "$APPIMAGETOOL" ]; then
  echo "ERROR: Failed to download appimagetool."
  exit 1
fi

chmod +x "$APPIMAGETOOL"

APP_DIR="build/packaging/AppDir"

rm -rf "$APP_DIR"

mkdir -p "$APP_DIR/usr/bin"

cp -a "$BUILD_DIR"/. "$APP_DIR/usr/bin/"

cat > "$APP_DIR/$APP_NAME.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$DISPLAY_NAME
Exec=$APP_NAME
Icon=$APP_NAME
Categories=Utility;Education;
Terminal=false
StartupWMClass=$APP_NAME
EOF

chmod 644 "$APP_DIR/$APP_NAME.desktop"

if [ -f "assets/logolinux.png" ]; then
  cp "assets/logolinux.png" "$APP_DIR/$APP_NAME.png"
elif [ -f "assets/logo.png" ]; then
  cp "assets/logo.png" "$APP_DIR/$APP_NAME.png"
else
  echo "WARNING: No Linux application icon found."
  touch "$APP_DIR/$APP_NAME.png"
fi

chmod 644 "$APP_DIR/$APP_NAME.png"

cat > "$APP_DIR/AppRun" <<EOF
#!/bin/sh

HERE="\$(dirname "\$(readlink -f "\$0")")"

export PATH="\$HERE/usr/bin:\$PATH"

if [ -n "\${LD_LIBRARY_PATH:-}" ]; then
  export LD_LIBRARY_PATH="\$HERE/usr/bin:\$HERE/usr/bin/lib:\$LD_LIBRARY_PATH"
else
  export LD_LIBRARY_PATH="\$HERE/usr/bin:\$HERE/usr/bin/lib"
fi

exec "\$HERE/usr/bin/$APP_NAME" "\$@"
EOF

chmod 755 "$APP_DIR/AppRun"

ARCH=x86_64 \
  "$APPIMAGETOOL" \
  --no-appstream \
  "$APP_DIR" \
  "$DIST_DIR/${APP_NAME}-${RELEASE_TAG}-x86_64.AppImage"

echo "Created:"
echo "  $DIST_DIR/${APP_NAME}-${RELEASE_TAG}-x86_64.AppImage"

# ---------------------------------------------------------
# 5. SNAP
# ---------------------------------------------------------

echo ""
echo "=========================================="
echo "5. Snap"
echo "=========================================="

echo ""
echo "Snap is packaged separately by GitHub Actions"
echo "using snap/snapcraft.yaml."
echo ""
echo "The Snapcraft configuration consumes:"
echo "  $BUILD_DIR"
echo ""
echo "It does NOT rebuild Flutter."

# ---------------------------------------------------------
# Final verification
# ---------------------------------------------------------

echo ""
echo "=========================================="
echo "Linux packaging complete"
echo "=========================================="

echo ""
echo "Artifacts:"

find "$DIST_DIR" \
  -maxdepth 1 \
  -type f \
  -printf "  %f (%s bytes)\n"

echo ""
echo "Done."