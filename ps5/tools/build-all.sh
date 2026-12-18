#!/usr/bin/env bash
# Eternal Darkness for the PlayStation 5 - build the game for every disc in dump/
# into the one title: eboot.bin (European, GEDP01) and eboot-<id>.bin for the
# USA (GEDE01), Japanese (GEDJ01) and Korean (GEDW01) discs. The recomp's
# launcher lists every disc it finds and starts that disc's eboot.
#
#   ps5/tools/build-all.sh [ninja arguments]
#
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ps5=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
root=$(dirname "$ps5")
built=0
for id in GEDP01 GEDE01 GEDJ01 GEDW01; do
    disc=
    for each in "$root"/dump/*.iso; do
        [[ -f $each && $(head -c 6 "$each") == "$id" ]] && { disc=$each; break; }
    done
    [[ -n $disc ]] || { echo "build-all.sh: no $id disc in dump/, skipped" >&2; continue; }
    echo "==> $id: $disc" >&2
    PS5_ED_DISC=$disc bash "$ps5/tools/build.sh" "$@"
    built=$((built + 1))
done
[[ $built -gt 0 ]] || { echo "build-all.sh: no Eternal Darkness disc in dump/" >&2; exit 2; }
