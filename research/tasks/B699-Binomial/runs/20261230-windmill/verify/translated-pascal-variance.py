#!/usr/bin/env python3
"""Independent exact checks for variance, finite digit transforms and translation phase.
Only fixed ternary digits; no statistical significance claims or random samples."""
from math import gcd,comb
from fractions import Fraction as F
from itertools import product
from collections import Counter
def red(a):
    while not a%3:a//=3
    return a
def height(a):
    r=0
    while not a%3:r+=1;a//=3
    return r
def spectrum(u,v):
    g=gcd(u,v);u//=g;v//=g;a,b,c=map(red,(u,v,u+v))
    return F(1,2)+F(c-a-b,3*a*b*c)
def ds(x,m):
    s=0
    for _ in range(m):s+=x%3;x//=3
    return s
def mean(v):return F(sum(v),len(v))
def moments(v):
    e=mean(v);return e,mean([x*x for x in v])-e*e
def cov(a,b):return mean([x*y for x,y in zip(a,b)])-mean(a)*mean(b)
def Phi(D,P):
    h=min(D%P,(-D)%P)
    return max(-F(1,3),F(2,3)-F(3*h,P))
def coeff(u,v,s,t,m):
    g=gcd(u,v);U=u//g;V=v//g;A,B,C=map(red,(U,V,U+V))
    return F(m,2)+F(C-A-B,2*A*B*C)*sum(Phi(V*s-U*t,3**j) for j in range(1,m+1))
def disk(u,v,s,t,m):
    P=3**m
    z=[(u*k+s,v*k+t) for k in range(P)]
    D=[[ds(x,m),ds(y,m),ds(x+y,m)] for x,y in z]
    Z=[a+b-c for a,b,c in D]
    C=[int((x%P+y%P)>=P) for x,y in z]
    S=[(x-c)//2 for x,c in zip(Z,C)]
    return moments(S),moments(Z)[1]/4
counts=0
for u in range(1,151):
    for v in range(u,151):
        if gcd(u,v)>1:continue
        w=u+v;Q=3**height(w)
        h=spectrum(u,v)
        assert (h==F(1,6))==(u==1 and w==Q)
        assert (h==F(13,42))==((u,v)==(2,7))
        assert h==F(1,6) or F(13,42)<=h<F(5,6)
        assert (h<F(1,3))==(w==Q and u<=2)
        assert h!=F(1,3)
        assert (h>=F(2,3))==(u==1 and red(v)==1 and v>=3)
        counts+=1
print("primitive unordered rays through steps 150; sharp comparisons:",counts)
# Integrate g(Ax+b/P)*g(Cx+d/P) by merging exact rational breakpoints.
# This check of the Fourier tent is different from its analytic derivation.
def G(a,t,b0=0):return int(3*((a*t+b0)%1))-1
def integral(a,c,b,d,P):
    T={F(0),F(1)}
    for A,B in ((a,b),(c,d)):
        for l in range(-3,6*A+3):
            x=F(l*P-3*(B%P),3*A*P)
            if 0<x<1:T.add(x)
    t=sorted(T)
    return sum((y-x)*G(a,(x+y)/2,F(b%P,P))*G(c,(x+y)/2,F(d%P,P)) for x,y in zip(t,t[1:]))
nt=0
for a,c in product([1,2,4,5,7,8],repeat=2):
    h=gcd(a,c)
    for b,d,P in ((0,0,9),(2,3,9),(5,11,27),(24,20,27),(37,58,81)):
        assert integral(a,c,b,d,P)==F(h*h,a*c)*Phi(c//h*b-a//h*d,P)
        nt+=1
print("continuous shifted cross-correlations by exact breakpoint integration:",nt)
# The complete marginal histogram of each coordinate after frozen trits.
nh=0
for m in range(6):
    P=3**m
    for a,e in product(range(1,16),(0,1,4,22,3451)):
        r=min(m,height(a));h=m-r
        pm=Counter(ds(a*k+e,m) for k in range(P))
        want=Counter()
        for word in product(range(3),repeat=h):want[ds(e,r)+sum(word)]+=3**r
        assert pm==want; nh+=1
print("exact affine digit-sum histograms:",nh)
# Finite block variance vs main term: diagnostic only, not a proof of the error.
print("m steps offsets: exact prefix variance/m; phase prediction/m")
for u,v in [(1,2),(1,3),(2,7),(2,10)]:
    for m in (5,8):
        P=3**m
        for s,t in ((0,0),(0,(P-1)//2)):
            (mu,var),digitvar=disk(u,v,s,t,m)
            predicted=coeff(u,v,s,t,m)
            print(m,(u,v),(s,t),round(float(var/m),5),round(float(predicted/m),5))

