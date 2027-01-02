#!/usr/bin/env python3
"""Raw five-point interpolation with affine binary suffixes; no connector presentation."""
from fractions import Fraction as Q
from math import comb, floor
def rank_mod(rows,p):
    """Sparse incremental elimination, over the stated finite prime field."""
    piv={}
    for row in rows:
        v={i:x%p for i,x in enumerate(row) if x%p}
        while v:
            i=min(v); a=v[i]
            if i not in piv:
                inv=pow(a,-1,p);piv[i]={k:(z*inv)%p for k,z in v.items()}
                break
            for k,z in piv[i].items():
                w=(v.get(k,0)-a*z)%p
                if w:v[k]=w
                elif k in v:del v[k]
    return len(piv)
def df(a,e,n,p):
    return comb(a,e)*pow(n,a-e,p)%p if a>=e else 0
def dim(s,r,beta,p,pre):
    D=6*s;mono=[(a,k-a) for k in range(D+1) for a in range(k+1)]
    z=r.numerator*pow(r.denominator,-1,p)%p;rows=[]
    for n0,j0,m in [(1,0,3*s),(1,1,3*s),(2,0,2*s),(2,1,2*s),(2,2,2*s),(0,0,s if pre else 0)]:
        for i in range(m):
            for t in range(m-i):
                rows.append([df(a,i,n0,p)*df(b,t,j0,p)%p for a,b in mono])
    if beta is not None:
        for i in range(s+1):
            for t in range(D+1):
                if i+beta*t<s:
                    rows.append([df(a,i,0,p)*df(b,t,z,p)%p for a,b in mono])
    return len(mono)-rank_mod(rows,p)
def run():
    tot=0
    for s in range(1,4):
     for p in [1009,2003]:
      for pre in [False,True]:
       e=5 if pre else 6
       for r in [Q(-1),Q(1,3),Q(1),Q(7,5)]:
        assert dim(s,r,None,p,pre)==e*s*(s+1)//2+1
        step=Q(s,e*s-1)
        assert dim(s,r,step,p,pre)==2
        assert dim(s,r,step-Q(1,10000),p,pre)==1
        assert dim(s,r,Q(1,e),p,pre)==1
        tot+=1
    print('nonzero centers × fields × levels × odd-part modes:',tot)
    for t in [Q(i,1200) for i in range(301)]:
     c=Q(1,6)-t*t if t<=Q(1,6) else 2*t-7*t*t
     assert 5*c<=(1-t)**2 and (5*c==(1-t)**2)==(t==Q(1,6))
    print('worst odd-part exponent 1/6 and both quadratic pieces checked')
if __name__=='__main__':run()
