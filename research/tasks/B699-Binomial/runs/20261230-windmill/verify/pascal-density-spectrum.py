"""Exact checks for clustered Pascal row support at the two named moduli.
Uses only Python's standard library. No number-factorisation routine."""
from fractions import Fraction as Q
from math import comb

def digs(n,p):
    v=[]
    while n:
        n,d=divmod(n,p);v.append(d)
    return v or [0]

def count(p,a,ds):
    # Uniform digits, state (number of outgoing borrows, previous outgoing bit).
    states={(0,0):1}
    for d in ds:
        t={}
        for (z,inbit),c in states.items():
            safe=d+1-inbit
            t[z,0]=t.get((z,0),0)+safe*c
            if z+1<a:
                t[z+1,1]=t.get((z+1,1),0)+(p-safe)*c
        states=t
    return sum(c for (z,out),c in states.items() if not out)

def row(ds,p):return sum(d*p**i for i,d in enumerate(ds))
def supported(ds,p,a):return Q(count(p,a,ds),1+row(ds,p))

def test():
    comparisons=0
    for n in range(451):
        actual=[comb(n,j) for j in range(n+1)]
        for p in [3,5]:
            ds=digs(n,p)
            for a in range(1,5):
                assert count(p,a,ds)==sum(x%p**a!=0 for x in actual)
                assert supported([p-1]*3+ds,p,a)==supported(ds,p,a)
                comparisons+=1
    for p in [3,5]:
        for n in range(25000):
            ds=digs(n,p);w=supported(ds,p,1)
            m=n+1
            while not m%p:m//=p
            assert (w==1)==(m<p)
            assert w==1 or w<=Q(2*p-2,2*p-1)
            assert (w==Q(2*p-2,2*p-1))==(m==2*p-1)
        for a in range(1,6):
            # Isolated single-unit deficits separated by at least a maximal digits.
            # Actual normalized box mass is insensitive to locations, whereas
            # the denominator is still geometry-dependent.
            for d in range(1,7):
                g=a+1
                L=g*(d+1)+1
                hi=[g*(i+1) for i in range(d)]
                ds=[p-1]*L
                for t in hi:ds[L-t]-=1
                A=Q(count(p,a,ds),p**L)
                # Independently convolve isolated, truncated geometric chains.
                pm=[Q(p-1,p)]+[Q(p-1,p**(k+1)) for k in range(1,a)]
                dist=[Q(1)]+[Q(0)]*(a-1)
                for _ in range(d):
                    dist=[sum(dist[j]*pm[k-j] for j in range(k+1)) for k in range(a)]
                assert A==sum(dist)
                assert supported(ds,p,a)==A/(1-sum(Q(1,p**t) for t in hi))
    records=0; recursions=0
    for p in (3,5):
        for a in range(1,5):
            Q0=p**a
            for n in range(12000):
                N=n+1
                while N%p==0:N//=p
                w=supported(digs(n,p),p,a)
                assert (w==1)==(N<Q0)
                if N>=Q0:
                    assert w <= Q(2*Q0-2,2*Q0-1)
                    assert (w==Q(2*Q0-2,2*Q0-1))==(N==2*Q0-1)
                    v,t=N+1,0
                    while v%p==0:v//=p;t+=1
                    island=(t>=a and v<p)
                    assert (w>Q(Q0-1,Q0))==island
                    if island:assert w==1-Q(N//Q0,N)
                records+=1
            for v in range(1,121):
                W=count(p,a,digs(v*Q0-2,p))
                rhs=sum((p-1)*p**(k-1)*count(p,k,digs(v-1,p)) for k in range(1,a+1))
                assert W==rhs
                recursions+=1
    print(records,'full and near-full classifications;',recursions,'exact upper-word transfers')
    print(comparisons,"ordinary binomial row/prime-power checks;",
          "50000 second-gap/equality cases and 60 separated-defect convolutions.")
if __name__=="__main__":test()
