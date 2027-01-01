#!/usr/bin/env python3
"""Exact finite-grid tests: fixed ternary Pascal, uniform translations vs colored cells."""
from fractions import Fraction as F
from itertools import product
from math import comb,gcd,sqrt
from collections import Counter
DIG=[(u,v) for u in range(3) for v in range(u+1)]
def mask(A,B,m):
    H=3**m;counts=Counter({0:1});p=1
    for _ in range(m):
        nxt=Counter()
        for s,count in counts.items():
            for u,v in DIG:nxt[(s+p*(A*u+B*v))%H]+=count
        counts=nxt;p*=3
    return [counts[i] for i in range(H)]
def linear(A,b):
    n=len(A);mat=[[F(x) for x in row]+[F(t)] for row,t in zip(A,b)]
    for j in range(n):
        k=next((k for k in range(j,n) if mat[k][j]),None)
        if k is None:return None
        mat[j],mat[k]=mat[k],mat[j];v=mat[j][j];mat[j]=[z/v for z in mat[j]]
        for i in range(n):
            if i==j or not mat[i][j]:continue
            c=mat[i][j];mat[i]=[x-c*y for x,y in zip(mat[i],mat[j])]
    return [row[-1] for row in mat]
def witness(a,k):
    H=3**k;C=[c%H for c in range(1-a,1)]
    P=mask(1,-a,k);T=6**k
    rows=[[P[(y-c)%H] for y in range(H)] for c in range(H)]
    g=linear(rows,[T*int(c in C) for c in range(H)])
    assert g is not None and sum(g)==len(set(C))
    for c in range(H):assert sum(w*z for w,z in zip(rows[c],g))==T*int(c in C)
    tau=(1-F(len(C),H))/(max(g)-min(g))
    assert 0<tau<1
    return g,tau
def main():
    # Actual integer binomial residues check whole count distributions (including periodic shifts).
    raw=0
    for a in range(2,13):
        for m in range(5):
            H=3**m;p=mask(1,-a,m)
            for e,expected in enumerate(p):
                n=sum(comb(a*j+e,j)%3!=0 for j in range(H))
                assert n==expected;raw+=H
    full=0
    for A in range(-5,6):
        for B in range(-5,6):
            if A%3==B%3==0:continue
            for k in (1,2,3):
                p=mask(A,B,k);assert sum(p)==6**k
                assert (len(set(p))==1)==(A%3==B%3);full+=1
    print('raw integer Pascal cells',raw,'projection balance classifications',full)
    for a in (3,4,6,7,9):
        k=1
        while 3**k<=a:k+=1
        g,tau=witness(a,k)
        print('slope',a,'block length',k,'conditional TV lower bound',str(tau),
              'max Hellinger affinity',str(1-tau**2/2))
        if a==3:print('slope 3 exact bounded block observable',','.join(str(v) for v in g))
    for a in (2,3,4,5,9):
        p=mask(1,-a,7);H=len(p);D=6**7
        print('m=7 slope',a,'min,median,max',min(p),sorted(p)[H//2],max(p),
              'Hellinger affinity %.9f'%sum(sqrt(v/(D*H)) for v in p))
if __name__=='__main__':main()
