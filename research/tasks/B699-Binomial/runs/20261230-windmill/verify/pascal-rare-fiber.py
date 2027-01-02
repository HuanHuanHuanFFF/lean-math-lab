#!/usr/bin/env python3
"""Actual fixed-color lower-tail residue distributions, exact until decimal display.
No large Pascal row is enumerated; all residue/valuation counts below are integer counts."""
from collections import Counter,defaultdict
from math import comb
from decimal import Decimal as D, getcontext
getcontext().prec=40
def digits(n,p):
    r=[]
    while n:r.append(n%p);n//=p
    return r or [0]
def val(n,p):
    assert n>0
    v=0
    while n%p==0:v+=1;n//=p
    return v
def literal(n,p,K,M):
    z=Counter()
    for j in range(n+1):
        if val(comb(n,j),p)<=K:z[j%M]+=1
    return [z[i] for i in range(M)]
def lower(n,p,K,M):
    dist={(0,0,0):1};w=1
    for d in digits(n,p):
        nxt=defaultdict(int)
        for (prev,c,r),cnt in dist.items():
            for x in range(p):
                b=int(x+prev>d)
                if c+b<=K:nxt[b,c+b,(r+w*x)%M]+=cnt
        w=w*p%M;dist=nxt
    z=[0]*M
    for (b,c,r),cnt in dist.items():
        if not b:z[r]+=cnt
    return z
def trace_freedom(n,p,j):
    prev=0;F=0
    for d in digits(n,p):
        x=j%p;j//=p;b=int(x+prev>d)
        width=(p-1-d+prev if b else d+1-prev)
        assert width>=1
        F+=int(width>=2);prev=b
    assert not prev
    return F
def controls():
    t=0;u=0;sharp=0
    for n in range(3,151):
      for p,M in ((3,5),(5,9)):
        ds=digits(n,p);s=sum(d>0 for d in ds)
        freedoms=Counter(trace_freedom(n,p,j) for j in range(n+1))
        for f in range(min(8,len(ds)+1)):
            bound=p**f*comb(2*s+1+f,f)
            assert sum(v for k,v in freedoms.items() if k<=f)<=bound;u+=1
        for K in range(min(5,len(ds))+1):
            assert lower(n,p,K,M)==literal(n,p,K,M);t+=1
    for w in (3,5):
      d=int(w==3)
      for ell in (1,2):
        E=d+ell
        for m in range(E+1,E+5):
          for r in range(3):
            n=w**m-w**E+r
            h=val(comb(n,3),w)
            assert h==ell
            ds=digits(n,w)
            for j in range(n+1):
                # independent Lucas test for zero depth
                x=j;ok=True
                for a in ds:
                    if x%w>a:ok=False
                    x//=w
                assert ok==(j%w**E<=r);sharp+=1
    return t,u,sharp
def summary(h):
    n=2**h
    for p,other,M in ((3,5,5),(5,3,9)):
        r=n%other;t=val(n-n%p,p);K=t-int(p==3)-1
        assert n%3<3 and n%9<3 and n%5<3 and K>=0
        z=lower(n,p,K,M);tot=sum(z)
        # Sufficient mask only: true loss in the other color can be smaller.
        bad=sum(z[:r+1])
        print("h,p,K,M; selected fraction; mask fraction; residual to uniform:",
              h,p,K,M,format(D(tot)/D(n+1),".5e"),format(D(bad)/D(tot),".15f"),
              format(abs(D(M*bad-(r+1)*tot)/D(M*tot)),".5e"))
if __name__=="__main__":
    print("literal tail tables, freedom inequalities, sharp whole-row mask cells:",controls())
    for h in (60,600,1200):summary(h)
