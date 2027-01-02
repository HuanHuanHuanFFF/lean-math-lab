from itertools import product
from collections import defaultdict
def analytic(s,t):
 d=s-2*t
 if d>0:
  if d%2==0:return 2**d
  if d==1:return 4
  return 3*2**(d-1)
 if s>t:return 1
 k=t-s
 return 3**(k+1) if k%2 else 4*3**k
def unrestricted(s,t):
 if t==0:return 2**s
 if s>2*t:return 2**(s-2*t)
 if s>t:return 1
 return 2*3**(t-s)
def audit(L,verbose=True):
 # Independent min-cost traversal over ALL row digits, tracking residue n mod4.
 # For each state retain just minimum exact integer volume. On a fixed
 # residue/carry/length/count state, future transitions multiply by same numbers.
 D={(0,0,0,0):1}; four={};allr={}
 for l in range(L):
  nxt={}
  for (c,s,t,r),v in D.items():
   for d in range(3):
    for e in (0,1):
     q=d+3*e-c
     if 0<=q<=4:
      key=(e,s+(d!=0),t+e,(d-r)%4); w=v*(1+min(q,4-q))
      if w<nxt.get(key,w+1):nxt[key]=w
  D=nxt
 for (c,s,t,r),x in D.items():
  if c==0 and s:
   assert x>=unrestricted(s,t),(s,t,r,x,unrestricted(s,t))
   allr[s,t]=min(allr.get((s,t),x),x)
   if not r:
    assert s>=2 and x>=analytic(s,t),(s,t,r,x,analytic(s,t))
    four[s,t]=x
 for s in range(2,L//3+1):
  for t in range(L//3+1):
   assert four[s,t]==analytic(s,t),(s,t,four.get((s,t)),analytic(s,t))
 for s in range(1,L//3+1):
  for t in range(L//3+1):
   assert allr[s,t]==unrestricted(s,t),(s,t,allr.get((s,t)),unrestricted(s,t))
 if verbose: print("all length-L count states:",L,len(D),len(four),len(allr))
def zero_masks():
 from fractions import Fraction
 from math import comb
 for d in range(4):
  h=12*5**d;n=2**h;M=5**(d+1);assert n%M==1
  # Direct Lucas digit choices; exact integers even on the 452-digit row.
  a=[1]+[0]*(M-1);q=1;v=n;s=0
  while v:
   v,r=divmod(v,3)
   if r:
    s+=1
    a=[sum(a[(i-k*q)%M] for k in range(r+1)) for i in range(M)]
   q=q*3%M
  def legalzero(j):
   v=n
   while j:
    j,b=divmod(j,3);v,r=divmod(v,3)
    if b>r:return False
   return True
  T=sum(a);bad=a[0]+a[1];c=int(legalzero(n//2))
  half=(T+c)//2-sum(legalzero(j) for j in range(4))
  mask=(bad+c*((n//2)%M<=1))//2-sum(legalzero(j) and j%M<=1 for j in range(4))
  if d==0:
   js=[j for j in range(4,n//2+1) if comb(n,j)%3]
   assert len(js)==half and sum(j%M<=1 for j in js)==mask
  print("h, ternary support, quinary cut, lower bound in actual legal zero-trace (rounded down in parts per million):",h,s,M,((half-mask)*10**6)//half)
if __name__=='__main__':
 audit(45); zero_masks()
