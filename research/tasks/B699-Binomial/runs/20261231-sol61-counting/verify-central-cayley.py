#!/usr/bin/env python3
"""Independent rational checks of the central all-dimension nonlinear estimate."""
from fractions import Fraction as F
from math import comb
from itertools import product
from pathlib import Path
import json, random

def check(j,k,x):
    z=[t-k for t in x]
    assert sum(z)==0 and all(0<=t<=j for t in x)
    E=F(sum(t*t for t in z),2)
    W=F(1)
    for t in x: W*=F(comb(j,t),comb(j,k))
    D=2*k*(j-k)+j+1; N=j+1
    L=F(D-N*E,D+N*E)
    old=1-F(N,(k+1)*(j-k+1))*E
    assert L<=W,(j,k,x,E,L,W)
    assert old<=L,(j,k,x,E,old,L)
    if E in (0,1): assert L==W
    return E>1 and L>old

cases=strict=0
for j in range(2,41):
    for k in {j//2,(j+1)//2}:
        if not 0<k<j: continue
        R=min(k,j-k,3)
        for q in range(2,6):
            for pre in product(range(-R,R+1),repeat=q-1):
                end=-sum(pre)
                if not -k<=end<=j-k: continue
                x=[k+t for t in (*pre,end)]
                strict+=check(j,k,x);cases+=1
rng=random.Random(20261231)
for q in (8,16,32):
    for j in (20,40,80,120):
        k=j//2
        for rep in range(12):
            x=[k]*q
            for _ in range(rep*5):
                a,b=rng.sample(range(q),2)
                if x[a]<j and x[b]>0:x[a]+=1;x[b]-=1
            strict+=check(j,k,x);cases+=1
# The centrality restriction cannot simply be removed.
j,k=17,3;x=(1,4,4);D=2*k*(j-k)+j+1;E=3
bad=F(comb(j,1)*comb(j,4)**2,comb(j,k)**3)
assert bad==F(49,160)<F(D-(j+1)*E,D+(j+1)*E)==F(4,13)
out={"result":"all rational central-column checks passed",
 "cases":cases,"strict_improvements_over_linear":strict,
 "scope":"all generated vectors; no exhaustiveness claim beyond the stated enumeration",
 "enumeration":"j=2..40, q=2..5, all first q-1 displacements in [-min(k,j-k,3),min(k,j-k,3)], last coordinate forced by zero sum",
 "additional":"144 deterministic legal samples in dimensions 8,16,32 and rows 20,40,80,120",
 "noncentral_counterexample":{"j":17,"k":3,"x":x,"E":E,"W":str(bad),"false_bound":"4/13"}}
Path(__file__).with_name('central-cayley-results.json').write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps(out,indent=2))
