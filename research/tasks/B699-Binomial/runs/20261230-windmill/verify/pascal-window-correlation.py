#!/usr/bin/env python3
"""Same-window joint Pascal valuation checks, deterministic; only the two named colors 3 and 5."""
from math import sqrt
from fractions import Fraction as F
from random import Random
from collections import Counter

def digitsum(p,n):
    out=0
    while n:
        n,r=divmod(n,p);out+=r
    return out
def val(p,n,j):
    return (digitsum(p,j)+digitsum(p,n-j)-digitsum(p,n))//(p-1)
def vp(p,x):
    assert x>0
    d=0
    while not x%p:
        x//=p;d+=1
    return d
def crt(u,m,v,k):
    return (u+m*((v-u)*pow(m,-1,k)%k))%(m*k)
def exact_witness(sign):
    n=2**961;h3,h5=n//27,n//25;b3,b5=35,30
    m3,m5=27*3**(b3+1),25*5**(b5+1)
    x3=(h3-3**b3)*27
    x5=((5**b5-1)*25+4) if sign<0 else (h5-5**b5-1)*25+7
    base=crt(x3,m3,x5,m5)
    start=base+(n//3-base)//(m3*m5)*(m3*m5)
    assert 3<start and 2*(start+24)<n
    def trace(p):
        a=[val(p,n,start)]
        for j in range(start,start+24):a.append(a[-1]+vp(p,n-j)-vp(p,j+1))
        assert a==[val(p,n,j) for j in range(start,start+25)]
        return a
    x,y=trace(3),trace(5)
    def cv(a,b):return len(a)*sum(i*j for i,j in zip(a,b))-sum(a)*sum(b)
    vx,vy,xy=cv(x,x),cv(y,y),cv(x,y)
    if sign>0:assert (vx,vy,xy)==(111600,77196,92655)
    else:assert (vx,vy,xy)==(111600,80556,-94670)
    return xy,F(xy*xy,vx*vy)

def first3(p,v):
    r=pow(2,61,p**3);s=b=0
    for _ in range(3):
        v,x=divmod(v,p);r,d=divmod(r,p);b=int(x>d or x==d and b);s+=b
    return s,b
def noise(p):
    a=[first3(p,v) for v in range(p**3)]
    eg=F(1,p-1);eg2=F(p+1,(p-1)**2)
    mu=sum(s+b*eg for s,b in a)/p**3
    var=sum(s*s+2*s*b*eg+b*eg2 for s,b in a)/p**3-mu*mu
    return mu,var
def lowrow(p,t):
    g={3:2,5:3}[p]
    return g*p**(t-1)-(p**3-pow(2,61,p**3))
def verify_finite():
    count=0
    for tq,sq in [(4,4),(6,4),(7,5)]:
        qs=(3**tq,5**sq);W=min(qs);rs=(lowrow(3,tq),lowrow(5,sq))
        n=crt(qs[0]+rs[0],3*qs[0],qs[1]+rs[1],5*qs[1])+15*qs[0]*qs[1]
        for sign in [-1,1]:
          for i in range(9):
            st=n//3+sign*i*W
            for p,t,Q,r in zip((3,5),(tq,sq),qs,rs):
                H,A=n//Q,st//Q
                a,d,c=vp(p,H-A),vp(p,A+1),vp(p,H-A-1)
                base=val(p,H,A)
                for j in range(st,st+W):
                    I,v=divmod(j,Q);I-=A
                    y,b=first3(p,v);raw=v//p**3
                    if b:
                        for _ in range(t-4):
                            raw,x=divmod(raw,p)
                            if x!=p-1:break
                            y+=1
                    result=base+y+I*(a-d)+(v>r)*(1+(c if I else a))
                    assert result==val(p,n,j);count+=1
    return count
def mark(p,rng):
    d=rng.randrange(p);v=0
    if d<3:
        v=1
        while not rng.randrange(p):v+=1
    return tuple(v if d==k else 0 for k in range(3))
def curve(p,x,m,u):
    a,d,c=m;gamma={3:2/3,5:3/5}[p];t=x+u;I=int(t>=1);w=t-I
    return I*(a-d)+(w>gamma)*(1+(c if I else a))
def exact_integral_profile(x,y,m,n):
    cuts=sorted({0,1}|{z for t,g in [(x,F(2,3)),(y,F(3,5))] for z in [1-t,g-t,1+g-t] if 0<z<1})
    ax=ay=axx=ayy=axy=0
    for a,b in zip(cuts,cuts[1:]):
        u=(a+b)/2
        def profile(t,g,mark):
            A,D,C=mark;i=int(t+u>=1)
            return i*(A-D)+(t+u-i>g)*(1+(C if i else A))
        v,w=profile(x,F(2,3),m),profile(y,F(3,5),n)
        h=b-a;ax+=h*v;ay+=h*w;axx+=h*v*v;ayy+=h*w*w;axy+=h*v*w
    return axx-ax*ax,ayy-ay*ay,axy-ax*ay
def diagnostics():
    rng=Random(699);pos=neg=0;mean=0
    for i in range(12000):
        x,y=rng.random(),rng.random()
        vx,vy,xy=exact_integral_profile(x,y,mark(3,rng),mark(5,rng))
        rho=xy/sqrt((1+vx)*(401/400+vy))
        mean+=xy;pos+=rho>0.2;neg+=rho<-.2
    print('seeded limit-law illustration, not a theorem:',pos,'above +.2,',neg,'below -.2, of 12000; mean raw covariance',round(mean/12000,4))

if __name__=='__main__':
    assert noise(3)==(1,1) and noise(5)==(F(7,4),F(401,400))
    print('microscopic means/variances',noise(3),noise(5))
    for sign in (1,-1):print('2^961, window sign / covariance numerator / squared correlation:',sign,*exact_witness(sign))
    print('exact finite-window profile vs actual binomials:',verify_finite(),'values')
    diagnostics()