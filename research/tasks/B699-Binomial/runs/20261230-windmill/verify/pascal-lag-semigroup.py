"""Independent direct binomials, shift-word transfer, and normalized semigroup ideals."""
from math import comb, gcd, factorial
from functools import reduce
from fractions import Fraction
from collections import defaultdict

def ideals(D):
    """Stop after the first min(D) consecutive representable integers."""
    S={0};run=1; m=min(D);u=0
    while run<m:
        u+=1
        if any(u-a in S for a in D):S.add(u);run+=1
        else:run=0
    c=u-m+1
    gaps=[i for i in range(c) if i not in S]
    E=[]
    for mask in range(1<<len(gaps)):
        extras={v for i,v in enumerate(gaps) if mask>>i&1}
        missing=set(gaps)-extras
        if all(x+a not in missing for x in extras for a in D):E.append(sorted(missing))
    return E

def transfer(p,D,m,first):
    h=max(D); states={():1};counts=[1]
    for i in range(m):
        nxt=defaultdict(int)
        for suffix,c in states.items():
            floor=max([int(i==0 and first)]+[suffix[-a] for a in D if len(suffix)>=a])
            for d in range(floor,p):nxt[(suffix+(d,))[-h:]]+=c
        states=nxt;counts.append(sum(states.values()))
    return counts

def count(p,A,K):
    g=reduce(gcd,A);D=tuple(sorted({a//g for a in A}))
    Z=transfer(p,D,K//g+1,True);U=transfer(p,D,K//g+1,False)
    result=[]
    for k in range(K+1):
        v=1
        for r in range(g):
            m=(k+g-1-r)//g
            v*=(Z if r==0 else U)[m]
        result.append(v)
    return result

def direct(p,A,k):
    return sum(all(comb(x,x//(p**a))%p for a in A) for x in range(p**(k-1),p**k))

def main():
    direct_checks=0;diffs=0
    for p in (3,5):
        for A in ((1,),(2,3),(2,5),(3,4),(4,6),(3,4,5),(4,6,10)):
            g=reduce(gcd,A);D=tuple(sorted({a//g for a in A}))
            E=ideals(D);J=len(E)
            if len(D)==2:
                a,b=D;assert J==comb(a+b,a)//(a+b)
            v=count(p,A,110)
            for k in range(1,7 if p==3 else 5):
                assert v[k]==direct(p,A,k),(p,A,k)
                direct_checks+=1
            degree=g*(p-1)-1
            lead=Fraction(J**(g*(p-1)),factorial(p-2)*factorial(p-1)**(g-1))
            for r in range(g):
                w=v[r::g]
                for _ in range(degree):w=[y-x for x,y in zip(w,w[1:])]
                assert w[-8:]==[lead*factorial(degree)]*8,(p,A,r,w[-8:],lead)
                diffs+=8
            if p==3 and A==(2,3):
                assert E==[[1],[]]
                print("3, lags (2,3), k=8..16:",v[8:17])
    print("ordinary binomial word totals:",direct_checks)
    print("eventual top-difference checks:",diffs)
if __name__=="__main__":main()
