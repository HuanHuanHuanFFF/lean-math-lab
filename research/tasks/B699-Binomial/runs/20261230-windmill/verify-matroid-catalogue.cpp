// Royle--Mayhew catalogue as distributed by Macaulay2, through 9 elements.
// Arguments: SmallMatroids.txt r4n9.txt. Output is TSV-like plain text.
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <map>
#include <set>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
int cbit[512]; long long num[10]={},sl[10]={},sumlat[10]={};
map<vector<int>,int>profiles; map<vector<int>,int> extremal;
void check(bool a,const char*msg){if(!a)throw runtime_error(msg);}
void evaluate(int n,int r,const array<int,512>&R){
 int full=(1<<n)-1; num[n]++; bool simple=true,loopless=true; int col=0;
 for(int e=0;e<n;e++){
  loopless &= (R[1<<e]==1);
  col += (R[full^(1<<e)]<r);
  for(int f=0;f<e;f++)simple &= R[(1<<e)|(1<<f)]==2;
 }
 if(!loopless)return;
 sl[n]++;
 int cnt[10]={},chi=0;
 for(int a=0;a<=full;a++){
  if(R[a]==cbit[a])cnt[cbit[a]]++;
  if(R[a]==r)chi+=(cbit[a]&1)?-1:1;
 }
 vector<int> h={n,r,col};h.insert(h.end(),cnt,cnt+r+1);profiles[h]++;
 if(!simple||col||!n)return;
 int k=abs(chi);check(r>=2&&k>=r,"rank > Mobius number");sumlat[n]++;
 check(n<=k+1+(k==4),"atom bound");
 if(k==r){
  bool circ=(n==r+1);
  if(circ)for(int s=0;s<=full;s++)check(R[s]==min(r,cbit[s]),"circuit equality");
  bool two=false;
  if(n==6&&r==4)for(int s=1;s<full&&!two;s++)
   if(cbit[s]==3&&R[s]==2&&R[full^s]==2){
    two=true;for(int a=0;a<=full;a++)check(R[a]==min(2,cbit[a&s])+min(2,cbit[a&(full^s)]),"triangle pair equality");
   }
  check(circ||two,"other equality matroid");extremal[{n,r,circ?1:2}]++;
 }
}
void decode(int n,int r,const vector<int>&bases){
 const int all=(1<<n)-1;array<unsigned char,512> dist;dist.fill(31);for(int b:bases)dist[b]=0;
 for(int bit=1;bit<=all;bit*=2)for(int low=0;low<=all;low+=2*bit)
  for(int z=low;z<low+bit;z++){int a=dist[z],b=dist[z+bit];dist[z]=min(a,b+1);dist[z+bit]=min(b,a+1);}
 array<int,512>R{},D{};
 for(int s=0;s<=all;s++){int num=cbit[s]+r-int(dist[s]);check(num>=0&&!(num%2),"rank distance parity");R[s]=num/2;}
 // Each local rank square is submodular iff two singly rank-preserving additions cannot increase rank.
 // Verify all such additions together, a stronger and still linear-per-subset test.
 for(int s=0;s<=all;s++){
  int flat=s;
  for(int u=all^s;u;u&=u-1){int f=s|(u&-u);check(R[f]==R[s]||R[f]==R[s]+1,"rank increment");
    if(R[f]==R[s])flat|=u&-u;}
  check(R[flat]==R[s],"closure failure (wrong decoding or nonmatroid)");
 }
 evaluate(n,r,R);if(n!=2*r){for(int s=0;s<=all;s++)D[s]=cbit[s]+R[all^s]-r;evaluate(n,n-r,D);}
}
void from(char**av,int idx){
 ifstream in(av[idx]);check(in.good(),"catalogue file absent");
 int n=(idx==2?9:0),r=(idx==2?4:0);string ln;vector<int>sub;
 auto start=[&](){sub.clear();for(int s=0;s<(1<<n);s++)if(cbit[s]==r)sub.push_back(s);};start();
 while(getline(in,ln)){
  if(!ln.empty()&&ln.back()=='\r')ln.pop_back();
  if(ln.empty())continue;
  if(ln.rfind("--",0)==0){check(sscanf(ln.c_str(),"-- %d elements, rank %d",&n,&r)==2,"header");start();continue;}
  check(ln.size()==sub.size(),"mask length");vector<int>basis;
  for(unsigned i=0;i<ln.size();i++){check(ln[i]=='*'||ln[i]=='0',"mask symbols");if(ln[i]=='*')basis.push_back(sub[i]);}
  check(!basis.empty(),"empty basis collection");decode(n,r,basis);
 }
}
int main(int ac,char**av){
 check(ac==3,"arguments: SmallMatroids.txt r4n9.txt");for(int i=0;i<512;i++)cbit[i]=__builtin_popcount(unsigned(i));
 for(int n=0;n<=9;n++){
  decode(n,0,{0});
  if(n>=2)for(int a=1;a<=n;a++){vector<int>b;for(int j=0;j<a;j++)b.push_back(1<<j);decode(n,1,b);}
 }
 from(av,1);from(av,2);
 const long long known[10]={1,2,4,8,17,38,98,306,1724,383172};
 for(int n=0;n<=9;n++){
  check(num[n]==known[n],"catalogue class count");cout<<"N "<<n<<" "<<num[n]<<" "<<sl[n]<<" "<<sumlat[n]<<"\n";
 }
 for(auto&p:extremal){cout<<"E";for(int i:p.first)cout<<" "<<i;cout<<" "<<p.second<<"\n";}
 for(auto&p:profiles){cout<<"P";for(int i:p.first)cout<<" "<<i;cout<<" "<<p.second<<"\n";}
}