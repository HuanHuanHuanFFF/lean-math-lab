#!/usr/bin/env python3
"""High-precision adversarial check of paper asymptotics, not a proof oracle.
Integer brackets use exact binomial and chord predicates; Decimal values only describe roots.
"""
from decimal import Decimal,localcontext
from math import comb,factorial,gcd
from functools import reduce
from pathlib import Path
import json

def first(j,pred):
    lo=j-1;hi=j
    while not pred(hi):hi*=2
    while hi-lo>1:
        mid=(lo+hi)//2
        if pred(mid):hi=mid
        else:lo=mid
    return hi

def row(i,j):
    fac=factorial(i);target=comb(j,i)**2
    n0=first(j,lambda n:comb(n,i)>target)
    A=2*j-i+1;D=3*A*A-i*i+1
    es=[6*(i-1),4*i*(i-2),i*(i+1),6*i*(i-1)];g=reduce(gcd,es);a1,a2,a3,a4=[v//g for v in es]
    left=(6**i*fac)**a1;right=D**a4
    nc=first(j,lambda n:left*(2*n-i+1)**a2*((2*n-i+1)**2-(i-1)**2)**a3>right)
    with localcontext() as ctx:
        ctx.prec=90
        I=Decimal(i);J0=Decimal(j);s=(I-1)/2;J=J0-s
        aa=(Decimal(fac).ln()/I).exp();V=(I*I-1)/12;M4=(I*I-1)*(3*I*I-7)/240
        tgt=Decimal(fac*target)
        lo=Decimal(n0-1)-s;hi=Decimal(n0)-s
        for _ in range(180):
            mid=(lo+hi)/2;p=Decimal(1)
            for r in range(i):p*=mid+s-r
            if p<tgt:lo=mid
            else:hi=mid
        true=(lo+hi)/2
        alpha=V/(2*s*s);M=J*J-V
        lo=Decimal(nc-1)-s;hi=Decimal(nc)-s
        for _ in range(180):
            mid=(lo+hi)/2
            f=aa.ln()+mid.ln()+alpha*(1-s*s/(mid*mid)).ln()-M.ln()
            if f<0:lo=mid
            else:hi=mid
        chord=(lo+hi)/2
        delta=J*J/aa-true
        beta=(M4-V*V-aa*aa*V)/(2*aa)
        prediction=V/aa+beta/(J*J)
        gap=chord-true;predgap=(M4-V*V)/(2*aa*J*J)
        scale=aa*J**4/(I**6)
        er=(delta-prediction)*scale;eg=(gap-predgap)*scale
        assert abs(er)<1 and abs(eg)<1,(i,j,er,eg)
        if i==2:assert abs(gap)<Decimal('1e-40')
        return dict(i=i,j=j,exact_integer=n0,chord_integer=nc,true_centered_root=str(true),chord_centered_root=str(chord),old_continuous_gap=str(delta),predicted_gap=str(prediction),normalized_old_residual=str(er),chord_gap=str(gap),predicted_chord_gap=str(predgap),normalized_chord_residual=str(eg))
params=sorted(set([(i,f*i) for i in (2,3,4,8,16) for f in (2,10,100)]+[(i,i*i) for i in (10,20,50,100)]+[(i,i**3) for i in (10,20,50)]))
rows=[row(i,j) for i,j in params]
out=dict(scope='90-digit numerical pressure check of separately paper-proved uniform expansions; not a proof or interval-arithmetic certification',cases=len(rows),root_bisections=180,rows=rows,result='No discrepancy found at tested scales; finite normalized residual checks are not uniform remainder bounds')
Path(__file__).with_name('centered-asymptotics-results.json').write_text(json.dumps(out,indent=2)+'\n')
print('checked',len(rows),'root pairs; max normalized old residual',max(abs(Decimal(r['normalized_old_residual'])) for r in rows),'max chord residual',max(abs(Decimal(r['normalized_chord_residual'])) for r in rows))
