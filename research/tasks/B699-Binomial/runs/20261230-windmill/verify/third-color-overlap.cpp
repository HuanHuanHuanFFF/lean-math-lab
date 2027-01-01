// Exact intersection of (i) two published geometric inequalities and
// (ii) zero colors of two Pascal entries modulo the one fixed constant 3.
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <vector>
using I=std::int64_t; using W=__int128_t; using A=std::array<I,4>;
// channels: all; selected row; row 0 mod 4; both selection and row 0 mod 4.
bool include(int channel,I n){return (!(channel&1)||n%9<3)&&(!(channel&2)||n%4==0);}
bool cut(I n,I j){I d=std::gcd(n,j); W cube=W(d)*d*d;return cube>=3*j||10*cube>=3*n;}
struct Prefix {
    I c[37]{},s[37]{};
    std::pair<I,I> get(I B) const {
        I t=B/36,r=B%36;
        return {t*c[36]+c[r],t*s[36]+9*t*(t-1)*c[36]+s[r]+18*t*c[r]};
    }
};
A geometry(I N) {
    Prefix table[36][4];
    for(int u=0;u<36;u++)for(int q=0;q<4;q++)for(int b=1;b<=36;b++){
        auto &v=table[u][q];bool ok=include(q,u*b);
        v.c[b]=v.c[b-1]+ok;v.s[b]=v.s[b-1]+ok*(b/2);
    }
    std::vector<int> mu(N+1);mu[1]=1;
    for(I k=1;k<=N;k++)if(mu[k])for(I t=2*k;t<=N;t+=k)mu[t]-=mu[k];
    A out{};
    for(I d=1;d<=N;d++)for(I z=1;d*z<=N;z++)if(mu[z]){
        I scale=d*z,B=N/scale,D=d*d,C=D/(3*z),H=std::min(B,10*D/(3*z));
        for(int q=0;q<4;q++){
            const auto &v=table[scale%36][q];
            auto [c,s]=v.get(H);
            out[q]+=mu[z]*(s+(v.get(B).first-c)*C);
        }
    }
    for(I n=1;n<=N;n++)for(I j=1;j<=3&&2*j<=n;j++)if(cut(n,j))
        for(int q=0;q<4;q++)if(include(q,n))out[q]--;
    return out;
}
struct Tot{I hits[2]{}, misses[2]{}, misses_on_cut[2]{};};
// Enumerate just the nonzero cells of a *fixed* mod-3 Pascal row via its ternary digits.
void nonzero(I n,I Nrem,I place,I j,Tot& v){
    if(2*j>n)return;
    if(Nrem){
        for(I s=0;s<=Nrem%3;s++)nonzero(n,Nrem/3,place*3,j+s*place,v);
    }else if(j>=4){
        for(int q=0;q<2;q++)if(!q||n%4==0){
            v.misses[q]++;if(cut(n,j))v.misses_on_cut[q]++;
        }
    }
}
Tot colors(I N){
    Tot v{};
    for(I n=8;n<=N;n++)if(n%9<3){
        for(int q=0;q<2;q++)if(!q||n%4==0)v.hits[q]+=n/2-3;
        nonzero(n,n,1,0,v);
    }
    for(int q=0;q<2;q++)v.hits[q]-=v.misses[q];
    return v;
}
void direct(I N){
    A e{};Tot v{};std::vector<int> row={1};
    for(I n=0;n<=N;n++){
        for(I j=4;2*j<=n;j++){
            bool E=cut(n,j),S=(row[3]==0),G=S&&row[j]==0;
            assert(S==(n%9<3));
            for(int q=0;q<4;q++)if(include(q,n))e[q]+=E;
            for(int q=0;q<2;q++)if(!q||n%4==0){
                v.hits[q]+=G;v.misses[q]+=(S&&!G);v.misses_on_cut[q]+=(E&&S&&!G);
            }
        }
        auto a=row;row.push_back(1);
        for(I j=1;j<=n;j++)row[j]=(a[j]+a[j-1])%3;
    }
    assert(e==geometry(N));
    auto w=colors(N);for(int q=0;q<2;q++){
        assert(w.hits[q]==v.hits[q]&&w.misses[q]==v.misses[q]&&w.misses_on_cut[q]==v.misses_on_cut[q]);
    }
}
int main(int argc,char**argv){
    I cap=(argc>1?std::stoll(argv[1]):59049);
    if(cap<9||cap>177147)throw std::invalid_argument("inclusive height cap 9..177147");
    for(I n=8;n<=243;n++)direct(n);
    direct(729);direct(2187);
    std::cout<<"validated_by_Pascal_addition_and_direct_coordinates=8..243,729,2187\n";
    std::cout<<"exclusive_H,row_filter,p3_hits,eligible_misses,geometric_exclusions,eligible_exclusions,cut_and_p3,cut_beyond_p3\n";
    for(I h=9;h<=cap;h*=3){
        auto e=geometry(h-1);auto v=colors(h-1);
        for(int q=0;q<2;q++){
            I both=e[2*q+1]-v.misses_on_cut[q];
            std::cout<<h<<','<<(q?"n=0mod4":"all")<<','<<v.hits[q]<<','<<v.misses[q]<<','<<e[2*q]<<','<<e[2*q+1]<<','<<both<<','<<e[2*q]-both<<'\n';
        }
    }
}
