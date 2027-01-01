#!/usr/bin/env python3
"""First missing colex face off the last vertex; certify by actual subsets, not shadows."""
from argparse import ArgumentParser
from math import comb,isqrt

def threshold(n):
    q=n-1
    z=5*q*q-18*q+17
    return (3-q+isqrt(z))//2+2

def direct(n):
    last=1<<(n-1)
    E,D=3,12
    full=(1<<n)-1
    # Binary order on equal-popcount masks is colex. Generate original matching faces directly.
    original=[0]*(n+1)
    for s in range(full+1):
        if s&E!=E and s&D!=D: original[s.bit_count()]+=1
    compressed=bytearray(full+1)
    taken=[0]*(n+1)
    for s in range(full+1):
        k=s.bit_count()
        if taken[k]<original[k]:
            compressed[s]=1
            taken[k]+=1
    assert taken==original
    min_rank=n+1
    relevant=0
    for s in range(full+1):
        bits=s; minimal=True
        while bits:
            bit=bits&-bits; bits-=bit
            if not compressed[s^bit]:
                assert not compressed[s], ("not downward closed",n,s)
                minimal=False
        if not compressed[s] and minimal:
            relevant|=s
            if not s&last:min_rank=min(min_rank,s.bit_count())
    assert min_rank==threshold(n), (n,min_rank,threshold(n))
    assert 2*min_rank>n and relevant.bit_count()>=min_rank
    return original, min_rank, relevant.bit_count()

def algebra(n):
    all_ranks=[]
    for k in range(1,n):
        t,q=k-1,n-1
        def S(d):return comb(n-d,k-d) if k>=d else 0
        by_count=2*S(2)-S(4)>comb(n-1,k-1)
        by_sign=t*t+(q-3)*t>(q-1)*(q-2)
        assert by_count==by_sign,(n,k)
        if by_count: all_ranks.append(k)
    assert all_ranks and all_ranks[0]==threshold(n)

if __name__=="__main__":
    a=ArgumentParser()
    a.add_argument("--direct",type=int,default=18)
    a.add_argument("--arithmetic",type=int,default=300)
    z=a.parse_args()
    for n in range(4,z.direct+1):
        _,m,r=direct(n)
        print(f"N={n} first_off_last={m} noncone_vertices={r}")
    for n in range(4,z.arithmetic+1):algebra(n)
    print(f"Arithmetic threshold checked through N={z.arithmetic}.")
