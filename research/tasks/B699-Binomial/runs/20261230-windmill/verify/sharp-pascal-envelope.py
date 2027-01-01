#!/usr/bin/env python3
"""Fixed ternary Pascal envelopes; integers only, standard library; no primality search."""
from functools import lru_cache
from math import comb,prod
from itertools import product
from collections import Counter

@lru_cache(None)
def K(n,b):
    return 1 if not n else sum(K(n-1,2-x) for x in range(b+1))
def f(m): return K(m,2)
def cap(a,e,m,r):
    R=1
    for i in range(r):
        b=e%3; e//=3
        R*=K((m+r-1-i)//r, 2-b if a%3==1 else b)
    return R
def val3(z):
    r=0
    while z%3==0: z//=3;r+=1
    return r
def carries(x,y):
    n=c=0
    while x or y or c:
        c=(x%3+y%3+c)//3;n+=c;x//=3;y//=3
    return n

# Raw materialized rows (no use of Lucas or Kummer by this oracle).
raw=0
for m in range(5):
    P=3**m
    for a in range(2,14):
        for e in range(7):
            assert [val3(comb(a*j+e,j)) for j in range(P)]==[carries(j,(a-1)*j+e) for j in range(P)]
            raw+=P

# Use only the low digits as an independent all-shift nonzero oracle.
def permits(j,n):
    while j:
        if j%3>n%3:return False
        j//=3;n//=3
    return True
tests=0
for m in range(7):
    P=3**m
    for a in range(2,50):
        for e in range(25):
            lhs=sum(permits(j,a*j+e) for j in range(P))
            if a%3==2: assert lhs==2**m
            else:
                r=val3(a if a%3==0 else a-1)
                full=prod(f((m+r-1-i)//r) for i in range(r))
                assert lhs<=cap(a,e,m,r)<=full
                if a==1+3**r and e<3**r: assert lhs==cap(a,e,m,r)
            tests+=1
for r in range(1,7):
    for m in range(9):
        assert sum(permits(j,(1+3**r)*j) for j in range(3**m))==prod(f((m+r-1-i)//r) for i in range(r))

# Exactly-d transfer with the terminal forced-zero digit.
def histogram(m):
    C={(0,0,0):1}
    for _ in range(m):
        D=Counter()
        for (u,c,d),h in C.items():
            for v in range(3):
                q=(u+v+c)//3;D[v,q,d+q]+=h
        C=D
    out=Counter()
    for (u,c,d),h in C.items():out[d+(u+c)//3]+=h
    return out
H=[histogram(m) for m in range(27)]
for m in range(9):
    assert H[m]==Counter(carries(j,3*j) for j in range(3**m))
for m,h in enumerate(H):
    assert sum(h.values())==3**m and h[0]==f(m)
# Coefficients of D(T,z), N(T,z), increasing T degree.
D=[[1],[-2,-2],[-1,4,-1],[1,1,1,1],[0,-1,-1,-1]]
N=[[1],[1, -2],[-1,-1,1],[0,1]]
for m in range(len(H)):
    for d in range(m+6):
        got=sum(v*H[m-i][d-j] for i,row in enumerate(D) if m>=i for j,v in enumerate(row))
        want=N[m][d] if m<len(N) and d<len(N[m]) else 0
        assert got==want,(m,d,got,want)
# Check the guarded packet 0,2,1,0: every selected slot is a block start,
# and different placements yield different sets of outgoing carries.
def carryset(w):
    s=set();c=u=0
    for i,v in enumerate((*w,0)):
        c=(u+v+c)//3
        if c:s.add(i)
        u=v
    return s
for m in range(5,10):
    for a in range(m-3):
        for word in product(range(3),repeat=m-4):
            b=word[:a];c=word[a:]
            if all(x+y<=2 for z in (b,c) for x,y in zip(z,z[1:])):
                assert carryset(b+(0,2,1,0)+c)=={a+2}
print("fixed prime: 3; raw materialized binomial valuations:",raw)
print("tested translated integer-slope bounds:",tests,"; equality blocks:",6*9)
print("f[0..12]:", [f(m) for m in range(13)])
print("slope 4 exact valuation rows d=0..4 at m=3,6,9,12:")
for m in (3,6,9,12): print(m, [H[m][d] for d in range(5)])
print("GF convolution through m=26; all explicit guarded-packet tests pass")
