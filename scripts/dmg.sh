#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tag=${1:?Expected a version tag such as v1.0.0}
if [[ ! $tag =~ ^v?([0-9]+\.[0-9]+\.[0-9]+)(-[a-zA-Z0-9]+([.-][a-zA-Z0-9]+)*)?$ ]]; then
  echo "Expected v1.2.3, 1.2.3 or v1.2.3-beta.1" >&2
  exit 1
fi
version=${BASH_REMATCH[1]}
build=${GITHUB_RUN_NUMBER:-1}
make test
make build SWIFT_FLAGS="-O -target arm64-apple-macos26.0"
tmp=$(mktemp -d /private/tmp/HDMoneyDMG.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/image" dist
app="$tmp/image/HD・Money.app"
ditto --norsrc '.build/HD・Money.app' "$app"
plist="$app/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$build" "$plist"
plutil -replace CFBundleShortVersionString -string "$version" "$plist"
plutil -replace LSMinimumSystemVersion -string 26.0 "$plist"
plutil -lint "$plist"
lipo "$app/Contents/MacOS/HDMoney" -verify_arch arm64
codesign --force --sign - "$app"
codesign --verify --strict "$app"
ln -s /Applications "$tmp/image/Applications"
file="HD-Money-$tag-macOS-arm64.dmg"
hdiutil create -ov -volname 'HD・Money' -srcfolder "$tmp/image" -fs HFS+ -format UDZO "$tmp/$file"
hdiutil verify "$tmp/$file"
mv "$tmp/$file" dist/
cd dist
shasum -a 256 "$file" > "$file.sha256"
shasum -a 256 -c "$file.sha256"
