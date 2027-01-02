#!/usr/bin/env python3
"""Independent integer controls; no project code or external input."""
from itertools import product
checks=0
for n in range(101,1001):
 for j in range(4,n//2+1):
  x=n-j;F=x*x*(x-1)**2*j*(n+j-2);A=(n-1)**3*(n-2)**2
  assert 0<256*F<=27*(n-1)**3*n**3 and 108*F<12*n*A
  checks+=1
levels={(u,K,d) for u,K,d,z in product((1,3),range(1,12),range(5),range(32)) if (u==1 or K==9) and (u*K+81*2**d*z*z)%32==0}
assert levels=={(1,7,0)}
tests=0
for n,j,y in product(range(1,27,3),range(27),range(27)):
 tests+=1
 assert ((n-1)*y-3*j*(j-1))%27 or (4*(y+3*j)*(y-6*j+3*n)**2-7*n*(n-2)**2)%27
print('size',checks,'whole mod-27 cube',tests,'levels',sorted(levels))
