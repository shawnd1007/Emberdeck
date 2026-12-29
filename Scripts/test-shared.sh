#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
xcrun swiftc Shared/Media.swift Shared/Directory.swift Shared/QuickSetup.swift Shared/Transport.swift Shared/Usenet.swift Shared/NewsConnection.swift Tests/Smoke.swift -o "$tmp/check"
"$tmp/check" "$@"
