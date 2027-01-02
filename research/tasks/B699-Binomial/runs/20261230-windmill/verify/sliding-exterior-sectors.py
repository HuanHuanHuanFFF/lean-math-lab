#!/usr/bin/env python3
"""Binary ring: compare marked sliding words to integer exterior-power traces.
Default is pure Python 3, no packages. --numeric adds mpmath and numpy.
Numerics are illustrations, not hypotheses in the proofs."""
from itertools import combinations,product
from math import comb
import sys
def matmul(a,b):
    return [[sum(x*y for x,y in zip(row,col)) for col in zip(*b)] for row in a]
def twisted(L,s,k):
    # Characteristic polynomial of T^k by Newton's identities. tr(T^m)
    # is computed independently by direct matrix multiplication (L by L).
    A=[[0]*L for _ in range(L)]
    for j in range(1,L):A[j-1][j]=1
    A[0][0]=1;A[-1][0]=s
    B=[[int(i==j) for j in range(L)] for i in range(L)]
    trace=[]
    for m in range(1,k*L+1):
        B=matmul(B,A)
        if m%k==0:trace.append(sum(B[i][i] for i in range(L)))
    e=[1]
    for h in range(1,L+1):
        numerator=sum((-1)**j*e[h-1-j]*trace[j] for j in range(h))
        assert numerator%h==0;e.append(numerator//h)
    return e
def repeated_word_counts(L,k):
    cnt=[0]*(L+1)
    for w in product(range(2),repeat=k):
        tops=max(sum(w[(i+j)%k] for j in range(L)) for i in range(k))
        bottoms=min(sum(w[(i+j)%k] for j in range(L-1)) for i in range(k))
        for h in range(tops,bottoms+2):cnt[h]+=1
    return cnt
def all_controls():
    n=0
    for L in range(2,10):
        for k in (1,2,3,4,5,6,7,9,12):
            a,b=twisted(L,1,k),twisted(L,-1,k)
            cl=[(a if h%2 else b)[h] for h in range(L+1)]
            assert cl==repeated_word_counts(L,k),(L,k,cl)
            n+=L+1
    print("cyclic sliding-word counts vs integer twisted characteristic coefficients:",n)
def numeric():
    import numpy as np, mpmath as mp
    mp.mp.dps=70
    for L in range(2,81):
        coeff=lambda v:[1,-1]+[0]*(L-2)+[v]
        base=[sorted(abs(np.roots(coeff(c))),reverse=True) for c in (1,-1)]
        a=[float(np.prod(base[h%2][:h])) for h in range(L+1)]
        for h in range(L-1):
            x=3*(h+1)-(L+1); v=a[h+2]-a[h]
            assert (abs(v)<1e-9 if x==0 else v*x<0),(L,h,x,v)
        assert a.index(max(a))==(L+2)//3
    print("floating trend/maximum illustration: 2 <= L <= 80")
    def w(L,t):
        N=mp.mpf(L)-1
        u=mp.lambertw(N)+1j*t
        for _ in range(14):
            e=mp.expm1(u/N)
            u-=(u+mp.log(e)-1j*t)/(1+(1+e)/(N*e))
        return u
    for L in (10**3,10**6,10**12,10**30):
        H=4; N=mp.mpf(L)-1
        d=H*w(L,0).real-sum(w(L,mp.pi*j).real for j in range(1-H,H,2))
        scaled=d*w(L,0).real**2/(mp.pi**2*H*(H**2-1)/6)
        print("L",L,"dilute exclusion loss/leading term",mp.nstr(scaled,12))
if __name__=="__main__":
    all_controls()
    if "--numeric" in sys.argv:numeric()
