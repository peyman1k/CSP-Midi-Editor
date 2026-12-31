#!/usr/bin/env bash
# Builds an unsigned IPA. macOS: just run it. Linux: SDK=/path/iPhoneOS.sdk (needs clang + lld).
set -euo pipefail
cd "$(dirname "$0")/.."
SDK="${SDK:-$(xcrun --sdk iphoneos --show-sdk-path)}"
LD=""; [ "$(uname)" = Linux ] && LD="-fuse-ld=lld"
APP=build/Payload/PianoRoll.app
rm -rf build; mkdir -p "$APP"
clang -target arm64-apple-ios15.0 -isysroot "$SDK" -fobjc-arc -O2 $LD ios/main.m -o "$APP/PianoRoll" \
  -framework UIKit -framework WebKit -framework CoreMIDI -framework AVFoundation -framework Foundation -framework CoreFoundation
cp web/index.html ios/icons/*.png "$APP/"
python3 - "$APP/Info.plist" <<'PY'
import plistlib, sys
icons = lambda *n: {'CFBundlePrimaryIcon': {'CFBundleIconFiles': ['AppIcon' + x for x in n]}}
info = dict(CFBundleIdentifier='com.example.pianoroll', CFBundleExecutable='PianoRoll', CFBundleName='PianoRoll',
    CFBundleDisplayName='CSP Midi Editor', CFBundlePackageType='APPL', CFBundleShortVersionString='3.0',
    CFBundleVersion='10', CFBundleInfoDictionaryVersion='6.0', CFBundleSupportedPlatforms=['iPhoneOS'],
    MinimumOSVersion='15.0', LSRequiresIPhoneOS=True, UIDeviceFamily=[1, 2], UILaunchScreen={},
    UIRequiredDeviceCapabilities=['arm64'], CFBundleIcons=icons('60x60'),
    UISupportedInterfaceOrientations=['UIInterfaceOrientation' + o for o in ('Portrait', 'LandscapeLeft', 'LandscapeRight')])
info['CFBundleIcons~ipad'] = icons('60x60', '76x76', '83.5x83.5')
with open(sys.argv[1], 'wb') as f: plistlib.dump(info, f, fmt=plistlib.FMT_BINARY)
PY
(cd build && zip -qr CSPMidiEditor.ipa Payload)
echo "Built build/CSPMidiEditor.ipa"
