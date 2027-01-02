"""Fixed quinary/ternary Pascal bulk windows: prefix bounds, runs, and Perron transfer."""
from math import comb, factorial
from fractions import Fraction as F
from itertools import product
from collections import defaultdict

def depthint(n,p):
    k=0
    while n%p==0:
        n//=p; k+=1
    return k
def digits(n,p):
    if not n:return [0]
    a=[]
    while n:n,d=divmod(n,p);a.append(d)
    return a[::-1]
def depth(n,j,p):
    b=k=0
    while n:
        b=int(j%p+b>n%p); k+=b; n//=p;j//=p
    return k
def runs(a):
    prev=a[0];l=1;e=0
    for d in a[1:]:
        if d==prev:l+=1;continue
        if d<prev:e+=l
        prev=d;l=1
    return e
def powers(n,p):
    P=1
    while P<=n:
        yield P;P*=p
def local():
    checks=0
    for p in (3,5):
        for n in range(1,230):
            e=[depthint(comb(n,j),p) for j in range(n+1)]
            for Q in powers(n,p):
                x=n//Q
                for M in (p,p*p,p**3):
                    R=depthint(comb(x,x//M),p)
                    assert e[Q*(x//M)]==R
                    lo=max(0,(n-Q)//M+1);hi=min(n,(n+Q-1)//M)
                    assert (not lo<=hi) or min(e[lo:hi+1])>=R
                    checks+=1
    return checks
def lag1(p,k):
    for x in range(p**(k-1),p**k):
        assert runs(digits(x,p))==depth(x,x//p,p)
def lag0(p,k,a):
    lengths=[len(range(t,k,a)) for t in range(min(a,k))]
    expected=comb(lengths[0]+p-2,p-2)
    for n in lengths[1:]:expected*=comb(n+p-1,p-1)
    actual=sum(depth(x,x//(p**a),p)==0 for x in range(p**(k-1),p**k))
    assert expected==actual
def weighted(p,k):
    # z=previous lower digit minus incoming borrow; z=p-1 only prior to first drop.
    a=[F(1)]*p
    for pos in range(1,k):
        b=[F(0)]*p
        for z in range(p):
            for w in range(int(pos==k-1),p):
                out=int(w>z)
                b[w-out]+=a[z]/(p**out)
        a=b
    total=sum(a) if k>1 else p-1
    assert total==sum(F(1,p**depth(x,x//p,p)) for x in range(p**(k-1),p**k))
def shift(p,S,kmax):
    # Count bounded total lengths of all runs terminating in a descent.
    states={(c,1,0):1 for c in range(1,p)}; seq=[0]
    for k in range(1,kmax+1):
        seq.append(sum(states.values()))
        out=defaultdict(int)
        for (last,l,e),v in states.items():
            for d in range(p):
                f=e+(l if d<last else 0)
                if f<S:out[d,min(S,l+1) if d==last else 1,f]+=v
        states=out
    # A polynomial in k of degree S(p-1)-1 for sufficiently large k;
    # its top finite difference is exactly 1.
    deg=S*(p-1)-1
    for _ in range(deg):seq=[b-a for a,b in zip(seq,seq[1:])]
    assert seq[-6:]==[1]*6
def strong(k,p,a,S):
    """Number of completions per leading digit class; independent actual integers."""
    M=p**a
    total=0
    for x in range(p**(k-1),p**k):
        q,s=divmod(x,M);y=(M-1)*q+s
        R=depth(x,q,p)
        assert (p-1)*R+sum(digits(s,p))==sum(digits(y,p))
        total+=R<S
    return total

def leading_probability(p,a,S):
    M=p**a-1
    D=(p-1)*(S+a-1)
    # Convolution of residues of D-1 distinguishable powers. The leading
    # position is distinguished and fixed in class zero (cyclic symmetry).
    v=[0]*M;v[0]=1
    for _ in range(D-1):
        w=[0]*M
        for i,h in enumerate(v):
            for r in range(a):w[(i+p**r)%M]+=h
        v=w
    return F(v[-1],a**(D-1)*factorial(D-1))

def lag_hist(k,p,a,S):
    """Position-count DP from the congruence, layout and threshold of the digit sum.
    Does not compute binomial coefficients."""
    M=p**a; xmin=p**(k-1);xmax=p**k-1
    total=0
    for s in range(M):
        q0=max(0,-((s-xmin)//M)); q1=(xmax-s)//M
        if q1<q0:continue
        dmax=(p-1)*(S-1)+sum(digits(s,p))
        def upto(Y):
            if Y<0:return 0
            v={(0,0,True):1}
            for cap in digits(Y,p):
                w=defaultdict(int)
                for (rr,d,hit),count in v.items():
                    for c in range(1+(cap if hit else p-1)):
                        if d+c<=dmax:
                            w[(p*rr+c)%(M-1),d+c,hit and c==cap]+=count
                v=w
            return sum(c for (rr,d,hit),c in v.items() if rr==s%(M-1))
        total+=upto((M-1)*q1+s)-upto((M-1)*q0+s-1)
    return total


def check_top_difference():
    # Counts at k=18,20,...,38, without enumerating those ternary words.
    p,a,S=3,2,2
    degree=(p-1)*(S+a-1)-1
    hs=[lag_hist(k,p,a,S) for k in range(18,40,2)]
    for _ in range(degree):hs=[u-v for u,v in zip(hs[1:],hs)]
    want=leading_probability(p,a,S)*factorial(degree)*a**degree
    assert all(v==want for v in hs),(hs,want)
    print("leading-coefficient check, step-two order",degree,":",hs)

def main():
    check_top_difference()
    print("ordinary-binomial scale tests:",local())
    for p in (3,5):
        for k in range(1,8 if p==3 else 6):
            lag1(p,k);weighted(p,k)
            for a in (1,2,3):
                lag0(p,k,a)
                for S in (1,2,3):
                    assert strong(k,p,a,S)==lag_hist(k,p,a,S)
                    assert leading_probability(p,a,S)>0
        for S in range(1,5):shift(p,S,50)
        root=p**(1/(p-1));lam=1+(1-1/p)/(root-1)
        from math import log
        print("p, Perron root, exponent:",p,lam,1-log(lam,p))
if __name__=="__main__":main()