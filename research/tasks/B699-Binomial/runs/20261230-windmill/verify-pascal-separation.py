#!/usr/bin/env python3
"""Exact Pascal profile distances, with no factorization or primality computations.
The brute force builds rows by Pascal addition, normalizes each pair of actual
adjacent counts, and compares every coordinate. It does not use step linearity.
"""
import argparse
from fractions import Fraction as Q

def claimed(M,h,half):
    # m = n+1, a = k+1; t = 0..h. Assumes at least two allowable rows.
    if not half:
        if M<h+3: return None
        best=Q(h+1,M*(M-1))
        s=M-(M-h)%2
        if s>=h+4: best=min(best,Q(h,s*(s-2)))
        return best
    if M<2*h+6: return None
    best=Q(h+2,M*(M-1))
    if h==2:
        s=M-M%3
        if s>=12: best=min(best,Q(3,s*(s-3)))
    if h==1:
        s=M-(M%3==0)
        if s>=10: best=min(best,Q(2,s*(s-3)))
        s=M-(M-2)%4
        if s>=14: best=min(best,Q(2,s*(s-4)))
    return best

def check(maxM):
    rows=[[1]]
    while len(rows)<maxM:
        v=rows[-1]; rows.append([1]+[a+b for a,b in zip(v,v[1:])]+[1])
    # Reduced rational transition coordinates, computed only from full row entries.
    coords=[tuple(Q(x,x+y) for x,y in zip(v,v[1:])) for v in rows]
    def close(u,v):
        best=(0,1)
        for x,y in zip(u,v,strict=True):
            c=abs(x.numerator*y.denominator-y.numerator*x.denominator)
            den=x.denominator*y.denominator
            if c*best[1]>best[0]*den: best=(c,den)
        return best
    nc=np=0
    for half in (False,True):
        for h in range(1,maxM-2):
            seen=[]; d=None
            for m in range(1,maxM+1):
                row=coords[m-1]
                for k in range(len(row)-h):
                    if half and not (k>=1 and 2*(k+h+1)<=m-1): continue
                    q=row[k:k+h+1]
                    for old in seen:
                        num,den=close(q,old)
                        if d is None or num*d.denominator<d.numerator*den:
                            d=Q(num,den)
                        np+=1
                    seen.append(q)
                expect=claimed(m,h,half)
                if expect is not None:
                    assert d==expect,(m,h,half,d,expect)
                    nc+=1
    print("row-coordinate caps checked:",maxM,"formulas checked:",nc,"whole-profile distances:",np)
    for h in (1,2,3,7):
        if 2*h+6<=maxM:
            print("h =", h, "whole", claimed(maxM,h,False),
                  "strict positive lower-half", claimed(maxM,h,True))
if __name__=="__main__":
    a=argparse.ArgumentParser();a.add_argument("--max-M",type=int,default=25)
    check(a.parse_args().max_M)
