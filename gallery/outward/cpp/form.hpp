// The miniature workshop. Coordinates are in metres, y points to the sky.
#pragma once
#include <algorithm>
#include <array>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstddef>
#include <cstdio>
#include <cstring>
#include <cstdlib>
#include <chrono>
#include <functional>
#include <limits>
#include <vector>
#include <utility>
#include <string>
#include <initializer_list>
using std::max;
using std::min;
using std::abs;
using std::vector;
using std::array;
using uint = uint32_t;
constexpr float pi=3.1415926535897932f,tau=2*pi;
constexpr float rad(float deg){return deg*(pi/180);}
inline float clamp(float x,float a=0,float b=1){return max(a,min(b,x));}
template<typename T> inline T mix(T a,T b,float t){return a+(b-a)*t;}
inline float sq(float x){return x*x;}
inline float p3(float x){return x*x*x;}
inline float p4(float x){return sq(sq(x));}
inline float p5(float x){return x*sq(sq(x));}
inline float frac(float x){return x-floorf(x);}
inline float ease(float t){return t*t*(3-2*t);}
inline float smooth(float a,float b,float t){return ease(clamp((t-a)/(b-a)));}
inline float pulse(float a,float b,float c,float d,float t){return smooth(a,b,t)*(1-smooth(c,d,t));}
inline float arch(float a,float b,float t){return sinf(pi*clamp((t-a)/(b-a)));}
inline float ease5(float x){x=clamp(x); return p3(x)*(x*(6*x-15)+10);}
inline float hermite(float v0,float v1,float v2,float v3,float t){
    return v1+.5f*t*(v2-v0+t*(2*v0-5*v1+4*v2-v3+t*(3*(v1-v2)+v3-v0)));
}
inline uint hash(uint x){
    x^=x>>16; x*=0x7feb352du; x^=x>>15; x*=0x846ca68bu; x^=x>>16; return x;
}
inline float rnd(uint x){return float(hash(x)>>8)*(1.f/16777216.f);}
inline float rs(uint x){return 2*rnd(x)-1;}
struct RNG{
    uint n;
    explicit RNG(uint seed):n(seed){}
    float f(){return rnd(n++);}
    float s(){return rs(n++);}
    float f(float l,float h){return mix(l,h,f());}
    int i(int N){return min(N-1,int(f()*N));}
    bool chance(float p){return f()<p;}
};
struct V{
    float x=0,y=0,z=0;
    constexpr V()=default;
    constexpr explicit V(float f):x(f),y(f),z(f){}
    constexpr V(float a,float b,float c):x(a),y(b),z(c){}
    constexpr V operator+(V b)const{return {x+b.x,y+b.y,z+b.z};}
    constexpr V operator-(V b)const{return {x-b.x,y-b.y,z-b.z};}
    constexpr V operator*(V b)const{return {x*b.x,y*b.y,z*b.z};}
    constexpr V operator/(V b)const{return {x/b.x,y/b.y,z/b.z};}
    constexpr V operator*(float b)const{return {x*b,y*b,z*b};}
    constexpr V operator/(float b)const{return *this*(1/b);}
    constexpr V operator-()const{return {-x,-y,-z};}
    V& operator+=(V b){return *this=*this+b;}
    V& operator-=(V b){return *this=*this-b;}
    V& operator*=(V b){return *this=*this*b;}
    V& operator*=(float b){return *this=*this*b;}
    V& operator/=(float b){return *this=*this/b;}
    float& operator[](int i){return (&x)[i];}
    float operator[](int i)const{return (&x)[i];}
};
constexpr V X(1,0,0),Y(0,1,0),Z(0,0,1),O(0),W(1);
inline V operator*(float a,V v){return v*a;}
inline V vmax(V a,V b){return {max(a.x,b.x),max(a.y,b.y),max(a.z,b.z)};}
inline V vmin(V a,V b){return {min(a.x,b.x),min(a.y,b.y),min(a.z,b.z)};}
inline V vclamp(V v,float l=0,float h=1){return {clamp(v.x,l,h),clamp(v.y,l,h),clamp(v.z,l,h)};}
inline float brightest(V v){return max(v.x,max(v.y,v.z));}
inline float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
inline V cross(V a,V b){return {a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x};}
inline float len2(V v){return dot(v,v);}
inline float len(V v){return sqrtf(len2(v));}
inline V norm(V v){return v/sqrtf(max(len2(v),1e-20f));}
inline V unit(V v,V fallback=Y){return len2(v)>1e-12f?norm(v):fallback;}
inline V reject(V v,V n){return v-n*dot(v,n);}
inline V perp(V d){return norm(cross(abs(d.y)<.95f?Y:Z,d));}
inline V polar(float a,float r=1){return {r*cosf(a),0,r*sinf(a)};}
inline V xy(float a,float r=1){return {r*cosf(a),r*sinf(a),0};}
inline V bez(V a,V b,V c,float u){return mix(mix(a,b,u),mix(b,c,u),u);}
inline V bez(V a,V b,V c,V d,float u){return mix(bez(a,b,c,u),bez(b,c,d,u),u);}
inline V rgb(uint c){
    V v=V((c>>16)&255,(c>>8)&255,c&255)*(1.f/255.f);
    return v*v;
}
inline float lum(V c){return c.x*.2126f+c.y*.7152f+c.z*.0722f;}
inline V sat(V c,float s){return mix(V(lum(c)),c,s);}
struct Basis{
    V x=X,y=Y,z=Z;
    V operator*(V p)const{return x*p.x+y*p.y+z*p.z;}
    Basis operator*(Basis b)const{return {*this*b.x,*this*b.y,*this*b.z};}
    V local(V v)const{return {dot(v,x),dot(v,y),dot(v,z)};}
};
inline Basis rx(float a){float c=cosf(a),s=sinf(a); return {X,Y*c+Z*s,Z*c-Y*s};}
inline Basis ry(float a){float c=cosf(a),s=sinf(a); return {X*c-Z*s,Y,Z*c+X*s};}
inline Basis rz(float a){float c=cosf(a),s=sinf(a); return {X*c+Y*s,Y*c-X*s,Z};}
inline Basis upframe(V up,V right=X){
    V y=unit(up),x=unit(reject(right,y),perp(y)); return {x,y,cross(x,y)};
}
inline Basis zframe(V dir,V up=Y){
    V z=unit(dir,Z),x=unit(cross(up,z),perp(z));return {x,cross(z,x),z};
}
inline V turn(V v,V axis,float a){return v*cosf(a)+cross(axis,v)*sinf(a)+axis*(dot(v,axis)*(1-cosf(a)));}
struct Pose{
    V p=O;
    Basis b;
    V operator()(V q)const{return p+b*q;}
    V operator()(float x,float y,float z)const{return p+b*V{x,y,z};}
    Pose moved(V q,Basis r={})const{return {(*this)(q),b*r};}
};
inline float lut[512*512];
inline void initNoise(){for(uint i=0;i<512*512;i++)lut[i]=rnd(0x109275+i);}
inline float noise(float x,float y){
    int a=int(floorf(x)),b=int(floorf(y));
    float s=ease(x-a),t=ease(y-b);
    int x0=a&511,x1=(a+1)&511,y0=(b&511)<<9,y1=((b+1)&511)<<9;
    return mix(mix(lut[y0+x0],lut[y0+x1],s),mix(lut[y1+x0],lut[y1+x1],s),t);
}
inline float fbm(float x,float y,int oct=5){
    float a=.5f,s=0;
    for(int i=0;i<oct;i++){
        s+=a*noise(x,y);
        float x2=x*1.697f+y*1.081f+20.5f;
        y=y*1.673f-x*1.138f+51.77f;x=x2;a*=.5f;
    }
    return s;
}
inline float ridge(float x,float y,int oct=6){
    float a=.55f,s=0,weight=1;
    for(int i=0;i<oct;i++){
        float r=1-abs(2*noise(x,y)-1);
        r=r*r*weight;
        weight=clamp(.25f+r*1.48f);
        s+=a*r;
        float x2=x*1.721f+y*1.211f;
        y=y*1.707f-x*1.218f+11.9f;x=x2;a*=.52f;
    }
    return s;
}

