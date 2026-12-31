#!/usr/bin/env python3
"""Exact finite root-lattice summation; no factoring or prime operations."""
from collections import Counter
from fractions import Fraction
from itertools import product
from math import comb, isqrt
from pathlib import Path
import json

def calc(q,j,k):
    num=j+1;den=(k+1)*(j-k+1);d=q-1
    # Positive weight requires sum z^2 < 2*den/num, so each coordinate is bounded.
    radius=isqrt((2*den-1)//num)
    rrange=range(max(-radius,-k),min(radius,j-k)+1)
    shells=Counter()
    for lead in product(rrange,repeat=d):
        last=-sum(lead)
        if not -k<=last<=j-k:continue
        sq=sum(t*t for t in lead)+last*last
        if num*sq>=2*den:continue
        assert sq%2==0
        shells[sq//2]+=1
    bound=sum((Fraction(n*(den-num*e),den) for e,n in shells.items()),Fraction())
    exact=Fraction(comb(q*j,q*k),comb(j,k)**q)
    assert 1<=bound<=exact
    best=Fraction(1);besth=0
    for h in range(min(k,j-k)//d+1):
        box=Fraction((2*h+1)**d)*(1-Fraction(num*d*h*(h+1),3*den))
        if box>best:best,besth=box,h
    assert bound>=best
    return dict(q=q,j=j,k=k,positive_points=sum(shells.values()),shell_counts=dict(sorted(shells.items())),bound=str(bound),exact=str(exact),retained=float(bound/exact),best_box=str(best),best_box_h=besth,ball_over_box=float(bound/best))
rows=[calc(q,j,k) for q in range(2,7) for j in (12,20,40,80) for k in sorted({j//3,j//2})]
out=dict(scope='exact finite enumeration; fixed-dimension asymptotics are separately paper-proved',cases=len(rows),rows=rows)
Path(__file__).with_name('lattice-ball-results.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n')
print('exact lattice-ball checks:',len(rows),'cases;',sum(r['positive_points'] for r in rows),'positive points')
