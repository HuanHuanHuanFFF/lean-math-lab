"""Exact bounded Frobenius obstructions for four known (2,3,7) points.

All finite traces matching are only a necessary condition for G_Q isomorphism.
A mismatching trace at one common good prime is a complete negative certificate.
Standard library only.  The finite prime window is fixed at ell <= 300.
"""
import json
from math import gcd
from modular_local_probe import is_prime, trace_legendre, trace_bruteforce


def legendre(d, ell):
    x = pow(d % ell, (ell - 1) // 2, ell)
    return 1 if x == 1 else -1


def main():
    p = 7
    solutions = [(71, -17, 2), (21063928, -76271, 17),
                 (2213459, 1414, 65), (15312283, 9262, 113)]
    twists = [-6, -3, -2, -1, 1, 2, 3, 6]
    target_A, target_B = -24, 48  # Cremona 864b1
    primes = [ell for ell in range(5, 301) if is_prime(ell)]
    target_traces = {ell: trace_legendre(target_A, target_B, ell) for ell in primes}
    records = []
    for a, b, c in solutions:
        assert a * a + b ** 3 == c ** p
        assert gcd(a, b) == gcd(a, c) == gcd(b, c) == 1
        frey_A, frey_B = 3 * b, -2 * a
        good = [ell for ell in primes if (6 * p * c) % ell]
        raw_traces = {ell: trace_legendre(frey_A, frey_B, ell) for ell in good}
        twist_records = []
        for d in twists:
            failures = []
            for ell in good:
                twisted = legendre(d, ell) * raw_traces[ell]
                # A direct point count on the explicit twisted model verifies
                # every reported failure, not just the twist-trace identity.
                if (twisted - target_traces[ell]) % p:
                    direct = trace_bruteforce(d * d * frey_A, d ** 3 * frey_B, ell)
                    assert twisted == direct
                    assert target_traces[ell] == trace_bruteforce(target_A, target_B, ell)
                    failures.append({"ell": ell, "twisted_trace": twisted,
                                     "target_trace": target_traces[ell],
                                     "difference_mod_7": (twisted - target_traces[ell]) % p})
                    # One witnessed mismatch is decisive. Continue the other
                    # twists, not a redundant count of all possible failures.
                    break
            twist_records.append({"d": d, "status": "excluded" if failures else "candidate_only",
                                  "first_obstruction": failures[0] if failures else None})
        records.append({"solution": [a, b, c], "good_primes_tested": good,
                        "twists": twist_records})
    report = {"p": p, "target": "864b1", "ell_max": 300,
              "twists": twists, "records": records,
              "candidate_twists": sum(r["status"] == "candidate_only"
                                      for rec in records for r in rec["twists"]),
              "scope": "Negative trace obstructions are exact; finite matching never proves G_Q isomorphism."}
    print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
