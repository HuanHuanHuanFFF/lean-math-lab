#!/usr/bin/env bash
# From repository root. Pin the committed Lean toolchain and Lake manifest.
set -euo pipefail
d=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "${1:?supply an out-of-tree output directory}"/{obj,src,logs}
out=$(cd "$1" && pwd)
PYTHONDONTWRITEBYTECODE=1 python3 "$d/verify/generate_six.py" "$out/src"
cp "$d/lean/"*.lean "$out/src/"
lake env bash -s -- "$out" <<'INNER'
set -euo pipefail
export LEAN_PATH="$1/obj:${LEAN_PATH:-}"
compile() {
  local n=$1
  lean -j 1 -R "$out/src" -o "$out/obj/$n.olean" "$out/src/$n.lean" > "$out/logs/$n.log" 2>&1 || { cat "$out/logs/$n.log"; exit 1; }
}
out=$1
for n in RowCriterion TameShift AffineHeight SmoothHeight SymmetricStrip SlopePacket ReciprocalKernel GridRows DenGrid SixSafe SixPacket SixBound SixResidues; do compile "$n"; done
for p in "$out"/src/SixDen*.lean; do n=${p##*/}; compile "${n%.lean}"; done
compile WindmillReciprocalSix
cat "$out/logs/WindmillReciprocalSix.log"
INNER
