#!/usr/bin/env python3
"""Exact rational checks for the circuit parallel-extension note (no third-party modules).
Floating values only propose integer weights or sign probes: real-root certificates use
integer comparisons, or independently the full rational Sturm chain for small degrees."""
from fractions import Fraction as F
from itertools import combinations_with_replacement
from math import sin,pi,ceil,prod,gcd
from functools import reduce

def primitive(a):
    while a and a[-1]==0:a.pop()
    if not a:return []
    if any(isinstance(t,F) and t.denominator!=1 for t in a):
        from math import lcm
        d=reduce(lcm,(F(z).denominator for z in a),1)
        a=[int(x*d) for x in a]
    else:a=list(map(int,a))
    g=reduce(gcd,a,0)
    return [x//g for x in a]
def rem(a,b):
    a=list(a)
    while a and len(a)>=len(b):
        z=F(a[-1],b[-1]);shift=len(a)-len(b)
        for i,c in enumerate(b):a[i+shift]-=z*c
        while a and not a[-1]:a.pop()
    return primitive(a)
def roots_real(f):
    """Real roots counted with multiplicity; one Sturm chain plus its gcd per iteration."""
    n=0
    while len(f)>1:
        s=[primitive(list(f)), primitive([i*c for i,c in enumerate(f) if i])]
        while True:
            r=rem(s[-2],s[-1])
            if not r:break
            s.append([-v for v in r])
        def variations(side):
            z=[(p[-1]>0)^(side<0 and not len(p)%2) for p in s]
            return sum(a!=b for a,b in zip(z,z[1:]))
        n+=variations(-1)-variations(1)
        f=s[-1]
    return n
def circuit(w):
    f=[1]
    for a in w:
        f=[a*x-y for x,y in zip(f+[0],[0]+f)]
    f[0]-=prod(w)
    return f
def peak(w,q):
    d,e=q.numerator,q.denominator
    return prod(a*e-d for a in w)>=prod(w)*e**len(w)
def stretch(n):
    th=pi/(2*n);ks=range(1,n+1,2)
    real=[(sin(k*th)/sin(th))**2 for k in ks];intw=[1]
    for a,b in zip(real,real[1:]):
        intw.append(ceil(intw[-1]*b/a-1e-12))
    w=tuple(v for i,v in enumerate(intw) for _ in range(1 if 2*i+1==n else 2))
    assert len(w)==n
    for pos in range(2,n,2):
        # First positive extremum between the preceding and next pair.
        x=(sin(pos*th)/sin(th))**2
        l,r=pos//2-1,pos//2
        rat=(intw[l]/real[l]+intw[r]/real[r])/2
        x2=F(x*rat).limit_denominator(10**6)
        assert w[pos-1]<x2<w[pos]
        if not peak(w,x2):
            # Exactly at a tight critical value (e.g. n=3); use a complete exact test.
            assert roots_real(circuit(w))==n
    return w
def brute(n,upper):
    # Any least-cost vector must start 1,1: lowering the first pair improves each
    # positive internal lobe and costs less; n=2 is immediate.
    def candidates(t,lo,count):
        if count==1:
            if lo<=t:yield (t,)
        else:
            for z in range(lo,t//count+1):
                for tail in candidates(t-z,z,count-1):
                    yield (z,)+tail
    trials=0
    if n==2:return 2,(1,1),1
    for b in range(n,upper+1):
        for w in candidates(b-2,1,n-2):
            w=(1,1)+w
            if len(w)>=3 and w[2]==1:continue
            trials+=1
            if roots_real(circuit(w))==n:return b,w,trials
    raise AssertionError(n)
def main():
    cnt=0
    for m in range(1,45):
        for j in range(1,m+1):
            odds=[2*i-1 for i in range(1,m+1)]
            # Independent telescoping factorial vs original integer products
            def df(k):return prod(2*i-1 for i in range(1,k+1))
            a=F(abs(prod(k*k-4*j*j for k in odds)),prod(k*k for k in odds))
            assert a==F(df(m-j)*df(m+j),df(m)**2)>1
            cnt+=1
    print("exact odd-square peak identities",cnt)
    # Independent exact all-layer perturbation tests at an open rational critical point.
    # Roots (1,1,b,b), interior positive peak at xi=(1+b)/2.
    for b in range(6,55):
        w=(1,1,b,b);p=circuit(w);p[0]=prod(w)
        xi=F(b+1,2);dt=F(1,1000*(b+1)**4);der=[i*c for i,c in enumerate(p) if i]
        g=[F(0)]*(len(der)-1);g[-1]=der[-1]
        for i in range(len(g)-2,-1,-1):g[i]=der[i+1]+xi*g[i+1]
        assert der[0]==-xi*g[0]
        h=list(map(F,p))
        for i,c in enumerate(g):h[i+2]+=dt*c;h[i+1]-=dt*c
        assert all(abs(h[i]/h[-1])<abs(F(p[i],p[-1])) for i in range(len(p)-1))
        assert roots_real(h)==4
        h[0]-=prod(w);assert roots_real(h)==4
    print("exact feasible all-layer descent perturbations",49)
    st=0
    for n in range(2,121):
        w=stretch(n)
        if n<=17:
            assert roots_real(circuit(w))==n;st+=1
        if n in (4,8,16,32,64,120):
            print("degree, constructed mass, continuous mass",n,sum(w),round(n/(2*sin(pi/(2*n))**2),6))
    print("119 tested integer stretch constructions; full rational Sturm chains",st)
    for n in range(2,7):
        m,w,k=brute(n,sum(stretch(n)))
        print("minimum integer mass, exact witness, tested",n,m,w,k)
    # Cross-check Sturm and exact sign criteria when sample points happen to certify.
    exhaustive=cert=0
    for n in range(2,7):
        for w in combinations_with_replacement(range(1,10),n):
            r=roots_real(circuit(w));exhaustive+=1
            if any(w.count(v)>=3 for v in set(w)):assert r<n
            groups=[(w[i-1],w[i]) for i in range(2,n,2)]
            if all(l<h and any(peak(w,F(l*(10-j)+h*j,10)) for j in range(1,10)) for l,h in groups):
                assert r==n;cert+=1
    print("Sturm multiset crosschecks, independent sign certificates",exhaustive,cert)
if __name__=="__main__":main()