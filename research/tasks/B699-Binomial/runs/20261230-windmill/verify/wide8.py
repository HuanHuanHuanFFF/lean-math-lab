"""Fixed-index bounded-denominator divisibility cover. No integer outside 7*88200 is factored."""
from math import gcd,lcm
from functools import lru_cache
from itertools import product
from collections import Counter
import sys

SM=(2,3,5,7); MODS=(8,9,25,49); L=420; PERIOD=88200
B=PERIOD  # fixed finite certificate, no external factoring input
lim=7*B+1; sf=list(range(lim))
for p in range(2,int(lim**.5)+1):
 if sf[p]==p:
  for y in range(p*p,lim,p):
   if sf[y]==y:sf[y]=p
@lru_cache(maxsize=200000)
def roughfac(v):
 assert 0<v<lim
 fs={}
 while v>1:
  p=sf[v];v//=p
  if p not in SM:fs[p]=fs.get(p,0)+1
 return tuple(fs.items())
def qconst(a,b,t):
 factors={}
 for r in range(t+1):
  w=abs(a*t-b*r)
  if not w:return None
  for p,e in roughfac(w):factors[p]=max(e,factors.get(p,0))
 K=1
 for p,e in factors.items():K*=p**e
 return K,factors
def divisors(f):
 ds=[1]
 for p,e in f.items():
  old=ds[:];w=1
  for _ in range(e):
   w*=p
   ds.extend(x*w for x in old)
 return ds
def saf(x):return all(x%m for m in MODS)
def checkb(b):
 per=PERIOD//gcd(b,PERIOD)
 patterns=set(sum(1<<t for t in range(1,8) if t%b and saf(b*m-t)) for m in range(per))
 all_t=[t for t in range(1,8) if t%b]
 for mask in range(256):
  if all(mask&v for v in patterns):break
 else: raise Exception(('no cover',b,patterns))
 # Increasing integer minimizes the largest t, then next largest, etc.
 cover=[t for t in all_t if mask&(1<<t)]
 gs={t:[g for g in divisors({2:2,3:1,5:1,7:1}) if gcd(g,b)==gcd(t,b)] for t in all_t}
 count=Counter(); survivors=[]; maxrow=0
 for a in range(1,b//2+1):
  if gcd(a,b)!=1:continue
  count['slopes']+=1; consts={}
  def get(t):
   if t not in consts:consts[t]=qconst(a,b,t)
   return consts[t]
  cand=set()
  for t in cover:
   K,fs=get(t)
   for y in divisors(fs):
    for g in gs[t]:
     x=g*y
     if (x+t)%b:continue
     n=x+t;j=a*(n//b)
     if j<=8:continue
     cand.add((n,j))
  count['raw']+=len(cand);maxrow=max(maxrow,*(n for n,_ in cand)) if cand else maxrow
  for n,j in cand:
   if any(saf(n-t) and (gcd(n-t,L)*get(t)[0])%(n-t) for t in all_t):continue
   survivors.append((a,b,n,j))
 return cover,count,survivors,maxrow
agg=Counter();surv=[];hmax=0
for b in range(2,B+1):
 if B%b:continue
 cover,c,ss,hh=checkb(b);agg+=c;surv+=ss;hmax=max(hmax,hh)
 if '--verbose' in sys.argv: print(b,cover,dict(c),'survivors',len(ss),'maxrow',hh)
assert agg['slopes']==44100 and agg['raw']==2908 and not surv and hmax==1330781543000
print(f"slopes={agg['slopes']}, coarse_pairs={agg['raw']}, largest_row={hmax}, survivors={len(surv)}")
