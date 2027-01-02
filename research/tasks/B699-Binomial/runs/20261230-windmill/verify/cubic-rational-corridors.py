#!/usr/bin/env python3
"""Exact identity and integral-quotient controls; never enumerate common-prime witnesses."""
from math import comb,gcd
from itertools import product

def L(a,b,r): return (b*r-a)*(b*r-a-b)
def prod(seq):
    y=1
    for x in seq:y*=x
    return y
def independent(n,j,a,b):
    c=n-j; E=b*j-a*n; u,v=b-a,-a
    direct=6*sum(comb(j,3-k)*comb(c,k)*u**(3-k)*v**k for k in range(4))
    power=lambda s:j*u**s+c*v**s
    assert power(1)==E and direct==E**3-3*E*power(2)+2*power(3)
    ell=3; T=ell*a*(b-a)
    F=lambda X:prod(X-ell*L(a,b,r) for r in range(3))
    assert F(T)==8*ell**3*a**3*(b-a)**3
    assert L(a,b,1)<L(a,b,0)<L(a,b,2)
def run():
    dirs=[(a,b) for b in range(3,15) for a in range(1,(b+1)//2)
          if 2*a<b and gcd(a,b)==1]
    counts=[0,0,0]
    for n in range(8,100):
      for j in range(4,n//2+1):
       for a,b in dirs:
        independent(n,j,a,b);counts[0]+=1
    for n in range(8,1601,4):
      u=n//(n&-n);v=u//gcd(3,u);M=(n-2)//2
      for j in [0,n,n*(n-1)*(n-2),*range(4,n//2+1)]:
       # Nonphysical points above exercise the exact congruence identities;
       # no physical counterexample is presupposed or reported.
       if 3*j*(j-1)%(n-1) or j*(j-1)*(j-2)%M:continue
       for a,b in dirs[:8]:
        E=b*j-a*n; X,rem=divmod(3*(E+a)*(E+a-b),n-1);assert not rem
        F=prod(X-3*L(a,b,r) for r in range(3))
        k,rem=divmod(F,M);assert not rem;counts[1]+=1
        if j%v==0:
         assert (k+8*27*a**3*(b-a)**3)%v==0;counts[2]+=1
    assert all(counts);print("moment identities / integral cubic labels / row congruences:",counts)
if __name__=="__main__":run()
