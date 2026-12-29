#!/bin/sh
# Packs PadThy.app into dist/PadThy.dmg, the file people download. APP=some/PadThy.app ./dmg.sh packs another copy.
set -e
cd "$(dirname "$0")"; APP="${APP:-PadThy.app}"; codesign --verify --strict "$APP"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; mkdir -p "$T/PadThy" dist; ditto "$APP" "$T/PadThy/PadThy.app"; ln -s /Applications "$T/PadThy/Applications"
hdiutil create -volname PadThy -srcfolder "$T/PadThy" -fs HFS+ -format UDZO -imagekey zlib-level=9 -ov -quiet dist/PadThy.dmg
hdiutil verify -quiet dist/PadThy.dmg; echo "Made $PWD/dist/PadThy.dmg, $(du -h dist/PadThy.dmg | cut -f1 | tr -d ' ')"
