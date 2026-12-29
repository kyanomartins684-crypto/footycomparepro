#!/bin/bash
set -eu
DD=/tmp/footycompare-dd
cd "$(dirname "$0")/.."
rm -rf "$DD/Build/Intermediates.noindex/FootyComparePro.build/Debug/FootyComparePro.build/assetcatalog_output"
rm -rf "$DD/Build/Intermediates.noindex/FootyComparePro.build/Debug/FootyComparePro.build/GeneratedAssetSymbols*"
rm -rf "$DD/Build/Products/Debug/FootyComparePro.app/Contents/Resources/AppIcon.icns"
rm -rf "$DD/Build/Products/Debug/FootyComparePro.app/Contents/Resources/Assets.car"
xcodebuild -project FootyComparePro.xcodeproj -scheme FootyComparePro -configuration Debug -destination 'platform=macOS' -derivedDataPath "$DD" CODE_SIGNING_ALLOWED=NO CODE_SIGN_IDENTITY="" build > /tmp/footycompare-icon-fresh.log 2>&1
echo "BUILD_EXIT:$?" >> /tmp/footycompare-icon-fresh.log
echo "--- tail ---"
tail -n 8 /tmp/footycompare-icon-fresh.log
echo "--- icon file ---"
ls -l "$DD/Build/Products/Debug/FootyComparePro.app/Contents/Resources/AppIcon.icns" 2>/dev/null || echo "no AppIcon.icns"
