#!/usr/bin/env python3
"""Exact powers only for the n-aware chord certificate; no factoring."""
from math import comb,factorial,gcd,e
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

def compare(j,i):
    fac=factorial(i);A=2*j-i+1;D=3*A*A-i*i+1
    exps=[6*(i-1),4*i*(i-2),i*(i+1),6*i*(i-1)]
    g=reduce(gcd,exps);e1,e2,e3,e4=[v//g for v in exps]
    K=(6**i*fac)**e1;rhs=D**e4
    chord=lambda n:K*(2*n-i+1)**e2*((2*n-i+1)**2-(i-1)**2)**e3>rhs
    target=comb(j,i)**2
    exact=first(j,lambda n:comb(n,i)>target)
    new=first(j,chord)
    var=first(j,lambda n:fac*fac*(12*(2*n-i+1)**2)**i>=(A*A*D)**i)
    assert exact<=new,(j,i,exact,new)
    if i==2:assert exact==new
    return dict(j=j,i=i,exact=exact,n_aware=new,variance=var,slack=new-exact,combined_slack=min(new,var)-exact)
rows=[compare(j,i) for j in range(3,101) for i in range(2,min(21,j))]
meso=[compare(i*i,i) for i in (10,20,50,100)]
assert comb(4,2)**2==comb(9,2)==36
complementary=[compare(101,100),compare(201,200)]
assert all(r['variance']<r['n_aware'] for r in complementary)
lo=2/3;hi=0.681
B=lambda r:e*(1-r+r*r/6)/(r*(2-r/2))*(1-r*r/(4*(2-r/2)**2))**(-1/6)
for _ in range(70):
    mid=(lo+hi)/2
    if B(mid)>1:lo=mid
    else:hi=mid
out=dict(explanatory_balanced_crossing=(lo+hi)/2,complementary_cases=complementary,scope='Exact finite checks; not a full Lean proof of the arbitrary-i chord theorem',cases=len(rows),exact_hits=sum(r['slack']==0 for r in rows),max_slack=max(r['slack'] for r in rows),strictly_better_than_variance=sum(r['n_aware']<r['variance'] for r in rows),variance_sometimes_better=sum(r['variance']<r['n_aware'] for r in rows),mesoscopic=meso,tie={'j':4,'i':2,'n':9,'both':36},result='All strict certificates sound; i=2 certificate is exact')
Path(__file__).with_name('n-aware-centering-results.json').write_text(json.dumps(out,indent=2)+'\n')
print(out)
