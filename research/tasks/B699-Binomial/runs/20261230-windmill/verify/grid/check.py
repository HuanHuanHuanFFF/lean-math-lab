"""Standard library, exact integer checker for the finite polynomial certificates.
No linear-system solver, CAS, imported generator, or sampling.
"""
import json
from itertools import combinations
from pathlib import Path
from math import gcd, lcm, prod, factorial
from functools import reduce

def prime(n):
    return n > 1 and all(n%d for d in range(2,n))
def check(i):
    s = i-1
    m = sum(map(prime,range(2,i)))
    k = s+1-m
    C = lcm(*range(1,i))*(i if prime(i) else 1)
    L = lcm(*range(1,i))
    expected = list(combinations(range(1,i),k))
    entries = [json.loads(x) for x in Path(__file__).with_name(f'i{i}.jsonl').read_text().splitlines()]
    assert [tuple(q['T']) for q in entries] == expected
    cells = 0
    maximum = 0
    max_c0 = 0
    maxD = 0
    for row in entries:
        T, terms = row['T'], row['terms']
        assert all(type(v) is int for term in terms for v in term)
        assert terms == sorted(terms) and len({(d,e) for d,e,c in terms}) == len(terms)
        assert len(terms)>1 and all(c and 0<=d and 0<=e<k and d+e<2*k for d,e,c in terms)
        assert [(d,e) for d,e,c in terms if d==0] == [(0,0)]
        assert reduce(gcd, [abs(c) for _,_,c in terms])==1
        D = max(d for d,e,c in terms)
        maxD = max(D,maxD)
        for t in T:
            for r in range(1,t+1):
                assert sum(c*t**d*r**(D-d+e) for d,e,c in terms) == 0, (i,T,t,r)
                cells += 1
        max_c0 = max(max_c0,abs(terms[0][2]))
        maximum = max(maximum, sum(abs(c) for _,_,c in terms))
    # If b divides a constant term, b <= max_c0. If the row itself is tame, b | C.
    zero_bound = s+C*(s*max(C,max_c0))**i
    normal_multiplier = (2**k*L**(k-1)*C*maximum)**2
    print(f'i={i} k={k}: {len(entries)} sets; {cells} cells; Dmax={maxD}; '
          f'max |c00|={max_c0}; max l1={maximum}; cutoff={zero_bound}; '
          f'height coefficient={normal_multiplier}; exponent={2*(1+maxD)}')
if __name__ == '__main__':
    for i in (3,4,5,6,8):
        check(i)
