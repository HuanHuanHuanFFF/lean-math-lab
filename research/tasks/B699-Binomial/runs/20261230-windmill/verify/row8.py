#!/usr/bin/env python3
"""Exact (i=8) finite cover. No third-party packages, no primality oracle.
Use base Python 3.9+. The only unbounded-input reasoning is in ../row8.md.
Run: python3 row8.py [--json FILE] ; JSON output is for the Lean generator.
"""
from math import gcd, lcm
from argparse import ArgumentParser
import json

SMALL = (2, 3, 5, 7)
FIRST = (8, 9, 25, 49)
L = lcm(*range(1, 8))  # 420
H = lcm(*FIRST)         # 88200; divisible by 420

def safe(x):
    return all(x % v != 0 for v in FIRST)

def rough(x):
    assert x > 0
    for p in SMALL:
        while x % p == 0:
            x //= p
    return x

def constants(a, b):
    ks = [0]
    for t in range(1, 8):
        vals = [abs(a*t-b*r) for r in range(t+1)]
        ks.append(0 if 0 in vals else lcm(*(rough(v) for v in vals)))
    return ks

def check_slope(a, b, sig):
    ks = constants(a, b)
    cap = 0
    for avail in sig:
        bounds = [t + d*ks[t] for t,d in avail if ks[t]]
        assert bounds, (a,b,avail)
        cap = max(cap, min(bounds))
    for m in range(1, cap//b+1):
        n, j = b*m, a*m
        if j <= 8:
            continue
        assert 2*j <= n
        assert any(ks[t] and safe(n-t) and gcd(n-t, L)*ks[t] % (n-t)
                   for t in range(1,8)), (n, j, a, b)
    return dict(a=a,b=b,ks=ks,upper=cap)

def main():
    ap=ArgumentParser(); ap.add_argument('--json'); args=ap.parse_args()
    packets=[]; cells=0
    for b in range(2,421):
        if L%b: continue
        assert H%b == 0
        sig = {tuple((t,gcd(b*m-t,L)) for t in range(1,8) if safe(b*m-t))
               for m in range(H//b)}
        for a in range(1,b//2+1):
            if gcd(a,b)==1:
                packets.append(check_slope(a,b,sig))
                cells+=H//b
    assert len(packets)==210
    print('reduced slopes:',len(packets),'residue cells:',cells)
    print('max inclusive row cap:',max(p['upper'] for p in packets))
    print('positive multipliers through caps, before 8 < j:',sum(p['upper']//p['b'] for p in packets))
    print('remaining candidates after row divisibility:',0)
    if args.json:
        with open(args.json,'w',encoding='utf-8') as f:
            json.dump(packets,f,separators=(',',':'));f.write('\n')
if __name__=='__main__':main()
