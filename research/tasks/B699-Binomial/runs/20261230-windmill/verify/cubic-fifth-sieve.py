from math import gcd,lcm
from functools import lru_cache
def S(n,j):
 return 4*j**5-12*j**4*n+4*j**4-16*j**3*n*n+76*j**3*n-56*j**3-28*j*j*n**3+128*j*j*n*n-204*j*j*n+104*j*j+33*j*n**4-94*j*n**3+13*j*n*n+124*j*n-76*j-5*n**5+35*n**4-95*n**3+125*n*n-80*n+20
# Evaluate against every possible x and retain moduli with no zero.
for u,T,ms in [(1,5,(25,)),(3,9,(7,19,37)),(5,15,(7,31,61)),(15,9,(19,37,109))]:
 empty=[]
 for k in range(T):
  row=[]
  for q in ms:
   assert pow(16,T,q)==1
   n=pow(4,-1,q)*u*pow(16,k,q)%q
   if all(S(n,j)%q!=0 for j in range(q)):row.append(q)
  assert row,(u,k);empty.append(row)
 print(u,empty)
