#!/usr/bin/env python3
"""Reproduce fixed-base Pascal reciprocal-slice entropy checks; no third-party modules."""
from math import comb
from collections import defaultdict

def digits(n,p):
    if not n: return [0]
    a=[]
    while n: n,d=divmod(n,p);a.append(d)
    return a[::-1]
def edge(p,M,r,d):
    b,s=divmod(p*r+d,M)
    return s if b<=d else None
def accepts(p,M,x):
    r=0
    for d in digits(x,p):
        r=edge(p,M,r,d)
        if r is None:return False
    return True
def reach(v,E):
    q=[v]; s={v}
    for x in q:
        for y in E[x]:
            if y not in s:s.add(y);q.append(y)
    return s
def has_branching_cycle(p,M):
    E=[[s for d in range(p) if (s:=edge(p,M,r,d)) is not None] for r in range(M)]
    F=[[] for r in E]
    for r,neigh in enumerate(E):
        for s in neigh:F[s].append(r)
    assert len(reach(0,E))==M
    done=set()
    for r in range(M):
        if r in done:continue
        C=reach(r,E)&reach(r,F);done|=C
        if any(sum(s in C for s in E[v])>=2 for v in C):return True
    return False
def split(M,p):
    a=0
    while M%p==0:M//=p;a+=1
    return a,M
def allmax_connectors(p,a,m):
    # A connector for every nonzero multiply-p orbit, with literal digit legality.
    P=p**a; M=P*m;done=set();count=0
    def check(k,js):
        r=P*k-1
        for j in js:
            r=edge(p,M,r,p-1-j)
            if r is None:return False
        if (r+1)%m==0:return False
        for _ in range(a):
            r=edge(p,M,r,p-1)
            assert r is not None
        assert (r+1)%P==0 and 1<=(r+1)//P<m
        return True
    for start in range(1,m):
        if start in done:continue
        C=[];k=start
        while k not in done:done.add(k);C.append(k);k=p*k%m
        ok=any(check(k,[j]) for k in C for j in range(1,p));count+=1
        if not ok:
            if (p,m)==(3,2):assert check(1,[1,1])
            elif (p,m)==(2,3) and a%2==1:
                assert check(1,[1,1] if a==1 else [1,0,1])
            else:raise AssertionError((p,a,m,C))
    return count
def count(p,M,k):
    v={0:1}
    for _ in range(k):
        w=defaultdict(int)
        for r,n in v.items():
            for d in range(p):
                s=edge(p,M,r,d)
                if s is not None:w[s]+=n
        v=w
    return sum(v.values())
if __name__=="__main__":
    pairs=graphs=orbits=0
    for p in (2,3,5,7):
        for M in range(2,151):
            a,m=split(M,p)
            assert has_branching_cycle(p,M)==(m>1);graphs+=1
            if m>1 and a:orbits+=allmax_connectors(p,a,m)
            if M<=36:
                for x in range(650):
                    assert accepts(p,M,x)==(comb(x,x//M)%p!=0)
                    pairs+=1
        for m in range(2,130):
            if m%p:
                for a in range(1,5):orbits+=allmax_connectors(p,a,m)
    for p in (3,5,7):
        h=(p+1)//2
        for k in range(1,15):
            assert count(p,2,k)==2*h**k-1
    print('integer-binomial checks',pairs,'exact automaton classifications',graphs,'explicit nonterminal orbit connectors',orbits)
    print('central count 2*((p+1)//2)**k - 1: all 42 cases')
