#!/usr/bin/env python3
"""Exact integer validation of the variance-refined sufficient criterion."""
from math import comb,factorial,e
from pathlib import Path
import json

def first(j,i,pred):
    lo=j-1;hi=j
    while not pred(hi):hi*=2
    while hi-lo>1:
        mid=(lo+hi)//2
        if pred(mid):hi=mid
        else:lo=mid
    return hi

def compare(j,i):
    fac=factorial(i);A=2*j-i+1;target=comb(j,i)**2
    exact=first(j,i,lambda n:comb(n,i)>target)
    old=first(j,i,lambda n:A**(2*i)<=fac*(2*(2*n-i+1))**i)
    new=first(j,i,lambda n:fac*fac*(12*(2*n-i+1)**2)**i>=(A*A*(3*A*A-i*i+1))**i)
    assert exact<=new<=old,(j,i,exact,new,old)
    return dict(j=j,i=i,exact=exact,old_centered=old,variance_refined=new,old_gap=old-exact,new_gap=new-exact,saving=old-new,old_gap_per_i=(old-exact)/i)
rows=[compare(j,i) for j in range(3,151) for i in range(2,j)]
meso=[compare(i*i,i) for i in (10,20,50,100,200)]
examples=[r for r in rows if r['saving']>0][:10]
lo=2/3;hi=0.7
f=lambda r:(r/e)**2*(2-r/2)**2-(1-r/2)**2*((1-r/2)**2-r*r/12)
for _ in range(70):
    mid=(lo+hi)/2
    if f(mid)>0:hi=mid
    else:lo=mid
out=dict(explanatory_balanced_crossing=(lo+hi)/2,scope='Exact integer checks, not a Lean certification or proof of the uniform asymptotic',cases=len(rows),strict_improvement_cases=sum(r['saving']>0 for r in rows),max_saving=max(r['saving'] for r in rows),first_improvements=examples,mesoscopic_examples=meso,predicted_limit=e/12,result='All exact sufficient criteria sound and variance criterion dominates original centered criterion')
Path(__file__).with_name('variance-centering-results.json').write_text(json.dumps(out,indent=2)+'\n')
print(out)
