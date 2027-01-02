#!/usr/bin/env python3
"""Exact critical-window counts on cubic-shaped rows; preset ternary/quinary colors.
Neither factors a row nor tests the unrestricted Erdos conjecture."""
from math import comb, isqrt
from itertools import combinations_with_replacement

def root4(x): return isqrt(isqrt(x))
def stride(n):
    # smallest power of two whose fourth power strictly exceeds 3 n^3
    return 1<<root4(3*n**3).bit_length()

def digits(n,p):
    ds=[]
    while n: n,d=divmod(n,p);ds.append(d)
    return ds or [0]
def any_nonzero(n,lo,hi,p):
    # Largest number <=hi having all digits <= those of n. Return only a Boolean.
    if lo>hi:return False
    nd=digits(n,p); ds=digits(hi,p)+[0]*len(nd)
    tight=True; value=0
    for i in reversed(range(len(nd))):
        ceiling=ds[i] if tight else p-1
        d=min(nd[i],ceiling)
        if d<ceiling:tight=False
        value=p*value+d
    return value>=lo
def limits(n,c,P):
    w=c*root4(n**3)
    return max(4,(n-w+P-1)//P),min(n//2,(n+w)//P)
def allowed_words(p,k):
    # Exact Lucas zero prefixes for floor(x/p), first digit nonzero
    for ds in combinations_with_replacement(range(1,p),k):
        v=0
        for d in ds:v=p*v+d
        yield v
def fullscan(L,p,c,res): # reference; no leading-word pruning
    lo=p**L; hi=p*lo; M=stride(lo)
    ans=[]
    for n in range(((lo+M-1)//M)*M,hi,M):
        if not (n%res[0] in res[1]):continue
        H=n&-n
        if H**4<=3*n**3:continue
        a,b=limits(n,c,p)
        if any_nonzero(n,a,b,p):ans.append(n)
    return ans
def quick(L,p,c,res):
    lo=p**L; hi=p*lo; M=stride(lo)
    Q=1;e=0
    while Q<=c*root4((hi-1)**3): Q*=p;e+=1
    if e>L: return fullscan(L,p,c,res)
    out=[]
    for x in allowed_words(p,L+1-e):
        a=max(lo,Q*x); b=min(hi,Q*(x+1))
        for n in range(((a+M-1)//M)*M,b,M):
            if not (n%res[0] in res[1]):continue
            H=n&-n
            if H**4<=3*n**3:continue
            l,r=limits(n,c,p)
            if any_nonzero(n,l,r,p):out.append(n)
    assert len(out)==len(set(out))
    return out
def main():
    controls=0
    for p in (3,5):
        for n in range(1,75):
            for l in range(n+1):
                for r in (l,min(n,l+2),n):
                    assert any_nonzero(n,l,r,p)==any(comb(n,j)%p for j in range(l,r+1))
                    controls+=1
    res=(45,{i for i in range(45) if i%9 in (0,1,2) and i%5 in (0,1,2)})
    for L in range(8,25):
        for c in (1,8,64):
            assert fullscan(L,3,c,res)==quick(L,3,c,res),(L,c)
    print('ordinary integer interval checks',controls,'complete grid cross-checks',51)
    for c in (1,16,256):
        for L in (32,64,96,128):
            lost=quick(L,3,c,res); also5=0
            for n in lost:
                l,r=limits(n,c,3)
                # "both somewhere" is an upper bound on a common missing column
                also5+=any_nonzero(n,l,r,5)
            print('C,L,ternary-lost,also-quinary-somewhere',c,L,len(lost),also5)
if __name__=='__main__':main()
