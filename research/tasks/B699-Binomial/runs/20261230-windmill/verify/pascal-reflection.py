"""Finite checks for two *fixed* Pascal colors and their row-reflection horizons.
Run: python3 pascal-reflection.py. No nonstandard dependencies."""
from math import comb, sqrt
from fractions import Fraction
from itertools import count
def vp(x,p):
    assert x>0 and p in (3,5)
    k=0
    while x%p==0:
        k+=1; x//=p
    return k
def W(N,p):
    q=p**vp(N,p)
    return q*((N//q)%p)
def radius(C,p):
    return 0 if C==0 else max(1,W(C+1,p)-1)
def bucket(H,p):
    q=1
    while q*p<=H: q*=p
    return p*q,[u*q for u in range(p) if u==0 or u>H//q]
def density(H):
    m,a=bucket(H,3); n,b=bucket(H,5)
    return Fraction(len(a)*len(b),m*n)
def main():
    checks=0
    P={p:[[vp(comb(n,j),p) for j in range(n+1)] for n in range(241)] for p in (3,5)}
    for C in range(121):
        for p in (3,5):
            g=P[p][C]
            obs=C
            for n in range(C+1):
                U=P[p][n]; V=P[p][2*C-n]
                v0=U[0]+V[C]
                flat=True
                for j in range(n+1):
                    v=U[j]+V[C-j]
                    assert v+g[n]==v0+g[j]+g[n-j]
                    checks+=1
                    flat=flat and v==v0
                if not flat: obs=min(obs,n-1)
            assert obs==radius(C,p)
    # Check the product law over full periods by enumeration, with no sample of size >2e5.
    pairs=0
    for H in range(2,122):
        q,A=bucket(H,3); r,B=bucket(H,5)
        obs=sum(min(radius(N-1,3),radius(N-1,5))>=H for N in range(1,1+q*r))
        assert obs==len(A)*len(B)
        pairs+=q*r
    for X in (80,901,8000,17771):
        R=[min(radius(N-1,3),radius(N-1,5)) for N in range(1,X+1)]
        for H in range(2,1+int(sqrt(8*X))):
            assert abs(sum(v>=H for v in R)-X*density(H))<=8
    print(f'row-entry identities: {checks}; reflection centers per color: 121')
    print(f'complete-period trials: 120; centers across periods: {pairs}')
    print('finite-window error bounds checked on 4 initial segments')
if __name__=='__main__': main()