#!/usr/bin/env python3
"""Exact arithmetic checks on affine slices of Pascal's triangle at the literal 3."""
from math import comb, gcd, ceil
from collections import Counter
from random import Random
def count3(n):
    assert n>0
    k=0
    while not n%3:k+=1;n//=3
    return k
def bits(n,j,m,b):
    word=0
    for t in range(m):
        n,x=divmod(n,3); j,y=divmod(j,3)
        b=int(x<y+b);word+=b<<t
    return word
def weight(w,m,b):
    z=1
    for t in range(m):
        c=(w>>t)&1
        if c==b:z*=2
        b=c
    return z
def base_flags(a,b):
    return a%3 and b%3 and a%3!=b%3
def terminal(L,u,v,s,t):
    gu,gv,gn=gcd(L,u),gcd(L,v),gcd(L,u+v)
    num=L+gn-gu-gv+2*((s%gu)+(t%gv)-((s+t)%gn))
    assert num%2==0
    return num//2
def B(n,j): return comb(n,j)
def main():
    rng=Random(6990101)
    term=short=0;locations=[]
    for L in (1,3,9,27,81,243):
        for _ in range(400):
            u,v=rng.randint(1,25),rng.randint(1,30)
            s,t=rng.randrange(5*L+3),rng.randrange(5*L+3)
            x=[(u*k+s)%L+(v*k+t)%L>=L for k in range(L)]
            H=terminal(L,u,v,s,t)
            assert sum(x)==H
            if L>=6*(u+v):assert 3*H>=L
            if gcd(L,gcd(u,v))==1:
                G=max(gcd(L,c) for c in (u,v,u+v))
                assert (L-G)//2<=H<=(L+G-2)//2
            term+=L;short+=1
    pos=words=0
    for a in range(1,13):
        for b in range(1,a+1):
            for m in range(1,6):
                L=3**m
                for e,f in [(0,0),(3,2),(17,9),(36,35)]:
                    for inc in [0,1]:
                        h=Counter(bits(a*k+e,b*k+f,m,inc) for k in range(L))
                        if base_flags(a,b):
                            assert h=={w:weight(w,m,inc) for w in range(1<<m)}
                            pos+=L;words+=len(h)
                        if m==1 and e==0 and not inc:
                            assert (h[0]==2)==bool(base_flags(a,b))
    # Compare the low borrow indicators and their first moment with literal
    # valuations of integer binomial coefficients (not a second digital check).
    direct=0; cohorts=0
    for u,v in ((1,1),(1,2),(1,8),(4,5),(3,6),(2,7)):
        for s,t in ((0,0),(3,4),(19,1)):
            for m in range(1,6):
                L=3**m
                samples=[B((u+v)*k+s+t,u*k+s) for k in range(L)]
                pop=[sum(int(((u*k+s)%3**i+(v*k+t)%3**i)>=3**i)
                           for i in range(1,m+1)) for k in range(L)]
                assert sum(pop)==sum(L//3**i*terminal(3**i,u,v,s,t) for i in range(1,m+1))
                assert all(count3(z)>=p for z,p in zip(samples,pop))
                if u==1 and s==0 and v==1 and t==0:assert all(count3(z)==p for z,p in zip(samples,pop))
                direct+=L;cohorts+=1
    verified_cases=verified_k=0
    for u,v in ((1,1),(1,2),(2,1),(1,3),(2,2)):
        L,z=27,3
        for s,t in ((0,0),(7,19),(95,42)):
            for m in (1,2,3):
                freq=Counter(); moment=0
                for k in range(L**m):
                    x=u*k+s;y=v*k+t;a=x;b=y
                    F=0
                    for _ in range(m):
                        F+=a%L+b%L>=L;a//=L;b//=L
                    n=x+y
                    if m==1: w=count3(comb(n,x))
                    else:
                        # Independent p=3 digit-sum identity for integer valuations.
                        def S(i):
                            c=0
                            while i:i,r=divmod(i,3);c+=r
                            return c
                        x=u*k+s;y=v*k+t
                        w=(S(x)+S(y)-S(x+y))//2
                    assert F<=w
                    freq[w]+=1;moment+=2**(m-F)
                assert 3**m*moment<=(5*L)**m
                for d in range(m+1):
                    assert 3**m*2**(m-d)*sum(cnt for w,cnt in freq.items() if w<=d)<=(5*L)**m
                verified_cases+=1;verified_k+=L**m
    print("multi-scale moment and actual lower-tail checks",verified_k,"in",verified_cases,"cohorts")
    print("one-block independent residue comparisons",term,"in",short,"settings")
    print("opposite-step prescribed-path frequencies",words,"from",pos,"columns")
    print("literal binomial valuation comparisons",direct,"across",cohorts,"settings")
    for u,v,s,t in ((1,1,0,0),(4,5,0,1),(3,6,3,4),(2,7,19,1)):
        L=81
        print("terminal",L,u,v,s,t,terminal(L,u,v,s,t))
if __name__=="__main__": main()
