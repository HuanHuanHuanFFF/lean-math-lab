"""Fixed-index certificate for all reciprocal columns at index six. No large-input factorization.
The finite integer checking route does not require any binomial evaluation.
"""
from math import gcd,lcm,prod
from itertools import combinations
import json,sys
from pathlib import Path

P = 1800; L = 60
def safe(x):
    return gcd(x,P)==gcd(x,L)
def rough(x):
    assert x>0
    for p in (2,3,5):
        while x%p==0:x//=p
    return x
def constants(b):
    out=[0]
    for t in range(1,6):
        d=[abs(t-b*r) for r in range(t+1)]
        out.append(0 if 0 in d else lcm(*(rough(v) for v in d)))
    return out
def covering():
    count=bad=worst=0
    for n in range(P):
        if safe(n):continue
        S=[t for t in range(1,6) if safe(n-t)]
        if len(S)<3:bad+=1;continue
        smallest=min(prod(gcd(n-t,L) for t in T) for T in combinations(S,3))
        worst=max(worst,smallest);count+=1
    assert bad==0 and worst==120
    return count,worst
def packets():
    out=[]
    for b in range(2,481):
        if rough(b)!=1:continue
        K=constants(b);per=P//gcd(P,b);cap=0
        for r in range(per):
            # Add P to avoid truncated subtraction in the later Lean instance.
            y=b*r+P
            available=[t+gcd(y-t,L)*K[t] for t in range(1,6) if K[t] and safe(y-t)]
            assert available
            cap=max(cap,min(available))
        for j in range(7,cap//b+1):
            n=b*j
            assert any(K[t] and safe(n-t) and (gcd(n-t,L)*K[t])%(n-t)
                       for t in range(1,6)),(b,j,n)
        out.append(dict(b=b,per=per,cap=cap,ks=K))
    return out
if __name__=='__main__':
    c,w=covering();qs=packets()
    print(f'{c} non-tame residue classes covered; maximum small-part product {w}.')
    print(f'{len(qs)} reduced denominators; total (unfiltered) upper column intervals '
          f'{sum(q["cap"]//q["b"] for q in qs)}; largest column cutoff '
          f'{max(q["cap"]//q["b"] for q in qs)}; no survivors.')
    if len(sys.argv)==3 and sys.argv[1]=='--json':
        Path(sys.argv[2]).write_text(json.dumps(qs,indent=1)+'\n')
