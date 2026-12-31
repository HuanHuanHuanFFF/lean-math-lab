#!/usr/bin/env python3
"""Exhaustive exact mixed-mode binomial checks, independent of transport proof."""
from fractions import Fraction
from itertools import product
from math import comb, prod
from pathlib import Path
import json
cases=points=witnesses=0
by_q={}
examples=[]
for q in range(2,6):
    qpoints=0
    for j in range(3,13):
        cs=[comb(j,a) for a in range(j+1)]
        for s in range(1,j-1):
            for r in range(1,q):
                b=[s]*(q-r)+[s+1]*r
                available=[('cross',(s+2)*(j-s+1),q-r,0)]
                if q-r>=2:available.append(('low',(s+1)*(j-s+1),0,1))
                if r>=2:available.append(('high',(s+2)*(j-s),q-r,q-r+1))
                cd=min(v[1] for v in available);cn=j+1
                base=cs[s]**(q-r)*cs[s+1]**r;N=q*s+r;ebase=sum(a*a for a in b)
                for kind,den,a,bb in available:
                    x=b.copy();x[a]+=1;x[bb]-=1
                    e=(sum(t*t for t in x)-ebase)//2
                    p=prod(cs[t] for t in x)
                    assert p*den==base*(den-cn*e)
                    witnesses+=1
                for lead in product(range(j+1),repeat=q-1):
                    last=N-sum(lead)
                    if not 0<=last<=j:continue
                    x=lead+(last,);diff=sum(a*a for a in x)-ebase
                    assert diff%2==0
                    e=diff//2
                    assert e>=0
                    p=prod(cs[a] for a in x)
                    assert p*cd>=base*(cd-cn*e),(q,j,s,r,x,e,cd,cn)
                    assert p<=base
                    if e==0:assert sorted(x)==b
                    points+=1;qpoints+=1
                cases+=1
                if j==8 and s==3:
                    examples.append(dict(q=q,j=j,s=s,r=r,sharp_C=str(Fraction(cn,cd)),available=[(v[0],str(Fraction(cn,v[1]))) for v in available]))
    by_q[q]=qpoints
out=dict(scope='Finite exact checks of the separately paper-proved mixed-mode theorem; not a full Lean certification',q_range=[2,5],j_range=[3,12],s_range='1 <= s <= j-2',r_range='1 <= r < q',parameter_cases=cases,composition_points=points,sharpness_witnesses=witnesses,points_by_q=by_q,examples=examples,result='All integer checks passed')
Path(__file__).with_name('balanced-mode-results.json').write_text(json.dumps(out,indent=2)+'\n')
print(cases,points,witnesses)
