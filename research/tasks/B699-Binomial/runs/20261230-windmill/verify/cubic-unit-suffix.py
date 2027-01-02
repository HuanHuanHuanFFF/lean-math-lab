#!/usr/bin/env python3
"""Independent fixed connector and binary residue checks for the +1 suffix."""
from math import gcd
def run():
 checked=0
 for n in range(101,1001):
  A=(n-1)**3*(n-2)**2
  for j in range(4,n//2+1):
   F=j*j*(j-1)**2*(n-j)*(2*n-2-j)
   assert 0<64*F<=3*n**4*(n-2)**2 and 108*F<6*n*A
   # The sign-normalized 201 word is computed directly from the row restrictions.
   vv=1
   for i,e in enumerate([2,0,1]):
    vv*=(j-i*(n-1))**e*(j-1+(1-i)*(n-1))**(2-e)
   assert vv==F
   checked+=1
 res=[sorted({-81*2**d*z*z%16 for z in range(1,16,2)}) for d in range(5)]
 assert res==[[7,15],[14],[12],[8],[0]]
 print('positive connector / bound / incidence controls:',checked,'; unit suffix residue lists:',res)
if __name__=='__main__':run()
