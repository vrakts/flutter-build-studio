#!/bin/bash
# The same as package_release.ps1, for Linux (.tar.gz) and macOS (.zip).
set -euo pipefail
cd "$(dirname "$0")/.."
tag="${1:-}"
version=$(sed -nE 's/^version: *([^+ ]+).*/\1/p' pubspec.yaml)
if [ -n "$tag" ] && [ "$tag" != "v$version" ]; then
  echo "The tag is $tag but pubspec.yaml says $version" >&2
  exit 1
fi
out=dist/release
rm -rf "$out"
notices=(LICENSE THIRD_PARTY_LICENSES.md docs/PLATFORMS.md)
if [ "$(uname)" = Darwin ]; then
  app="build/macos/Build/Products/Release/Flutter Build Studio.app"
  archs=$(lipo -archs "$app/Contents/MacOS/Flutter Build Studio")
  case "$archs" in *x86_64*arm64* | *arm64*x86_64*) arch=universal ;; *) arch="$archs" ;; esac
  codesign --verify --deep --strict "$app"
  name="FlutterBuildStudio-$version-macos-$arch"
  mkdir -p "$out/$name"
  ditto "$app" "$out/$name/Flutter Build Studio.app"
  cp "${notices[@]}" "$out/$name"
  # ditto keeps the links and the signature inside the .app.
  ditto -c -k --keepParent "$out/$name" "$out/$name.zip"
else
  name="FlutterBuildStudio-$version-linux-x64"
  mkdir -p "$out/$name"
  cp -a build/linux/x64/release/bundle/. "$out/$name"
  cp "${notices[@]}" "$out/$name"
  tar -C "$out" -czf "$out/$name.tar.gz" "$name"
fi
rm -rf "${out:?}/$name"
ls -l "$out"
