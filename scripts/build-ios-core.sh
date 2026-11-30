#!/bin/bash
# Builds what the iOS app links, on a Mac with Xcode: the Go core as a
# framework for the iPhone (gomobile bind of the package the Android app uses,
# core/mobile) and hev-socks5-tunnel as a static library (app/ios/hev).
# Output in app/ios/Frameworks: ArmanCore.xcframework, libhev-socks5-tunnel.a.
# GitHub Actions (.github/workflows/ios.yml) runs it before Flutter.
set -euo pipefail
cd "$(dirname "$0")/.."
version="$(sed -n 's/^version:[[:space:]]*\([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p' app/pubspec.yaml)"
GOMOBILE_VERSION="${GOMOBILE_VERSION:-v0.0.0-20260908204917-8b95e45f8d3e}"
mkdir -p app/ios/Frameworks
# gomobile at the commit core/go.mod keeps (the Android build's).
go install "golang.org/x/mobile/cmd/gomobile@$GOMOBILE_VERSION" "golang.org/x/mobile/cmd/gobind@$GOMOBILE_VERSION"
export PATH="$PATH:$(go env GOPATH)/bin"
# The iPhone (arm64) only: the app runs on devices, not in a simulator.
(cd core && gomobile bind -target=ios -trimpath \
    -ldflags "-s -w -X github.com/armanlife/arman-vpn-client/core/internal/version.Current=$version" \
    -o ../app/ios/Frameworks/ArmanCore.xcframework ./mobile)
make -C app/ios/hev
echo "Built:"
find app/ios/Frameworks -maxdepth 3 | sort
header="$(find app/ios/Frameworks/ArmanCore.xcframework -name '*.objc.h' | head -1)"
echo "The core's Objective-C header: $header"
cat "$header"
