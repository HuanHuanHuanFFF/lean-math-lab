"""Exact low-mask checks. No inference about other primes or all columns."""
from fractions import Fraction
from math import comb

def lift(z,A,w,B):return z+A*((w-z)*pow(A,-1,B)%B)
def pceil(p,H):
    v=1
    while v<H:v*=p
    return v
def cover(p,n,j):
    # Lucas nonvanishing, for large rows; small checks below instead use math.comb
    while j:
        if j%p>n%p:return False
        n//=p;j//=p
    return True
def low_period(p,d):
    T=pceil(p,d)
    return T,[t for t in range(T) if cover(p,T-d,t)]
def test():
    tested=0
    for H in (10,21,46,90,120):
        A=pceil(3,H);B=pceil(5,H);P=A*B
        h=(200*P**3-1).bit_length()
        for r in range(3):
            for s in range(3):
                residue=lift(r-9,A,s-5,B)%P
                u=residue*pow(pow(2,h,P),-1,P)%P
                u=u+P if (u+P)%2 else u+2*P
                n=(2**h)*u
                assert P<=u<3*P and u%2 and 3*u**3<2**h
                assert n%9==r and n%5==s
                assert h>=1 and comb(n,3)%15==0
                for j in range(4,H):
                    expect=j%9<=r and j%5<=s
                    assert (comb(n,j)%3!=0 and comb(n,j)%5!=0)==expect
                    tested+=1
    square=0
    # Three small bounded blocks satisfying the range and the required high digits;
    # enumerate at most 1600 points near sqrt(n), any larger examples use Lucas.
    for L,K in [(5,3),(13,9),(29,19)]:
        A=3**L;B=5**K
        assert L%4==1 and K%2==1
        if max(A,B)>=2*min(A,B):continue
        for r in range(3):
            for s in range(3):
                d=(-lift(r,9,s,5))%45 or 45;n=A*B-d
                T3,lo3=low_period(3,d);T5,lo5=low_period(5,d)
                assert n%9==r and n%5==s and comb(n,3)%15==0
                for j in range(max(A,B),min(2*min(A,B),max(A,B)+1600)):
                    got=cover(3,n,j) and cover(5,n,j)
                    want=(j%T3 in lo3) and (j%T5 in lo5)
                    assert j*j>=n and j*2<=n and got==want
                    if n<100000:assert got==(comb(n,j)%3!=0 and comb(n,j)%5!=0)
                    square+=1
    assert square>0
    print(tested,"cubic-shaped prefix columns checked with ordinary binomial coefficients;",
          square,"square-root band checks.")
if __name__=="__main__":test()
