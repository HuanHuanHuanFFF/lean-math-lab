#!/usr/bin/env bash
# From repository root, with the locked Lake toolchain and dependency artifacts.
set -euo pipefail
d=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "${1:?supply an out-of-tree build directory}"/{src,obj,logs}
out=$(cd "$1" && pwd)
PYTHONDONTWRITEBYTECODE=1 python3 "$d/verify/generate_reciprocal.py" "$out/src"
cp "$d/lean/"*.lean "$out/src/"
lake env bash -s -- "$out" <<'INNER'
set -euo pipefail
export LEAN_PATH="$1/obj:${LEAN_PATH:-}"
for m in RowCriterion TameShift AffineHeight SmoothHeight SymmetricStrip SlopePacket ReciprocalKernel ReciprocalFive WindmillReciprocalFive; do
  lean -j 1 -R "$1/src" -o "$1/obj/$m.olean" "$1/src/$m.lean" >"$1/logs/$m.log" 2>&1 || { cat "$1/logs/$m.log"; exit 1; }
done
cat "$1/logs/WindmillReciprocalFive.log"
INNER
