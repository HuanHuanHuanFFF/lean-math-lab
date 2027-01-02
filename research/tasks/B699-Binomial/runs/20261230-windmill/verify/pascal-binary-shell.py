#!/usr/bin/env python3
"""Pure Python, prescribed moduli 3/5. Finite mechanism and sharpness checks."""
from math import comb,log2
def val(x,p):
    assert x
    t=0
    while x%p==0:x//=p;t+=1
    return t
def depth(p,n,j):
    t=0;z=p
    while z<=n:
        t+=(j%z>n%z);z*=p
    return t
def sd(x,p):
    c=0
    while x:x,r=divmod(x,p);c+=r
    return c
def signal(p,a,n,j):
    P=p**a;Q=1
    while Q<=abs(P*j-n):Q*=p
    x,s=divmod(n,Q); q,r=divmod(x,P);y=x-q
    b=depth(p,x,q);D=sd(y,p)
    R=(P-1)*s-Q*r
    assert b<=depth(p,n,j) and D==(p-1)*b+sd(r,p)
    assert (P-1)*n==P*Q*y+R and abs(R)<P*Q
    return D,R
def boundary(p,a,k):
    top=p**k;h=((3*top**3).bit_length()+3)//4
    assert 2**(4*h)>3*top**3
    mod=9 if p==3 else 5
    unit=2**h
    v=(top-1)//unit
    v-= (v-next(s for s in range(1,2*mod,2) if unit*s%mod==2))%(2*mod)
    n=unit*v; j=p**(k-a)
    assert v>0 and v%2==1 and 3*v**3<unit
    assert 0<top-n<=2*mod*unit and top-j<=n<top
    assert n%mod==2 and 2*j<=n and depth(p,n,3)>0
    assert n//j%p==p-1 and depth(p,n,j)==0
    return (k,h,top-n,n,j)
if __name__=='__main__':
    checks=0
    for p in (3,5):
        for n in range(8,281):
            for j in range(4,n//2+1):
                assert depth(p,n,j)==val(comb(n,j),p)
                for a in (1,2,3):signal(p,a,n,j);checks+=1
    constructions=0
    for p in (3,5):
        for a in (1,2,3):
            for k in range(40,201):
                boundary(p,a,k);constructions+=1
        k,h,d,n,j=boundary(p,1,100)
        print(f'p={p}: k={k}, v2(row)={h}, signed offset={d}, prescribed depth=0')
    print('independent integer signal checks',checks,'constructed active zero-depth rows',constructions)
