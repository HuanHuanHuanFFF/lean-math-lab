#!/usr/bin/env python3
"""Exact integer checks for cutoff paths and their central bridges. No external package.
The bridge shapes in the table are illustrations, not a limit-law proof."""
from fractions import Fraction as F
from collections import Counter,defaultdict
from itertools import combinations_with_replacement,product
from math import comb

def words(p,n):
    z=[]
    while n:z.append(n%p);n//=p
    return z or [0]
def paths(p,d,x,start=0):
    bits=[];b=start
    for t in d:
        a=x%p;x//=p
        b=int(a>t or (a==t and b));bits.append(b)
    return bits
def val(p,n):
    v=0
    while n%p==0:v+=1;n//=p
    return v
def dist(p,d,initial=0):
    a={(0,initial):1}
    for t in d:
        b=defaultdict(int)
        for (s,k),w in a.items():
            b[s,0]+=(t+1-k)*w
            b[s+1,1]+=(p-1-t+k)*w
        a={k:v for k,v in b.items() if v}
    return a
def split_table(p,d,k):
    low=dist(p,d[:k]);high=[dist(p,d[k:],b) for b in (0,1)]
    z=Counter()
    for (r,b),w in low.items():
      for (v,e),u in high[b].items():
        if not e:z[r,r+v]+=w*u
    return z
def small():
    moments=0;partitions=0;examples=0
    for p,Lmax in [(2,4),(3,3),(5,2)]:
      for L in range(1,Lmax+1):
        for d in product(range(p),repeat=L):
          if not d[-1]:continue
          n=sum(v*p**i for i,v in enumerate(d))
          B=[paths(p,d,x) for x in range(p**L)]
          mu=[F(sum(r[i] for r in B),len(B)) for i in range(L)]
          A=[v*(1-v) for v in mu]
          Y=[[b-t for b,t in zip(r,mu)] for r in B];inv=F(1,p)
          for i,j,k,l in combinations_with_replacement(range(L),4):
            value=sum(r[i]*r[j]*r[k]*r[l] for r in Y)/len(Y)
            predicted=inv**(l-i)*(1-2*mu[j])*(1-2*mu[k])*A[i]+inv**(j-i+l-k)*A[i]*A[k]
            assert value==predicted;moments+=1
          for k in range(L+1):
            z=split_table(p,d,k)
            literal=Counter((sum(B[j][:k]),val(p,comb(n,j))) for j in range(n+1))
            assert z==literal;partitions+=1
          examples+=1
    return examples,moments,partitions
def frac_mom(a):
    N=sum(a.values());mu=F(sum(k*z for k,z in a.items()),N)
    return mu,F(sum(k*k*z for k,z in a.items()),N)-mu*mu
def central(p,L):
    # Constant middle digit, with the final legal bit fixed to zero.
    t=(p-1)//2;d=[t]*L;z=split_table(p,d,L//2);law=Counter()
    for (r,m),x in z.items():law[m]+=x
    mu,var=frac_mom(law);m=round(mu)
    prefix=Counter({r:x for (r,a),x in z.items() if a==m})
    m1,v1=frac_mom(prefix)
    assert sum(prefix.values())==law[m]
    return float(mu),float(var),m,float(m1),float(v1/var)
if __name__=='__main__':
    print("words, four-point moments, true-row split tables:",small())
    for p in (3,5):
      for L in (40,80,160,320):
        print("p,L, mean, variance, pinned level, low mean, low/whole variance:",p,L,
              *(round(x,7) for x in central(p,L)))
