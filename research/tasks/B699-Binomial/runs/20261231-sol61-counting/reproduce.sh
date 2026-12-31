#!/usr/bin/env bash
# Run inside a checkout with the root lake-manifest dependencies installed.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
run="$PWD/research/tasks/B699-Binomial/runs/20261231-sol61-counting"
# Ensure the two imported Mathlib roots are available; pinned lake-manifest is used.
lake build Mathlib.Data.Nat.Choose.Vandermonde Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Data.Nat.Factorial.BigOperators Mathlib.Tactic.Linarith Mathlib.Tactic.Ring
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
export RUN="$run" OUT="$out"
lake env bash -c '
  set -eu
  cd "$RUN"
  lean -o "$OUT/BlockThreshold.olean" BlockThreshold.lean
  export LEAN_PATH="$OUT:${LEAN_PATH:-}"
  lean BoundaryExtension.lean
  lean -o "$OUT/FactorialCriterion.olean" FactorialCriterion.lean
  lean -o "$OUT/MidpointPair.olean" MidpointPair.lean
  lean CenteredCriterion.lean
'
python3 "$run/verify-counting.py"
