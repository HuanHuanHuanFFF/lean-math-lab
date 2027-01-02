#!/usr/bin/env python3
"""Exact whole-row fixed-color covariance. Standard-library Python; no row enumeration in normal use.
python3 pascal-global-covariance.py --self-test
python3 pascal-global-covariance.py --power 61     # n=2**61; --power 961 is a longer optional replay
"""
from fractions import Fraction as F
from math import comb,sqrt
from argparse import ArgumentParser
def fm(n,m,a,b):
    """Sum floor((ai+b)/m), i*floor, floor² for 0<=i<n (all integer arithmetic)."""
    if n==0:return (0,0,0)
    A,a=divmod(a,m);B,b=divmod(b,m)
    I=n*(n-1)//2;I2=I*(2*n-1)//3
    y=(a*(n-1)+b)//m
    if y:
        v,w,z=fm(y,a,m,m-b+a-1)
        h=n*y-v;g=I*y-(z-v)//2;e=n*y*y-2*w-v
    else:h=g=e=0
    return h+A*I+B*n,g+A*I2+B*I,e+2*A*g+2*B*h+A*A*I2+2*A*B*I+B*B*n
def joint(N,a,b):
    """Count two actual terminal borrow bits, on columns 0,...,N-1 of row N-1."""
    A,r=divmod(N,a);B,s=divmod(N,b)
    if not(r and s and A and B):return 0
    # Reflection at N-1 reduces the answer to 2 sum C_b(ak) - A*C_b(N).
    # Use exact period peel for coprime moduli only at call sites where encoded here.
    if (a%3==0 and b%5==0) or (a%5==0 and b%3==0):
        # public calls use a,b powers of these distinct primes; protect other callers.
        from math import gcd
        if gcd(a,b)==1:
            q,x=divmod(N,a*b)
            if q:
                return q*(a-r)*(b-s)+joint(x,a,b)
    # choose smaller number of progressions when one modulus is large
    if A>B:a,b,A,B,r,s=b,a,B,A,s,r
    if A<5:
        def C(z):
            u,v=divmod(z,b);return (b-s)*u+max(0,v-s)
        return 2*sum(C(k*a) for k in range(1,A+1))-A*B*(b-s)
    x,y,z=fm(A,b,a,a);X,Y,Z=fm(A,b,a,a+b-s)
    d=X-x;kdelta=Y-y+d
    return 2*(b-s)*x+2*a*kdelta+(b-2*s)*d-b*(Z-z)-A*B*(b-s)
def moments(p,n):
    d=[];v=n
    while v:v,r=divmod(v,p);d.append(r)
    c=[1,0];s=[0,0];t=[0,0]
    for r in d:
        u=[0,0];y=[0,0];z=[0,0]
        for old in (0,1):
            for new,count in ((0,r+1-old),(1,p-1-r+old)):
                u[new]+=count*c[old]
                y[new]+=count*(s[old]+new*c[old])
                z[new]+=count*(t[old]+2*new*s[old]+new*c[old])
        c,s,t=u,y,z
    assert c[0]==n+1
    return s[0],t[0]
def powers(p,n):
    a=p
    while a<=n:
        yield a;a*=p
def full(n):
    N=n+1;s,t=moments(3,n);u,v=moments(5,n)
    cross=sum(joint(N,a,b) for a in powers(3,n) for b in powers(5,n))
    xy=N*cross-s*u;xx=N*t-s*s;yy=N*v-u*u
    return xy,xx,yy
def literal(p,n):
    a=[]
    for i in range(n+1):
        v=comb(n,i);s=0
        while v%p==0:v//=p;s+=1
        a.append(s)
    return a
def test():
    import random
    g=random.Random(699);checks=0
    for _ in range(12000):
        n=g.randrange(90);m=g.randrange(1,80);a=g.randrange(130);b=g.randrange(-100,180)
        y=[(a*i+b)//m for i in range(n)]
        assert fm(n,m,a,b)==(sum(y),sum(i*v for i,v in enumerate(y)),sum(v*v for v in y));checks+=1
    for _ in range(5000):
        N=g.randrange(1,2000);a=g.randrange(2,150);b=g.randrange(2,150)
        mask=lambda j,m: j%m>(N-1)%m
        assert joint(N,a,b)==sum(mask(j,a) and mask(j,b) for j in range(N));checks+=1
    for n in range(220):
        x=literal(3,n);y=literal(5,n)
        c=lambda a,b:(n+1)*sum(s*t for s,t in zip(a,b))-sum(a)*sum(b)
        assert full(n)==(c(x,y),c(x,x),c(y,y));checks+=1
    print("exact controls:",checks)
if __name__=="__main__":
    ap=ArgumentParser();ap.add_argument("--self-test",action="store_true");ap.add_argument("--power",type=int);ap.add_argument("--n",type=int);a=ap.parse_args()
    if a.self_test or (a.power is None and a.n is None):test()
    if a.power is not None or a.n is not None:
        n=a.n if a.n is not None else 2**a.power
        xy,xx,yy=full(n);N=n+1
        def show(t):return format(float(F(t,N*N)),'.12g')
        print("covariance, variances:",show(xy),show(xx),show(yy))
        if xx*yy:print("correlation:",(-1 if xy<0 else 1)*sqrt(float(F(xy*xy,xx*yy))))
        print("integer numerators (all over (n+1)^2):",xy,xx,yy)
