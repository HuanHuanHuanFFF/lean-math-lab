#!/usr/bin/env python3
"""Exact replay of the local obstruction for all divisor-of-square columns, i=4.
No prime factorization, search cutoff or original-row enumeration is used.
"""
from math import gcd
safe=lambda n:gcd(n,36)==gcd(n,6)
def cases():
    one=[]; results={}
    for r in range(36):
        n=r+36
        if safe(n):continue
        if all(safe(n-t) for t in (1,2)):continue
        if gcd(n-1,6)==1:continue
        assert all(safe(n-t) for t in (2,3))
        one.append((r,gcd(n-2,6)*gcd(n-3,6)))
    assert one==[(9,6),(28,2)]
    for r,G in one:
        before,after=set(),[]
        for a in range(36):
            for b in range(36):
                if r==9 and (b%3 or not a%3):continue
                for c in range(1,2*G):
                    n=c*a*b;j=c*a*a
                    if n%36!=r:continue
                    for k in range(1,(2*G-1)//c+1):
                        if (k*(n-2)*(n-3)-G*(b-a)*(2*b-3*a)*(j-1))%36:continue
                        before.add((c,k))
                        if c*k==G and (c*(b*b-5*a*b+3*a*a)+3)%36:continue
                        after.append((a,b,c,k))
        assert not after
        results[r]=[G,sorted(before),len(after)]
    return results
if __name__=='__main__':print(cases())
