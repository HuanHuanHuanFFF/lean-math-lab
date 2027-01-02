#!/usr/bin/env python3
"""Independent finite checks of the gamma/negative-binomial smoothing identity (3,5)."""
from fractions import Fraction as F
from math import pi,sin,cos
def raw(N,a,b):
    def cut(m):
        r=N%m
        # Center the indicator by its one-period mean, even when N<m.
        return [((int(j%m>=r)*m-(m-r)) if r else 0) for j in range(N)]
    return F(sum(x*y for x,y in zip(cut(a),cut(b))),a*b)
def geometric_exact(a,b,z):
    # N*E[f_a f_b] is periodic in N modulo a*b, using coprimality.
    terms=[raw(N,a,b) for N in range(1,a*b+1)]
    for N in range(1,min(16,a*b)):
        assert raw(N+a*b,a,b)==terms[N-1]
    acc=F(0)
    for elem in reversed(terms):acc=elem+z*acc
    return (1-z)**2*acc/(1-z**(a*b))
def spectral(a,b,z):
    u=(1-z)**2;v=4*z
    def den(t):return u+v*sin(t)**2
    out=0
    for k in range(1,(a+1)//2):
      for l in range(1,(b+1)//2):
        A,B=pi*k/a,pi*l/b;S=A+B;D=A-B
        out+=2*u/(a*b)*(1/den(S)+2*v*cos(D)*cos(A)*cos(B)/(den(D)*den(S))+(u+v)/(den(A)*den(B)))
    return out
def main():
    c=0
    for a in [3,9,27]:
      for b in [5,25]:
        for z in [F(1,2),F(3,4),F(15,16),F(64,65)]:
            ref=geometric_exact(a,b,z);ap=spectral(a,b,float(z))
            assert ref>0 and abs(float(ref)-ap)<2e-12,(a,b,z,ref,ap);c+=1
    print(c,"strictly positive exact rational geometric-weight sums; full positive Fourier kernel agrees to 2e-12.")
if __name__=="__main__":main()