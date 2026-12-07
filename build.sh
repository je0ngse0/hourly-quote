#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
bundle="build/힘나는 한마디.app"
contents="$bundle/Contents"
mkdir -p "$contents/MacOS"

swiftc -swift-version 6 -O -warnings-as-errors -module-cache-path build/ModuleCache \
    -target "$(uname -m)-apple-macosx14.0" \
    -o "$contents/MacOS/HourlyQuote" QuoteCatalog.swift HourlyQuote.swift main.swift
cp Info.plist "$contents/Info.plist"
codesign --force --sign - "$bundle"
codesign --verify --strict "$bundle"
printf '%s\n' "$PWD/$bundle"
