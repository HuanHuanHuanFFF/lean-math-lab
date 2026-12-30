#!/usr/bin/env bash
# Aggregate day-one replay; the individual scripts are also independently usable.
# Run at the repository root under the pinned Lean/Lake environment.
set -euo pipefail
if [ "$#" -ne 1 ]; then
    echo "usage: $0 OUT_OF_TREE_DIRECTORY" >&2
    exit 2
fi
d=$(cd "$(dirname "$0")" && pwd)
out=$1
mkdir -p "$out"
out=$(cd "$out" && pwd)
jobs=$(printenv WINDMILL_LEAN_JOBS || true)
if [ -z "$jobs" ]; then jobs=2; fi
export WINDMILL_LEAN_JOBS="$jobs"
for spec in \
  'replay-affine.sh:affine' \
  'replay.sh:eight-slopes' \
  'replay-reciprocal.sh:five-reciprocal' \
  'replay-six.sh:six-reciprocal' \
  'replay-eight.sh:eight-reciprocal' \
  'replay-cubic.sh:cubic' \
  'replay-square.sh:quartic-square' \
  'replay-local-large-gcd.sh:quartic-local' \
  'replay-local-quintic-gap.sh:quintic-local'; do
    IFS=: read -r script name <<<"$spec"
    printf '\n=== %s ===\n' "$name"
    if [ "$script" = replay.sh ]; then
        bash "$d/$script" "$out/$name" "$jobs"
    else
        bash "$d/$script" "$out/$name"
    fi
done
python3 "$d/quartic_squares.py"
python3 "$d/quintic_local.py"
python3 "$d/quintic_local_gap.py"
