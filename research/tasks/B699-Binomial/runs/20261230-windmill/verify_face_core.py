#!/usr/bin/env python3
"""Exact small-core enumeration. Exhaust all real-rooted integral candidate f-polynomials at edge deficit delta,
up to adjoining simplex vertices. No floating-point root test. Requires SymPy 1.14."""
from math import comb
from functools import lru_cache
from collections import Counter
import sympy as sp
x=sp.Symbol('x')

@lru_cache(None)
def roots_real(c):
    p=sp.Poly.from_list(list(c),gens=x,domain=sp.ZZ)
    # count_roots counts distinct roots on the interval; square-free factors restore multiplicity.
    return all(f.count_roots(-sp.oo,sp.oo)==f.degree() for f,e in p.sqf_list()[1])

def normalized_derivative_prefix(vals,d):
    # kth derivative of t^d f(-1/t), where k=d-s, and s=len(vals)-1, scaled by k!.
    s=len(vals)-1
    return tuple((-1)**i*comb(d-i,d-s)*v for i,v in enumerate(vals))

def core_polys(delta):
    if delta==0: return [(0,(1,))]
    out=set()
    for r in range(2,2*delta+1):
        b=comb(r,2)-delta
        if b<0: continue
        if b==0:
            out.add((r,(1,r)))
            continue
        # Degree r forces all its positive reciprocal roots to equal one (integer leading
        # coefficient at least one, AM-GM with average one), which has deficit zero.
        for d in range(2,r):
            if d*(r+2*delta)<r*r: continue
            start=(1,r,b)
            if not roots_real(normalized_derivative_prefix(start,d)): continue
            def extend(vals):
                s=len(vals)-1
                if s==d:
                    if sum((-1)**i*v for i,v in enumerate(vals))!=0: out.add((r,vals))
                    return
                # Newton plus positivity/AM-GM for coefficient size gives a finite exact bound.
                cap=min(comb(r,s+1), vals[-1]**2 * s*(d-s)//(vals[-2]*(s+1)*(d-s+1)))
                for z in range(1,cap+1):
                    w=(*vals,z)
                    if roots_real(normalized_derivative_prefix(w,d)): extend(w)
            extend(start)
    return sorted(out)

def binrep(m,k):
    # Unique k-binomial representation, greedy.
    out=[]
    for i in range(k,0,-1):
        if not m: break
        t=i
        while comb(t+1,i)<=m: t+=1
        out.append((t,i)); m-=comb(t,i)
    assert not m
    return out

def shadow_min(m,k):
    return sum(comb(t,i-1) for t,i in binrep(m,k))

def kk_ok(c):
    return all(c[i-1]>=shadow_min(c[i],i) for i in range(2,len(c)))

def six_vertex_check():
    """Different enumeration: all Boolean ideals, with genuine vertices, by deletion and link."""
    n=6; prior=[0,1]
    for d in range(1,n):
        step=1<<(d-1)
        prior=[a|(b<<step) for a in prior for b in prior if not b&~a]
    rank=[sum(1<<m for m in range(1<<n) if m.bit_count()==k) for k in range(n+1)]
    vectors=Counter(); total=0
    for a in prior:
        for b in prior:
            if b&~a: continue
            total+=1
            m=a|(b<<32)
            if (m&rank[1])!=rank[1]: continue
            vectors[tuple((m&v).bit_count() for v in rank)]+=1
    rr=0; by=Counter()
    for c,lab in vectors.items():
        d=comb(n,2)-c[2]
        v=list(c)
        while v[-1]==0: v.pop()
        if not roots_real(tuple(reversed(v))):continue
        rr+=lab; by[d]+=lab
        r=n
        while len(v)>1 and not sum((-1)**i*q for i,q in enumerate(v)):
            w=[v[0]]
            for q in v[1:-1]: w.append(q-w[-1])
            assert w[-1]==v[-1]; v=w; r-=1
        assert r<=2*d
        if r==2*d: assert v==[comb(d,i)*2**i for i in range(d+1)]
        if d<=5: assert (r,tuple(v)) in pre[d]
    print('six-vertex census (all ideals, actual six vertices, distinct vectors, real-rooted labelled):',
          total,sum(vectors.values()),len(vectors),rr)
    print('real-rooted labelled by missing edges:',dict(sorted(by.items())))
    assert (total,sum(vectors.values()),len(vectors),rr)==(7828354,7785062,457,327469)

if __name__=='__main__':
    import argparse
    ap=argparse.ArgumentParser(); ap.add_argument('--limit',type=int,default=5)
    ap.add_argument('--six',action='store_true'); args=ap.parse_args()
    limit=args.limit
    pre={d:set(core_polys(d)) for d in range(max(limit,5 if args.six else 0)+1)}
    for delta in range(limit+1):
        rows=sorted(pre[delta])
        assert all(kk_ok(c) for r,c in rows)
        print('deficit',delta,'cores',len(rows),'by r',dict(sorted(Counter(r for r,c in rows).items())),flush=True)
        for r,c in rows: print(r,','.join(map(str,c)),flush=True)
    if args.six: six_vertex_check()
