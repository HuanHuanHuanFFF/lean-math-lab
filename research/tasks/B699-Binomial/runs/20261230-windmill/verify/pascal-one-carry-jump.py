#!/usr/bin/env python3
"""Exact (integer and rational only) certificates for a one-carry entropy jump."""
from collections import defaultdict
from fractions import Fraction as Q
from itertools import product
from math import comb
from sys import path
from pathlib import Path
import runpy

ray=runpy.run_path(str(Path(__file__).with_name('pascal-rational-rays.py')))
def vector_bounds(S,adj,steps):
    w={s:1 for s in S}
    mul=lambda z:{t:sum(z[v] for v in adj[t] if v in S) for t in S}
    for _ in range(steps):w=mul(w)
    z=mul(w)
    qs=[Q(z[t],w[t]) for t in S]
    # min/max of M*w/w bound the Perron root without any floating point
    return min(qs),max(qs)

def exact_low(p,A,B,k):
    C=B-A; val={(0,0,0):1}
    for i in range(k):
        nxt=defaultdict(int)
        for (s,out,r),m in val.items():
            for u in range(p):
                for v in range(p):
                    for low in (0,1):
                        d=u+v+low-p*out
                        t=p*s+A*d-B*u
                        if r+low<=1 and 0<=d<p and -A<=t<B:
                            nxt[t,low,r+low]+=m
        val=nxt
    return [sum(m for (s,h,r),m in val.items() if 0<=s<B and h==0 and r==z)
            for z in (0,1)]

def test(p,lo0,hi0,lo1,hi1):
    A=1+p+p*p; C=p**3; B=A+C; K=p-1
    g=ray['vertices'](p,A,B,True); adj={t:[v for v,_,_ in es] for t,es in g.items()}
    Scc,_=ray['components'](adj)
    acc=ray['reach']([0],adj)
    def digits(t):
        T=K*(t+A)
        return tuple((T//p**i)%p for i in (3,2,1,0))
    # Residual p^4-1 has four max digits (separate from the zero vector).
    assert len({digits(t) for t in g})==len(g)
    levels={j:{t for t in g if sum(digits(t))==j*K} for j in range(5)}
    assert {frozenset(s) for s in Scc}=={frozenset(s) for s in levels.values()}
    assert 0 in levels[3] and -1 in levels[2] and acc==levels[3]|levels[4]
    for t,es in g.items():
        a,b,c,d=digits(t); n=sum((a,b,c,d))
        for v,rd,u in es:
            w=K-rd
            wrap=int(w>b)
            assert digits(v)==(b-w+p*wrap,c,d,w+a-wrap)
            assert sum(digits(v))==n+wrap*K
    bounds={j:vector_bounds(s,adj,40) for j,s in levels.items()}
    assert lo0<bounds[3][0]<=bounds[3][1]<hi0<lo1<bounds[2][0]<=bounds[2][1]<hi1
    assert all(bounds[j][1]<lo1 for j in (0,1,3,4))
    # Word (row p,column 1) has one and only one carry, ends at residual -1.
    assert A*p-B==-1 and comb(p,1)==p
    good=sum(1 for t in levels[2] if 0<=t<B)
    assert good
    stop=1
    while p**stop<=1100:stop+=1
    direct=0
    for k in range(stop):
        count=exact_low(p,A,B,k); want=[0,0]
        for n in range(p**k):
            v=comb(n,A*n//B)
            if v%p:want[0]+=1
            elif v%(p*p):want[1]+=1
        assert want==count
        direct+=p**k
    return [len(levels[j]) for j in range(5)],direct

for pp,vv in [(2,[1380,1381,1401,1402]),(3,[1766,1767,1849,1850]),
              (5,[2544,2545,2790,2791]),(7,[3324,3325,3747,3748])]:
    sizes,tests=test(pp,*[Q(x,1000) for x in vv])
    print('p',pp,'level sizes',sizes,'binomial controls',tests,'certified millirate bounds',vv)

# Independent 0-1 shortest paths in the two-boundary-carry graph:
# check the general level-access cost without using the digit-sum proof.
from collections import deque
state_checks=0
for p in (2,3,5):
    for m in range(1,8):
        C=p**m; A=(C-1)//(p-1); B=A+C
        if B>3500: break
        g=ray['vertices'](p,A,B,True)
        adj={t:[v for v,d,u in es] for t,es in g.items()}
        groups,_=ray['components'](adj) if len(g)<600 else ([],None)
        def level(t):
            T=(p-1)*(t+A); digit_sum=0
            while T: digit_sum+=T%p; T//=p
            return digit_sum//(p-1)
        if groups:
            assert len(groups)==m+2 and all(len({level(t) for t in S})==1 for S in groups)
        dist={(0,0):0}; queue=deque([(0,0)])
        while queue:
            t,h=queue.popleft()
            for d,u,low in product(range(p),range(p),range(2)):
                if not 0<=d+p*h-u-low<p: continue
                t2=p*t+A*d-B*u; cost=dist[t,h]+low
                if -A<=t2<B and cost<dist.get((t2,low),m+5):
                    dist[t2,low]=cost
                    (queue.append if low else queue.appendleft)((t2,low))
        for t in g:
            assert dist[t,0]==max(0,m-level(t)),(p,m,t)
        state_checks+=len(g)
print('general minimum-cost states checked',state_checks)
