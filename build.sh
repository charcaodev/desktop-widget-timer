#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
configuration="${1:-release}"
swift build --configuration "$configuration" --product CatTimer
bin="$(swift build --configuration "$configuration" --show-bin-path)"

app='dist/Cat Timer.app'
contents="$app/Contents"
icons='.build/CatTimer.iconset'
mkdir -p "$contents/MacOS" "$contents/Resources" "$icons"
swiftc Sources/CatTimer/AnimalArt.swift Sources/CatTimer/AnimalFaces.swift Scripts/MakeIcon.swift -o .build/MakeIcon
.build/MakeIcon "$icons"
iconutil --convert icns --output "$contents/Resources/CatTimer.icns" "$icons"
cp Resources/Info.plist "$contents/"
install -m 755 "$bin/CatTimer" "$contents/MacOS/CatTimer"
# File Provider may add Finder metadata to bundles in Documents between builds.
xattr -d com.apple.FinderInfo "$app" 2>/dev/null || true
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo "Built $PWD/$app"
