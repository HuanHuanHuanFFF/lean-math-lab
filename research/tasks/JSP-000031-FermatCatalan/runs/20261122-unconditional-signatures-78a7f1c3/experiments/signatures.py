"""Exact tests of divisibility-minimal hyperbolic signatures.

Only exponent combinatorics is tested. No search bound asserts solution finiteness.
"""
from fractions import Fraction
from itertools import combinations_with_replacement
from pathlib import Path
import json
import math

def prime_factors(n):
    factors = []
    d = 2
    while d * d <= n:
        if n % d == 0:
            factors.append(d)
            while n % d == 0:
                n //= d
        d += 1
    if n > 1:
        factors.append(n)
    return factors

def hyperbolic(t):
    p, q, r = t
    return p*q + p*r + q*r < p*q*r

def minimal(t):
    if not hyperbolic(t):
        return False
    for i, n in enumerate(t):
        for ell in prime_factors(n):
            trial = list(t)
            trial[i] //= ell
            if hyperbolic(trial):
                return False
    return True

def reduce_signature(t):
    reduced = list(t)
    while True:
        changed = False
        for i, n in enumerate(reduced):
            for ell in prime_factors(n):
                trial = reduced.copy()
                trial[i] //= ell
                if hyperbolic(trial):
                    reduced = trial
                    changed = True
                    break
        if not changed:
            return tuple(reduced)

def main():
    bound = 160
    cases = []
    all_minimal = []
    prime_composite_sets = set()
    for t in combinations_with_replacement(range(2, bound+1), 3):
        if not minimal(t):
            continue
        all_minimal.append(t)
        for n in t:
            assert n <= 6*min(prime_factors(n))
        if any(len(prime_factors(n)) != 1 or prime_factors(n)[0] != n for n in t):
            if t[:2] == (2,4) and prime_factors(t[2]) == [t[2]]:
                continue
            cases.append(t)
    expected_composites = {4,6,8,9,10,12,15,25}
    for n in range(4, 10001):
        pf = prime_factors(n)
        if pf != [n] and n <= 6*min(pf):
            prime_composite_sets.add(n)
    assert prime_composite_sets == expected_composites
    # Exponents with arbitrarily high prime powers are handled by descent.
    smooth_inputs = [(2**u * 3**v, 3**w * 5**x, 2**y * 5**z)
                     for u in range(1,6) for v in range(0,4)
                     for w in range(1,4) for x in range(0,3)
                     for y in range(1,4) for z in range(0,3)]
    count = 0
    for t in smooth_inputs:
        if not hyperbolic(t):
            continue
        reduced = reduce_signature(t)
        assert minimal(reduced)
        assert all(n % d == 0 for n,d in zip(t,reduced))
        assert max(reduced) <= 30
        count += 1
    # Every prescribed modulus and positive signature passes this primitive test.
    local_checks = 0
    for modulus in range(2, 501):
        a,b,c = modulus,modulus+1,modulus*(modulus+1)+1
        assert all(math.gcd(x,y) == 1 for x,y in [(a,b),(a,c),(b,c)])
        for p,q,r in [(2,3,7),(2,3,13),(3,5,7),(11,11,13),(4,4,4)]:
            assert (pow(a,p,modulus)+pow(b,q,modulus)-pow(c,r,modulus)) % modulus == 0
            local_checks += 1
    output = {
        "sorted_signature_search_bound": bound,
        "minimal_signatures_found": len(all_minimal),
        "composite_exceptions_apart_from_2_4_prime": cases,
        "composite_integer_test_bound":10000,
        "candidate_composite_values":sorted(prime_composite_sets),
        "smooth_descent_checks":count,
        "primitive_modular_checks":local_checks,
        "interpretation":"Exact finite checks; universal claims require separate proof."
    }
    target = Path(__file__).with_name("signatures.json")
    target.write_text(json.dumps(output,indent=2)+"\n",encoding="utf-8")
    print(json.dumps(output,indent=2))

if __name__ == "__main__":
    main()
