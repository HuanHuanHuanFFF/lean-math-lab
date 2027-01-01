#!/usr/bin/env python3
"""Exact checks for the first hidden Hall-type fault on two central Boolean levels.
No third-party dependencies. Ordinary selftest checks actual surviving degrees.
"""
from fractions import Fraction
from itertools import combinations
from math import comb, factorial
from argparse import ArgumentParser
import importlib.util
from pathlib import Path

def load_checker():
    p=Path(__file__).with_name("boolean-fault-spectrum.py")
    spec=importlib.util.spec_from_file_location("fault_spectrum",p)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
    return m

def bits(indices):
    return sum(1<<x for x in indices)

def target(j,m):
    return m*(j+1)-comb(m,2)

def exact_scores(j,m):
    A=comb(2*j+1,j-1); B=comb(2*j+1,j); r=j+2
    def F(s):
        return Fraction(A*(s*r-comb(s,2))-B*s,A-s)
    a=min(F(m),F(r+1)); b=min(F(m+1),F(r+1))
    d=target(j,m)
    assert d-1<a<d<b and 1<Fraction(B-d,A)<1+Fraction(1,m)
    return a,b

def neighborhood(x,N):
    full=(1<<N)-1; others=full^x
    while others:
        b=others&-others; yield x|b;others-=b

def constructed_graph(j,m):
    """Build the damaged hypergraph; check every left vertex and all subfamilies
    inside the unique exceptional star. Large outside tests follow from the
    minimum measured outside degree and the separately checked all-size cutoff."""
    N=2*j+1; k=j-1
    C=(1<<(k-1))-1
    S=[C | (1<<i) for i in range(k-1,k-1+m)]
    A=comb(N,k); B=comb(N,j); d=target(j,m)
    U=set().union(*(set(neighborhood(x,N)) for x in S))
    H={S[i] | S[(i+1)%m] for i in range(m)}
    D=U-H
    assert len(U)==m*(j+2)-comb(m,2) and len(D)==d and len(H)==m
    lam=Fraction(B-d,A)
    for selected in range(1,(1<<m)-1):
        hits=set().union(*(set(neighborhood(x,N)) for i,x in enumerate(S) if selected>>i&1))-D
        assert len(hits)>lam*selected.bit_count()
    assert len(H)<m*lam
    minoutside=N+1; star=set(S)
    for kset in combinations(range(N),k):
        x=bits(kset)
        if x in star:continue
        degree=sum(y not in D for y in neighborhood(x,N))
        minoutside=min(minoutside,degree)
    assert minoutside>=j+2-m and minoutside>m*lam
    patterns=comb(N,j-2)*comb(j+3,m)*factorial(m-1)//2
    return A,minoutside,patterns

def residual_graphs(m):
    """Enumerate every labelled simple m-vertex graph with m edges, independently
    testing all proper nonempty subsets; exactly the cycles should pass."""
    pairs=[(1<<a)|(1<<b) for a,b in combinations(range(m),2)]
    found=0; total=0
    for H in combinations(pairs,m):
        total+=1
        if any(sum(bool(h&(1<<v)) for h in H)<2 for v in range(m)):continue
        if all(sum(bool(h&u) for h in H)>u.bit_count() for u in range(1,2**m-1)):
            found+=1
    assert found==factorial(m-1)//2
    return found,total

def main():
    p=ArgumentParser(description=__doc__)
    p.add_argument("--max-j",type=int,default=110)
    p.add_argument("--graph-j",type=int,default=10)
    p.add_argument("--cycle-m",type=int,default=7)
    a=p.parse_args(); spec=load_checker();ar=0;chk=0;rows=0;graphs=0
    for j in range(6,a.max_j+1):
        for m in range(3,j//2+1):
            f,g=exact_scores(j,m);ar+=1
            if j<=25:
                assert spec.threshold(2*j+1,j-1,j,m)[0]==f
                assert spec.threshold(2*j+1,j-1,j,m+1)[0]==g
                chk+=2
    for j in range(6,a.graph_j+1):
        for m in range(3,j//2+1):
            A,md,num=constructed_graph(j,m);rows+=A;graphs+=1
            print("damaged_graph",j,m,"left",A,"outside_min",md,"unique-pattern count",num)
    cyc=0
    for m in range(3,a.cycle_m+1):
        k,t=residual_graphs(m);cyc+=t;print("cycles/graphs",m,k,t)
    print("arithmetic_pairs",ar,"full_spectrum_crosschecks",chk,
          "explicit_damaged_graphs",graphs,"actual_left_vertices",rows,"residual_graphs",cyc)

if __name__=="__main__": main()
