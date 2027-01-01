#!/usr/bin/env python3
"""Digit capacity theorem, independent exact enumeration; no input factorization."""
from itertools import product
from collections import Counter
from math import comb, factorial
from random import Random
def radix(v):
    s=0
    for z in reversed(v):s=3*s+z
    return s
def digits(x,r):
    a=[]
    for _ in range(r):x,t=divmod(x,3);a.append(t)
    return a
def rot(B,i):return B[i:]+B[:i]
def normalize(z,Q):return (z-1)%(Q-1)+1 if z else 0
def support(B):
    r=len(B);q=3**r;S={0}
    for i,v in enumerate(B):
        P=3**i
        S={normalize(z+t*P,q) for z in S for t in range(v+1)}
    return S
def stable(B,choice=0):
    C=list(B);r=len(B)
    while max(C)>=5:
        good=[i for i,x in enumerate(C) if x>=5];i=good[choice]
        C[i]-=3;C[(i+1)%r]+=1
    return tuple(C)
def rot_shadow(B):
    r=len(B);q=3**r
    cuts=[radix(rot(B,i)) for i in range(r)];out=set()
    for a in product(range(3),repeat=r):
        if all(radix(rot(a,i))<=cuts[i] for i in range(r)):out.add(radix(a))
    return out
def top(B):
    S=stable(B); d=[min(x,2) for x in S];r=len(d); choices=[]
    for u in range(r):
        if S[u]>=2:continue
        p=(u-1)%r;slots=[None]
        while S[p]==4:
            slots.append((p,u));p=(p-1)%r
        choices.append(slots)
    ans=set()
    for moves in product(*choices):
        a=d[:]
        for z in moves:
            if z is not None:
                p,u=z;a[p]-=1;a[u]+=1
        ans.add(radix(a))
    return (sum(d),ans)
def audit(B):
    S=support(B);r=len(B)
    D,ans=top(B)
    assert stable(B)==stable(B,-1)
    assert support(stable(B))==S
    assert S==rot_shadow(B),(B,S,rot_shadow(B))
    d={s:sum(digits(s,r)) for s in S};mx=max(d.values())
    assert mx==D and ans=={s for s,v in d.items() if v==D}, (B,D,mx,ans)
    return len(S)
def limit_mass(d):
    return (2+d%2)*3**(d//2)-2
def cap_degree(B):return sum(min(x,2) for x in stable(B))
def coeff(l,b):
    return sum(comb(l,b-u)*comb(b-u,u) for u in range(b//2+1) if b-u<=l)
def compositions(t,r):
    if r==1:
        yield (t,);return
    for v in range(t+1):
        for w in compositions(t-v,r-1):yield (v,)+w
def P(m,r,d):
    l=[(m+r-1-i)//r for i in range(r)];cap=limit_mass(d)
    a=0
    for n in range(min(2*m,cap)+1):
        for B in compositions(n,r):
            if any(x>2*y for x,y in zip(B,l)):continue
            if cap_degree(B)!=d:continue
            z=1
            for size,weight in zip(l,B):z*=coeff(size,weight)
            a+=z
    return a
def counts(m,r):
    H=Counter()
    for e in range(3**m):
        rnd=digits(e,m);B=[sum(rnd[i::r]) for i in range(r)];H[cap_degree(B)]+=1
    return H
def extra():
    N=0
    for r in range(1,5):
        for m in range(8):
            D=counts(m,r)
            for d in range(2*r):assert P(m,r,d)==D[d];N+=1
    cand=0
    for r in (1,2,3,4):
        Q=3**r
        ceiling=min(Q-2,32)
        for n in range(ceiling+1):
            for B in compositions(n,r):
                d=cap_degree(B)
                if d==2*r:continue
                assert n<=limit_mass(d)
                if n==limit_mass(d):
                    assert sum(x>0 for x in B)<=1
                cand+=1
        for d in range(2*r):
            v=limit_mass(d);assert cap_degree([v]+[0]*(r-1))==d
            assert cap_degree([v+1]+[0]*(r-1))>d
    print('exact offset-stratum counts',N,'nonfull-degree capacity inventories',cand)
def main():
    cases=checks=0
    for r,end in [(1,24),(2,13),(3,9),(4,6)]:
        for B in product(range(end),repeat=r):
            checks+=audit(B);cases+=1
    rng=Random(20270101)
    for r in range(3,7):
        for _ in range(50):
            checks+=audit(tuple(rng.randrange(15) for _ in range(r)));cases+=1
    print('all-cut shadow test, stable reduction, degree and all top words')
    print('capacity tuples',cases,'distinct folded words checked',checks)
    for B in ((4,4,0),(6,1,0),(3,0),(5,0),(8,8,0,1)):
        print('B',B,'normal form',stable(B),'degree, top words',top(B))
    extra()
if __name__=='__main__':main()
