// Screen a prospective directional ordering of the Pascal full-depth pressure.
// Finite exact outward bounds by component ratios; no floating eigenvalue verdict.
// c++ -O3 -std=c++17 ray-pressure-survey.cpp -o survey; ./survey 300
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <numeric>
#include <utility>
#include <vector>
using ll=int64_t; using ww=__int128_t; using frac=std::pair<ll,ll>;
struct edge{int j[5];};
bool lessf(frac x,frac y){return ww(x.first)*y.second<ww(y.first)*x.second;}
double value(frac b){return double(b.first)/b.second;}
int sgn(ww x){return (x>0)-(x<0);}
int cmpunit(frac v,int p){
  // Perron root of unweighted-digit-lumped p*M(1/p) is the upper
  // root of x^2−(p+1)^2/2*x+p^2. The lower root lies below p.
  ll x=v.first,y=v.second;
  if(x<=p*y)return -1;
  return sgn(ww(x)*x-ww((p+1)*(p+1)/2)*x*y+ww(p*p)*y*y);
}
std::pair<frac,frac> interval(int p,int A,int B,int rounds){
 int C=B-A; std::vector<frac> cuts{{0,1}};
 for(int D:{A,C,B})for(int j=1;j<D;j++)cuts.push_back({j,D});
 std::sort(cuts.begin(),cuts.end(),lessf);
 int m=cuts.size();
 if(m!=2*B-2)std::abort();
 std::vector<edge>E(m);
 for(int k=0;k<m;k++){
   auto [x,y]=cuts[k];int a=A*x/y,c=C*x/y,b=B*x/y;
   if(a+c+b!=k||b-a-c!=(k&1))std::abort();
   for(int d=0;d<p;d++) E[k].j[d]=(A*d+a)/p+(C*d+c)/p+(B*d+b)/p;
 }
 std::vector<ll> v(m,10000000000LL),u(m),w(m);
 for(int t=0;;t++){
   for(int i=0;i<m;i++)w[i]=v[i]*((i&1)?1:p);
   ll mx=0;
   for(int i=0;i<m;i++){
    ll y=0;for(int d=0;d<p;d++)y+=w[E[i].j[d]];
    u[i]=y;mx=std::max(mx,y);
   }
   if(t==rounds){
    frac lo(u[0],v[0]),hi=lo;
    for(int i=1;i<m;i++){frac z(u[i],v[i]);if(lessf(z,lo))lo=z;if(lessf(hi,z))hi=z;}
    return {lo,hi};
   }
   // Strictly positive vectors, rounded arbitrarily. Ratios at final
   // step are computed using exact integer products independent of normalizer.
   const double scale=10000000000.0/double(mx);
   for(int i=0;i<m;i++)v[i]=1+ll(u[i]*scale);
 }
}
int main(int ac,char**av){
 int maxB=ac>1?std::atoi(av[1]):120;if(maxB<3||maxB>3000)return 2;
 for(int p:{3,5}){
  int unit=0,lower=0,higher=0,incon=0,reverse=0,rec=0,minerr=0,uncmin=0;
  auto [lrec,hrec]=interval(p,1,p,100);
  double maxlo=0,minother=10;int maxA=0,maxN=0,minA=0,minN=0;
  for(int B=3;B<=maxB;B++){
   for(int A=1;2*A<B;A++){
    if(std::gcd(A,B)!=1)continue;
    if((A%p)&&((B-A)%p)&&(B%p)){unit++;continue;}
    int tmp=B;while(tmp%p==0)tmp/=p;
    bool isrec=(A==1&&tmp==1);
    const int desired=(B%p==0)?-1:1;
    auto [lo,hi]=interval(p,A,B,45);
    int verdict=cmpunit(lo,p)>0?1:(cmpunit(hi,p)<0?-1:0);
    if(verdict==0){
     auto tight=interval(p,A,B,115);lo=tight.first;hi=tight.second;
     verdict=cmpunit(lo,p)>0?1:(cmpunit(hi,p)<0?-1:0);
    }
    if(verdict==0)incon++;
    else if(verdict==desired){if(verdict>0)higher++;else lower++;}
    else {if(reverse<12)std::printf("reversal p=%d A/B=%d/%d lambda interval %.12f %.12f\n",p,A,B,value(lo)/p,value(hi)/p);reverse++;}
    if(isrec)rec++;
    else{
      if(lessf(hi,lrec))minerr++;else if(!lessf(hrec,lo))uncmin++;
      if(value(lo)/p<minother)minother=value(lo)/p,minA=A,minN=B;
    }
    if(value(lo)/p>maxlo)maxlo=value(lo)/p,maxA=A,maxN=B;
   }
  }
  std::printf("p=%d through B=%d: unit-exact %d, lower %d, higher %d, reversed %d, unresolved %d; reciprocal %d, strictly below reciprocal %d, unresolved relative to reciprocal %d. Smallest nonrec lower %.9f at %d/%d, largest lower %.9f at %d/%d.\n",p,maxB,unit,lower,higher,reverse,incon,rec,minerr,uncmin,minother,minA,minN,maxlo,maxA,maxN);
 }
}