#!/usr/bin/env python3
"""Integer-only checks for the third-index dyadic shelves. No large binomials or prime search.
Each sampled n has a theorem for all j: the numerical checks verify construction parameters,
not that all j on enormous rows have been individually tested.
Python 3.8+; run: python3 verify/cubic-dyadic-shelves.py
"""
from math import gcd
def next3(x):
    n,k=1,0
    while n<=x: n*=3;k+=1
    return n,k
def covered(n,p,u):
    r=n-p
    return 0<=r<p and n%9<3 and n%u==0 and gcd(u,6)==1 and 13824*r**3<u**4*n**2
def run():
    E=11790184577799450709873220189191385701073557653253933439647744
    U=2016792912961
    P=3**128
    r=E-P
    assert E==2**162*U and E.bit_length()==203 and covered(E,P,U)
    assert 18*r*r*(r-1)**2>(E-2)*(E-1)**2
    # On small rows validate the alternative directly with Pascal arithmetic:
    # remove powers of two from binomial(n,3), check existence by gcd without finding a prime.
    from math import comb
    checked=rows=0
    for n in range(8,600):
        q=comb(n,3)
        while q%2==0:q//=2
        p=1
        while 3*p<=n:p*=3
        u=n
        for prime in (2,3):
            while u%prime==0:u//=prime
        if covered(n,p,u):
            rows+=1
            for j in range(4,n//2+1):
                assert gcd(q,comb(n,j))>1
                checked+=1
    sample=0;full=0
    for m in range(5,101):
        B=2**m;D=B**12;P,k=next3(B**15);N=B*B//512
        ids=range(N) if m<=10 else sorted({0,1,N//2,N-2,N-1})
        prev=-1
        for t in ids:
            u=18*(P//(18*D)+1+t)+1;n=D*u
            assert n>prev and covered(n,P,u)
            assert n%9==1 and u%2==1 and B**15<n<=4*B**15 and B**3<=u<=4*B**3
            sample+=1;prev=n
        if m<=10:full+=N
    print('small rows:',rows,'direct original columns:',checked)
    print('exponent blocks: 96; checked family parameters:',sample,'exhaustive first six blocks:',full)
    print('203-bit E: new hypotheses pass; older single-endpoint criterion fails')
if __name__=='__main__':run()
