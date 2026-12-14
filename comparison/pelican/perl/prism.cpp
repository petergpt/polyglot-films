// Prism: a generic, single-threaded triangle renderer.
// Input is a stream of floating point command buffers. The calling program
// supplies the optics, lights, materials, control meshes and image response.
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <cmath>
#include <algorithm>
#include <cstdint>
#include <cstring>
#include <unistd.h>
using namespace std;
constexpr float TAU=6.28318530718f;
static inline float sat(float a){return min(1.f,max(0.f,a));}
static inline float sq(float a){return a*a;}
static inline float smooth(float a){a=sat(a); return a*a*(3.f-2.f*a);}
static inline float mix(float a,float b,float t){return a+(b-a)*t;}
struct V {
    float x,y,z;
    V operator+(V a) const{return {x+a.x,y+a.y,z+a.z};}
    V operator-(V a) const{return {x-a.x,y-a.y,z-a.z};}
    V operator*(float a) const{return {x*a,y*a,z*a};}
    V operator*(V a) const{return {x*a.x,y*a.y,z*a.z};}
    V operator/(float a) const{return *this*(1/a);}
    V operator-() const{return {-x,-y,-z};}
    V& operator+=(V a){*this=*this+a;return *this;}
};
V mix(V a,V b,float t){return a+(b-a)*t;}
float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
V cross(V a,V b){return {a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x};}
V unit(V a){return a*(1.f/sqrtf(dot(a,a)+1.e-21f));}
float lum(V a){return dot(a,{.28f,.58f,.14f});}
struct Reader {
    const float* p; const float *end;
    float f(){return *p++;}
    int i(){return int(f());}
    V v(){return {f(),f(),f()};}
};
uint32_t hash32(uint32_t n){n=(n^(n>>16))*0x7feb352dU;n=(n^(n>>15))*0x846ca68bU;return n^(n>>16);}
float atlas[512*512];
float noise(float x,float y){
    int i=(int)floorf(x),j=(int)floorf(y);
    float u=smooth(x-i),v=smooth(y-j);
    int a=(i&511),b=((i+1)&511),c=((j&511)<<9),d=(((j+1)&511)<<9);
    return mix(mix(atlas[a+c],atlas[b+c],u),mix(atlas[a+d],atlas[b+d],u),v);
}
struct Layer {
    V tint;float u,v,ox,oy,lo,hi,strength,warp;
};
struct Material{
    int flags;V base;
    float spec, power, metal, wrap, rim, su,sv, skew, strength, bump, ox,oy;
    vector<Layer> layers; V exposure{};
};
struct Vertex {V w,n,c;float u,v;};
struct Tri {int a,b,c,m;};
struct Ring {V p,u,v,c;float bow;};
struct Point {float x,y,q;};
struct Basis {
    V o,u,v,w;float cx,cy,k;
    Point proj(V a) const{
        a=a-o;float q=1.f/max(.0001f,dot(a,w));
        return {cx+dot(a,u)*q*k,cy-dot(a,v)*q*k,q};
    }
};
struct Glow {float x,y,sx,sy,c,s,q,ex;V col;};
struct Scene {
    int W,H,S,SS;float screen,focus,aperture,span,bias;
    Basis cam;V sd,su,sv,so,sc;
    V key,fill,fillDir,upper,lower,edge,tint,mirror,horizon;
    float aoRad,aoWeight,threshold,halo,toe,knee,grain,vignette;
    vector<Material> mat;
    vector<Vertex> vs;
    vector<Tri> tri;
    vector<Point> ps;
    vector<Glow> glows;
    vector<float> depth,sm;
    vector<int> ids;
    vector<V> buf;
    void init(Reader &r) {
        S=r.i();SS=r.i();
        cam.o=r.v();V target=r.v();
        cam.w=unit(target-cam.o);
        V right=unit(cross(cam.w,{0,1,0}));V up=cross(right,cam.w);
        float roll=r.f();cam.u=right*cosf(roll)+up*sinf(roll);cam.v=cross(cam.u,cam.w);
        screen=r.f();focus=r.f();aperture=r.f();cam.cx=W*.5f;cam.cy=H*.5f;cam.k=H*focus/screen;
        sd=unit(r.v());su=unit(cross({0,1,0},sd));sv=cross(sd,su);
        so=r.v();span=r.f();bias=r.f();
        key=r.v();fillDir=unit(r.v());fill=r.v();upper=r.v();lower=r.v();edge=r.v();
        tint=r.v();mirror=r.v();horizon=r.v();
        aoRad=r.f();aoWeight=r.f();threshold=r.f();halo=r.f();toe=r.f();knee=r.f();grain=r.f();vignette=r.f();
        vs.clear();tri.clear();mat.clear();glows.clear();
    }
    void ringmesh(Reader &r) {
        int m=r.i(),K=r.i(),T=r.i(),N=r.i();
        vector<Ring> rings(N+2);
        for(int j=1;j<=N;j++)rings[j]={r.v(),r.v(),r.v(),r.v(),r.f()};
        rings[0]=rings[1];rings[N+1]=rings[N];
        const int I=int(vs.size()),L=T*(N-1);
        vector<float> cs(K),sn(K);
        for(int k=0;k<K;k++){cs[k]=cosf(TAU*k/K);sn[k]=sinf(TAU*k/K);}
        for(int i=0;i<=L;i++){
            int j=min(i/T,N-2);float t=float(i-j*T)/T;
            Ring h;
            if(t==0.f)h=rings[j+1];
            else if(t==1.f)h=rings[j+2];
            else{
                float a=-.5f*t*sq(1-t),b=1-2.5f*t*t+1.5f*t*t*t,d=-.5f*sq(t)*(1-t),c=1-a-b-d;
                const auto f=[&](V Ring::*field){return rings[j].*field*a+rings[j+1].*field*b+rings[j+2].*field*c+rings[j+3].*field*d;};
                h={f(&Ring::p),f(&Ring::u),f(&Ring::v),f(&Ring::c),rings[j].bow*a+rings[j+1].bow*b+rings[j+2].bow*c+rings[j+3].bow*d};
            }
            for(int k=0;k<K;k++){
                float u=cs[k],v=sn[k];
                V A=h.u+h.v*(2*h.bow*u);
                V p=h.p+h.u*u+h.v*(v+h.bow*u*u);
                vs.push_back({p,h.v*u-A*v,h.c,u,float(i)/L});
            }
        }
        for(int i=0;i<=L;i++){
            int start=I+i*K;
            for(int k=0;k<K;k++){
                int a=start+k,b=start+(k+1)%K;
                V der=vs[a+(i<L?K:0)].w-vs[a-(i?K:0)].w;
                vs[a].n=unit(cross(vs[a].n,der));
                if(i==L) continue;
                tri.push_back({a,b,a+K,m});tri.push_back({b,b+K,a+K,m});
            }
        }
    }
    void mesh(Reader &r) {
        int m=r.i(),w=r.i(),h=r.i(),I=int(vs.size());
        for(int j=0;j<h;j++)for(int i=0;i<w;i++){
            V p=r.v(),c=r.v();float u=r.f(),v=r.f();vs.push_back({p,{},c,u,v});
        }
        for(int j=0;j<h;j++)for(int i=0;i<w;i++){
            int a=I+j*w+i;
            V u=vs[a+(i<w-1)].w-vs[a-(i>0)].w;
            V v=vs[a+(j<h-1? w:0)].w-vs[a-(j>0?w:0)].w;
            vs[a].n=unit(cross(u,v));
            if(i<w-1&&j<h-1){tri.push_back({a,a+1,a+w,m});tri.push_back({a+1,a+w+1,a+w,m});}
        }
    }
    void read(Reader &r){
        init(r);
        while(r.p<r.end){
            int op=r.i();
            if(op==1)mat.push_back({r.i(),r.v(),r.f(),r.f(),r.f(),r.f(),r.f(),r.f(),r.f(),r.f(),r.f(),r.f(),r.f(),r.f()});
            else if(op==6){int i=r.i();mat.at(i).exposure=r.v();}
            else if(op==5){
                mat.at(r.i()).layers.push_back({r.v(),r.f(),r.f(),r.f(),r.f(),r.f(),r.f(),r.f(),r.f()});
            }
            else if(op==2)ringmesh(r);
            else if(op==3)mesh(r);
            else if(op==4){
                Point q=cam.proj(r.v());float x=r.f(),y=r.f(),a=r.f(),e=r.f();V c=r.v();
                glows.push_back({q.x,q.y,max(.45f,x*cam.k*q.q),max(.45f,y*cam.k*q.q),cosf(a),sinf(a),q.q,e,c});
            }
            else {fprintf(stderr,"Invalid command %d\n",op); exit(1);}
        }
    }
    template<bool shadow>
    void raster(){
        const int wid=shadow?SS:W,hei=shadow?SS:H,ns=shadow?1:S;
        ps.clear();ps.reserve(vs.size());
        for(const auto &v:vs){
            if(shadow){
                V a=v.w-so;
                ps.push_back({SS*(.5f+dot(a,su)/span),SS*(.5f+dot(a,sv)/span),dot(a,sd)+100});
            }else ps.push_back(cam.proj(v.w));
        }
        const float dx[]={.125f,.375f,.625f,.875f},dy[]={.625f,.125f,.875f,.375f};
        float *z=shadow?sm.data():depth.data();
        for(int ti=0;ti<(int)tri.size();ti++){
            const Tri &t=tri[ti];
            if(shadow && (mat[t.m].flags&2))continue;
            Point a=ps[t.a],b=ps[t.b],c=ps[t.c];
            if(!shadow&&max(a.q,max(b.q,c.q))>5000.f)continue;
            int x0=max(0,(int)floorf(min(a.x,min(b.x,c.x)))),x1=min(wid-1,(int)floorf(max(a.x,max(b.x,c.x))));
            int y0=max(0,(int)floorf(min(a.y,min(b.y,c.y)))),y1=min(hei-1,(int)floorf(max(a.y,max(b.y,c.y))));
            if(x0>x1||y0>y1)continue;
            float x=b.x-a.x,y=b.y-a.y,X=c.x-a.x,Y=c.y-a.y;
            float det=x*Y-X*y;
            if(fabsf(det)<1.e-7f)continue;
            float ix=Y/det,iy=-X/det,jx=-y/det,jy=x/det;
            for(int l=0;l<ns;l++){
                float qx=(ns==1?.5f:ns==2?.25f+.5f*l:dx[l])-a.x;
                float qy=(ns==1?.5f:ns==2?.75f-.5f*l:dy[l])-a.y;
                for(int v=y0;v<=y1;v++){
                    int off=(v*wid+x0)*ns+l;
                    float f=(v+qy)*iy,g=(v+qy)*jy;
                    for(int u=x0;u<=x1;u++,off+=ns){
                        float p=(u+qx)*ix+f,r=(u+qx)*jx+g;
                        if(min(p,r)<-1.e-5f||p+r>1.00001f)continue;
                        float d=a.q+(b.q-a.q)*p+(c.q-a.q)*r;
                        if(d>z[off]){
                            z[off]=d;
                            if(!shadow)ids[off]=ti;
                        }
                    }
                }
            }
        }
    }
    float visible(V a,float nl) const{
        a=a-so;
        float x=SS*(.5f+dot(a,su)/span)-.5f,y=SS*(.5f+dot(a,sv)/span)-.5f;
        if(x<2||x>=SS-3||y<2||y>=SS-3)return 1;
        float z=dot(a,sd)+100+bias*(1.3f-.86f*nl);
        int i=(int)x,j=(int)y;
        float u=x-i,v=y-j;
        const auto row=[&](int k){
            const float *p=&sm[(j+k)*SS+i];
            return (1-u)*float(p[-1]<=z)+float(p[0]<=z)+float(p[1]<=z)+u*float(p[2]<=z);
        };
        return ((1-v)*row(-1)+row(0)+row(1)+v*row(2))*(1.f/9);
    }
    struct Sample {V c,n;float ao;};
    Sample shade(int ti,float x,float y,float q) const{
        if(ti<0)return {{0,0,0},{},0};
        const Tri &t=tri[ti];const Material &m=mat[t.m];
        const Vertex &a=vs[t.a],&b=vs[t.b],&c=vs[t.c];
        Point p=ps[t.a],j=ps[t.b],k=ps[t.c];
        float den=1.f/(((j.x-p.x)*(k.y-p.y)-(k.x-p.x)*(j.y-p.y))*q);
        float u=((x-p.x)*(k.y-p.y)-(y-p.y)*(k.x-p.x))*den*j.q;
        float v=((y-p.y)*(j.x-p.x)-(x-p.x)*(j.y-p.y))*den*k.q;
        V rgb=(a.c+(b.c-a.c)*u+(c.c-a.c)*v)*m.base;
        V P=a.w+(b.w-a.w)*u+(c.w-a.w)*v;
        V N=unit(a.n+(b.n-a.n)*u+(c.n-a.n)*v);
        V eye=unit(cam.o-P);
        if(dot(N,eye)<0)N=-N;
        float tex=0,texb=0;
        if(m.strength||m.bump){
            float s=a.u+(b.u-a.u)*u+(c.u-a.u)*v;
            float r=a.v+(b.v-a.v)*u+(c.v-a.v)*v;
            float A=m.su*s+m.ox,B=m.sv*r+m.oy+m.skew*fabsf(s);
            tex=noise(A,B);texb=noise(A*2.43f+4,B*2.23f-3);
            if(m.flags&16){
                float det=noise(A*7,B*7);
                tex=.65f*tex+.43f*texb+.26f*det;
            }
            rgb=rgb*(1+m.strength*tex);
            N=unit(N+V{tex,0,texb}*m.bump);
        }
        for(auto& layer:m.layers){
            float s=a.u+(b.u-a.u)*u+(c.u-a.u)*v;
            float t=a.v+(b.v-a.v)*u+(c.v-a.v)*v;
            float f=noise(s*layer.u+layer.ox+texb*layer.warp,t*layer.v+layer.oy+tex*layer.warp);
            float amt=smooth((f-layer.lo)/(layer.hi-layer.lo));
            rgb=rgb*(1+layer.strength*amt)+layer.tint*amt;
        }
        if(m.flags&1)return {rgb,{},0};
        float nl=dot(N,sd),ne=sat(dot(eye,N)),nf=dot(N,fillDir);
        float sun=(m.flags&4)?1:visible(P,nl);
        float fres=sq(1-ne);
        V env=mix(lower,upper,N.y*.5f+.5f);
        V diffuse=env+fill*sat((nf+.25f)*.8f)+key*(sun*sat(nl*(1-m.wrap)+m.wrap));
        V color=rgb*diffuse;
        if(m.rim>0)color+=edge*(m.rim*fres*sat(nl+.45f)*(.2f+.8f*sun));
        if(m.spec>0){
            V R=N*(2*ne)-eye;
            float gl=sat(dot(R,sd)),fl=sat(dot(R,fillDir));
            float a=powf(gl,m.power)*sun,b=powf(fl,m.power*.55f);
            V highlight=tint*a+mirror*b;
            if(m.metal>0){
                float t=smooth((R.y+.07f)*9);
                V reflected=mix(lower*.64f,upper*1.1f,t);
                reflected+=horizon*sq(sat(1-fabsf(R.y-.15f)*4.2f));
                reflected+=edge*sq(sat(1-fabsf(dot(R,cam.u)+.38f)*8.f))*.003f;
                color=mix(color,rgb*reflected,m.metal);
            }
            color+=highlight*(m.spec*(.63f+.72f*fres));
        }
        return {color,N,(m.flags&8)?0.f:1.f};
    }
    float ambient(int x,int y,float q,V n) const {
        if(!q)return 1;
        float px=cam.k*q;
        float radius=aoRad*px;
        constexpr int taps=12;
        static const float u[taps]={.16f,-.17f,.027f,.234f,-.41f,.415f,-.142f,-.32f,.70f,-.74f,.36f,.3f};
        static const float v[taps]={0,.15f,-.29f,.30f,-.07f,-.27f,.54f,-.56f,.26f,.32f,-.82f,.93f};
        V dx=cam.u,dy=-cam.v,dz=cam.w+cam.u*((x-cam.cx)/cam.k)-cam.v*((y-cam.cy)/cam.k);
        float sum=0;
        for(int i=0;i<taps;i++){
            int a=int(x+radius*u[i]+.5f),b=int(y+radius*v[i]+.5f);
            if(unsigned(a)>=unsigned(W)||unsigned(b)>=unsigned(H))continue;
            float z=depth[(b*W+a)*S];
            if(z<=0)continue;
            float d=(q/z-1)*cam.k;
            if(fabsf(d)>radius*2)continue;
            V diff=dx*float(a-x)+dy*float(b-y)+dz*d;
            float len=dot(diff,diff);
            sum+=sat(dot(diff,n)/sqrtf(.04f+len)-.05f)*sat(1-len/(radius*radius*3));
        }
        return max(.47f,1-sum*aoWeight/taps);
    }
    void paint(){
        buf.resize(W*H);
        for(int y=0,r=0;y<H;y++)for(int x=0;x<W;x++,r++){
            int o=r*S;bool single=true;
            for(int i=1;i<S;i++)single&=ids[o]==ids[o+i];
            float m=depth[o];V pix{};
            if(single){
                float q=0;for(int i=0;i<S;i++)q+=depth[o+i]/S;
                Sample a=shade(ids[o],x+.5f,y+.5f,q);
                pix=a.c*(a.ao?ambient(x,y,q,a.n):1.f);
            }else{
                for(int i=0;i<S;i++){
                    const float dy[]={.625f,.125f,.875f,.375f};
                    float px=.125f+.25f*i,py=dy[i];
                    if(S==2){px=.25f+.5f*i;py=1-px;}
                    Sample a=shade(ids[o+i],x+px,y+py,depth[o+i]);
                    pix+=a.c*(a.ao?ambient(x,y,depth[o+i],a.n):1.f);
                }
                pix=pix/float(S);
            }
            buf[r]=pix;
        }
    }
    void flare(){
        for(auto &g:glows){
            float halfx=fabsf(g.c*g.sx)+fabsf(g.s*g.sy),halfy=fabsf(g.s*g.sx)+fabsf(g.c*g.sy);
            for(int j=max(0,int(g.y-halfy));j<min(H,int(g.y+halfy)+1);j++)
            for(int i=max(0,int(g.x-halfx));i<min(W,int(g.x+halfx)+1);i++){
                float x=i+.5f-g.x,y=j+.5f-g.y;
                float d=sq((x*g.c+y*g.s)/g.sx)+sq((y*g.c-x*g.s)/g.sy);
                if(d>=1)continue;
                int k=j*W+i;
                if(depth[k*S]>g.q*1.0004f)continue;
                float a=g.ex==2?sq(1-d):powf(1-d,g.ex);
                buf[k]+=g.col*a;
            }
        }
    }
    void defocus(){
        if(aperture<=0)return;
        vector<V> dst(W*H);
        constexpr int n=16;float dx[n],dy[n];
        for(int i=0;i<n;i++){float r=sqrtf((i+.5f)/n);dx[i]=r*cosf(2.4f*i);dy[i]=r*sinf(2.4f*i);}
        for(int y=0,k=0;y<H;y++)for(int x=0;x<W;x++,k++){
            float q=depth[k*S],r=min(20.f,fabsf(q*focus-1.f)*aperture*H);
            int id=ids[k*S];
            V move=id>=0?mat[tri[id].m].exposure:V{};
            float dz=dot(move,cam.w);
            float vx=q*(cam.k*dot(move,cam.u)-(x-cam.cx)*dz),vy=q*(-cam.k*dot(move,cam.v)-(y-cam.cy)*dz);
            if(r<.83f&&sq(vx)+sq(vy)<.72f){dst[k]=buf[k];continue;}
            V a=buf[k];float weight=1;
            for(int i=0;i<n;i++){
                float phase=(i+.5f)/n-.5f;
                int xx=clamp(int(x+.5f+dx[i]*r+phase*vx),0,W-1),yy=clamp(int(y+.5f+dy[i]*r+phase*vy),0,H-1),j=yy*W+xx;
                if(depth[j*S]>q+.12f/focus)continue;
                a+=buf[j];weight++;
            }
            dst[k]=a/weight;
        }
        dst.swap(buf);
    }
    vector<V> blur(const vector<V>&src,int w,int h,int R) {
        vector<V> tmp(w*h),dst(w*h);
        float s=1.f/(2*R+1);
        for(int y=0;y<h;y++){
            V acc{};for(int i=-R;i<=R;i++)acc+=src[clamp(i,0,w-1)+y*w];
            for(int x=0;x<w;x++){
                tmp[x+y*w]=acc*s;
                acc+=src[min(w-1,x+R+1)+y*w]-src[max(0,x-R)+y*w];
            }
        }
        for(int x=0;x<w;x++){
            V acc{};for(int i=-R;i<=R;i++)acc+=tmp[clamp(i,0,h-1)*w+x];
            for(int y=0;y<h;y++){
                dst[x+y*w]=acc*s;
                acc+=tmp[min(h-1,y+R+1)*w+x]-tmp[max(0,y-R)*w+x];
            }
        }
        return dst;
    }
    void finish(){
        const int B=4,w=(W+B-1)/B,h=(H+B-1)/B;
        vector<V> bloom(w*h);
        for(int y=0,k=0;y<H;y++)for(int x=0;x<W;x++,k++){
            V a=buf[k];bloom[(y/B)*w+x/B]+=a*(sat((lum(a)-threshold)/80)/(B*B));
        }
        int radius=max(1,int(.013f*h));
        for(int i=0;i<3;i++)bloom=blur(bloom,w,h,radius);
        auto broad=blur(blur(bloom,w,h,radius*4),w,h,radius*4);
        for(int i=0;i<w*h;i++)bloom[i]=bloom[i]*.72f+broad[i]*.28f;
        vector<uint8_t> out(3*W*H);
        for(int y=0,k=0;y<H;y++)for(int x=0;x<W;x++,k++){
            float dx=float(x)/W-.5f,dy=float(y)/H-.5f;
            float falloff=1-vignette*(dx*dx+dy*dy);
            float n=(float(hash32(k)&65535)*(1.f/65536)-.5f)*grain;
            float fx=x*.25f,fy=y*.25f;int j=int(fx),l=int(fy),J=min(w-1,j+1),L=min(h-1,l+1);
            V shine=mix(mix(bloom[l*w+j],bloom[l*w+J],fx-j),mix(bloom[L*w+j],bloom[L*w+J],fx-j),fy-l);
            V c=(buf[k]+shine*halo)*falloff;
            const auto tonemap=[&](float v){
                v=toe+v*(1-toe/215);
                if(v>knee){float t=v-knee;v=knee+t/(1+t/(256-knee));}
                return uint8_t(clamp(v+n+.5f,0.f,255.f));
            };
            out[k*3]=tonemap(c.x);out[k*3+1]=tonemap(c.y);out[k*3+2]=tonemap(c.z);
        }
        fwrite(out.data(),1,out.size(),stdout);fflush(stdout);
    }
    void frame(){
        sm.assign(SS*SS,0);depth.assign(W*H*S,0);ids.assign(W*H*S,-1);
        raster<true>();raster<false>();paint();flare();defocus();finish();
    }
};
int main(int argc,char**argv){
    if(argc!=4)return 1;
    int ack=atoi(argv[3]);
    for(int i=0;i<512*512;i++)atlas[i]=float(hash32(i)&65535)*(1.f/32768)-1;
    Scene scene;scene.W=atoi(argv[1]);scene.H=atoi(argv[2]);
    int count;
    while(fread(&count,4,1,stdin)==1){
        vector<float> data(count);
        if(fread(data.data(),4,count,stdin)!=(size_t)count)return 1;
        Reader r{data.data(),data.data()+count};
        scene.read(r);scene.frame();
        if(ferror(stdout)||write(ack,".",1)!=1)return 1;
    }
    return 0;
}
