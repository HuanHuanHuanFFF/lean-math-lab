#!/usr/bin/env bash
# Run at the root of the checked-out Git revision, with the pinned Lake in PATH.
# The build path must be outside the source directory; no dependency is modified.
set -euo pipefail
src=$(cd "$(dirname "$0")/../lean" && pwd)
mkdir -p "${1:?supply an out-of-tree object directory}"
out=$(cd "$1" && pwd)
lake env bash -s -- "$src" "$out" <<'INNER'
set -euo pipefail
export LEAN_PATH="$2:${LEAN_PATH:-}"
for m in RowCriterion TameShift AffineHeight SmoothHeight SymmetricStrip; do
  lean -j 1 -R "$1" -o "$2/$m.olean" "$1/$m.lean"
done
INNER
