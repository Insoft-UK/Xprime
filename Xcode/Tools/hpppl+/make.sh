#!/bin/bash
DIR=$(dirname "$0")
cd "$DIR"
export ARCH=$(arch)
clear

./version_code.sh
echo "Version successfully updated."
read -n 1 -s -r -p "Press any key to continue..."
echo

export PROJECT_NAME=$(basename $(PWD))

# Ask the user a question
result=$(osascript -e 'display dialog "Do you want build a macOS universal binary?" buttons {"Yes", "No"} default button "Yes"')

# Process the result
if [[ "$result" == *"Yes"* ]]; then
    ARCH=universal
    make -j$(sysctl -n hw.ncpu)
else
    make -j$(sysctl -n hw.ncpu) native
fi

# Ask the user a question
result=$(osascript -e 'display dialog "Do you want build a Windows x86_64 binary?" buttons {"Yes", "No"} default button "No"')
if [[ "$result" == *"Yes"* ]]; then
    make -j$(sysctl -n hw.ncpu) win_x86_64
fi

# Ask the user a question
result=$(osascript -e 'display dialog "Do you want build a Linux x86_64 binary?" buttons {"Yes", "No"} default button "No"')
if [[ "$result" == *"Yes"* ]]; then
    make -j$(sysctl -n hw.ncpu) linux_x86_64
fi


# Process the result
source ~/GitHub/notarization.sh

find build -type f -exec xattr -c {} \;
find build -type f -exec codesign --remove-signature {} \;
find build -type f -exec codesign --sign "Developer ID Application: $YOUR_NAME ($TEAM_ID)" --options runtime --timestamp {} \;
codesign --verify --verbose build/$PROJECT_NAME

# Ask the user a question
result=$(osascript -e 'display dialog "Do you want create the package installer?" buttons {"Yes", "No"} default button "No"')

# Process the result
if [[ "$result" == *"Yes"* ]]; then
    cp build/$PROJECT_NAME installer/package-root/usr/local/bin/
    cd installer
    ./pkgbuild.sh
    cd ../
    zip -j $PROJECT_NAME-$ARCH.zip $PROJECT_NAME-$ARCH.pkg
fi


echo "📦 Project name: $PROJECT_NAME build."
read -p "Press Enter to exit!"

# Close the Terminal window
osascript -e 'tell application "Terminal" to close window 1' & exit
