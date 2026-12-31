#!/usr/bin/env python3
"""Exact checks of the independently proved finite published ratio bound; no primes."""
from fractions import Fraction as F
from math import comb
import json
from pathlib import Path

def cap(x,r):
    return max(F(0),F(2*x+1-r*r,2*x+1+r*r))

pairs=terms=advantages=0
for j in range(2,101):
    for k in range(1,j):
        pairs+=1
        c=F(j+1,(k+1)*(j-k+1))
        for r in range(min(k,j-k)+1):
            w=F(comb(j,k-r)*comb(j,k+r),comb(j,k)**2)
            b=cap(k,r)*cap(j-k,r)
            assert b<=w,(j,k,r,b,w)
            if r<=1: assert b==w
            if b>max(F(0),1-c*r*r): advantages+=1
            terms+=1
assert F(49,324)>F(1,63504)
assert F(comb(10,0)*comb(10,10),comb(10,5)**2)==F(1,63504)
j,k=28,10
margin=1+2*sum((cap(k,r)*cap(j-k,r) for r in range(1,min(k,j-k)+1)),F(0))
assert margin>4
out={"kind":"exact rational finite verification, not a minimality or originality claim",
     "row_range":[2,100],"parameter_pairs":pairs,"legal_terms":terms,
     "strict_improvements_over_clipped_sharp_quadratic":advantages,
     "boundary":"r=0,1 exact in all tested cases",
     "j28_k10_margin":str(margin),"margin_exceeds_four":margin>4,
     "known_source":"Burić–Elezović (2013), as reproduced in Elezović (2015), equation (7.41); non-strict boundaries are independently retained"}
Path(__file__).with_name('cayley-exchange-results.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n')
print(json.dumps(out,ensure_ascii=False,indent=2))
