#!/usr/bin/env bash
# Run inside a checkout with the root lake-manifest dependencies installed.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
run="$PWD/research/tasks/B699-Binomial/runs/20261231-sol61-counting"
# Ensure the two imported Mathlib roots are available; pinned lake-manifest is used.
lake build Mathlib.Data.Nat.Choose.Vandermonde Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Data.Nat.Factorial.BigOperators Mathlib.Tactic.Linarith Mathlib.Tactic.Ring Mathlib.Tactic.FieldSimp Mathlib.Data.Fintype.Fin Mathlib.Algebra.BigOperators.Group.Finset.Piecewise Mathlib.Analysis.MeanInequalities Mathlib.Data.Finset.Powerset Mathlib.Data.Finset.Max Mathlib.Algebra.Order.BigOperators.GroupWithZero.Finset Mathlib.Algebra.Order.Ring.Abs Mathlib.Algebra.BigOperators.Fin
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
  lean -o "$OUT/ExchangeCertificate.olean" ExchangeCertificate.lean
  lean -o "$OUT/SharpExchangePotential.olean" SharpExchangePotential.lean
  lean -o "$OUT/ZeroSumTransport.olean" ZeroSumTransport.lean
  lean -o "$OUT/BinomialProductTransfer.olean" BinomialProductTransfer.lean
  lean -o "$OUT/ZeroSumBinomial.olean" ZeroSumBinomial.lean
  lean EqualityCases.lean
  lean OddExchange.lean
  lean -o "$OUT/DiscreteCurvature.olean" DiscreteCurvature.lean
  lean CurvatureExchange.lean
  lean LowColumnCounting.lean
  lean -o "$OUT/VarianceRefinement.olean" VarianceRefinement.lean
  lean ChordRefinement.lean
  lean -o "$OUT/ModeSelection.olean" ModeSelection.lean
  lean -o "$OUT/CayleyExchange.olean" CayleyExchange.lean
  lean -o "$OUT/OrderedBaseTransport.olean" OrderedBaseTransport.lean
  lean MixedModeBound.lean
  lean OrderedSharpness.lean
  lean -o "$OUT/CentralCayley.olean" CentralCayley.lean
  lean TwoBlockCayley.lean
  lean -o "$OUT/SevenBandCayley.olean" SevenBandCayley.lean
  lean -o "$OUT/GapConditionCayley.olean" GapConditionCayley.lean
  lean SkewObstruction.lean
'
python3 "$run/verify-counting.py"
python3 "$run/verify-exchange-band.py"
python3 "$run/verify-multiblock-box.py"
python3 "$run/verify-lattice-ball.py"
python3 "$run/verify-balanced-mode.py"
python3 "$run/verify-curvature-exponential.py"
python3 "$run/verify-exponential-certificate.py"
python3 "$run/verify-variance-centering.py"
python3 "$run/verify-n-aware-centering.py"
python3 "$run/verify-centered-asymptotics.py"
python3 "$run/verify-cayley-exchange.py"
python3 "$run/verify-central-cayley.py"
python3 "$run/verify-gap-condition.py"
