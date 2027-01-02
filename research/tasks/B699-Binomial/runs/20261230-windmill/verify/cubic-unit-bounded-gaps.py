#!/usr/bin/env python3
"""Integer-only checks of the phase-screen assertions; not a search for original counterexamples."""
from math import gcd
D=2**23
# Finite odd-part orbits; check the dilation bound directly for all phase windows.
for u in (3301,3611,8191,10001,13271,32801,59049):
 v=u//gcd(3,u);m=v//gcd(v,540)
 # sweep one entire orbit of the centered level, independent of the doubling proof
 y=540*pow(D,-1,v)%v;ini=y;run=0;flags=[];L=0
 while D*2**L<2592*u:L+=1
 while True:
  flags.append(D*min(y,v-y)<2592*u);y=(y*((v+1)//2))%v
  if y==ini:break
 for z in flags*2:
  run=run+1 if z else 0
  assert run<=L,(u,L,run)
# Exact inferences of the strongest one-level screen for extended Mersenne periods.
for t in range(25,202,2):
 u=2**t-1
 pass_classes=[l for l in range(1,t+1) if D*min((540*2**(t-l))%u,(-540*2**(t-l))%u)>=2592*u]
 assert pass_classes==list(range(3,21))
# Sharp level sequences for u=2^t-135. Check directly for all offsets, allowing
# the exponents in this finite check to be translated by a unit period as in the proof.
for t in range(24,202):
 u=2**t-135;B=t-21;L=0
 while D*2**L<2592*u:L+=1
 for h in range(L):
  z=2**h;assert D*z<2592*u and (pow(2,B-h+23,u)*z-540)%u==0
print('all fixed-odd-part windows, 89 exact Mersenne spectra, 178 sharp certificates passed')
