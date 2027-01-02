#!/usr/bin/env python3
"""Fixed central sextic: independent rational, local and geometric identities.
The test cases are algebra controls, not claimed bad Pascal pairs."""
from fractions import Fraction as Q
from math import gcd
def f(n,d):
    y=d*d
    A=y-3*n+2
    return A*((y+n-2)*A+4*(n-2)*(n-1)**2)
def val2(x):
    def v(a):return (abs(a)&-abs(a)).bit_length()-1
    assert x
    return v(x.numerator)-v(x.denominator)
def check():
    mid=out=curve=dyad=0
    for m in range(3,130,2):
      for h in range(1,5):
       n=2+m*h
       for s in range(1,23):
        for r in (-2,0,2):
          d=r+s*m
          assert f(n,d)%(m*m)==0
          if r:out+=1
          else:mid+=1
    for n in range(8,111,4):
      for d in range(0,n+1,2):
        z=n-2; x=Q(d*d-1,n-1)
        k=Q(f(n,d),(n-1)**3*z*z)
        assert k*z*z==(x-3)**2*(x+1)+4*z*(x-3) and k and x!=3
        Y=k*z/(x-3)-2
        assert Y*Y==4+k*(x+1)
        assert k*k*n==(Y+2)*(Y*Y-4-4*k)+2*k*k
        G=Y**3-2*Y**2-(5*k+4)*Y+k*k+10*k+8
        assert k**3*d*d==(Y+2)**2*G
        assert -k*k*(27*k*k-140*k-144)!=0
        curve+=1
    for h in range(3,17):
     for u in range(1,38,2):
      n=(1<<h)*u;v=u//gcd(3,u)
      for t in range(0,h-1):
       if h<=2*t+2:continue
       for ds in (1,3,5,7,11):
        d=(2<<t)*v*ds
        k=Q(f(n,d),(n-1)**3*(n-2)**2)
        assert val2(k)==1 and val2(k-6)==2*t+2
        assert (k-6).numerator%v==0
        dyad+=1
    print("central/outer second-order labels, curve identities, exact dyadic controls:",mid,out,curve,dyad)
if __name__=="__main__":check()
