#!/bin/sh
# Builds Timestamps.app for Apple silicon and Intel Macs into ./build and
# zips it as Timestamps-<version>-macos.zip, the name the in-app updater
# looks for in a release. Run on a Mac with Go and the Xcode command line
# tools.
set -eu
cd "$(dirname "$0")"

export CGO_ENABLED=1 MACOSX_DEPLOYMENT_TARGET=11.3
version=$(sed -n 's/^const Version = "\(.*\)"$/\1/p' internal/server/server.go)
app=build/Timestamps.app
zip=build/Timestamps-$version-macos.zip

rm -rf "$app" build/Timestamps-*-macos.zip
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
for arch in arm64 amd64; do
	GOARCH=$arch go build -trimpath -ldflags "-s -w" -o "build/timestamps-$arch" .
done
lipo -create -output "$app/Contents/MacOS/Timestamps" build/timestamps-arm64 build/timestamps-amd64
rm build/timestamps-arm64 build/timestamps-amd64

sed "s/__VERSION__/$version/g" assets/Info.plist > "$app/Contents/Info.plist"
cp assets/Timestamps.icns "$app/Contents/Resources/"
cp -R assets/zh-Hans.lproj "$app/Contents/Resources/"
plutil -lint "$app/Contents/Info.plist"

# Apple silicon runs only signed code. macOS ties the permissions it gives
# (Accessibility, Input Monitoring, Screen Recording) to the signature: an
# ad hoc one names this one build, so after an update they no longer apply
# though System Settings still shows them on. MAC_SIGN_IDENTITY names a
# certificate in the keychain (a Developer ID, or a self-signed code signing
# one, see docs/macos.md) whose permissions carry over to every build signed
# with it. Not notarized either way, so Gatekeeper asks before the first start.
identity=${MAC_SIGN_IDENTITY:--}
if [ "$identity" = - ]; then
	echo "warning: signing ad hoc; set MAC_SIGN_IDENTITY so permissions survive updates" >&2
fi
codesign --force --sign "$identity" "$app"
codesign --verify --verbose "$app"

ditto -c -k --keepParent "$app" "$zip"
echo "Built $app $version ($(lipo -archs "$app/Contents/MacOS/Timestamps")) and $zip"
