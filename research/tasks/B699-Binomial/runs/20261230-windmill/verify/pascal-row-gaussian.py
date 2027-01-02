#!/usr/bin/env python3
"""Exact moment/rectangle controls and illustrative Gaussian diagnostics; Python standard library."""
from fractions import Fraction as F
from math import comb,sqrt,pi,exp
def digits(p,n):
    a=[]
    while n:
        n,r=divmod(n,p);a.append(r)
    return a
def vp(p,n):
    assert n>0
    k=0
    while not n%p:k+=1;n//=p
    return k
def value(p,n,j):
    assert 0<=j<=n
    return (sum(digits(p,j))+sum(digits(p,n-j))-sum(digits(p,n)))//(p-1)
def step(p,ds):
    h={(0,0):1}
    for d in ds:
        g={}
        for (b,k),v in h.items():
            for e,c in ((0,d+1-b),(1,p-1-d+b)):
                if c:g[e,k+e]=g.get((e,k+e),0)+c*v
        h=g
    return h
def calc(p,n):
    ds=digits(p,n);L=len(ds);q=F(1,p);qpow=[q**i for i in range(L+1)]
    means=[];u=0
    for d in ds:
        u=(p-1-d+u)*q;means.append(u)
    v=[a*(1-a) for a in means]
    mean=sum(means);var=sum(v[i]*qpow[j-i]*(2 if j!=i else 1) for i in range(L) for j in range(i,L))
    cov=sum(v[i]*qpow[L-1-i] for i in range(L))
    kum=sum(v[i]*(1-2*means[j])*qpow[L-1-i]*(1 if i==j else 2) for i in range(L) for j in range(i,L))
    cm=mean-cov/(1-u);cv=var-kum/(1-u)-(cov/(1-u))**2
    assert (p-1)*mean==L*(p-1)-sum(ds)-u
    return cm,cv
def histcheck(p,n):
    h=step(p,digits(p,n))
    def mean(f):
        return F(sum(f(x)*c for (e,x),c in h.items() if e==0),n+1)
    assert [(e,x) for e,x in h if e not in (0,1)]==[]
    assert sum(c for (e,_),c in h.items() if e==0)==n+1
    y,z=calc(p,n)
    assert (y,z)==(mean(lambda a:a),mean(lambda a:a*a)-y*y)
    if n<=100:
        from collections import Counter
        assert Counter(vp(p,comb(n,j)) for j in range(n+1))=={x:c for (e,x),c in h.items() if e==0}
def main():
    for p in (2,3,5):
        for n in range(1,451):histcheck(p,n)
    print("1350 exact conditional means/variances; 300 complete literal-binomial row histograms")
    count=0
    for p in (2,3,5):
        for t in range(1,4):
            Q=p**t
            for H in (1,2,5,9):
                for A in range(H):
                    for r in sorted({0,1,Q//2,Q-1}):
                        n=H*Q+r
                        for v in range(Q):
                            assert value(p,n,A*Q+v)==value(p,H,A)+value(p,Q+r,v)+(vp(p,H-A) if v>r else 0)
                            count+=1
    print("actual aligned-block identities",count)
    # Enumerate all good three-digit words proving local unit lattice noise.
    ctr=0
    for p in (2,3,5,7):
        for a in range(p):
          for b in range(p):
           for c in range(p):
            interior=0<b<p-1
            if not(interior or (a,b) in [(0,p-1),(p-1,0)]):continue
            l=1 if a==0 else a-1
            r=1 if c==0 else c-1
            u,v=(b-1,b+1) if interior else ((p-2,p-1) if b==p-1 else (0,1))
            for inc in (0,1):
                pair=[]
                for m in (u,v):
                    bit=inc;total=0
                    for col,row in zip((l,m,r),(a,b,c)):
                        bit=int(col>row or (col==row and bit));total+=bit
                    pair.append((total,bit))
                assert pair[1]==(pair[0][0]+1,pair[0][1]);ctr+=1
    print("uniform block smoothing certificates",ctr)
    for p in (2,3,5):
        for L in (40,80,160):
            ds=[(i*i+i+1)%p if p!=2 else i%2 for i in range(L)];ds[-1]=max(1,ds[-1])
            h=step(p,ds);N=sum(c for (e,k),c in h.items() if e==0)
            m=sum(F(k*c,N) for (e,k),c in h.items() if e==0);v=sum(F(c,N)*(k-m)**2 for (e,k),c in h.items() if e==0)
            m=float(m);sd=sqrt(float(v))
            err=max(abs(sd*h.get((0,k),0)/N-exp(-((k-m)/sd)**2/2)/sqrt(2*pi)) for k in range(L+1))
            print("local normal diagnostic",p,L,round(sd,3),round(err,6))
if __name__=="__main__":main()