"""Finite checks for full-row bounds from sparse automatic intersections.
These do not enumerate the global exceptional sets or prove the external theorem."""
from math import comb, prod
from fractions import Fraction as F

def digits(n,p):
    out=[]
    while n:
        n,d=divmod(n,p);out.append(d)
    return out or [0]

def bound(n,p,a):
    w=digits(n,p);D=sum(d!=p-1 for d in w)
    # Upper bound on #j in 0..n with fewer than a carries. Full strings of
    # this length with few raw digit mismatches stochastically dominate survivors.
    U=sum(F(comb(D,k)*(p-1)**(D-k),p**D) for k in range(min(a-1,D)+1))
    return p**len(w)*U

def tests():
    tested=0
    for n in range(1,251):
        row=[comb(n,j) for j in range(n+1)]
        for p in (3,5):
            w=digits(n,p)
            assert sum(c%p!=0 for c in row)==prod(d+1 for d in w)
            for a in (1,2,3,5):
                assert sum(c%p**a!=0 for c in row)<=bound(n,p,a)
                tested+=1
    for t in range(1,20):
        n=5**(6*t+1)-3;m=3**(4*t+3)-7
        assert (n%9,n%5)==(2,2) and (m%9,m%5)==(2,0)
        assert prod(d+1 for d in digits(n,5))==3*5**(6*t)
        assert prod(d+1 for d in digits(m,3))==3**(4*t+2)
    for r in range(3):
        for s in range(3):
            if F(r+1,9)>F(s+1,5):
                w=[(3,9*3**k-9+r, (r+1)*3**k) for k in range(1,50)]
            else:
                w=[(5,a*5**(k+1)-5+s,(s+1)*a*5**k)
                   for a in (1,3) for k in range(1,50)]
            w=[(p,n,h) for p,n,h in w if (n%9,n%5)==(r,s)]
            assert len(w)>=7 and all(prod(d+1 for d in digits(n,p))==h for p,n,h in w)
    print("Nine residue-class spectral endpoints: exact attaining digit patterns checked")
    print("Full-row exact comparisons at fixed powers 3,5:",tested)
    # A bounded experiment about maximum of min individual survival fractions,
    # not about the last possible exception over infinitely many rows.
    for N in (100,1000,10000,100000):
        best=max((min(F(prod(d+1 for d in digits(n,p)),n+1) for p in (3,5)),n)
                 for n in range(N,2*N))
        print("N",N,"maximum min(s3,s5) attained at n",best[1], ":",best[0])
if __name__=="__main__":tests()