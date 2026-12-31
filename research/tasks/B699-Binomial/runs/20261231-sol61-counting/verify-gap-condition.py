#!/usr/bin/env python3
"""Exact independent enumeration of the all-dimension rational parameter criterion."""
from math import comb
from itertools import product
from pathlib import Path
import json

params=valid=invalid=cases=small_cases=0
first_bad=None
equality_cases=0
nonunit_equalities=0
def assert_equality_shape(j,k,z):
    global equality_cases,nonunit_equalities
    nz=sorted(t for t in z if t)
    assert not nz or nz==[-1,1] or ((j,k)==(20,6) and nz==[-2,1,1]),(j,k,z)
    equality_cases+=1
    if nz==[-2,1,1]:nonunit_equalities+=1
for j in range(4,61):
    C=[comb(j,t) for t in range(j+1)]
    for k in range(2,j//2+1):
        params+=1;l=j-k;N=j+1;D=2*k*l+N
        criterion=D*(abs(j-2*k)-1)<=3*N*N
        if criterion:valid+=1
        else:invalid+=1
        x=(k-2,k+1,k+1);W=C[x[0]]*C[x[1]]*C[x[2]];den=C[k]**3
        witness_pass=W*(D+3*N)>=(D-3*N)*den
        assert criterion==witness_pass,(j,k,criterion,x)
        if not criterion and first_bad is None:first_bad={'j':j,'k':k,'x':x}
        # Entire dimension-three simplex, not a sampled displacement cube.
        for a in range(j+1):
            for b in range(j+1):
                c=3*k-a-b
                if not 0<=c<=j:continue
                E2=(a-k)**2+(b-k)**2+(c-k)**2
                assert E2%2==0;E=E2//2
                W=C[a]*C[b]*C[c]
                if criterion:
                    assert W*(D+N*E)>=(D-N*E)*den,(j,k,(a,b,c),E)
                    if W*(D+N*E)==(D-N*E)*den:assert_equality_shape(j,k,(a-k,b-k,c-k))
                cases+=1
        if criterion:
            for q in (4,5):
                denq=C[k]**q
                for pre in product(range(-2,3),repeat=q-1):
                    end=-sum(pre);z=(*pre,end)
                    if not all(-k<=t<=l for t in z):continue
                    E2=sum(t*t for t in z);assert E2%2==0;E=E2//2
                    W=1
                    for t in z:W*=C[k+t]
                    assert W*(D+N*E)>=(D-N*E)*denq,(j,k,z,E)
                    if W*(D+N*E)==(D-N*E)*denq:assert_equality_shape(j,k,z)
                    small_cases+=1
# Edge columns also satisfy the criterion, even when far from the central band.
for j in range(2,1001):
    k=1;D=2*k*(j-k)+j+1
    assert D*(abs(j-2*k)-1)<=3*(j+1)**2
# Band seven holds in every tested row, while offset eight is sharply false from k=7.
for k in range(1,1001):
    for d in range(8):
        j=2*k+d;D=2*k*(j-k)+j+1
        assert D*(d-1)<=3*(j+1)**2
for k in range(7,101):
    j=2*k+8;N=j+1;D=2*k*(j-k)+N
    W=comb(j,k-2)*comb(j,k+1)**2;den=comb(j,k)**3
    assert W*(D+3*N)<(D-3*N)*den
two_terms=0
for j in range(2,101):
    C=[comb(j,t) for t in range(j+1)]
    for k in range(1,j):
        N=j+1;D=2*k*(j-k)+N
        for r in range(min(k,j-k)+1):
            assert C[k-r]*C[k+r]*(D+N*r*r)>=(D-N*r*r)*C[k]**2
            two_terms+=1
assert comb(20,4)*comb(20,7)**2*2==comb(20,6)**3
out={'result':'all exact checks passed','parameter_pairs':params,'criterion_true':valid,
     'criterion_false':invalid,'complete_dimension_three_vectors':cases,
     'additional_dimension_four_and_five_vectors':small_cases,
     'first_failing_parameters_in_enumeration_order':first_bad,
     'arbitrary_column_two_block_terms':two_terms,'boundary_equality':'j=20,k=6,x=(4,7,7),E=3,W=1/2',
     'equality_shape_checks':equality_cases,'nonunit_equalities':nonunit_equalities,
     'edge_column_checks':999,'band_seven_integer_checks':8000,
     'offset_eight_counterfamily_checks':94,
     'scope':'finite enumeration supports the kernel proofs; does not replace them or establish priority'}
Path(__file__).with_name('gap-condition-results.json').write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps(out,indent=2))
