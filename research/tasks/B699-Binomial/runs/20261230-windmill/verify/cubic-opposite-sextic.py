#!/usr/bin/env python3
"""Independent integer checks, no external data or factoring algorithm."""
from math import gcd
def Q(n,j):
    t=j*(n-j)
    return 4*t**3-2*n*(n-1)*t*t+n*(n-1)**2*(n-2)*t
def A(n):return (n-1)**3*(n-2)**2
def gen(n,j,w):
    r=1
    for i,a in enumerate(w):
        r*=(j-i*(n-1))**a*(j-1+(1-i)*(n-1))**(2-a)
    return r
def run():
    nc=0
    for n in range(8,501):
        for j in range(4,n//2+1):
            t=j*(n-j);q=Q(n,j);g=gcd(n,j);D=g*g*gcd(n,g**4)
            assert q>0 and 16*q<=n**3*(n-2)**2*(3*n-2)
            assert q==gen(n,j,(1,2,0))+gen(n,j,(2,0,1))-6*gen(n,j,(2,1,0))
            assert q%D==0 and (q+4*j**6)%n==0
            if n%4==0 and 432*q%A(n)==0: assert D<=512*n
            nc+=1
    for n in range(40,1001):
        assert 5*n*n*(3*n-2)<16*(n-1)**3
    sets=[sorted({27*2**d*z**6%32 for z in range(1,32,2)}) for d in range(6)]
    assert sets==[[3,11,19,27],[6,22],[12],[24],[16],[0]]
    for a in range(13):
      n=2**a
      for j in range(4,n//2+1):
        assert j**6%n or 3*j*(j-1)%(n-1) or 12*j*(j-1)*(j-2)%(n-2)
    for a in range(13,64):
      for u in [1,3,5,7,9,11,15,25]:
       n=2**a*u;B=A(n)//4
       for k in range((a+5)//6,(a+5)//6+8):
        for z in range(1,64,2):
         j=2**k*z;q=Q(n,j);H=2**a
         assert (q+4*j**6)%(128*n)==0 and q%(4*H)==0
         assert B%32==31
         if (27*q)%(n*A(n))==0:
          K=27*q//(n*A(n))
          assert (K*u-27*2**(6*k-a)*z**6)%32==0
    # The small local impossibility is universal over the full rings,
    # not sampled large integers.
    for n in range(1,27,3):
      assert all((4*y**3-6*n*y**2+9*n*(n-2)*y-3*n*(n-2)**2)%27 for y in range(27))
    print('direct integer sextic, incidence, growth and divisor checks:',nc)
    print('six dyadic lists and independent cubic obstruction modulo 27 confirmed')
if __name__=='__main__':run()
