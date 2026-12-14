"""Bounded exact checks for the independent (2,3,p) modular route.

No Lean acceptance or full Fermat-Catalan solution is claimed.  This file only
checks finite-field point counts and elementary certificates required by a
published/preprint local obstruction theorem.  Python standard library only.
"""
from fractions import Fraction
from math import gcd, isqrt
import json


def is_prime(n):
    return n >= 2 and all(n % d for d in range(2, isqrt(n) + 1))


def trace_bruteforce(a, b, ell):
    # Count affine points independently of the Legendre-symbol implementation.
    count = 1 + sum(
        (y * y - (x * x * x + a * x + b)) % ell == 0
        for x in range(ell) for y in range(ell)
    )
    return ell + 1 - count


def trace_legendre(a, b, ell):
    total = 0
    for x in range(ell):
        rhs = (x * x * x + a * x + b) % ell
        residue = pow(rhs, (ell - 1) // 2, ell)
        total += 0 if rhs == 0 else (1 if residue == 1 else -1)
    return -total


def curve_invariants(a, b):
    disc = -16 * (4 * a ** 3 + 27 * b ** 2)
    c4 = -48 * a
    c6 = -864 * b
    return disc, c4, c6, Fraction(c4 ** 3, disc)


def main():
    curves = {"864a1": (-3, 6), "864b1": (-24, 48), "864c1": (24, -16)}
    # Equation (2.5) of arXiv:2512.10781v1, independent certificate check.
    targets = [("864a1", 5, 19), ("864a1", 31, 43),
               ("864b1", 7, 19), ("864b1", 13, 43),
               ("864b1", 19, 67)]
    certificates = []
    for label, ell, p in targets:
        a, b = curves[label]
        assert is_prime(ell) and is_prime(p) and ell != p and ell > 3
        discriminant, _, _, _ = curve_invariants(a, b)
        assert discriminant % ell != 0
        t = trace_bruteforce(a, b, ell)
        assert t == trace_legendre(a, b, ell)
        delta = t * t - 4 * ell
        assert t % ell != 0  # ordinary at a prime > 3
        assert p % 4 == 3 and delta == -p and 16 * ell < p * p
        # Corrected six-condition criterion in arXiv:2509.04294v4,
        # Theorem 5.3 (2026-09-28).  The old 2025 application omitted (6).
        assert ell % p != 1
        assert p > abs(t) and (p - abs(t)) ** 2 > 4 * ell
        # delta=-p fundamental => the Frobenius order already is maximal,
        # b_E=1.  The only prime divisor of delta is p, whose Legendre
        # symbol modulo p is 0; the local criterion's other clauses follow.
        certificates.append({"curve": label, "ell": ell, "p": p,
                             "trace": t, "Frobenius_discriminant": delta,
                             "b_E": 1, "16ell_lt_p2": True,
                             "latest_v4_conditions_5_and_6": True})

    # Signed Frey model at the Catalan solution (3,-2,1):
    # F: y^2=x^3-6x-6, twist d=-2 gives 864b1 exactly.
    base_a, base_b, d = -6, -6, -2
    assert (d * d * base_a, d ** 3 * base_b) == curves["864b1"]
    disc, c4, c6, j = curve_invariants(*curves["864b1"])
    assert j == -13824
    assert all(3 ** 2 + (-2) ** 3 == 1 ** p for p in [7, 11, 13, 19, 43, 67])

    # Test the weighted-scaling lemma underlying Theorem 3.1.
    # For each nonzero alpha, choose u,c !=0 with alpha*u^12=c^p.
    # This is a bounded check of the universal elementary group argument.
    scaling_checks = 0
    for ell in [5, 7, 11, 13, 17, 19, 23, 29, 31, 43]:
        for p in [7, 11, 13, 17, 19]:
            if ell == p:
                continue
            powers = {pow(c, p, ell) for c in range(1, ell)}
            for alpha in range(1, ell):
                assert any(alpha * pow(u, 12, ell) % ell in powers
                           for u in range(1, ell))
                scaling_checks += 1

    # Stronger exact algebraic construction: s*p=1+12*t implies
    # alpha*(alpha^t)^12=(alpha^s)^p over any field.  This needs neither
    # finite-field cyclicity nor Hensel lifting.  A unit alpha gives a local
    # primitive solution; a nonunit alpha can introduce a global common factor.
    exact_scalings = []
    for p in [7, 11, 13, 17, 19]:
        s = pow(p, -1, 12)
        t = (s * p - 1) // 12
        assert s * p == 1 + 12 * t
        a0, b0 = Fraction(1), Fraction(1)
        alpha = a0 ** 2 + b0 ** 3
        a, b, c = a0 * alpha ** (6 * t), b0 * alpha ** (4 * t), alpha ** s
        assert a ** 2 + b ** 3 == c ** p
        assert gcd(int(a), int(b)) > 1
        exact_scalings.append({"p": p, "s": s, "t": t,
                               "globally_nonprimitive": True})

    print(json.dumps({
        "finite_field_certificates": certificates,
        "Catalan_twist": {"F_A": base_a, "F_B": base_b, "d": d,
                           "target": "864b1", "discriminant": disc,
                           "c4": c4, "c6": c6, "j": str(j)},
        "scaling_checks": scaling_checks,
        "exact_weighted_scalings": exact_scalings,
        "claims": ["Exact finite-field certificates only",
                   "No new prime signature completely excluded",
                   "No local-to-global implication assumed"]
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
