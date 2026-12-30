#!/usr/bin/env bash
# Run from the root of the checkout with the project's pinned 'lake' in PATH.
# Usage: bash <path>/replay.sh /absolute/path/to/an/external/build-dir [jobs]
set -euo pipefail
src=$(cd "$(dirname "$0")/.." && pwd)
build=${1:?supply an out-of-tree build directory}
mkdir -p "$build/src" "$build/obj" "$build/logs"
build=$(cd "$build" && pwd)
jobs=${2:-1}
python3 "$src/verify/row8.py" --json "$build/rows.json"
python3 "$src/verify/generate.py" "$build/rows.json" "$build/src"
cp "$src/lean/"*.lean "$build/src/"
# Each generated file imports only sound kernels from the preceding level.
lake env bash -s -- "$build" "$jobs" <<'INNER'
set -euo pipefail
build=$1; jobs=$2
export LEAN_PATH="$build/obj:${LEAN_PATH:-}"
compile() {
  local name=$1
  lean -j 1 -R "$build/src" -o "$build/obj/$name.olean" "$build/src/$name.lean" >"$build/logs/$name.log" 2>&1 || { tail -80 "$build/logs/$name.log" >&2; return 1; }
  printf 'built %s\n' "$name"
}
export -f compile; export build
for name in RowCriterion SlopePacket SlopeGlue; do compile "$name"; done
for path in "$build"/src/Packet*.lean; do name=${path##*/}; printf '%s\n' "${name%.lean}"; done | sort -V | xargs -P "$jobs" -n 1 bash -c 'compile "$1"' _
for path in "$build"/src/Slopes*.lean; do name=${path##*/}; printf '%s\n' "${name%.lean}"; done | sort -Vr | xargs -P "$jobs" -n 1 bash -c 'compile "$1"' _
compile WindmillEight
cat "$build/logs/WindmillEight.log"
INNER
