"""First-power row-density rank. All bases in examples are fixed tiny primes.
Uses fractions, digit products, and division by the stated base only."""
from fractions import Fraction as Q
from math import prod

def digs(n,p):
    out=[]
    while n:n,d=divmod(n,p);out.append(d)
    return out or [0]

def vp(n,p):
    c=0
    while n%p==0:n//=p;c+=1
    return c

def maxsteps(c,r,x):
    k=0
    while c*r>=x:k+=1;c*=r
    return k

def ranks(p,x):
    if x<=0 or x>1:raise ValueError('positive density at most one only')
    h=Q(p-1,p);K=maxsteps(Q(p),h,x);M=maxsteps(Q(1),h,x)
    products=[{1}]
    for _ in range(K):products.append({a*b for a in products[-1] for b in range(1,p)})
    ans={}
    for m in range(M+1):
        for z in products[m]:
            F=x*p**m/z
            if F>1:continue
            q=vp(F.numerator,p)-vp(F.denominator,p)
            if q<0:continue
            for d in range(K-m+1):
                for y in products[d]:
                    N=p**q*y/F
                    if N.denominator!=1:continue
                    N=N.numerator
                    if N%p and Q(prod(v+1 for v in digs(N-1,p)),N)==F:
                        ans.setdefault(m,(N,z))
    return ans

def check():
    for p,x in [(3,Q(1,2)),(3,Q(2,3)),(3,Q(3,4)),(5,Q(1,3)),(5,Q(4,5))]:
        a=ranks(p,x);print(p,str(x),a)
    for den in range(1,127,2):
        for e in range(-2,den.bit_count()+2):
            x=Q(2)**e/den
            if x>1:continue
            expect=den.bit_count()-1-e
            got=ranks(2,x)
            assert (max(got) if got else -1)==max(expect,-1),(x,got,expect)
    print('binary odd-denominator formula checked on 63 primitive denominators')
if __name__=='__main__':check()
