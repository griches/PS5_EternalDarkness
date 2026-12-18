#!/usr/bin/env bash
# Zip dist/PPSA99314/ as a ready-made release: the title as it is on the
# console, with an empty dump/ where the player puts their disc image. Nothing
# from the game goes in (the title reads main.dol from the disc on its first
# start); this checks that before zipping.
#
#   ps5/tools/package-release.sh [version]   -> dist/EternalDarkness-PS5-<version>.zip
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
title=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["titleId"])' "$root/ps5/sce_sys/param.json")
version=${1:-$(python3 -c 'import json,sys; v=json.load(open(sys.argv[1]))["contentVersion"]; print(".".join(str(int(p)) for p in v.split(".")))' "$root/ps5/sce_sys/param.json")}
dist="$root/dist/$title"
for eboot in eboot.bin eboot-GEDE01.bin eboot-GEDJ01.bin eboot-GEDW01.bin; do
    [[ -f $dist/$eboot ]] || { echo "package-release.sh: build every disc first (ps5/tools/build-all.sh; no $dist/$eboot)" >&2; exit 2; }
done

found=$(find "$dist" \( -iname '*.dol' -o -iname '*.iso' -o -iname '*.gcm' -o -iname '*.ciso' \
    -o -iname '*.dolcard' -o -iname '*.state' -o -name settings.ini -o -name env.txt \) -print)
[[ -z $found ]] || { echo "make-release.sh: game or player files in $dist:" >&2; echo "$found" >&2; exit 2; }

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R "$dist" "$work/$title"
mkdir -p "$work/$title/dump"
cat > "$work/$title/dump/PUT YOUR DISC HERE.txt" <<'EOF'
Put your own image of the Eternal Darkness disc (.iso or .gcm) in this
folder: European (GEDP01), USA (GEDE01), Japanese (GEDJ01) or Korean (GEDW01).
Any file name works, and more than one disc can go here: the launcher lists
them, and Play on another region's disc starts its game.
EOF
mkdir -p "$work/$title/textures"
cat > "$work/$title/textures/PUT HD TEXTURE PACKS HERE.txt" <<'EOF'
Put HD texture packs here: unpack each pack and put its folder in this one
as it comes (Dolphin's format: tex1_... .png or .dds files, in any
subfolders). Options > Graphics > HD textures then says how many it found.
EOF
zip_path="$root/dist/EternalDarkness-PS5-$version.zip"
rm -f "$zip_path"
(cd "$work" && COPYFILE_DISABLE=1 zip -q -r -X "$zip_path" "$title")
echo "$zip_path ($(du -h "$zip_path" | cut -f1))"
