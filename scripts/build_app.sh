#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "Building FilmTriangle (release)..."
swift build -c release

BUILD_DIR="$ROOT_DIR/.build/release"
APP_DIR="$ROOT_DIR/build/FilmTriangle.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
ICONSET_DIR="$ROOT_DIR/build/FilmTriangle.iconset"
ICON_PNG="$ROOT_DIR/build/icon.svg.png"

rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

cp "$BUILD_DIR/FilmTriangle" "$MACOS_DIR/FilmTriangle"
chmod +x "$MACOS_DIR/FilmTriangle"

# Copy SwiftPM resource bundle next to executable and into Resources
if [ -d "$BUILD_DIR/FilmTriangle_FilmTriangle.bundle" ]; then
    cp -R "$BUILD_DIR/FilmTriangle_FilmTriangle.bundle" "$APP_DIR/"
    cp -R "$BUILD_DIR/FilmTriangle_FilmTriangle.bundle" "$RESOURCES_DIR/"
fi

# Render the vector brand mark into the standard macOS icon sizes and package an .icns file.
mkdir -p "$ROOT_DIR/build" "$ICONSET_DIR"
qlmanage -t -s 1024 -o "$ROOT_DIR/build" "$ROOT_DIR/assets/icon.svg" >/dev/null
make_icon() {
    local icon_name="$1"
    local pixels="$2"
    sips -z "$pixels" "$pixels" "$ICON_PNG" --out "$ICONSET_DIR/$icon_name.png" >/dev/null
}
make_icon icon_16x16 16
make_icon icon_16x16@2x 32
make_icon icon_32x32 32
make_icon icon_32x32@2x 64
make_icon icon_128x128 128
make_icon icon_128x128@2x 256
make_icon icon_256x256 256
make_icon icon_256x256@2x 512
make_icon icon_512x512 512
make_icon icon_512x512@2x 1024
iconutil -c icns "$ICONSET_DIR" -o "$RESOURCES_DIR/FilmTriangle.icns"

cat > "$CONTENTS_DIR/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>FilmTriangle</string>
    <key>CFBundleIdentifier</key>
    <string>com.filmtriangle.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>FilmTriangle</string>
    <key>CFBundleDisplayName</key>
    <string>FilmTriangle</string>
    <key>CFBundleIconFile</key>
    <string>FilmTriangle</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>26.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
EOF

echo "Packaged: $APP_DIR"
