#!/usr/bin/env python3
"""Verify logarithmic powers by an independent layered-graph longest-chain test.
No eigenvalue fits. The edge costs are ordinary Kummer borrows for fixed p."""
from collections import defaultdict,deque
from math import comb
from itertools import product
from functools import lru_cache

def build(p,m,E=0):
    A=(p**m-1)//(p-1);B=A+p**m
    # E=0 is floor; E=2 permits final column difference +-2.
    lo=-A-E*B;hi=B+E*B
    g={};rev=defaultdict(set)
    start=(0,0);q=deque([start]);seen={start}
    while q:
        t,e=q.popleft();out=[]
        for a,b,l in product(range(p),range(p),range(2)):
            if not 0<=a+p*e-b-l<p:continue
            s=(p*t+A*a-B*b,l)
            if not lo<=s[0]<hi:continue
            out.append((s,l));rev[s].add((t,e))
            if s not in seen:seen.add(s);q.append(s)
        g[t,e]=out
    accept={s for s in seen if s[1]==0 and -E*B<=s[0]<(E+1)*B}
    good=set(accept);todo=list(accept)
    while todo:
        s=todo.pop()
        for v in rev[s]:
            if v not in good:good.add(v);todo.append(v)
    g={s:[(k,c) for k,c in g[s] if k in good] for s in good}
    def level(s):
        t,e=s
        if e or not -A<=t<=p**m:return -1
        v=(p-1)*(t+A);ds=0
        while v:ds+=v%p;v//=p
        return ds//(p-1)
    return (p,m,A,B,g,accept,level)

def chaincheck(model,D,r,expect):
    """Condense awarded-component copies by remembering only their visit counts.
    Counting first entry into the distinguished level at each used-cost layer
    equals counting visits to maximal-radius diagonal irreducible blocks."""
    p,m,A,B,g,finish,lev=model
    cur={((0,0),0,lev((0,0))==r)};seen=set(cur);q=deque(cur)
    while q:
        s,u,mask=q.popleft()
        for v,c in g[s]:
            if u+c>D:continue
            z=(v,u+c,mask|((1<<(u+c)) if lev(v)==r else 0))
            if z not in seen:seen.add(z);q.append(z)
    got=max((mask.bit_count() for s,u,mask in seen if s in finish and u==D),default=-1)
    assert got==expect,(p,m,D,r,got,expect)

def rowcounts(model,D,N):
    p,m,A,B,g,finish,lev=model
    v={((0,0),0):1};hist=[]
    for k in range(1,N+1):
        nxt=defaultdict(int)
        for (s,b),c in v.items():
            for t,a in g[s]:
                if b+a<=D:nxt[t,b+a]+=c
        v=nxt
        hist.append([sum(c for (s,b),c in v.items() if s in finish and b==d) for d in range(D+1)])
    return hist

def val(x,p):
    b=0
    while x%p==0:b+=1;x//=p
    return b

def check():
    chains=0;cases=0
    for p,m in ((2,2),(2,3),(2,4),(2,5),(2,6),(3,3),(5,3)):
        peak=(m+3)//3-1 if p==2 else 1
        for E in (0,2):
            model=build(p,m,E)
            for D in range(5):
                d0=min(D,peak);r=m-d0
                chaincheck(model,D,r,D-d0+1);chains+=1
            if E==0:
                k=1
                while p**(k+1)<=500:k+=1
                hist=rowcounts(model,4,k);A,B=model[2:4]
                for i,counts in enumerate(hist,1):
                    check=[0]*5
                    for n in range(p**i):
                        b=val(comb(n,A*n//B),p)
                        if b<5:check[b]+=1
                    assert counts==check,(p,m,i,counts,check)
                    cases+=p**i
    print("certified critical-copy chain lengths (two terminal offsets):",chains)
    print("independent ordinary full-binomial controls:",cases)
    for p in (3,5):
        h=rowcounts(build(p,3),3,48)
        for k in (12,24,48):
            print("p,k,exact depths 0/1/2/3:",p,k,h[k-1])
if __name__=="__main__":check()
