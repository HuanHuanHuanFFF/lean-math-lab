#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
lib=$(cd -- "${1:?pass pinned mathlib checkout with cached dependencies}" && pwd)
test "$(git -C "$lib" rev-parse HEAD)" = 0df444a360eaa60ab8c11dca51a86af692955474
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
cd "$lib"
export LEAN_PATH="$out"
for m in PascalThreeColors PascalThreeHalf PascalThreeFiveAtoms PascalThreeRowCrown; do
  cp "$here/$m.lean" "$out"
  lake env lean --root="$out" -o "$out/$m.olean" "$out/$m.lean" | tee "$out/$m.log"
done
if grep -E 'sorryAx|warning:|error:' "$out"/*.log; then exit 1; fi
