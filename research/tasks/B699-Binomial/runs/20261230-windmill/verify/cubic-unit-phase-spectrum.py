#!/usr/bin/env python3
"""Level-screen counts, not a binomial prime search. Exact rational counting and direct abacus."""
from math import gcd
from fractions import Fraction
D=2**16
assert D>2*2592
for b in range(2,11):
 u=5**b;m=u//5;period=4*m//5;L=(2592*m-1)//D
 excluded=2*(L-L//5)
 # Direct orbit across all exponents; 108*2^(-a-r) is the candidate w mod m.
 start=108*pow(D,-1,m)%m;cur=start;inv2=(m+1)//2;fails=0
 for i in range(period):
  assert cur!=start or i==0
  if min(cur,m-cur)*D<2592*m:fails+=1
  cur=cur*inv2%m
 assert cur==start and fails==excluded
 if b in (5,8,10):print('b',b,'pass classes',period-fails,'/',period)
assert Fraction(1)-Fraction(5184,D)==Fraction(943,1024)
print('limiting certified exponent-class fraction:',Fraction(943,1024))
