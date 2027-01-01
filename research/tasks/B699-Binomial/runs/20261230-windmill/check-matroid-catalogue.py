#!/usr/bin/env python3
"""Read verify-matroid-catalogue.cpp's stdout; exact f-polynomial checks using SymPy."""
import sys
from collections import Counter, defaultdict
from pathlib import Path
from sympy import Poly, symbols
x=symbols('x'); totals=defaultdict(Counter); first=defaultdict(list); spectra={}
for raw in Path(sys.argv[1]).read_text().splitlines():
    tag,*fields=raw.split()
    if tag!='P': continue
    n,r,col,*f,count=map(int,fields); key=tuple(f)
    assert len(f)==r+1 and f[0]==1 and (r==0 or f[1]==n)
    if key not in spectra:
        p=Poly.from_list(f[::-1],x); p0=p; mult=0
        while p.eval(-1)==0: p=p.exquo(Poly(x+1,x));mult+=1
        split=sum(m for _,m in p.intervals())==p.degree()
        mu=(-1)**p.degree()*p.eval(-1)
        assert mu>=1
        spectra[key]=(mult,split,p,int(mu))
    mult,split,core,mu=spectra[key]
    assert mult==col
    totals[n]['loopless']+=count
    if not split: continue
    delta=n*(n-1)//2-(f[2] if r>=2 else 0); m=n-col; eps=2*delta-m
    assert eps>=0 and eps not in (1,2,4,5)
    assert (not m) or (2*delta)**m>=m**m*mu**2
    totals[n]['real-rooted']+=count
    if eps<6:
        assert count==1, ('claimed rigid f-profile not unique',n,f,count)
        s=r-col
        if eps==0: assert core==Poly((1+2*x)**s,x)
        if eps==3: assert s>=1 and core==Poly((1+3*x)*(1+2*x)**(s-1),x)
        totals[n]['rigid']+=count
    if count>1:
        first[eps].append((n,key,count))
    if eps==6:
        s=r-col
        assert s>=2 and core==Poly((1+3*x)**2*(1+2*x)**(s-2),x) and count==2
        totals[n]['excess6']+=count
assert min(first)==6
print('n | loopless | real-rooted | excess <6 | excess 6')
for n in sorted(totals):
    print(n,*[totals[n][i] for i in ('loopless','real-rooted','rigid','excess6')],sep=' | ')
print('distinct loopless polynomials:',len(spectra))
print('least excess with multiple isomorphism types:',min(first))
print('ambiguous profiles at excess six:',first[6])
