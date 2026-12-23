#!/bin/bash
# Local debug exports only. Run on macOS from a checkout with Godot templates.
set -euo pipefail
cd "$(dirname "$0")"
engine="${GODOT:-$PWD/.tools/Godot.app/Contents/MacOS/Godot}"
export JAVA_HOME="${JAVA_HOME:-$PWD/.tools/jdk/Contents/Home}"
export ANDROID_HOME="${ANDROID_HOME:-$PWD/.tools/sdk}"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/build-tools/35.0.0:$PATH"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
mkdir -p build/android build/ios
touch build/.gdignore
case "${1:-all}" in
 android|ios|all) ;;
 *) echo "Usage: $0 [android|ios|all]" >&2; exit 2 ;;
esac
if [[ "${1:-all}" != ios ]]; then
 "$engine" --headless --export-debug Android
 apksigner verify --verbose build/android/EternalHearts.apk
 aapt dump badging build/android/EternalHearts.apk | grep -E '^package:|^native-code:'
fi
if [[ "${1:-all}" != android ]]; then
 "$engine" --headless --export-debug iOS
 python3 - <<'PY'
from pathlib import Path
import plistlib
pbx=Path('build/ios/EternalHearts.xcodeproj/project.pbxproj')
pbx.write_text(pbx.read_text().replace('= UNSIGNED;', '= "";').replace('IPHONEOS_DEPLOYMENT_TARGET = 14.0;', 'IPHONEOS_DEPLOYMENT_TARGET = 15.0;'))
for path in Path('build/ios/EternalHearts').glob('*.plist'):
    info=plistlib.loads(path.read_bytes())
    for key in ('NSCameraUsageDescription','NSPhotoLibraryUsageDescription','NSMicrophoneUsageDescription'):
        if info.get(key)=='': del info[key]
    if info.get('teamID')=='UNSIGNED': del info['teamID']
    path.write_bytes(plistlib.dumps(info))
PY
 xcodebuild -project build/ios/EternalHearts.xcodeproj -scheme EternalHearts -configuration Debug -destination 'generic/platform=iOS' -derivedDataPath "$PWD/build/Derived" CODE_SIGNING_ALLOWED=NO DEVELOPMENT_TEAM= IPHONEOS_DEPLOYMENT_TARGET=15.0 build
fi
