#!/usr/bin/env python3
"""Check fixed-modulus Pascal colors against actual Pascal addition (no unknown factors)."""
from math import comb
from collections import Counter

def profiles(n):
    v=n
    number=1
    central=1
    while v:
        v,digit=divmod(v,3)
        number*=digit+1
        if digit==1: central=0
    return number,central

def formulas(m):
    L=3**m
    slots=(L-1)*(27*L-33)//4
    misses=(6**(m+1)+2**(m+1))//2-6*L+2
    return slots-misses,misses

def extremal(v):
    w=v+1
    while w%3==0:w//=3
    return w in {1,2}

def main():
    H=3**7
    cur=[1]
    hits=misses=0
    levels={}
    exact_raw=0
    for n in range(H):
        count=sum(z!=0 for z in cur)
        midpoint=int(n%2==0 and cur[n//2]!=0)
        assert (count,midpoint)==profiles(n)
        eligible=n>=3 and cur[3]==0
        if n<3: eligible=True  # choose(n,3)=0; no legal column exists
        assert eligible==(n%9<3)
        if eligible:
            T=sum(z==0 for z in cur[4:n//2+1])
            M=sum(z!=0 for z in cur[4:n//2+1])
            if n>=9:
                v,s=divmod(n,9); f,c=profiles(v)
                assert 2*M+2*(s+1)==(s+1)*f+(s!=1)*c
                bound=(s+1)*(v+1)+(s!=1)*(v%2==0)
                lhs=2*M+2*(s+1)
                assert lhs<=bound and ((lhs==bound)==extremal(v))
            if n<243:
                for j in range(4,n//2+1):
                    assert ((comb(n,3)%3==0 and comb(n,j)%3==0)==(cur[j]==0))
                    exact_raw+=1
            hits+=T;misses+=M
        if n+1 in (3**k for k in range(2,8)):
            levels[n+1]=hits,misses
        cur=[1]+[(x+y)%3 for x,y in zip(cur,cur[1:])]+[1]
    print("H,hit,eligible_miss")
    for H,(good,bad) in levels.items():
        m=0
        while 9*3**m<H:m+=1
        assert (good,bad)==formulas(m)
        print(f"{H},{good},{bad}")
    print("rowwise_pascal_recurrence_checks=2187")
    print("raw_binomial_comparisons="+str(exact_raw))
    for m in (6,7,8,9):
        good,bad=formulas(m)
        print("formula_only",9*3**m,good,bad)

if __name__=="__main__":main()
