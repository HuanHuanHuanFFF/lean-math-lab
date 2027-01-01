// Count fixed *geometric* tests from the published third-index envelope.
// Competing computations: literal original-coordinate scan; primitive-lattice inversion.
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <vector>
using I=std::int64_t;
using W=__int128_t;
using Results=std::array<std::array<I,2>,4>; // unrestricted, row4, parabola, row4&parabola
W cubic(I b,I a) {return W(a)*(b-a)*(b-2*a);}
I peak(I b) {
    I L=0,R=b/2;
    while(L<R){I a=(L+R)/2; if(cubic(b,a)<cubic(b,a+1)) L=a+1; else R=a;}
    return L;
}
template<class Pred> I first(I L,I R,Pred p) { // [L,R), R if absent
    while(L<R){I t=(L+R)/2; if(p(t))R=t; else L=t+1;}
    return L;
}
I cnt(I lo,I hi,I L,I R){return std::max<I>(0,std::min(hi,R)-std::max(lo,L)+1);}
void update(Results &out,I n,int z,I lo,I hi,I left,I right,I lc,I rc,I cap,I d) {
    if(lo>hi)return;
    I box=cnt(lo,hi,1,lc)+cnt(lo,hi,rc,cap);
    I curve=cnt(lo,hi,1,left)+cnt(lo,hi,right,cap);
    for(int f:{0,1}){
        if(f&&n%4)continue;
        out[d+f][0]+=z*box;out[d+f][1]+=z*curve;
    }
}
Results fast(I N) {
    std::vector<int> mu(N+1), peaks(N+1), cs(N+1);
    mu[1]=1;
    for(I k=1,s=0;k<=N;k++){
        peaks[k]=peak(k);
        while(s*s<k)++s;
        cs[k]=s;
        if(mu[k])for(I t=2*k;t<=N;t+=k) mu[t]-=mu[k];
    }
    Results out{};
    for(I d=1;d<=N;d++)for(I z=1;d*z<=N;z++)if(mu[z]){
        I scale=d*z,B=N/scale; W unit=W(3)*z*z*z;
        I low=(4+scale-1)/scale;
        for(I b=(101+scale-1)/scale;b<=B;b++){
            I n=scale*b, cap=b/2;
            if(low>cap)continue;
            W S=W(n-1)*(n-2), mx=unit*cubic(b,peaks[b]);
            I left=cap,right=cap+1;
            if(mx>=S){
                I peak_b=peaks[b];
                left=first(0,peak_b,[&](I a){return unit*cubic(b,a)>=S;})-1;
                right=first(peak_b,cap+1,[&](I a){return unit*cubic(b,a)<S;});
            }
            I lc=(W(10)*d*d>=3*z*b ? cap : std::min(cap,d*d/(3*z))),rc=cap+1;
            update(out,n,mu[z],low,cap,left,right,lc,rc,cap,0);
            update(out,n,mu[z],std::max<I>(low,(cs[n]+scale-1)/scale),cap,left,right,lc,rc,cap,2);
        }
    }
    return out;
}
void directrow(Results &out,I n){
    if(n<=100)return;
    for(I j=4;2*j<=n;j++){
        I d=std::gcd(n,j),a=j/d,b=n/d;
        bool cut=(W(d)*d*d>=3*j || W(10)*d*d*d>=3*n);
        bool full=(W(n-1)*(n-2)>3*cubic(b,a));
        assert(!cut||full);
        for(int f=0;f<4;f++){
            if((f&1)&&n%4)continue;
            if((f&2)&&j*j<n)continue;
            out[f][0]+=cut;out[f][1]+=full;
        }
    }
}
int main(int argc,char**argv){
    I cap=argc>1?std::stoll(argv[1]):100000;
    if(cap<1||cap>1000000)throw std::invalid_argument("cap must be 1..1000000");
    Results v{};
    for(I n=1;n<=2000;n++){
        directrow(v,n);
        if (n<=512||n%100==0)assert(v==fast(n));
    }
    std::cout<<"direct_crosscheck=all_cutoffs_through_512_then_each_100_through_2000\n";
    std::cout<<"N,subpopulation,boxed,uncollapsed\n";
    for(I n: {I(1000),I(10000),I(100000),I(1000000)})if(n<=cap){
        auto v=fast(n);
        for(int h=0;h<4;h++)std::cout<<n<<','<<std::array<const char*,4>{"all","row4","j2>=n","both"}[h]<<','<<v[h][0]<<','<<v[h][1]<<'\n';
    }
}
