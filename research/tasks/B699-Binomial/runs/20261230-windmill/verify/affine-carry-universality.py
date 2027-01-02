#!/usr/bin/env python3
"""Exact affine fixed-color carry traces, disjoint-digit completion, power-sum transfer."""
from math import gcd, comb
from collections import Counter
from itertools import product
def trace(p,U,V,k):
    c=0;m=0
    for i in range(k):
        U,u=divmod(U,p);V,v=divmod(V,p);c=(u+v+c>=p);m|=int(c)<<i
    return m
def path_weight(p,mask,k):
    h=(p+1)//2;w=1;prev=0
    for i in range(k):
        curr=mask>>i&1;w*=h if curr==prev else h-1;prev=curr
    return w
def disjoint(p,u,v):
    while u or v:
        u,a=divmod(u,p);v,b=divmod(v,p)
        if a and b:return False
    return True
def completion(p,A,C,t):
    # Return nonnegative U,V with A*V-C*U=t, disjoint places.
    assert gcd(A,C)==gcd(A*C,p)==1
    if A>C:
        v,u=completion(p,C,A,-t);return u,v
    scale=1;U=V=0; orig=t
    def power(mod):
        F=p
        while F<=abs(t)+A+C or (F-1)%mod:F*=p
        return F
    def positive():
        nonlocal t,scale,U
        F=power(C);s=t%C;w=(F*s-t)//C
        assert 0<=w<F and (t+C*w)==F*s
        U+=scale*w;scale*=F;t=s
    def negative():
        nonlocal t,scale,V
        F=power(A);s=-((-t)%A);v=(t-F*s)//A
        assert 0<=v<F and t-A*v==F*s
        V+=scale*v;scale*=F;t=s
    if t<=-A:positive()
    negative()
    for _ in range(A):
        if t==0:break
        positive();negative()
    assert t==0 and A*V-C*U==orig and disjoint(p,U,V)
    return U,V
def full_depth(p,U,V):
    return trace(p,U,V,(U+V).bit_length()+1).bit_count()
if __name__=='__main__':
    paths=words=cert=0
    for p,pars in [(3,[(1,1),(1,4),(5,8),(7,10)]),(5,[(1,1),(1,7),(2,9),(3,8)]),(7,[(1,2),(3,8)])]:
        for A,C in pars:
            assert A*C*(A+C)%p
            for u,v in [(0,0),(1,4),(13,2),(-2,5)]:
                for k in range(1,6):
                    obs=Counter(trace(p,A*q+u,C*q+v,k) for q in range(p**k))
                    assert obs=={s:path_weight(p,s,k) for s in range(2**k)}
                    paths+=len(obs);words+=p**k
        for A in range(1,16):
            for C in range(1,16):
                if gcd(A,C)!=1 or A*C%p==0:continue
                for t in range(-45,46):
                    completion(p,A,C,t);cert+=1
    two=Counter((trace(3,q+1,7*q+1,3),trace(5,q+1,7*q+1,3)) for q in range(3**3*5**3))
    assert two=={(u,v):path_weight(3,u,3)*path_weight(5,v,3) for u,v in product(range(8),repeat=2)}
    exact=0
    for p in (3,5):
        for U in range(65):
            for V in range(65):
                z=comb(U+V,U);r=0
                while z%p==0:z//=p;r+=1
                assert full_depth(p,U,V)==r;exact+=1
    print('independent word cases',words,'exact trace histogram cells',paths,'two-color joint cells',len(two))
    print('disjoint completions',cert,'complete integer binomial controls',exact)
