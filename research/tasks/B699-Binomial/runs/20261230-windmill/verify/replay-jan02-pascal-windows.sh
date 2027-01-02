#!/usr/bin/env bash
# Requires the pinned Mathlib checkout with its dependencies built.
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
lib=$(cd -- "${1:?pass the pinned Mathlib checkout}" && pwd)
test "$(git -C "$lib" rev-parse HEAD)" = 0df444a360eaa60ab8c11dca51a86af692955474
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
mods=(ThirdDepthRetention ThirdRareDigits BulkWindow ScaledPascalWindows LagSemigroup LagSpectrumInverse)
for m in "${mods[@]}"; do cp -- "$here/$m.lean" "$out/$m.lean"; done
cd -- "$lib"
export LEAN_PATH="$out"
for m in "${mods[@]}"; do
  lake env lean --root="$out" -o "$out/$m.olean" "$out/$m.lean" | tee "$out/$m.log"
done
if grep -E 'sorryAx|warning:|error:' "$out"/*.log; then exit 1; fi
grep -h 'depends on axioms:' "$out"/*.log | sort -u
