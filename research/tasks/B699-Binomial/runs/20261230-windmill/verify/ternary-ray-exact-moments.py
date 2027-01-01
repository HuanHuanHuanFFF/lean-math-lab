#!/usr/bin/env python3
"""Exact O(m) digit-level moment algorithm for a *fixed* ternary affine ray.
Work per level depends on the fixed steps and on integer bit lengths, not on
the number 3**m of grid points. Returns exact means and variances both for
the low carry count and the full ordinary binomial valuation."""
from fractions import Fraction as F
from math import gcd,comb
from itertools import product

def digit_sum(z):
    a=0
    while z:a+=z%3;z//=3
    return a

def split3(a):
    u=a;r=0
    while not u%3:r+=1;u//=3
    return r,u

def ceildiv(a,b):return -((-a)//b)

def intervals(q,terms):
    # Each term (A,B) is floor((A*k+B)/q); partition k=0,...,q-1.
    cuts={0,q}
    for a,b in terms:
        for i in range(b//q+1,(a*(q-1)+b)//q+1):
            cuts.add(ceildiv(q*i-b,a))
    d=sorted(cuts)
    return zip(d,d[1:])

def compact(ray,m):
    u,v,s,t=ray;P=3**m
    a3=[(u,s,1),(v,t,1),(u+v,s+t,-1)]
    ls=[];mu=0
    for a,b,sign in a3:
        r,U=split3(a);h=max(0,m-r)
        mu+=sign*(digit_sum(b%3**min(r,m))+h)
        ls.append((U,b//3**r,sign,h))
    # On these high plateaus terminal correction for 2S is -terminal, and
    # for 2*full it is +signed full digit sum of the high quotients.
    bd=[]
    for l,r in intervals(P,[(a,b) for a,b,_ in a3]):
        xx,yy,zz=[(a*l+b)//P for a,b,_ in a3]
        bd.append((l,r,-(zz-xx-yy),digit_sum(xx)+digit_sum(yy)-digit_sum(zz)))
    EZ2=F(0);covs=[F(0),F(0)]
    for i in range(m):
        q=3**(i+1)
        active=[(a,b%q,c) for a,b,c,h in ls if h>i]
        seg=[(l,r,sum(c*((3*(a*l+b)//q)%3-1) for a,b,c in active))
              for l,r in intervals(q,[(3*a,3*b) for a,b,_ in active])]
        assert sum((r-l)*z for l,r,z in seg)==0  # centered innovation
        EZ2+=F(sum((r-l)*z*z for l,r,z in seg),q)
        # Full periods contribute zero, even on translated subintervals.
        def mass(n):
            x=n%q
            return sum(max(0,min(r,x)-l)*z for l,r,z in seg)
        for l,r,lo,hi in bd:
            h=F(mass(r)-mass(l),P)
            covs[0]+=h*lo;covs[1]+=h*hi
    out=[]
    for b in range(2):
        eb=F(sum((r-l)*a[b] for l,r,*a in bd),P)
        vb=F(sum((r-l)*a[b]**2 for l,r,*a in bd),P)-eb**2
        out.append(((mu+eb)/2,(EZ2+vb+2*covs[b])/4))
    return out,bd
def brute(ray,m):
    u,v,s,t=ray;P=3**m;ll=[];ff=[]
    for k in range(P):
        x=u*k+s;y=v*k+t;z=x+y;c=int(x%P+y%P>=P)
        Z=digit_sum(x%P)+digit_sum(y%P)-digit_sum(z%P)
        ll.append((Z-c)//2)
        ff.append((digit_sum(x)+digit_sum(y)-digit_sum(z))//2)
    return [(F(sum(V),P),F(sum(i*i for i in V),P)-F(sum(V),P)**2) for V in (ll,ff)]
def phase(ray,m):
    u,v,s,t=ray;g=gcd(u,v);U=u//g;V=v//g;a,b,c=[split3(h)[1] for h in (U,V,U+V)]
    D=V*s-U*t
    return F(m,2)+F(c-a-b,2*a*b*c)*sum(max(-F(1,3),F(2,3)-F(3*min(D%q,(-D)%q),q)) for q in (3**j for j in range(1,m+1)))
if __name__=='__main__':
    n=0
    for m in range(6):
        for u,v in product(range(1,10),range(1,7)):
            for s,t in [(0,0),(3,9),(14,35),(3**(m+11)-21,11),(8347,3**(m+4)-16)]:
                ray=(u,v,s,t)
                assert compact(ray,m)[0]==brute(ray,m),(m,ray,compact(ray,m),brute(ray,m))
                n+=1
    print("exact prefix/full mean/variance vs direct digit iteration:",n,"complete blocks")
    print("phase formula across 3**m cells without enumeration; normalization is variance/m")
    print("steps m det-pattern     prefix    phase   (prefix variance - phase main term)")
    for u,v in ((1,2),(1,3),(2,7),(1,9),(2,10)):
        for m in (12,48,192):
            P=3**m;g=gcd(u,v);U=u//g;V=v//g
            for pat,D in (('zero',0),('ones',(P-1)//2),('half',((3**(m//2)-1)//2)*3**(m-m//2))):
                t=next(j for j in range(V) if (D+U*j)%V==0)
                s=(D+U*t)//V;ray=(u,v,s,t)
                var=compact(ray,m)[0][0][1];th=phase(ray,m)
                print((u,v),m,pat,*(f'{float(x):.5f}' for x in (var/m,th/m,var-th)))
    for m in range(1,6):
        for L in range(1,11):
            P=3**m
            for j in range(P):
                y=j+P*(3**L-1)
                def value(x,y):return (digit_sum(x)+digit_sum(y)-digit_sum(x+y))//2
                assert value(j,y)-value(j,j)==(L if 2*j>=P else 0)
    print("exact two-peak boundary identity verified on all listed blocks")
    for m in range(2,7):
        P=3**m;cut=P//4
        for h,L in ((1,2),(2,5),(m,3*m)):
            qx=3**h;qz=3**L;qy=qz-qx
            for k in range(P):
                x=P*qx-cut+k;y=P*qy-(P-cut)+k
                H=digit_sum(x//P)+digit_sum(y//P)-digit_sum((x+y)//P)
                target=(2*h-1 if k<cut else 0 if 2*k<P else 2*L-1 if k<P-cut else 2*(L-h))
                assert H==target
    print("four exact high levels: verified pointwise for m=2..6 and three height pairs")
    for m in (12,48,192):
        P=3**m;cut=P//4;h=m;L=3*m
        ray=(1,1,P*3**h-cut,P*(3**L-3**h)-(P-cut))
        (low,whole),_=compact(ray,m)
        print("four-peak macroscopic mean/variance, m =",m,
              "mean/m =",round(float(whole[0]/m),6),"var/m**2 =",round(float(whole[1]/m**2),6))


