// Fixed-size transfer certificates for a four-box occupancy model.
// All reported bounds result from integer inequalities; no eigensolver.
#include <algorithm>
#include <array>
#include <limits>
#include <cstdint>
#include <iostream>
#include <vector>
#include <cstdlib>
using U=uint64_t;
struct Bounds {U lo,hi;};
Bounds bounds(int K,int H,int rounds){
 int q=K+1; size_t size=size_t(q)*q*q;
 auto idx=[&](int a,int b,int c){return (size_t(a)*q+b)*q+c;};
 const U unit=1000000000, mult=1000000;
 std::vector<U>x(size),y(size),cum(q+1);
 for(int a=0;a<q;a++)for(int b=0;b<q;b++)for(int c=0;c<q;c++)
   if(H-K<=a+b+c&&a+b+c<=H)x[idx(a,b,c)]=unit;
 for(int step=0;step<=rounds;step++){
   U mx=0,low=(U)-1,high=0;
   for(int b=0;b<q;b++)for(int c=0;c<q;c++){
     cum[0]=0;for(int d=0;d<q;d++)cum[d+1]=cum[d]+x[idx(b,c,d)];
     int l=std::max(0,H-K-b-c),u=std::min(K,H-b-c);
     for(int a=l;a<=u;a++){
       int dmax=std::min(K,H-a-b-c);
       U v=cum[dmax+1]-cum[l];
       auto i=idx(a,b,c);y[i]=v;mx=std::max(mx,v);
       if(!v||!x[i])std::abort();
       if(step==rounds){
         low=std::min(low,(v*mult)/x[i]);high=std::max(high,(v*mult+x[i]-1)/x[i]);
       }
     }
   }
   if(step==rounds)return {low,high};
   for(size_t i=0;i<size;i++)if(y[i])x[i]=1+(U)(((unsigned __int128)unit*y[i])/mx);
 }
 std::abort();
}
int main(int argc,char**argv){
 if(argc==1){
   // v*10^6<9e16 for these capacities; the reweighting product uses 128 bits.
   std::array<std::array<Bounds,3>,89> z{};
   for(int k=1;k<=88;k++)for(int a=1;a<=3;a++)z[k][a-1]=bounds(k,a*k,36);
   U direct=UINT64_MAX,coarse=UINT64_MAX;
   auto diff=[](U a,U b){if(a<=b)std::abort();return a-b;};
   for(int k=1;k<40;k++)direct=std::min(direct,diff(z[k][1].lo,std::max(z[k][0].hi,z[k][2].hi)));
   for(int q=40;q<80;q++)coarse=std::min(coarse,diff(z[q-6][1].lo,std::max(z[q][0].hi,z[q+9][2].hi)));
   std::cout<<"units: 1/1000000; direct minimum margin "<<direct
            <<"; scaled minimum margin "<<coarse<<std::endl;
   return 0;
 }
 for(int i=1;i<argc;i++){int k=std::atoi(argv[i]); if(k<1||k>256)return 2;
   std::cout<<k; for(int a=1;a<=3;a++){auto t=bounds(k,a*k,36);std::cout<<"  "<<t.lo<<":"<<t.hi;}
   std::cout<<std::endl;
 }
}