#!/bin/bash
DIR=$(dirname "$0")
cd "$DIR"

clear

set -euo pipefail

# ============================================================
# macOS Developer ID release
# Signs -> verifies -> notarizes -> staples -> creates ZIP
# ============================================================

# ---------- CONFIGURATION ----------

if [ -f "$HOME/GitHub/notarization.sh" ]; then
    source "$HOME/GitHub/notarization.sh"
else
    source ./notarization.sh
fi


APP_PATH=$(find ./build -maxdepth 1 -name "*.app" -type d -print -quit)
APP_NAME=$(basename "$APP_PATH" .app)
APP="build/$APP_NAME.app"

IDENTITY="Developer ID Application: $DEVELOPER_NAME ($TEAM_ID)"

NOTARY_PROFILE="Apple-Notary"

# Output directory
DIST="dist"

# ---------- CHECKS ----------

if [ ! -d "$APP" ]; then
    echo "ERROR: App not found:"
    echo "       $APP"
    exit 1
fi

echo
echo "========================================"
echo " $APP_NAME Release"
echo "========================================"
echo
echo "App:      $APP"
echo "Identity: $IDENTITY"
echo

# Make sure the signing identity exists
if ! security find-identity -v -p codesigning | grep -Fq "$IDENTITY"; then
    echo "ERROR: Developer ID signing identity not found:"
    echo "$IDENTITY"
    exit 1
fi

# Clean distribution directory
rm -rf "$DIST"
mkdir -p "$DIST"

# ---------- SIGN MAIN APPLICATION ----------

echo
echo "Signing $APP_NAME.app..."

codesign \
    --force \
    --options runtime \
    --timestamp \
    --sign "$IDENTITY" \
    "$APP"

# ---------- VERIFY APP ----------

echo
echo "Verifying $APP_NAME.app..."

codesign \
    --verify \
    --deep \
    --strict \
    --verbose=2 \
    "$APP"

# ---------- DISPLAY SIGNATURE ----------

echo
echo "Signature information:"
echo

codesign \
    --display \
    --verbose=4 \
    "$APP"

# ---------- CREATE ZIP FOR NOTARIZATION ----------

ZIP="$DIST/$APP_NAME-notarize.zip"

echo
echo "Creating notarization ZIP..."

ditto \
    -c \
    -k \
    --keepParent \
    "$APP" \
    "$ZIP"

# ---------- NOTARIZE ----------

echo
echo "Submitting to Apple notarization service..."
echo "(This may take a few minutes.)"
echo

xcrun notarytool submit \
    "$ZIP" \
    --keychain-profile "$NOTARY_PROFILE" \
    --wait

# ---------- STAPLE ----------

echo
echo "Stapling notarization ticket to $APP_NAME.app..."

xcrun stapler staple \
    "$APP"

# ---------- VERIFY STAPLE ----------

echo
echo "Verifying notarization ticket..."

xcrun stapler validate \
    "$APP"

# ---------- GATEKEEPER CHECK ----------

echo
echo "Checking Gatekeeper assessment..."

spctl \
    --assess \
    --type execute \
    --verbose=4 \
    "$APP"

# ---------- CREATE FINAL DISTRIBUTION ZIP ----------

FINAL="$DIST/$APP_NAME.zip"

echo
echo "Creating final distribution ZIP..."

rm -f "$FINAL"

ditto \
    -c \
    -k \
    --keepParent \
    "$APP" \
    "$FINAL"

# ---------- FINAL SHA-256 ----------

echo
echo "SHA-256:"
shasum -a 256 "$FINAL"


# --------- RENAME ----------

VERSION=$(/usr/libexec/PlistBuddy \
    -c "Print :CFBundleShortVersionString" \
    "$APP_PATH/Contents/Info.plist")
    
BUNDLE_ID=$(/usr/libexec/PlistBuddy \
    -c "Print :CFBundleIdentifier" \
    "${APP_PATH}/Contents/Info.plist")

DATE=$(date +%Y%m%d)

SOURCE="dist/${APP_NAME}.zip"
DESTINATION="dist/${BUNDLE_ID}.zip"

rm -f "$DESTINATION"
mv "$SOURCE" "$DESTINATION"

# ---------- DONE ----------

echo
echo "========================================"
echo " $APP_NAME $VERSION notarization complete"
echo "========================================"
echo
echo "Final distribution:"
echo "  $FINAL"
echo
echo "The app has been:"
echo "  ✓ Developer ID signed"
echo "  ✓ Hardened Runtime enabled"
echo "  ✓ Notarized by Apple"
echo "  ✓ Ticket stapled"
echo "  ✓ Gatekeeper checked"
echo
