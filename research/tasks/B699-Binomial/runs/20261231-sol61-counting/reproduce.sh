#!/usr/bin/env bash
# Run inside a checkout with the root lake-manifest dependencies installed.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
run="$PWD/research/tasks/B699-Binomial/runs/20261231-sol61-counting"
# Ensure the two imported Mathlib roots are available; pinned lake-manifest is used.
lake build Mathlib.Data.Nat.Choose.Vandermonde Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Data.Nat.Factorial.BigOperators Mathlib.Tactic.Linarith Mathlib.Tactic.Ring Mathlib.Tactic.FieldSimp Mathlib.Data.Fintype.Fin Mathlib.Algebra.BigOperators.Group.Finset.Piecewise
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
  lean -o "$OUT/ExchangeDeficit.olean" ExchangeDeficit.lean
  lean -o "$OUT/ChooseExchange.olean" ChooseExchange.lean
  lean -o "$OUT/VandermondeBand.olean" VandermondeBand.lean
  lean ExchangeCertificate.lean
  lean -o "$OUT/SharpExchangePotential.olean" SharpExchangePotential.lean
  lean -o "$OUT/ZeroSumTransport.olean" ZeroSumTransport.lean
  lean -o "$OUT/BinomialProductTransfer.olean" BinomialProductTransfer.lean
  lean -o "$OUT/ZeroSumBinomial.olean" ZeroSumBinomial.lean
  lean EqualityCases.lean
  lean OddExchange.lean
'
python3 "$run/verify-counting.py"
python3 "$run/verify-exchange-band.py"
python3 "$run/verify-multiblock-box.py"
python3 "$run/verify-lattice-ball.py"
python3 "$run/verify-balanced-mode.py"
