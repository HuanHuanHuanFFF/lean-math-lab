#!/usr/bin/env bash
# From repository root. No generated object is part of the trusted input.
set -euo pipefail
d=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "${1:?supply an out-of-tree output directory}"/{src,obj,logs}
out=$(cd "$1" && pwd)
PYTHONDONTWRITEBYTECODE=1 python3 "$d/verify/generate_eight.py" "$out/src"
cp -p "$d/lean/"*.lean "$out/src/"
lake env python3 "$d/verify/eight_build.py" "$out" "${WINDMILL_LEAN_JOBS:-2}" EightDenCertified
