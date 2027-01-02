#!/usr/bin/env python3
"""Finite controls for the midpoint trace and its ternary obstruction, standard library only."""
from collections import Counter
from math import prod
def digits(n,p):
    s=[]
    while n:s.append(n%p);n//=p
    return s or [0]
def trace(n,j,p):
    out=[];q=p
    while q<=n:
        out.append(j%q>n%q);q*=p
    return tuple(out)
def trit_runs(x):
    runs=0;last=0
    for d in digits(x,3):
        if d==1:continue
        runs+=int(d==2 and last==0);last=d
    return runs
def controls():
    rows=cols=cpairs=0
    for p in (3,5):
      for a in range(0,1001):
        n=2*a;rows+=1
        z=Counter(trace(n,j,p) for j in range(n+1));cols+=n+1
        t=trace(n,a,p)
        target=prod(2*min(v,p-1-v)+1 for v in digits(a,p))
        assert z[t]==target
        assert [u for u,h in z.items() if h%2]==[t]
        if p==3 and a%2==0:assert z[t]==9**trit_runs(a//2)
    for h in range(801):
        x=2**h;t=digits(2*x,3).count(1)
        assert t==2*trit_runs(x)
        assert (t==0)==(2 not in digits(x,3));cpairs+=1
    print("word-grouped rows / actual columns / orbit cross-checks",rows,cols,cpairs)
    print("singleton exponents scanned up to 800:",[h for h in range(801) if not trit_runs(2**h)])
if __name__=="__main__":controls()
