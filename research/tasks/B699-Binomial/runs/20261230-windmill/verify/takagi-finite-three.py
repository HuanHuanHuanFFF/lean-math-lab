"""Exhaustive exact audit through m=7; --extended checks all pairs through m=8.
Larger rows use only eight pinned candidates and are explicitly labeled.
No finite computation replaces the eventual pinning proof."""
import sys
from math import gcd
from fractions import Fraction
def prec(m):
    P=3**m; pref=[0]*(P+1)
    for k in range(P):
        pref[k+1]=pref[k]+sum((k%3**j)*2>=3**j for j in range(1,m+1))
    return P,pref
def opt(m,full):
    P,F=prec(m); T=F[-1]; bn,bd=-1,1; wins=[]
    if full: pairs=((a,b) for a in range(1,P-1) for b in range(a+1,P))
    else:
        from itertools import product
        S=[Fraction(1,18),Fraction(1,6),Fraction(1,3),Fraction(4,9)]
        pos=[(s,Fraction(1,2)) for s in S]+[(Fraction(1,2),1-s) for s in S]
        ps=set()
        for u,v in pos:
            for a,b in product(range(int(P*u)-5,int(P*u)+7),range(int(P*v)-5,int(P*v)+7)):
                if 0<a<b<P:ps.add((a,b))
        pairs=ps
    for a,b in pairs:
        x=F[a];y=F[b]; ab=b-a; bc=P-b
        den=a*ab*bc
        num=x*x*ab*bc+(y-x)**2*a*bc+(T-y)**2*a*ab
        v=num*bd-bn*den
        if v>0:bn,bd=num,den; wins=[(a,b)]
        elif v==0:wins.append((a,b))
    B=Fraction(bn,P*bd)-Fraction(T*T,P*P)
    return P,wins,float(B),B
if __name__=='__main__':
    for m in range(1,12):
        allpairs=m<=(8 if '--extended' in sys.argv else 7)
        p,w,B,exact=opt(m,allpairs)
        assert exact==Fraction((p-1)**2*(5*p+1),8*p*p*(p+1))
        if m>=2: assert set(w)=={((p+1)//2,2*p//3),((p+1)//2,(5*p+3)//6)}
        print(m,p,'all cuts' if allpairs else 'neighborhood test only',w,round(B,9),exact,flush=True)