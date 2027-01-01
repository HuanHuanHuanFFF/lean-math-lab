#!/usr/bin/env python3
"""Independent finite collision census on actual Pascal entries, not adjacent-ratio recurrences."""
from fractions import Fraction
from math import comb
import argparse

def check(N):
    raw_count = shape_count = 0
    for h in range(1,N+1):
        seen = {}
        for n in range(h,N+1):
            for k in range(n-h+1):
                key = (comb(n,k),comb(n,k+h))
                assert key not in seen, (h,key,seen.get(key),(n,k))
                seen[key] = (n,k)
        raw_count += len(seen)
        for g in range(1,N-h+1):
            seen = {}
            for n in range(h+g,N+1):
                for k in range(n-h-g+1):
                    a,b,c = (comb(n,z) for z in (k,k+h,k+h+g))
                    key = Fraction(b,a),Fraction(c,a)
                    assert key not in seen, (h,g,key,seen.get(key),(n,k))
                    seen[key] = (n,k)
            shape_count += len(seen)
    assert raw_count==comb(N+2,3) and shape_count==comb(N+2,4)
    # Dropping scale really matters with two samples.
    assert Fraction(comb(5,2),comb(5,1)) == Fraction(comb(11,4),comb(11,3)) == 2
    # Omitting the prescribed offsets is a different question.
    assert (comb(10,0),comb(10,3),comb(10,10))==(comb(16,0),comb(16,2),comb(16,16))==(1,120,1)
    print(f"N={N}: {raw_count} raw pairs, {shape_count} proportional triples, no collisions within prescribed gaps.")

if __name__ == "__main__":
    p=argparse.ArgumentParser()
    p.add_argument("N",nargs="?",default=64,type=int)
    check(p.parse_args().N)
