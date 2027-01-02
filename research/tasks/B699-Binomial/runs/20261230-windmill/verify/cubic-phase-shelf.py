#!/usr/bin/env python3
"""Integer-only Taylor, circular distance and complete second-crown parameter checks."""
from math import isqrt
def data(n,d):
 y=d*d
 A=(n-1)**3*(n-2)**2
 F=(y-3*n+2)*((y+n-2)*(y-3*n+2)+4*(n-2)*(n-1)**2)
 return F,A
def ht(n,d):return (d*d+3*n+2)*((d*d+n+2)*(d*d+3*n+2)+4*n**3)
def run():
 checks=0
 for u in range(1,32):
  for a in range(-10,11):
   for b in range(-10,11):
    n,d=u*a,u*b;F,A=data(n,d)
    assert (F-(6+n)*A)%(u*u)==0
    assert (F-(6+n-3*(n*n-d*d))*A)%(u**3)==0
    checks+=1
 print('signed Taylor controls:',checks)
 n=6659792732278172547992660785948068540931941052211999596448256805128110080
 u=1060966193161105;p=3**152;r=n-2*p
 F,A=data(n,r);w=u*u;a=108*(6+n)%w;dist=min(a,w-a)
 assert n==2**192*u and n%9==1 and n.bit_length()==242
 assert 0<r<p and 13824*r**3<u**4*n*n
 assert 108*ht(n,r)<A*dist and 108*F>150*u*A and 10*dist>4*w
 print('242-bit example: all numerical hypotheses; quotient at the edge exceeds 150u')
 # Finite illustration of the reciprocal phase, not a proof of equidistribution.
 for m in (6,8,10,12,14):
  B=2**m;D=B**12;p=1
  while p<=B**15:p*=3
  R=isqrt(B**27)//32;base=2*p;N=hits=0
  for v in range((base+R//2)//(18*D),(base+R)//(18*D)+1):
   u=18*v+1;n=D*u;r=n-base
   if not R//2<r<=R:continue
   w=u*u;t=108*(6+n)%w;dist=min(t,w-t)
   if 6*dist>=w:
    _,A=data(n,r)
    assert 0<r<p and n%9==1 and 13824*r**3<u**4*n*n and 108*ht(n,r)<A*dist
    hits+=1
   N+=1
  print('m / windows / arc >= 1/6:',m,N,hits)
if __name__=='__main__':run()
