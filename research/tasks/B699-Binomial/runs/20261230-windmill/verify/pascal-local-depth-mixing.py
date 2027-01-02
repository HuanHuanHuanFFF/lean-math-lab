#!/usr/bin/env python3
"""Finite exact local deficit tails and critical-scale controls; only primes 3 and 5."""
from math import comb
from fractions import Fraction as F

def vp(x,p):
    assert x>0
    v=0
    while x%p==0:x//=p;v+=1
    return v
def digs(x,p,k):
    out=[]
    for _ in range(k):
        x,d=divmod(x,p);out.append(d)
    return out
def low_borrows(n,j,p,k):
    b=cost=0
    for a,d in zip(digs(n,p,k),digs(j,p,k)):
        b=int(d+b>a); cost+=b
    return cost

def local(p,n,k):
    r=n%p;d=int(p==3)
    if r>2 or n==r:return 0
    t=vp(n-r,p)
    if not 0<t<k:return 0
    digits=digs(n,p,k);D=sum(z<p-1 for z in digits[t:])
    q=p**k;tot=0
    for loss in range(1,t-d+1):
        actual=sum(t-d-low_borrows(n,j,p,k)>=loss for j in range(q))
        bound=F((r+1)*q,p**(d+loss))*(1-F(p-1,p*p))**D
        assert actual<=bound,(p,n,k,loss,actual,bound)
        # tighter row-digit-specific product, no independence assumption on different colors
        tight=F((r+1)*q,p**(d+loss))
        for z in digits[t:]:tight*=1-F((p-1)*(p-1-z),p*p)
        assert actual<=tight<=bound
        tot+=1
    return tot

def crt_res(a,mod,b,mod2):
    return a + mod*((b-a)*pow(mod,-1,mod2)%mod2)
def first(a,m,x):return x+(a-x)%m

def boundary(hh):
    q3=3**hh; q5=5
    while q5<q3:q5*=5
    U=q3*q5
    h=(3*(4*U)**3).bit_length(); B=1<<h
    a=crt_res((-7*pow(B,-1,q3))%q3,q3,(-3*pow(B,-1,q5))%q5,q5)
    u=first(a,U,U)
    if not u%2:u+=U
    n=B*u;assert (n&-n)==B and 3*u**3<B and U<=u<3*U
    assert n%q3==q3-7 and n%q5==q5-3
    assert vp(n-n%3,3)-1==vp(n-n%5,5)==1
    count=0
    for j in range(4,q3//2+1):
        both=j%9<3 and j%5<3
        if both:
            assert low_borrows(n,j,3,hh+2)==0
            assert low_borrows(n,j,5,q5.bit_length()+1)==0
            count+=1
    return q3,n.bit_length(),count
def main():
    tests=0;direct=0
    for p in (3,5):
        for n in range(4,151):
            for k in range(2,6 if p==3 else 5):tests+=local(p,n,k)
            for j in range(n+1):
                assert low_borrows(n,j,p,n.bit_length())==vp(comb(n,j),p)
                direct+=1
    print('exact low-block tail tests',tests,'ordinary binomial controls',direct)
    for h in (4,5,6,7,8):print('two-color sharpness: W, row bits, both missing in [4,W/2]',*boundary(h))
if __name__=='__main__':main()
