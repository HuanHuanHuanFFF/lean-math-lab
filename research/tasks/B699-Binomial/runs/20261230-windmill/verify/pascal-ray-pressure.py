#!/usr/bin/env python3
"""Exact rational transfer bounds for same-row losses at fixed rational slopes.
Uses named 3/5 only; no general prime-witness search. Python standard library."""
from fractions import Fraction as F
from math import comb,gcd,log
from bisect import bisect_right
from collections import Counter
from itertools import product

class UniformRay:
    def __init__(self,p,A,B):
        C=B-A; self.p=p; self.D=(A,C,B)
        cuts=sorted({F(j,D) for D in self.D for j in range(D+1)})
        self.cuts=cuts; self.n=len(cuts)-1
        self.S=[self.state(x) for x in cuts[:-1]]
        mids=[(a+b)/2 for a,b in zip(cuts,cuts[1:])]
        self.mask=[(s[2]-s[1]-s[0]) for s in self.S]
        assert all(z in (0,1) for z in self.mask)
        self.adj=[[(bisect_right(cuts,(x+d)/p)-1) for d in range(p)] for x in mids]
        for i,row in enumerate(self.adj):
            for d,j in enumerate(row):
                assert self.S[j]==tuple((D*d+a)//p for a,D in zip(self.S[i],self.D))
                assert (cuts[i]+d)/p>=cuts[j] and (cuts[i+1]+d)/p<=cuts[j+1]
                assert j==self.n-1-self.adj[self.n-1-i][p-1-d]
                assert self.mask[j]+self.mask[self.n-1-j]==1
        # Stationarity of interval lengths, not the uniform law on states.
        widths=[b-a for a,b in zip(cuts,cuts[1:])]
        check=[F(0)]*self.n
        for i,row in enumerate(self.adj):
            for j in row:check[j]+=widths[i]/p
        assert check==widths
        assert sum(a*b for a,b in zip(widths,self.mask))==F(1,2)
    def state(self,x):
        return tuple(int(a*x//1) for a in self.D)
    def bounds(self,t,steps=90):
        # t rational; clear the same denominator on every edge.
        v=[1]*self.n
        a,b=t.numerator,t.denominator; weights=[(b,a)[w] for w in self.mask]
        def mv(v):return [sum(weights[k]*v[k] for k in row) for row in self.adj]
        for _ in range(steps):v=mv(v)
        w=mv(v);q=[F(x,b*y) for x,y in zip(w,v)]
        return min(q),max(q)
    def real_depth(self,q):
        p=self.p;s=(0,0,0);k=0
        while q or any(s):
            d=q%p;q//=p;s=tuple((a+D*d)//p for a,D in zip(s,self.D))
            k+=s[2]-s[1]-s[0]
        return k
    def depth_poly(self,k):
        """Independent whole-block exact multiplicities, including high carry flush."""
        tr=Counter({(0,0):1})
        for t in range(k):
            nex=Counter()
            for (i,v),w in tr.items():
                for j in self.adj[i]:nex[j,v+self.mask[j]]+=w
            tr=nex
        out=Counter()
        for (i,v),w in tr.items():
            while i:
                i=self.adj[i][0];v+=self.mask[i]
            out[v]+=w
        return out

def val(p,u):
    k=0
    while u and u%p==0:k+=1;u//=p
    return k

def nd(p,n,j):
    # Kummer by modular inequalities independently of the matrix.
    z=0;f=p
    while f<=n:
        z+=(j%f>n%f);f*=p
    return z

def verify():
    count=0; spec=0; shifts=0
    for p in (3,5):
        for B in range(3,12):
            for A in range(1,(B+1)//2):
                if gcd(A,B)>1:continue
                r=UniformRay(p,A,B)
                for q in range(250):
                    h=val(p,comb(B*q,A*q))
                    assert h==nd(p,B*q,A*q)==r.real_depth(q);count+=1
                for k in (1,2,3,4):
                    assert r.depth_poly(k)==Counter(nd(p,B*q,A*q) for q in range(p**k))
                    spec+=1
                # For bounded affine offsets the recurrence with different
                # initial floors still recovers the entire ordinary coefficient.
                for a,c in [(1,0),(0,2),(3,1),(6,5)]:
                    for q0 in range(60):
                        q=q0;s=(a,c,a+c);v=0
                        while q or any(s):
                            d=q%p;q//=p;s=tuple((x+D*d)//p for x,D in zip(s,r.D))
                            v+=s[2]-s[1]-s[0]
                        assert v==val(p,comb(B*q0+a+c,A*q0+a));shifts+=1
    print("full integer binomials:",count,"whole block histogram checks:",spec,"shifted direct integer checks:",shifts)

def fmt(x,ceil=False):
    n=x.numerator*10**8;d=x.denominator
    return (n+d-1)//d if ceil else n//d

def report():
    for p,A,B in [(3,13,40),(5,31,156),(3,1,3),(5,1,5),(3,1,5),(5,1,3)]:
        r=UniformRay(p,A,B);w=F(1,p);lo,hi=r.bounds(w,180)
        # Compare with an unrelated rational weight and the exact complement law.
        a,b=r.bounds(1/w,180)
        assert lo<=w*b and w*a<=hi
        # Three-point slope secant enclosure for the tilted carry fraction,
        # using convexity in log weight. Floats here are for display only.
        step=F(10001,10000)
        u,v=r.bounds(w/step,180);x,y=r.bounds(w*step,180)
        beta0=log(float(lo/v))/log(float(step));beta1=log(float(y/lo))/log(float(step))
        print("p,A,B,states",p,A,B,r.n,"lambda*1e8 outward",fmt(lo),fmt(hi,True),
            "loss exponent %.8f"%(1-log(float((lo+hi)/2),p)),"depth/log-width (indicative)",round(beta0,5),round(beta1,5))
if __name__=="__main__":verify();report()