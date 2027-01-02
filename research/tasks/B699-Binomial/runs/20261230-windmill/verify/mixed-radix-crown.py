#!/usr/bin/env python3
"""Independent, fixed-colour slice controls. No generic prime-factor search."""
from math import comb, isqrt, gcd
def digits(x,p):
    out=[]
    while x: x,t=divmod(x,p);out.append(t)
    return out or [0]
def fits(n,j,p):
    while j:
        if j%p>n%p:return False
        j//=p;n//=p
    return True
def last(n,b,p):
    # greatest coordinate <= b lying in the prescribed Lucas mask
    nd=digits(n,p); bd=digits(b,p)
    bd += [0]*(len(nd)-len(bd))
    eq=True; v=0
    for d,c in reversed(list(zip(nd,bd))):
        c=c if eq else p-1
        x=min(c,d); eq &= x==c; v=v*p+x
    return v
def check(n,h,U):
    P=3**h; r=n-U*P
    assert 0<=r<P
    if n%9>=3 or n%5>=3:return None
    live=[v for v in range(1,U//2+1) if fits(U,v,3)]
    return all(last(n,min(n//2,v*P+r),5)<v*P for v in live),live
def candidates(h,U,C=45):
    N=U*3**h
    stride=1<<isqrt(isqrt(3*N**3)).bit_length()
    M=(N+stride-1)//stride
    if not M%2:M+=1
    for q in range(M,M+C,2):
        n=q*stride;r=n-N
        if r>=3**h or 3*q**3>=stride:continue
        yield n
def envelope_controls():
    checks=0
    for m in (1,2,3,4):
        Q=5**m
        for A in (1,2,4,5,7,24,25):
            for D in (1,2,3,4,5,7,25):
                if gcd(A,D)!=1:continue
                for a,d in ((0,0),(1,7),(-5,3),(2,-8)):
                    num=sum(fits((A*z+a+D*z+d)%Q,(A*z+a)%Q,5)
                        for z in range(Q))
                    # fits() allows extra zeroes only, but both are <Q.
                    slow=next((b for b in (A,D,A+D) if b%5==0),None)
                    if not slow:
                        assert num==3**m
                    else:
                        r=0
                        while slow%5==0:r+=1;slow//=5
                        k=m//(2*r)
                        assert num<=15**(r*k)*5**(m-2*r*k)
                    checks+=1
    return checks
def main():
    print('independent translated-line bound tests:',envelope_controls())
    qc=0; lc=0
    for n in range(1,75):
        for p in (3,5):
            oracle=[j for j in range(n+1) if comb(n,j)%p]
            for b in range(n+1):
                assert last(n,b,p)==max(j for j in oracle if j<=b);qc+=1
    for h in range(1,4):
        for U in range(1,19):
            for r in range(3**h):
                n=U*3**h+r
                ev=check(n,h,U)
                if ev is not None:
                    stronger=all(not(fits(n,j,3) and fits(n,j,5)) for j in range(r+1,n//2+1))
                    enlarged=all(not fits(n,j,5) for v in ev[1] for j in range(v*3**h,min(v*3**h+r,n//2)+1))
                    assert ev[0]==enlarged and (not ev[0] or stronger);lc+=1
    print('full binomial independent comparisons, small-row envelope controls:',qc,lc)
    acc=0; interior=0;lee=0;example=[]
    for h in range(56,161):
        for U in (4,10,14,16,26):
            for n in candidates(h,U):
                chk=check(n,h,U)
                if chk is None:continue
                acc+=1; valid,live=chk
                if not valid:continue
                interior+=1; r=n-U*3**h
                if 18*r*r*(r-1)**2>(n-2)*(n-1)**2:continue
                lee+=1
                if len(example)<4 and U not in [t[1] for t in example]:
                    example.append((h,U,n,r,n&-n,live))
    print('cubic, active test rows / enlarged interior clear / explicit Lee cutoff:',acc,interior,lee)
    for w in example:print('witness',*w)
if __name__=='__main__':main()
