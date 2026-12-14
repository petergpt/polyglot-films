// The observation deck. Shared optics and a repeatable random medium.
#include <metal_stdlib>
using namespace metal;
constant float PI=3.14159265358979f;
constant float TAU=6.28318530717959f;
constant float BIG=1e8f;
struct Time { uint w,h,frame,total; float phase,dt,pixelScale,jitter; float4 path; };
typedef texture3d<float,access::sample> Lattice;
typedef texture2d<float,access::sample> Table;
typedef texture2d<float,access::write> Output;
constant sampler linearRepeat(coord::normalized, address::repeat, filter::linear);
constant sampler linearClamp(coord::normalized, address::clamp_to_edge, filter::linear);
constant sampler longLat(coord::normalized,s_address::repeat,t_address::clamp_to_edge,filter::linear);
#define SHOT kernel void camera(constant Time& u [[buffer(0)]], Lattice tex [[texture(0)]], Table height [[texture(1)]], Output hdr [[texture(2)]], uint2 xy [[thread_position_in_grid]])
inline float sq(float x){return x*x;}
inline float sum2(float2 p){return dot(p,p);}
inline float sum2(float3 p){return dot(p,p);}
inline float ramp(float a,float b,float t){float q=saturate((t-a)/(b-a));return q*q*(3.f-2.f*q);}
inline float gauss(float x){return exp(-x*x);}
inline float bell(float x,float center,float radius){return gauss((x-center)/radius);}
inline float fall(float x,float k){return exp(-abs(x)*k);}
inline float max3(float3 v){return max(v.x,max(v.y,v.z));}
inline float lum(float3 v){return dot(v,float3(.2126f,.7152f,.0722f));}
inline float2 turn(float2 p,float phi){float c=cos(phi),s=sin(phi);return float2(c*p.x-s*p.y,s*p.x+c*p.y);}
inline float3 rotX(float3 p,float a){p.yz=turn(p.yz,a);return p;}
inline float3 rotY(float3 p,float a){p.zx=turn(p.zx,a);return p;}
inline float3 rotZ(float3 p,float a){p.xy=turn(p.xy,a);return p;}
inline float3 axisRot(float3 p,float3 ax,float a){return p*cos(a)+cross(ax,p)*sin(a)+ax*dot(ax,p)*(1.f-cos(a));}
inline float2 film(float2 p,constant Time& u){return (p+.5f-.5f*float2(u.w,u.h))*float2(u.pixelScale,-u.pixelScale);}
inline float2 film(uint2 p,constant Time& u){return film(float2(p),u);}
inline float2 frameUV(uint2 p,constant Time& u){return (float2(p)+.5f)/float2(u.w,u.h);}
inline float3 lookAt(float3 eye,float3 target,float2 f,float lens,float roll){
    float3 w=normalize(target-eye),r=normalize(cross(w,float3(0,1,0))),v=cross(r,w);
    float2 q=turn(f,roll);
    return normalize(lens*w+q.x*r+q.y*v);
}
// Intersections return +BIG/-BIG on a miss. Use exit > 0 to test.
inline float2 sphere(float3 p,float3 d,float r){
    float c=dot(p,d), h=c*c-dot(p,p)+r*r;
    return h<0.f?float2(BIG,-BIG):-c+float2(-1,1)*sqrt(max(0.f,h));
}
inline float2 slab(float3 p,float3 d,float3 b){
    float3 a=-p/d,k=b/abs(d);
    return float2(max3(a-k),-max3(-a-k));
}
inline float segment2(float2 p,float2 a,float2 b){
    float2 v=b-a;return length(p-a-v*saturate(dot(p-a,v)/dot(v,v)));
}
inline uint hashU(uint x){
    x^=x>>16;x*=0x7feb352du;x^=x>>15;x*=0x846ca68bu;x^=x>>16;return x;
}
inline uint seed2(int2 p){return uint(p.x)*0x8da6b343u+uint(p.y)*0xd8163841u;}
inline uint seed3(int3 p){return seed2(p.xy)+uint(p.z)*0xcb1ab31fu;}
inline float rand1(uint h){return float(hashU(h)>>8)*5.960464477539063e-8f;}
inline float3 rand3(uint h){return float3(rand1(h),rand1(h+0xcc42b173u),rand1(h+0x91ad37dfu));}
inline float4 rand4(uint h){return float4(rand3(h),rand1(h+0x013b87e9u));}
inline float dither(uint2 p){return fract(52.982f*fract(dot(float2(p),float2(.06711056f,.00583715f))));}
kernel void makeNoise(texture3d<float,access::write> out [[texture(0)]], uint3 p [[thread_position_in_grid]]){
    out.write(rand4(seed3(int3(p))),p);
}
inline float4 medium(Lattice t,float3 p){return t.sample(linearRepeat,(p+.5f)*(1.f/128.f));}
inline float noise(Lattice t,float3 p){return medium(t,p).x;}
inline float3 curl3(Lattice t,float3 p){return (medium(t,p).xyz-.5f)*2.f;}
inline float signedN(Lattice t,float3 p){return 2.f*noise(t,p)-1.f;}
inline float4 softN(Lattice t,float3 p){
    float3 u=fract(p);return medium(t,floor(p)+u*u*(3.f-2.f*u));
}
inline float smoothN(Lattice t,float3 p){return softN(t,p).x;}
// A fixed orthogonal basis decorrelates the lattice axes between octaves.
inline float3 spin(float3 p){
    return float3(-.8f*p.y-.6f*p.z,.8f*p.x+.36f*p.y-.48f*p.z,.6f*p.x-.48f*p.y+.64f*p.z);
}
inline float fbm(Lattice t,float3 p,int k,float decay=.51f){
    float v=0.f,a=1.f;
    for(int i=0;i<k;i++){v+=a*signedN(t,p);p=spin(p)*2.031f+27.17f;a*=decay;}
    return v;
}
inline float smoothF(Lattice t,float3 p,int k,float decay=.5f){
    float v=0.f,a=1.f;
    for(int i=0;i<k;i++){v+=a*(2.f*smoothN(t,p)-1.f);p=spin(p)*2.031f+27.17f;a*=decay;}
    return v;
}
inline float3 vectorF(Lattice t,float3 p,int k,float decay=.5f){
    float3 v=0.f;float a=1.f;
    for(int i=0;i<k;i++){v+=a*curl3(t,p);p=spin(p)*2.031f+27.17f;a*=decay;}
    return v;
}
inline float ridgeF(Lattice t,float3 p,int k,float decay=.51f){
    float v=0.f,a=1.f;
    for(int i=0;i<k;i++){v+=a*abs(signedN(t,p));p=spin(p)*2.031f+27.17f;a*=decay;}
    return v;
}
inline float oneNoise(Lattice t,float p){return signedN(t,float3(p,9.f,14.f));}
inline float3 starHue(float f){
    return mix(mix(float3(1.f,.55f,.29f),float3(1.f,.95f,.85f),ramp(.0f,.48f,f)),float3(.43f,.67f,1.f),ramp(.48f,1.f,f));
}
inline float3 speckle(float2 p,float n,float px,uint salt,float gain){
    float2 id=floor(p*n),f=fract(p*n)-.5f;
    float4 rv=rand4(seed2(int2(id))^salt);
    float2 q=(f-.71f*(rv.xy-.5f))/n;
    float bright=powr(rv.z,10.f), r2=dot(q,q),sz=.00024f+.00021f*bright;
    float sc=sz*sz+.31f*px*px;
    float disk=exp(-r2/sc)*min(1.f,sq(sz*1.9f)/sc);
    float gleam=0.f;
    if(n<50.f){
        float2 a=abs(q);
        gleam=(.065f*exp(-r2/.000004f)+.12f*exp(-min(a.x,a.y)*2600.f-(a.x+a.y)*535.f))*bright;
    }
    return starHue(rv.w)*gain*bright*(disk+gleam);
}
