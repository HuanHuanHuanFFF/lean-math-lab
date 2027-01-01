#!/usr/bin/env python3
"""Exact finite cross-checks for the second and terminal hidden-matching regimes."""
import importlib.util
from argparse import ArgumentParser
from fractions import Fraction
from itertools import combinations
from math import comb
from pathlib import Path
from random import Random
def load(name):
    spec=importlib.util.spec_from_file_location(name.replace("-","_"),Path(__file__).with_name(name+".py"))
    mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod);return mod
base=load("hidden-hall-cycle")
spec=load("boolean-fault-spectrum")

def thresholds(j):
    h=j//2; r=j+2; A=comb(2*j+1,j-1);B=comb(2*j+1,j)
    def F(s,w):return Fraction(A*w-B*s,A-s)
    def small(s):return F(s,s*r-comb(s,2))
    dj=j*(j+3)//2;tt=dj-2
    assert A>j*(h+1)*dj
    tmin=Fraction(B-tt,A)-1
    assert tmin*h<1<tmin*(h+1) and tmin*j<2<tmin*(j+1) and tmin*(j+3)<3
    tail=r+1; wt=comb(tail,2)
    assert tt-1<small(tail)<tt and min(small(s) for s in (j,j+1,j+2))>tt
    later=[(tail+1,wt+r-1),(tail+r,wt+comb(r,2)),(comb(r+2,2),comb(r+2,3))]
    after=min(F(s,w) for s,w in later)
    assert after>tt
    values={s:min(small(s),small(tail)) for s in range(1,tail+1)}
    values[tail+1]=after
    for m in range(h+1,j):
        d=base.target(j,m);t=d-1;lam=Fraction(B-t,A)-1
        assert t-1<values[m]<t<values[m+1]
        assert lam*h<1<lam*(h+1) and lam*m<2
    return values

def paths(v,number):
    e=v+number-2
    lengths=[e//number+(i<e%number) for i in range(number)]
    out=[];i=2
    for length in lengths:
        seq=[0]+list(range(i,i+length-1))+[1]
        i+=length-1
        out.extend(zip(seq,seq[1:]))
    assert i==v and len(set(frozenset(x) for x in out))==e
    return out

def graph_check(j,m,terminal):
    h=j//2;v=j+3 if terminal else m
    G=paths(v,4 if terminal else 3)
    N=2*j+1;k=j-1;core=(1<<(k-1))-1
    extra=list(range(k-1,N));S=[core|1<<i for i in extra[:v]]
    U=set().union(*(set(base.neighborhood(x,N)) for x in S))
    remain={S[a]|S[b] for a,b in G};D=U-remain
    A=comb(N,k);B=comb(N,j);t=len(D); lam=Fraction(B-t,A)
    assert t==(j*(j+3)//2-2 if terminal else base.target(j,m)-1)
    full=(1<<v)-1;bitsE=[(1<<a)|(1<<b) for a,b in G]
    # All tests among every core-containing lower face, including the unselected extras.
    H=[(1<<a)|(1<<b) for a,b in combinations(range(len(extra)),2)
       if (core|(1<<extra[a])|(1<<extra[b])) not in D]
    fail=[q for q in range(1,1<<len(extra)) if sum(bool(q&e) for e in H)<lam*q.bit_count()]
    assert fail==[full]
    # Every lower face not containing the core can lose at most one neighbor even
    # if we count *only* its neighbors that avoid the whole affected upper star.
    ext=0;mind=N+1
    for z in combinations(range(N),k):
        x=base.bits(z)
        if x&core==core:continue
        deg=sum(y&core!=core for y in base.neighborhood(x,N))
        mind=min(mind,deg);ext+=1
    assert mind>=j+1 and Fraction(mind)-Fraction(v-1,2)>lam
    return len(H),len(fail),ext

def circuit_test(edges,v):
    """Every deletion of a single edge leaves a pseudoforest (loops allowed)."""
    def pseudo(E):
        parent=list(range(v));V=[1]*v;nedge=[0]*v
        def find(i):
            while i!=parent[i]: i,parent[i]=parent[i],parent[parent[i]]
            return i
        for a,b in E:
            a,b=find(a),find(b)
            if a!=b:
                parent[b]=a;V[a]+=V[b];nedge[a]+=nedge[b]
            nedge[a]+=1
        return all(nedge[i]<=V[i] for i in range(v) if parent[i]==i)
    return not pseudo(edges) and all(pseudo(edges[:i]+edges[i+1:]) for i in range(len(edges)))
def girth(edges,v):
    # Remove each edge and seek the shortest alternate route between its endpoints.
    g=v+1
    for i,(a,b) in enumerate(edges):
        Q=[a];dist={a:0}
        for u in Q:
            if u==b:break
            for k,(p,q) in enumerate(edges):
                if k==i or u not in (p,q):continue
                w=q if u==p else p
                if w not in dist:dist[w]=dist[u]+1;Q.append(w)
        if b in dist:g=min(g,dist[b]+1)
    return g
def allproper(E,v,lam):
    bits=[(1<<a)|(1<<b) for a,b in E]
    return all(sum(bool(mask&e) for e in bits)>lam*mask.bit_count() for mask in range(1,(1<<v)-1))
def residues():
    c=0;nok=0;rng=Random(270101)
    for j,v in ((6,4),(6,5),(7,4),(7,5),(7,6),(8,5),(8,6),(8,7)):
        A=comb(2*j+1,j-1);B=comb(2*j+1,j);t=base.target(j,v)-1;lam=Fraction(B-t,A)
        options=list(combinations(range(v),2))+[(i,i) for i in range(v) for _ in range(2)]
        trials=combinations(options,v+1) if v<=4 else (tuple(rng.sample(options,v+1)) for _ in range(5000))
        for E in trials:
            actual=allproper(E,v,lam)
            predict=circuit_test(E,v) and girth(E,v)>=v-j//2
            assert actual==predict,(j,v,E)
            c+=1;nok+=actual
    return c,nok
def main():
    p=ArgumentParser(description=__doc__);p.add_argument('--max-j',type=int,default=110)
    p.add_argument('--graph-j',type=int,default=9);a=p.parse_args()
    total=0;checks=0;ng=0;nvertices=0
    for j in range(6,a.max_j+1):
        vals=thresholds(j);total+=len(vals)
        if j<=36:
            for k,v in vals.items():
                assert spec.threshold(2*j+1,j-1,j,k)[0]==v,(j,k,v);checks+=1
        if j<=a.graph_j:
            for v in range(j//2+1,j):
                _,_,z=graph_check(j,v,False);ng+=1;nvertices+=z
            _,_,z=graph_check(j,j+3,True);ng+=1;nvertices+=z
    ex,ok=residues()
    print("rank/cutoff arithmetic",total,"independent exact thresholds",checks)
    print("explicit graphs",ng,"off-core actual vertices",nvertices)
    print("residual multigraph checks",ex,"meeting all tests",ok)
if __name__=="__main__":main()
