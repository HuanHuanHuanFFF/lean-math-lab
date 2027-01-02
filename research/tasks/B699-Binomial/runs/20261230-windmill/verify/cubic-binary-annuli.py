#!/usr/bin/env python3
"""Fixed, finite arithmetic and polynomial cross-checks for the two new annuli."""
from itertools import product
def E(n,j):
 t=j*(n-j)
 return 4*(t*t+t*(n-1)+(n-1)**2)-2*n*(n-1)*(t+n-1)+n*(n-1)**2*(n-2)
def raw(n,j):
 t=j*(n-j);A=(n-1)**3*(n-2)**2
 return 4*t**3-2*n*(n-1)*t*t+n*(n-1)**2*(n-2)*t,A
def run():
 for d,K in [(2,[3]),(4,[3,11,19])]:
  assert sorted({x for x in range(1,22) if 5*x<27*d and any((x-27*z**6)%32==0 for z in range(32))})==K
 for K,ys in [(3,[]),(11,[2,5,8]),(19,[])]:
  vals=[y for y in range(9) if (4*(4*y**3-24*y*y+72*y)-16*K)%9==0]
  assert vals==ys and all((3*y-3*j*(4-j))%9 for y,j in product(vals,range(9)))
 for a in [1,2,7,8,13,14]:
  n=2**a
  for j in range(4,n//2+1):
   assert 3*j*(j-1)%(n-1) or 12*j*(j-1)*(j-2)%(n-2)
 count=0
 for n in range(5,650,3):
  h=n-2
  for j in range(4,n//2+1):
   t=j*(n-j);P,A=raw(n,j)
   if j%3==1:
    x=3*(j-1);e=E(n,j);a=-2*e;b=2*e;c=(n-18)*(n-1)**3
    assert P-A==(j-1)*(n-1-j)*e
   else:
    x=3*t;a=2*(4*t-2*n*(n-1));b=2*n*(n-1)**2;c=n*(n-1)**3
   assert (a%3,c%3)==(1,2) and a*x*x+3*b*x*h-c*h*h==18*P-n*A!=0
   count+=1
 print('two exact level tables; six small rows; two anisotropic identities on',count,'points')
if __name__=='__main__':run()
