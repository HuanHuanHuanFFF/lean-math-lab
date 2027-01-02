#!/usr/bin/env python3
"""Independent finite checks: actual integer Pascal columns, no dependencies."""
from math import comb, gcd
from collections import Counter

def zero(n,j,p):
    while j:
        if j%p>n%p:return False
        j//=p;n//=p
    return True

def longest(tags):
    out=z=0
    for x in tags:
        z=(z+1 if x else 0);out=max(out,z)
    return out

def allowed(n,p,lo,hi):
    # Enumerate all legal source-zero columns of a finite observation window.
    vals=[0];w=1
    while w<=hi:
        vals=[x+k*w for k in range(n//w%p+1) for x in vals if x+k*w<=hi]
        w*=p
    return sorted(x for x in vals if x>=lo)

def crt(a,m,b,n):
    return (a+m*((b-a)*pow(m,-1,n)%n))%(m*n)

def sharp(r,t):
    gap=next(g for g in range(2,48) if g%9==(-r)%9 and g%5==(-t)%5)
    P,Q=81,125
    Y=P*Q;X=Y-gap;c=min(r,t)+1
    f=next(3**i for i in range(1,20) if 3**i>Y+P)
    g=next(5**i for i in range(1,20) if 5**i>Y+Q)
    R=(Y+P-gap)%f; S=(Y+Q-gap)%g
    h=4*((3*(2*f*g).bit_length()+8)//4+1)
    U=crt(R*pow(2,-h,f)%f,f,S*pow(2,-h,g)%g,g)
    if U%2==0:U+=f*g
    n=U<<h
    assert n%9==r and n%5==t and (1<<h)>3*U**3 and Y+3<=n//2
    expect=list(range(X-c+1,X+1))+list(range(Y,Y+c))
    def check(n3,n5):
        a=allowed(n3,3,X-c+1,Y+c-1);b=allowed(n5,5,X-c+1,Y+c-1)
        assert a==b==expect,(r,t,a,b,expect)
    check(n,n)
    if r==t and r>0:
        # Explicit small finite pair of exponent periods, not a general logarithm solver.
        h0=r-1
        k3=next(k for k in range(2187) if pow(2,h0+12*k,f)==R)
        k5=next(k for k in range(3125) if pow(2,h0+12*k,g)==S)
        pure=h0+12*crt(k3,2187,k5,3125)
        check(pow(2,pure,f),pow(2,pure,g))
    else:pure=None
    return f"residues {r}/{t}, actual overlap={2*c}, X={X}, Y={Y}, U={U}, h={h}, pure h={pure}"

def main():
    for r in range(3):
        for t in range(3):print(sharp(r,t),flush=True)
    maxs=Counter();rows=0;cols=0
    for n in range(8,12001,4):
        r,t=n%9,n%5
        if max(r,t)>2:continue
        A=set(allowed(n,3,4,n//2));B=set(allowed(n,5,4,n//2))
        u=sorted(A|B)
        if n<300:
            assert A=={j for j in range(4,n//2+1) if comb(n,j)%3}
            assert B=={j for j in range(4,n//2+1) if comb(n,j)%5}
        v=longest(x in A and x in B for x in u)
        assert v<=2*(1+min(r,t))
        maxs[r,t]=max(maxs[r,t],v);rows+=1;cols+=len(u)
    print("rows",rows,"union ranks",cols,"finite maxima",sorted(maxs.items()))
    for h0,p,w,M,lim in [(0,3,5,5,6),(1,3,5,5,10),(0,5,3,9,6),
                           (6,5,3,9,4),(1,5,3,9,10),(7,5,3,9,6)]:
        best=0;wit=None
        step=4 if p==3 else 12
        for h in range(h0+step,h0+900,step):
            hi=min((1<<h)//2,30000)
            if hi<4:continue
            # n itself never needs to be represented in a large power experiment.
            n=1<<h
            z=longest(zero(n,x,w) for x in allowed(n,p,4,hi))
            if z>best:best=z;wit=h
            assert z<=lim
        print(f"pure direction {p}->{w}, exponent {h0} mod {step}: finite maximum {best}, h={wit}, sharp theoretical {lim}")
if __name__=="__main__":main()
