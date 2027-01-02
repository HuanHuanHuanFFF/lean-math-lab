#!/usr/bin/env python3
"""Independent check. Start with ALL affine monomials total degree <=6s;
impose the original five fat points and the weighted infinity jets directly.
No use of the seven-generator presentation in the main test. Standard Python.
"""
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
def dim(s,r,delta,p,origin=0):
    d=6*s;mono=[(a,k-a) for k in range(d+1) for a in range(k+1)]
    z=r.numerator*pow(r.denominator,-1,p)%p;rows=[]
    for n0,j0,m in [(1,0,3*s),(1,1,3*s),(2,0,2*s),(2,1,2*s),(2,2,2*s),(0,0,origin)]:
        for i in range(m):
            for t in range(m-i):
                rows.append([df(a,i,n0,p)*df(b,t,j0,p)%p for a,b in mono])
    if delta is not None:
        for v in range(s+1):
            for t in range(d+1):
                if v+delta*t<s:
                    rows.append([df(b,t,z,p) if d-a-b==v else 0 for a,b in mono])
    return len(mono)-rank_mod(rows,p)
def jet_check():
    # Exact signed bivariate Taylor coefficients, independent of the connector space.
    def const(a):return {(0,0):a}
    def add(a,b):
        out=dict(a)
        for k,x in b.items():out[k]=out.get(k,0)+x
        return {k:x for k,x in out.items() if x}
    def mul(a,b):
        out={}
        for (i,j),x in a.items():
            for (k,l),y in b.items():out[i+k,j+l]=out.get((i+k,j+l),0)+x*y
        return {k:x for k,x in out.items() if x}
    def sub(a,b):return add(a,mul(const(-1),b))
    for r,s,m in [(1,0,3),(1,1,3),(2,0,2),(2,1,2),(2,2,2)]:
        n=add(const(r),{(1,0):1});j=add(const(s),{(0,1):1})
        ds=sub(n,mul(const(2),j));y=mul(ds,ds)
        a=add(sub(y,mul(const(3),n)),const(2));z=sub(n,const(2));w=sub(n,const(1))
        f=mul(a,add(mul(add(y,z),a),mul(mul(const(4),z),mul(w,w))))
        assert min(i+l for i,l in f)==m
    print('central generating sextic: all five point orders exactly checked')
def run():
    jet_check()
    count=0
    for s in range(1,4):
        for p in (1009,2003):
            for r in (Q(0),Q(1,4),Q(1,3),Q(2,5),Q(1,2)):
                assert dim(s,r,None,p)==3*s*(s+1)+1
                delta=Q(s,6*s-1)
                exact=dim(s,r,delta,p)
                if r!=Q(1,2):
                    assert exact==2 and dim(s,r,delta-Q(1,10000),p)==1
                assert dim(s,r,Q(1,6),p)==(s+1 if r==Q(1,2) else 1)
                assert dim(s,r,Q(1,6)-Q(1,10000),p)==1
                count+=1
            for h in range(4*s+1):
                lattice=sum(1 for a in range(2*s+1) for b in range(2*s+1)
                    if abs(a-b)<=s and a+b>=h)
                assert dim(s,Q(1,3),None,p,h)==lattice
    print('five-point, critical and supercritical cases:',count,'(two characteristics)')
    print('origin filtration: all 54 scale/field/order tests pass')
if __name__=='__main__':run()
