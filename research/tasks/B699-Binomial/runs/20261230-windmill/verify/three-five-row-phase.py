"""A frozen witness to a logarithmic interval. Only exact rational arithmetic;
the integers 3^k and 5^(60m) are never expanded. Python 3 stdlib."""
from fractions import Fraction as F

def ln_bounds(u, N=180):
    x = F(u-1,u+1); x2=x*x
    term=x
    lo=F(0)
    for n in range(N):
        lo+=2*term/(2*n+1)
        term*=x2
    return lo,lo+2*term/((2*N+1)*(1-x2))

if __name__=="__main__":
    m=11744783379365907685261
    k=1032347799440344092633813
    M=2**61
    a,b=ln_bounds(2); c,d=ln_bounds(5); e,f=ln_bounds(3)
    lo=61*a+60*m*c-k*f
    hi=61*b+60*m*d-k*e
    assert 0<lo<=hi<1
    # For z in [lo,hi], z-z²/2 <= 1-e^-z <= z.
    lower=M*(lo-hi*hi/2); upper=M*hi
    assert F(4999,10000)<lower<=upper<F(1,2)
    print("m =",m,"k =",k)
    print("proved: 4999/10000 < (2^61 * 5^(60m) - 3^k)/5^(60m) < 1/2")
    # Non-vacuous small examples checked directly with the actual integer binomials.
    from math import comb
    tested=0
    for n in range(8,1001):
        if n%9>=3 or n%5: continue
        p=1
        while p*3 <= n: p*=3
        L=1
        while n%(5*L)==0: L*=5
        r=n-p
        if r>=L or r>=p: continue
        for j in range(4,n//2+1):
            fixed=3 if j>r else 5
            assert comb(n,3)%fixed==comb(n,j)%fixed==0
            tested+=1
    print("individual fixed-color column tests on small rows:",tested)
