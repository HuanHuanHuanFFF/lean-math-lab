#!/usr/bin/env python3
"""Independent finite automata and exact binomial controls; Python standard library."""
from collections import defaultdict, deque
from math import comb, gcd

def vertices(p,A,B,geometric):
    C=B-A
    V=range(-A,C+1) if geometric else range(-A-B,C+B+1)
    V=set(V); adj={t:[] for t in V}
    for t in V:
        for d in range(p):
            for u in range(d+1):
                e=p*t+A*d-B*u
                if e in V: adj[t].append((e,d,u))
    return adj

def reach(start,adj):
    seen=set(start); todo=list(start)
    while todo:
        for v in adj[todo.pop()]:
            if v not in seen: seen.add(v);todo.append(v)
    return seen

def components(adj):
    # Kosaraju, including parallel edges (needed later for branching)
    vs=set(adj);seen=set();order=[]
    def dfs(t):
        if t in seen:return
        seen.add(t)
        for s in adj[t]:dfs(s)
        order.append(t)
    for t in vs:dfs(t)
    rev={v:[] for v in vs}
    for t in vs:
        for s in adj[t]:rev[s].append(t)
    groups=[];seen.clear()
    def back(t,g):
        if t in seen:return
        seen.add(t);g.add(t)
        for s in rev[t]:back(s,g)
    for t in reversed(order):
        if t not in seen:
            g=set();back(t,g);groups.append(g)
    return groups,rev

def branching(p,A,B,geometric):
    g=vertices(p,A,B,geometric)
    adj={t:[s for s,d,u in es] for t,es in g.items()}
    groups,rev=components(adj)
    useful=reach([0],adj)
    if not geometric:
        # accepted terminal floor remainder 0,...,B-1
        useful &= reach(range(B),rev)
    for g in groups:
        if not g<=useful:continue
        if any(sum(s in g for s in adj[t])>=2 for t in g):
            return True
    return False

def finite(p,A,B,k):
    G=vertices(p,A,B,False)
    # Count all k-digit words including leading zero on purpose
    x={0:1}
    for _ in range(k):
        y=defaultdict(int)
        for t,m in x.items():
            for s,d,u in G[t]:y[s]+=m
        x=y
    return sum(m for t,m in x.items() if 0<=t<B)

def main():
    checks=0; controls=0
    for p in (2,3,5,7):
        small=0
        for B in range(2,81):
            b=B
            while b%p==0:b//=p
            for A in range(1,B//2+1):
                if gcd(A,B)!=1:continue
                flag=(A!=1 or b!=1)
                for geo in (0,1):
                    assert branching(p,A,B,geo)==flag,(p,A,B,geo)
                    checks+=1
                if B<=20:
                    for k in range(1,10):
                        if p**k>480: break
                        truth=sum(comb(x,A*x//B)%p!=0 for x in range(p**k))
                        assert finite(p,A,B,k)==truth,(p,A,B,k)
                        controls+=1
                        small+=p**k
        print('p',p,'finite row checks',small)
    print('SCC classifications',checks,'exact histogram totals',controls)
if __name__=='__main__':main()
