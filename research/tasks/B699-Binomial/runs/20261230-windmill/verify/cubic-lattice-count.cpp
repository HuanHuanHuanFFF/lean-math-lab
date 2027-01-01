// Exact lattice counts for two already proved coordinate exclusions.
// No binomial coefficient, unknown prime, or common-factor witness is computed.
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
using V=std::array<I,4>; // union of cubic cuts, row cut, column cut, square cut

// Sum floor(b/2) over positive multiples of q<=B; q=1,2,4.
I triangle(I B,I q) {
    I h=B/q;
    return q==1 ? (h*h)/4 : (q/2)*h*(h+1)/2;
}
I capped(I B,I A,I q) {
    I U=std::min(B,2*A+1);
    return triangle(U,q)+(B/q-U/q)*A;
}
V rect(I B,I d,I z,I q) {
    I D=d*d, C=D/(3*z), H=std::min(B,10*D/(3*z));
    I R=triangle(H,q), col=capped(B,C,q);
    return {R+(B/q-H/q)*C,R,col,capped(B,d/z,q)};
}
V point(I n,I j) {
    I d=std::gcd(n,j); __int128 cube=(__int128)d*d*d;
    bool r=10*cube>=3*n, c=cube>=3*j;
    return {r||c,r,c,d*d>=j};
}
void add(V &out,const V &v,int sg) {
    for(int k=0;k<4;k++) out[k]+=sg*v[k];
}
// mu is defined by its divisor-sum identity, not by factor extraction.
std::vector<int> mobius(I N) {
    std::vector<int> z(N+1,0); z[1]=1;
    for(I k=1;k<=N;k++) if(z[k])
        for(I t=2*k;t<=N;t+=k) z[t]-=z[k];
    return z;
}
std::array<V,2> fast(I N,const std::vector<int>& mu) {
    std::array<V,2> ans{};
    for(I d=1;d<=N;d++) {
        I Q=N/d;
        for(I z=1;z<=Q;z++) if(mu[z]) {
            I B=Q/z, q=4/std::gcd<I>(4,d*z);
            add(ans[0],rect(B,d,z,1),mu[z]);
            add(ans[1],rect(B,d,z,q),mu[z]);
        }
    }
    for(I n=1;n<=N;n++) for(I j=1;j<=3&&2*j<=n;j++) {
        auto v=point(n,j); add(ans[0],v,-1); if(n%4==0)add(ans[1],v,-1);
    }
    return ans;
}
int main(int argc,char** argv) {
    I cap=(argc>1?std::stoll(argv[1]):1000000);
    if(cap<1||cap>10000000) throw std::invalid_argument("cap must be 1..10000000");
    auto mu=mobius(std::max<I>(512,cap));
    std::array<V,2> direct{};
    for(I n=1;n<=512;n++) {
        for(I j=4;2*j<=n;j++) {
            auto v=point(n,j); add(direct[0],v,1); if(n%4==0)add(direct[1],v,1);
        }
        assert(fast(n,mu)==direct);
    }
    std::cout<<"brute_crosscheck_every_N_through=512\n";
    std::cout<<"N,row_filter,cubic_union,row_cut,column_cut,square_cut\n";
    for(I n:{I(100),I(1000),I(10000),I(100000),I(1000000),I(10000000)}) {
        if(n>cap)break;
        auto x=fast(n,mu);
        for(int h=0;h<2;h++) {
            std::cout<<n<<','<<(h==0?"all":"n=0mod4");
            for(I v:x[h])std::cout<<','<<v;
            std::cout<<'\n';
        }
    }
}
