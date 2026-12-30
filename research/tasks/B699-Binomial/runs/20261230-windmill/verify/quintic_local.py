#!/usr/bin/env python3
"""Independent fixed-residue replay: the constants range over 49 fixed
affine cases. No general factor search or external data is used."""
from math import gcd, prod, comb

def safe(x):
    return gcd(x,72)==gcd(x,12)

def factors(g,k,t):
    return [abs(5*g*(1-r)+k*(t-1)) for r in range(t+1)]

def main():
    cases=0
    cap=0
    survivors=set()
    multipliers=0
    for r in range(72):
        y=r+72
        if safe(y) or not safe(y-1):
            continue
        g=gcd(y-1,12)
        t=2 if safe(y-2) else 3
        assert safe(y-t)
        for k in range(1,(5*g-1)//2+1):
            C=60*prod(factors(g,k,t))
            assert C>0
            cases+=1
            cap=max(cap,C)
            for n in range(r,C+t+1,72):
                multipliers+=1
                if n<=t or C%(n-t):
                    continue
                if k*(n-1)%(5*g):
                    continue
                j=1+k*(n-1)//(5*g)
                if 5<j<=n//2:
                    survivors.add((n,j))
    assert (cases,cap,survivors)==(49,172260,{(16,7),(16,8)})
    for n,j in survivors:
        assert comb(n,5)%13==0 and comb(n,j)%13==0
    print(f"{cases} affine cases; maximum constant {cap}; {multipliers} multiplier positions; survivors {sorted(survivors)}; both excluded by the fixed prime 13.")

if __name__=="__main__":
    main()
