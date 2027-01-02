#!/usr/bin/env python3
"""Independent checks for prefix valuation dominance, orbit CRT, and the critical window.
NumPy is used only by the seeded probabilistic illustration, not the exact tests."""
from collections import Counter
from math import asin,comb,gcd,lcm,pi
from fractions import Fraction
from random import Random
def valuation(x,w):
    assert x>0
    c=0
    while x%w==0:x//=w;c+=1
    return c
def ds(n,w,k):
    a=[]
    for _ in range(k):a.append(n%w);n//=w
    return a
def counts(row,w):
    a=[1];b=[0]
    for d in row:
        a,b=([x*(d+1)+y*d for x,y in zip(a,b)]+[0],
             [0]+[x*(w-1-d)+y*(w-d) for x,y in zip(a,b)])
    return [x+y for x,y in zip(a,b)]
def exact():
    refs=hist=crt=0
    for w in (3,5):
        for n in range(2,500):
            for a in (1,2,3,4):
                cut=w**a-1
                if n<=cut:continue
                v=valuation(comb(n,cut),w)
                lam=valuation(n+1,w);u=valuation(n//(w**a),w)
                assert v==(a-lam+u if lam<a else 0)
                for j in range(cut+1):
                    assert valuation(comb(n,j),w)<=v;refs+=1
        for k in range(1,5):
          M=w**k
          for n in range(M):
            literal=Counter(sum(j%w**i>n%w**i for i in range(1,k+1)) for j in range(M))
            assert counts(ds(n,w,k),w)==[literal[i] for i in range(k+1)];hist+=1
    for a,b in [(2,1),(3,2),(4,3),(3,4)]:
        r=2*3**(a-1);s=4*5**(b-1);P=lcm(r,s)
        for u in (1,7,11):
            z=Counter((h%2,(u*pow(2,h,3**a))%3**a,(u*pow(2,h,5**b))%5**b) for h in range(P))
            for par in (0,1):
                U={x for rr,x,y in z if rr==par};V={y for rr,x,y in z if rr==par}
                assert len(U)*len(V)==P//2
                assert all(z[par,x,y]==1 for x in U for y in V);crt+=len(U)*len(V)
    print("actual binomial comparisons / low-row histograms / joint orbit cells:",refs,hist,crt)
def sampled(w,k,num,rng):
    # An auxiliary Haar-row illustration, NOT a claim to have sampled all source traces.
    import numpy as np
    a=k//2;v=[]
    for _ in range(num):
        row=[rng.randrange(1,w)]+[rng.randrange(w) for j in range(1,k)]
        lam=next((i for i,d in enumerate(row) if d!=w-1),k)
        z=next((i for i,d in enumerate(row[a:]) if d),k-a)
        ref=0 if lam>=a else a-lam+z  # append an upper digit 1
        clear=np.array([1.]);owed=np.array([0.])
        for d in row:
            clear,owed=np.r_[((d+1)*clear+d*owed)/w,0.],np.r_[0.,((w-1-d)*clear+(w-d)*owed)/w]
        score=clear+owed
        assert abs(score.sum()-1)<1e-11
        v.append(score[ref:].sum())
    print("auxiliary target rows; w,k,N, mean & across-row variance:",w,k,num,
          format(np.mean(v),".6f"),format(np.var(v),".6f"))
if __name__=="__main__":
    exact();rng=Random(20270102)
    for k in (32,128,512):
        for w in (3,5):sampled(w,k,384,rng)
    print("limiting mean and variance:",0.5,asin(1/3)/(2*pi))
