#!/usr/bin/env bash
# Given the pinned Mathlib checkout with compiled dependencies, replay from clean output.
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
lib=$(cd -- "${1:?usage: bash verify/replay-third-boundary-colors.sh /path/to/mathlib4}" && pwd)
sha=0df444a360eaa60ab8c11dca51a86af692955474
test "$(git -C "$lib" rev-parse HEAD)" = "$sha" || { echo "wrong Mathlib revision" >&2; exit 1; }
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
mods=(PascalThreeColors PascalThreeHalf PascalThreeArchive PascalThreeExtremal PascalThreePacking PascalThreeTransfer PascalThreeCusp PascalThreeLines PascalThreeBorrow PascalThreeValuation PascalThreeTail PascalThreeShift PascalThreeMean PascalThreeRays PascalThreeResidues PascalThreeRationalPaths PascalThreeForced PascalThreeSeeds PascalThreeRepunit PascalThreeStride PascalThreeSmallProfile PascalThreeCycles PascalThreeBranching PascalThreeShadow PascalThreeTensor PascalThreeMixture PascalThreeCapacity PascalThreeAllCuts PascalThreeAverage PascalThreeProjectionMask PascalThreeAdaptive PascalThreePullback PascalThreeIntegerEnvelope PascalThreeSharpEnvelope PascalThreeMoments PascalThreeSpectrumEdges PascalThreeHighBoundary PascalThreeConcentration PascalThreeFourPeaks PascalThreeFourGroups PascalThreeRareBoundary PascalThreeSpatialPartition)
for m in "${mods[@]}"; do cp "$here/$m.lean" "$out"; done
cd "$lib"
export LEAN_PATH="$out"
for m in "${mods[@]}"; do
  lake env lean --root="$out" -o "$out/$m.olean" "$out/$m.lean" | tee "$out/$m.log"
done
if grep -E 'sorryAx|warning:|error:' "$out"/*.log; then exit 1; fi
grep -h 'depends on axioms:' "$out"/*.log | sort
