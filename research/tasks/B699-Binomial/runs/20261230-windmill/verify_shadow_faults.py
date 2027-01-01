#!/usr/bin/env python3
"""Exhaust all left families in small Boolean rank pairs; independently delete actual right subsets on smaller pairs. Python 3.10+; no packages."""
from array import array
from itertools import combinations
from math import comb
from fractions import Fraction

def layer(n,k):
    return [sum(1<<i for i in x) for x in combinations(range(n),k)]

def verify(n,k,l):
    L,R=layer(n,k),layer(n,l); a,b=len(L),len(R)
    neigh=[sum(1<<i for i,y in enumerate(R) if x&y==x) for x in L]
    d=comb(n-k,l-k); assert all(v.bit_count()==d for v in neigh)
    best=(a*d-b, a-1)
    U=array('Q',[0])*(1<<a)
    bad_strict=set(); bad_weak=set(); ne=0; interior=0; direct=0
    for f in range(1,1<<a):
        bit=f&-f
        U[f]=g=U[f^bit]|neigh[bit.bit_length()-1]
        s=f.bit_count(); w=g.bit_count()
        sl=(a-1)*w-(b-d)*s-(a*d-b)
        assert sl>=0, (n,k,l,f,sl)
        if not sl:
            ne+=1
            if 1<s<a: interior+=1
        if s==a: continue
        assert (a*w-b*s)*best[1]>=best[0]*(a-s)
        if a+b<=18:
            # Separate brute force: compute the actual ratios after every possible deletion,
            # not just the formula w-t. Accumulate which t permit weak/strict failure.
            for z in range(1<<b):
                t=z.bit_count()
                if t==b: continue
                lhs=a*(g&~z).bit_count()-s*(b-t)
                if lhs<=0: bad_strict.add(t)
                if lhs<0: bad_weak.add(t)
                direct+=1
    if a+b<=18:
        cut=Fraction(*best)
        assert bad_strict=={t for t in range(b) if t>=cut},(n,k,l,cut,bad_strict)
        assert bad_weak=={t for t in range(b) if t>cut},(n,k,l,cut,bad_weak)
    return (1<<a)-1,ne,interior,direct

if __name__=='__main__':
    sums=[0]*4; pairs=0; interiors=[]
    for n in range(3,8):
        for k in range(1,n-1):
            if comb(n,k)>21: continue
            for l in range(k+1,n):
                counts=verify(n,k,l); pairs+=1
                if counts[2]: interiors.append((n,k,l,counts[2]))
                for i,v in enumerate(counts): sums[i]+=v
    print('rank pairs:',pairs,'nonempty left families:',sums[0])
    print('equalities total:',sums[1],'interior:',sums[2],interiors)
    print('direct (proper nonempty lower family, proper deletion) pairs:',sums[3])
