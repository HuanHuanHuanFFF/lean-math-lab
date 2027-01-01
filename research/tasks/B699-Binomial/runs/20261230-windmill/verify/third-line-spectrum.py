#!/usr/bin/env python3
"""Independent finite-state and raw-Pascal checks for the fixed-3 ray trichotomy."""
from collections import defaultdict,Counter
from functools import cache
from math import comb
def digits(n):
    d=[]
    while n:n,r=divmod(n,3);d.append(r)
    return d
def pow3(n):return n>0 and sum(digits(n))==1
def state(a,q):
    return [(r,(a*r+q)//3) for r in range(3) if r<=(a*r+q)%3]
@cache
def support(a,e,m):
    if m==0:return 1
    return sum(support(a,p,m-1) for _,p in state(a,e))
def type_scc(a,e):
    # Kosaraju independently classifies path growth in the finite multigraph.
    todo=[e];seen=set();G={};R=defaultdict(set)
    while todo:
        q=todo.pop()
        if q in seen:continue
        seen.add(q);G[q]=[p for _,p in state(a,q)]
        todo+=G[q]
        for p in G[q]:R[p].add(q)
    marked=set();order=[]
    def walk(q):
        if q in marked:return
        marked.add(q)
        for p in G[q]:walk(p)
        order.append(q)
    walk(e);blocks=[];owner={}
    for q in reversed(order):
        if q in owner:continue
        group=set();todo=[q]
        while todo:
            v=todo.pop()
            if v in owner:continue
            owner[v]=len(blocks);group.add(v);todo+=list(R[v])
        blocks.append(group)
    deg={}
    for i in reversed(range(len(blocks))):
        c=blocks[i];cyclic=len(c)>1 or any(q in G[q] for q in c)
        if cyclic and any(sum(p in c for p in G[q])>1 for q in c):return "exponential",None
        tail=max([deg[owner[p]] for q in c for p in G[q] if owner[p]!=i]+[0])
        deg[i]=int(cyclic)+tail
    k=deg[owner[e]]-1
    return ("bounded" if k==0 else "polynomial"),k
def deg_reach(Q,e):
    seen={e};t=[e];best=0
    while t:
        q=t.pop()
        if q<Q:best=max(best,sum(digits(q)));continue
        for _,x in state(Q,q):
            if x not in seen:seen.add(x);t.append(x)
    return best
def predict(a,e):
    if a%3==0 and not e:return "bounded"
    if pow3(a):return "polynomial"
    return "exponential"
def R(Q,h):return (Q**h-1)//(Q-1)
@cache
def subs(n):
    if n==0:return (0,)
    return tuple(3*w+t for w in subs(n//3) for t in range(n%3+1))
def digit_deg(Q,e):
    return max(sum(digits(0 if not z else 1+(z-1)%(Q-1))) for z in subs(e))
def main():
    ct=Counter(); inc=0; tested_bounds=0
    for a in range(2,122):
        for e in list(range(41))+[75,121,199]:
            typ,k=type_scc(a,e);assert typ==predict(a,e),(a,e,k)
            if pow3(a):assert k==deg_reach(a,e);inc+=1
            ct[typ]+=1
    for d in range(1,5):
        Q=3**d
        for e in range(Q):
            shape=digits(e)+[0]*d
            for m in range(18):
                predicted=1
                for i in range(d):
                    l=max(0,(m+d-1-i)//d)
                    predicted*=comb(l+shape[i],shape[i])
                assert support(Q,e,m)==predicted
                tested_bounds+=1
    nraw=0
    for a in range(2,19):
        for e in range(32):
            raw=[(comb(a*j+e,j)%3!=0) for j in range(82)]
            for m in range(5):assert sum(raw[:3**m])==support(a,e,m)
            seed=any((a*r+e)%9<3 and r<=(a*r+e)%9 and (a%3 or a*r+e>=9) for r in range(3))
            real=[j for j in range(4,82) if raw[j] and comb(a*j+e,3)%3==0]
            if real:assert seed
            if not seed:assert not real
            nraw+=len(raw)
    repcases=shift=0
    for d in range(1,5):
        Q=3**d
        rep=[R(Q,h) for h in range(10)]
        for s in range(3):
            vals=({0} if s==0 else set(rep) if s==1 else {a+b for a in rep for b in rep})
            for j in range(801):
                # Direct integer for small inputs and exact digit support for larger.
                n=Q*j+s
                if n<10000:hit=comb(n,j)%3!=0
                else:
                    x,y=n,j;hit=True
                    while y:
                        if y%3>x%3:hit=False;break
                        x//=3;y//=3
                assert hit==(j in vals);repcases+=1
        for h in range(2,12):
            for k in range(1,200):
                expected=(k%(2**(h-(d%2)))==0)
                assert (R(Q,k)%(2**h)==0)==expected;shift+=1
    print("SCC growth classification by multiplicitous edges",dict(sorted(ct.items())))
    print("polynomial degree vs reachable digit-sum",inc)
    print("small-offset exact polynomial support",tested_bounds)
    print("raw binomial comparisons",nraw,"repunit support",repcases,"stride checks",shift)
    cnt=shadow=0
    for X in range(250):
        for P in (1,3,9,27,81):
            for d in (1,2,3,4):
                A={z+t*P for z in subs(X) for t in range(d+1)}
                B={z for t in range(d+1) for z in subs(X+t*P)}
                assert A==B;shadow+=1
    for Q in (3,9,27,81):
        for e in range(1250):
            assert deg_reach(Q,e)==digit_deg(Q,e);cnt+=1
    print("setwise digit-shadow identities",shadow,"cyclic degree crosschecks",cnt)
    for Q in (3,9,27,81):
        ex=next(((e,deg_reach(Q,e),min(2*(len(digits(Q))-1),sum(digits(e))))
                  for e in range(1,2000) if deg_reach(Q,e)<min(2*(len(digits(Q))-1),sum(digits(e)))),None)
        print("simple degree cap not always attained; Q,example",Q,ex)
if __name__=="__main__":main()
