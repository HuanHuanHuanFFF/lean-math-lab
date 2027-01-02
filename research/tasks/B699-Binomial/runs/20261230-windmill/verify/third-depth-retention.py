"""Exact column-depth deficits for the fixed colors 3,5; run with Python 3."""
from math import comb
from collections import Counter
from fractions import Fraction
def vp(a,p):
    assert a>0 and p in (3,5)
    v=0
    while a%p==0: a//=p; v+=1
    return v
def valuation(n,j,p):
    # Independent Kummer implementation, only for the named color.
    b=v=0
    while n or j:
        b=int(j%p+b>n%p)
        v+=b; j//=p; n//=p
    return v
def check(p):
    d=int(p==3); ids=0; tails=0; full=0
    for t in range(1,6):
        Q=p**t
        for q in range(1,23):
            if not q%p: continue
            a=[valuation(q-1,k,p) for k in range(q)]
            e=[valuation(q,k,p) for k in range(q+1)]
            for r in range(3):
                n=Q*q+r; raw=n<450
                vals=[]
                for j in range(n+1):
                    k,s=divmod(j,Q)
                    if s<=r: predicted=e[k]
                    else:
                        b=max(vp(s-z,p) for z in range(r+1))
                        predicted=t-b+a[k]
                    if raw:
                        assert predicted==vp(comb(n,j),p)
                        ids+=1
                    else: assert predicted==valuation(n,j,p)
                    assert j%p**(d+1)<=r or predicted>=t-d
                    vals.append(predicted)
                if raw: assert vp(comb(n,3),p)==t-d
                counts=Counter(vals)
                K=sum((Fraction(1,p**v) for v in a),Fraction())
                for ell in range(1,t+3):
                    T=t-d-ell
                    if T<0: ans=0
                    else:
                        ans=(r+1)*(sum(max((p**(T-v) if v<=T else 0)-1,0) for v in a)+sum(v<=T for v in e))
                    obs=sum(c for v,c in counts.items() if v<=T)
                    assert ans==obs
                    if T>=max(max(a),max(e)):
                        assert ans==(r+1)*(p**T*K+1)
                        full+=1
                    bound=(r+1)*Fraction(1,p**(d+ell))*K/q
                    assert abs(Fraction(obs,n+1)-bound)<=Fraction(3*(r+1),Q)
                    tails+=1
    return ids,tails,full
def amplitudes():
    checked=0
    for p in (3,5):
        target=1-Fraction(p-1,p*(2*p-1))
        for q in range(p+1,701):
            if q%p==0: continue
            A=sum((Fraction(1,p**valuation(q-1,k,p)) for k in range(q)),Fraction())/q
            assert A<=target and (A==target)==(q==2*p-1)
            checked+=1
    print("primitive nonfull amplitudes:",checked)
if __name__=='__main__': amplitudes(); print('ordinary-binomial entry identities, exact tail counts, saturated identities:',*[check(p) for p in (3,5)])