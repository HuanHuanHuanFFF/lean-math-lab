#!/usr/bin/env python3
"""Independent exact checks on unregistered four-entry Pascal packets. Python >=3.9."""
from collections import defaultdict
from fractions import Fraction
from math import comb, gcd
from itertools import combinations
import json

def inspect(cap=100):
    seen, lower, rays = {}, {}, defaultdict(list)
    total = lower_total = ambiguous_extra = lower_collisions = 0
    for n in range(2,cap+1):
        row = tuple(comb(n,i) for i in range(n+1))
        for i,j in combinations(range(n),2):
            abcd = (row[i], row[i+1], row[j], row[j+1])
            scale = gcd(*abcd)
            packet = tuple(t//scale for t in abcd)
            x = (n,i,j)
            if packet in seen:
                n0,i0,j0 = seen[packet]
                assert i+j+1==n and i0+j0+1==n0
                assert (i+1)*(n0+1)==(i0+1)*(n+1)
                ambiguous_extra += 1
            else:
                seen[packet]=x
            if 2*j<=n:
                if packet in lower:
                    lower_collisions += 1
                lower[packet] = x
                lower_total += 1
            p,q = Fraction(abcd[0],sum(abcd[:2])), Fraction(abcd[2],sum(abcd[2:]))
            growth = Fraction(abcd[2],abcd[0])
            rays[p,q].append((n,growth))
            total += 1
    # Stronger monotonicity statement tested from actual quadruples, not grids/products.
    inc=const=dec=0
    for (p,q),vals in rays.items():
        for (n,r),(m,s) in zip(vals,vals[1:]):
            assert n<m
            sign = (s>r)-(s<r)
            assert sign==(p+q<1)-(p+q>1)
            if sign==1: inc+=1
            elif sign==0: const+=1
            else: dec+=1
    assert lower_collisions==0 and const==ambiguous_extra
    assert seen[(1,3,3,1)] in ((3,0,2),(7,1,5),(11,2,8))
    out=dict(cap=cap,full_packets=total,distinct_full_packets=len(seen),
             lower_half_packets=lower_total,distinct_lower_packets=len(lower),
             nonfirst_proportional_collisions=ambiguous_extra,normalized_endpoint_classes=len(rays),
             increasing_neighbor_scale_steps=inc,constant_neighbor_scale_steps=const,
             decreasing_neighbor_scale_steps=dec)
    for k in range(1,5001):
        d = Fraction(k*k+8*k+18,6)
        n,i,j = 2*k+7,k,k+3
        mm = (2*k+8)*d-1; kk=(k+1)*d-1
        assert mm.denominator==kk.denominator==1
        m,l=int(mm),int(kk)
        assert n<m and 2*j<=n and 2*(l+2)<=m
        def growth(nn,ii,hh):
            val=Fraction(1)
            for x in range(hh):
                val*=Fraction(nn-ii-x,ii+x+1)
            return val
        assert growth(n,i,1)==growth(m,l,1)
        assert growth(n,i,3)==growth(m,l,2)
        assert growth(n,i,4)!=growth(m,l,3)
        if k<=18:
            v=(comb(n,i),comb(n,i+1),comb(n,j))
            w=(comb(m,l),comb(m,l+1),comb(m,l+2))
            assert tuple(t//gcd(*v) for t in v)==tuple(t//gcd(*w) for t in w)
    out.update(three_sample_collision_parameter_checks=5000,three_sample_raw_collision_checks=18)
    print(json.dumps(out,sort_keys=True,indent=2))
if __name__=="__main__":
    inspect()
