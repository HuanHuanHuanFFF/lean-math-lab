#!/usr/bin/env python3
"""Exhaust all labelled matroids on <=6 fixed elements via the bases axiom.
Requires Python 3, SymPy, and a C++17 compiler. No databases or float tests.
The basis lists include all ranks and allow loops; polynomial claims concern loopless ground sets.
"""
from collections import Counter, defaultdict
from itertools import groupby
from pathlib import Path
from tempfile import TemporaryDirectory
import os, subprocess
from sympy import Poly, symbols

CPP = r'''
#include <algorithm>
#include <array>
#include <cstdint>
#include <iostream>
#include <map>
#include <vector>
using namespace std;
int pc(unsigned x){return __builtin_popcount(x);}
int main(){
 for(int n=0;n<=6;n++) {
  int all=(1<<n)-1;
  map<vector<int>,unsigned> agg; unsigned total=0;
  for(int r=0;r<=n;r++){
   vector<int>b; for(int v=0;v<=all;v++)if(pc(v)==r)b.push_back(v);
   int k=b.size(); unsigned ex[20][20][6]={};
   for(int i=0;i<k;i++)for(int j=0;j<k;j++)for(int x=0;x<n;x++)
    if((b[i]&~b[j])>>x&1)for(int h=0;h<k;h++){
     int added=b[h]&~b[i];
     if(pc(added)==1 && (added&b[j]) && (b[i]&~b[h])==(1<<x)) ex[i][j][x]|=1u<<h;
    }
   for(unsigned g=1;g<(1u<<k);g++){
    bool ok=true;
    for(unsigned u=g;u&&ok;u&=u-1)for(unsigned v=g;v&&ok;v&=v-1){
     int i=__builtin_ctz(u),j=__builtin_ctz(v);
     for(unsigned t=b[i]&~b[j];t;t&=t-1)if(!(ex[i][j][__builtin_ctz(t)]&g)){ok=false;break;}
    }
    if(!ok)continue;
    total++; int meet=all,join=0; array<int,64>faces={}; array<int,7>f={};
    for(unsigned u=g;u;u&=u-1){
     int base=b[__builtin_ctz(u)];meet&=base;join|=base;
     for(int s=base;;s=(s-1)&base){faces[s]=1;if(!s)break;}
    }
    if(join!=all)continue;
    for(int s=0;s<=all;s++)if(faces[s])f[pc(s)]++;
    int nc=n-pc(meet), delta=n*(n-1)/2-f[2];vector<int>parts;
    int unused=all^meet;
    while(unused){
     int x=__builtin_ctz(unsigned(unused)), cl=1<<x;
     for(int y=x+1;y<n;y++)if((unused>>y&1)&&!faces[(1<<x)|(1<<y)])cl|=1<<y;
     parts.push_back(pc(cl));unused^=cl;
    }
    sort(parts.begin(),parts.end());
    vector<int>key={n,r,nc,delta};for(int t=0;t<=r;t++)key.push_back(f[t]);
    key.push_back(-1);key.insert(key.end(),parts.begin(),parts.end());agg[key]++;
   }
  }
  cout<<"total "<<n<<" "<<total<<"\n";
  for(auto& p:agg){cout<<"row "<<p.second;for(int z:p.first)cout<<" "<<z;cout<<"\n";}
 }
}
'''

def main():
    with TemporaryDirectory() as tmp:
        p = Path(tmp)
        (p/'basis.cpp').write_text(CPP)
        subprocess.run([os.environ.get('CXX','c++'),'-std=c++17','-O2',str(p/'basis.cpp'),'-o',str(p/'basis')],check=True)
        data=subprocess.check_output([str(p/'basis')],text=True)
    x=symbols('x'); counts=defaultdict(Counter); geoms=defaultdict(set); polys={}
    for line in data.splitlines():
        w=line.split()
        if w[0]=='total':
            _,n,c=map(int,[0,*w[1:]]);counts[n]['all']=c;continue
        c,n,r,m,delta,*tail=map(int,w[1:]); F=tuple(tail[:r+1]); assert tail[r+1]==-1
        classes=tuple(tail[r+2:]); assert sum(classes)==m
        if F not in polys:
            f=Poly.from_list(F[::-1],x); col=0; u=f
            while u.eval(-1)==0: u=u.exquo(Poly(x+1,x));col+=1
            # SymPy intervals() certifies all distinct real roots with multiplicities by isolating intervals.
            rr=sum(mult for _,mult in f.intervals())==r
            polys[F]=col,rr,u
        col,rr,u=polys[F]
        assert col==n-m
        mu=(-1)**u.degree()*u.eval(-1); assert mu>=1
        counts[n]['loopless']+=c
        if not rr: continue
        counts[n]['real']+=c
        eps=2*delta-m
        assert eps>=0
        assert eps not in (1,2,4,5)
        assert m==0 or (2*delta)**m>=m**m*int(mu)**2
        s=r-col
        if eps==0:
            assert classes==(2,)*s and u==Poly((1+2*x)**s,x)
        if eps==3:
            assert s>=1 and classes==(2,)*(s-1)+(3,) and u==Poly((1+3*x)*(1+2*x)**(s-1),x)
        if eps==6: geoms[(n,F)].add(classes)
        counts[n]['eps'+str(eps)]+=c
    for n in sorted(counts): print(f'n={n}:',dict(sorted(counts[n].items())))
    assert geoms[(6,(1,6,9))]=={(3,3),(1,1,4)}
    print('First ambiguous profile example:',(1,6,9),sorted(geoms[(6,(1,6,9))]))
    print('Distinct loopless f-polynomials checked:',len(polys))
if __name__=='__main__':main()