// Surface recipes. Diffuse albedos are linear. Lamp and matte values are radiance.
enum Surface:unsigned{
    CLAY, SILK, WOOL, LEATHER, SKIN, HAIR, BRASS, STEEL, STONE, OAK, LEAF,
    GLASS, LAMP, MATTE, PAPER, CHALK, ICE, SNOW, FIRE, VELVET, WATER, STAR,
    ENAMEL, WAX, IRIS, INK, LACQUER, HALF, WALL, STRIPE, SPHERE, CERAMIC, BROCADE, TEAK
};
struct M{
    V c;
    Surface s;
    M(V color=V(.5f),Surface type=CLAY):c(color),s(type){}
    M(uint color,Surface type=CLAY):c(rgb(color)),s(type){}
    M operator*(float f)const{return {c*f,s};}
    M tint(V f)const{return {c*f,s};}
};
struct Vertex{V p,n,c;float u,v;};
struct Tri{uint a,b,c; Surface m;};
struct Model {
    vector<Vertex> ver;
    vector<Tri> faces;
    void clear(){ver.clear();faces.clear();}
    uint at()const{return uint(ver.size());}
    uint add(V p,V n,V c,float u=0,float v=0){
        uint i=at();ver.push_back({p,n,c,u,v});return i;
    }
    void tri(uint a,uint b,uint c,Surface s){faces.push_back({a,b,c,s});}
    void quad(uint a,uint b,uint c,uint d,Surface s){tri(a,b,c,s);tri(a,c,d,s);}
    void tri(V a,V b,V c,M m){
        V n=norm(cross(b-a,c-a));uint i=at();
        add(a,n,m.c);add(b,n,m.c,1,0);add(c,n,m.c,.5f,1);
        tri(i,i+1,i+2,m.s);
    }
    void quad(V a,V b,V c,V d,M m){
        V n=norm(cross(c-a,d-b));uint i=at();
        add(a,n,m.c);add(b,n,m.c,1,0);add(c,n,m.c,1,1);add(d,n,m.c,0,1);
        quad(i,i+1,i+2,i+3,m.s);
    }
    void panel(V p,V a,V b,M m){quad(p-a-b,p+a-b,p+a+b,p-a+b,m);}
    void block(V p,V a,V b,V c,M m){
        panel(p+c,a,b,m);panel(p-c,a,-b,m);
        panel(p+a,b,c,m);panel(p-a,b,-c,m);
        panel(p+b,c,a,m);panel(p-b,c,-a,m);
    }
    // Boxes use full dimensions. Balls and elliptical profiles use radii.
    void box(V p,V size,M m,Basis f={}){
        block(p,f.x*(size.x*.5f),f.y*(size.y*.5f),f.z*(size.z*.5f),m);
    }
    void bar(V a,V b,float w,float d,M m,V right=X){
        Basis f=upframe(b-a,right);box((a+b)*.5f,{w,len(b-a),d},m,f);
    }
    template<class Fn> void patch(int nu,int nv,M mat,Fn fn,bool closed=false,bool flat=false){
        uint start=at(); int stride=nu+1;
        for(int j=0;j<=nv;j++)for(int i=0;i<=nu;i++){
            float u=float(i)/nu,v=float(j)/nv;
            V col=mat.c;
            V p=fn(u,v,col);
            add(p,O,col,u,v);
        }
        if(!flat)for(int j=0;j<=nv;j++)for(int i=0;i<=nu;i++){
            int k=start+j*stride+i;
            V tx=ver[k+(i<nu?1:closed?1-nu:0)].p-ver[k-(i>0?1:closed?1-nu:0)].p;
            V ty=ver[k+(j<nv?stride:0)].p-ver[k-(j>0?stride:0)].p;
            ver[k].n=norm(cross(tx,ty));
        }
        for(int j=0;j<nv;j++)for(int i=0;i<nu;i++){
            uint k=start+j*stride+i;
            quad(k,k+1,k+stride+1,k+stride,mat.s);
        }
    }
    void ball(V p,V radius,M m,Basis basis={},int N=16,int H=0){
        if(!H) H=max(4,N/2);
        V inv=W/vmax(radius,V(1e-6f));
        uint k=at();
        for(int j=0;j<=H;j++){
            float v=float(j)/H,b=(v-.5f)*pi,cb=cosf(b),sb=sinf(b);
            for(int i=0;i<=N;i++){
                float u=float(i)/N;
                V d=polar(tau*u,cb)+Y*sb;
                add(p+basis*(d*radius),basis*norm(d*inv),m.c,u,v);
                if(j&&i)quad(k-N-2,k-N-1,k,k-1,m.s);
                k++;
            }
        }
    }
    void orb(V p,float r,M m,int n=12){ball(p,V(r),m,{},n);}
    void spindle(V a,V b,float w,float d,M m,V right=X,int N=16){
        ball((a+b)*.5f,{w,len(b-a)*.5f,d},m,upframe(b-a,right),N);
    }
    void cone(V a,V b,float r0,float r1,M m,int N=12,bool cap=true){
        V p=b-a;
        if(len2(p)<1e-14f)return;
        V y=norm(p),x=perp(y),z=cross(y,x),grad=y*((r0-r1)/len(p));
        uint k=at();
        for(int i=0;i<=N;i++){
            float u=float(i)/N;
            V r=x*cosf(tau*u)+z*sinf(tau*u),n=norm(r+grad);
            add(a+r*r0,n,m.c,u,0); add(b+r*r1,n,m.c,u,1);
            if(i)quad(k-2,k,k+1,k-1,m.s);
            k+=2;
        }
        if(cap)for(int end=0;end<2;end++){
            if((end?r1:r0)<.00001f)continue;
            uint s=at(),prev=k-2*N-2+end;
            for(int i=0;i<N;i++){
                add(ver[prev+2*i].p,end?y:-y,m.c);
                if(i>1)tri(s,s+i-1,s+i,m.s);
            }
        }
    }
    void rod(V a,V b,float r,M m,int sides=10,bool caps=true){cone(a,b,r,r,m,sides,caps);}
    template<class Fn> void tube(int steps,int sides,M mat,Fn fn,V right=X){
        // Parallel transport the two axes to minimise twist.
        uint k=at();V prev=O;
        for(int j=0;j<=steps;j++){
            float u=float(j)/steps;
            float r=1,rn=1;V col=mat.c,tmp=mat.c;
            V p=fn(u,r,col);
            V next=j<steps?fn(float(j+1)/steps,rn,tmp):2*p-prev;
            if(!j)prev=2*p-next;
            V t=unit(next-prev);
            V left=unit(reject(right,t),perp(t)),side=cross(t,left);
            right=left;
            prev=p;
            for(int i=0;i<=sides;i++){
                float v=float(i)/sides;
                V n=left*cosf(tau*v)+side*sinf(tau*v);
                add(p+n*r,n,col,v,u);
                if(i&&j)quad(k-sides-2,k-sides-1,k,k-1,mat.s);
                k++;
            }
        }
    }
    void curve(V a,V b,V c,float r,M m,int n=10,int sides=6,float end=-1){
        if(end<0)end=r;
        tube(n,sides,m,[&](float t,float& R,V&){R=mix(r,end,t);return bez(a,b,c,t);});
    }
    void curve(V a,V b,V c,V d,float r,M m,int n=12,int sides=6,float end=-1){
        if(end<0)end=r;
        tube(n,sides,m,[&](float t,float& R,V&){R=mix(r,end,t);return bez(a,b,c,d,t);});
    }
    void ring(V p,V axis,float r,float width,M m,int N=24,int sides=6){
        Basis f=upframe(axis);
        tube(N,sides,m,[&](float u,float& w,V&){w=width;return p+f*polar(u*tau,r);},f.y);
    }
    struct Section {float y,x,z,dx=0,dz=0;};
    void lathe(Pose a,std::initializer_list<Section> list,M m,int n=20){
        patch(n,int(list.size())-1,m,[&](float u,float v,V&){
            auto h=list.begin()[int(v*(list.size()-1)+.5f)];
            return a(h.dx+h.x*cosf(u*tau),h.y,h.dz+h.z*sinf(u*tau));
        },true);
    }
};
