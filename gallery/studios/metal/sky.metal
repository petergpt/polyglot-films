// The observation deck. Shared optics and a repeatable random medium.
#include <metal_stdlib>
using namespace metal;
constant float PI=3.14159265358979f;
constant float TAU=6.28318530717959f;
constant float BIG=1e8f;
struct Time { uint w,h,frame,total; float phase,dt,pixelScale,jitter; };
typedef texture3d<float,access::sample> Lattice;
typedef texture2d<float,access::sample> Table;
typedef texture2d<float,access::write> Output;
constant sampler linearRepeat(coord::normalized, address::repeat, filter::linear);
constant sampler linearClamp(coord::normalized, address::clamp_to_edge, filter::linear);
constant sampler longLat(coord::normalized,s_address::repeat,t_address::clamp_to_edge,filter::linear);
#define SHOT kernel void camera(constant Time& u [[buffer(0)]], Lattice tex [[texture(0)]], Table lut [[texture(1)]], Output hdr [[texture(2)]], uint2 xy [[thread_position_in_grid]])
#define TABLE_INIT kernel void prime(Lattice tex [[texture(0)]], Output m [[texture(1)]], uint2 xy [[thread_position_in_grid]])
#define TABLE_FRAME kernel void steps(constant Time& u [[buffer(0)]], Lattice tex [[texture(0)]], Output m [[texture(1)]], uint2 xy [[thread_position_in_grid]])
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
// Rotate the sky to keep the long, powdered band of the galaxy far from the lens axis.
inline float3 stars(float3 v,float px){
    float3 d=rotZ(rotX(v,.291f),.418f);
    float2 p=float2(atan2(d.x,-d.z),asin(clamp(d.y,-1.f,1.f)));
    return speckle(p,39.f,px,71u,4.8f)+speckle(p,91.f,px,139u,1.3f)+speckle(p,185.f,px,1277u,.42f);
}
inline float3 galaxy(Lattice t,float3 d){
    float3 p=rotZ(rotX(d,.153f),.553f);
    float3 warp=.08f*vectorF(t,p*9.f,3);
    float lum=gauss(4.4f*(p.y+warp.x));
    float field=fbm(t,p*6.f+warp,6,.68f);
    float dust=abs(fbm(t,p*14.f+warp*16.f,5,.62f));
    float f=lum*exp(field*.97f)*(.7f+.5f*signedN(t,p*260.f))*exp(-dust*.74f);
    return f*mix(float3(.042f,.052f,.085f),float3(.079f,.048f,.026f),ramp(.13f,.0f,abs(p.y+warp.x)));
}
inline float3 backdrop(Lattice t,float3 d,float px){
    return float3(.0015f,.0024f,.0055f)+galaxy(t,d)*.21f+stars(d,px);
}
inline float3 starGlow(float2 p,float radius,float3 col){
    float2 a=p/radius;float d=length(a);
    return col*(1.5f/(.02f+d*d)+.6f*exp(-d*.84f)+.33f*exp(-abs(a.y)*18.f-d*.12f));
}
// Impact scars carved into a unit sphere. Tangent normals derived analytically from
// the crater profile, with the centers attached to the spinning body in 3D.
inline float4 scars(float3 p,float freq,uint key){
    float3 u=p*freq, q=floor(u), f=fract(u);
    float3 grad=0;float pale=0.f;
    for(int x=-1;x<=1;x++)for(int y=-1;y<=1;y++)for(int z=-1;z<=1;z++){
        float3 cell=float3(x,y,z);
        float4 h=rand4(seed3(int3(q+cell))^key);
        float r=.15f+.36f*sq(h.w);
        float3 v=f-cell-h.xyz;
        float d2=dot(v,v);
        if(d2>sq(r*1.35f))continue;
        float3 tangent=v-p*dot(v,p);float l=length(tangent),s=l/r;
        float mask=bell(dot(v,p),0.f,r*.55f);
        // Ejecta, a bright raised rim, concave floor, central impact peak.
        float slope=.92f*s*ramp(1.f,.8f,s)+.44f*bell(s,.89f,.075f)-.58f*bell(s,1.055f,.13f)-.39f*bell(s,.16f,.12f);
        grad+=mask*tangent*slope/max(.001f,l);
        pale+=mask*(.62f*bell(s,1.f,.15f)-.25f*ramp(1.f,.73f,s));
    }
    return float4(grad,pale);
}
inline float3 lunar(Lattice t,float3 n,float3 view,float3 key,float3 fill,float3 bounce){
    float4 pits=scars(n,3.4f,761u)+.84f*scars(n,8.5f,913u)+.59f*scars(n,21.f,50u)+.32f*scars(n,56.f,923344u);
    float h=fbm(t,n*4.27f,6,.61f);
    float3 bump=vectorF(t,n*33.f+2.f,4,.84f);
    float3 g=normalize(n-pits.xyz+.094f*bump);
    float albedo=(.39f+.72f*ramp(-.61f,.35f,h)+pits.w)*(.83f+.17f*fbm(t,n*71.f,4,.79f));
    float3 rock=mix(float3(.48f,.42f,.37f), float3(.92f,.9f,.88f),ramp(-.5f,.1f,h));
    float keyCos=max(0.f,dot(g,key))*ramp(-.11f,.24f,dot(n,key));
    float fillCos=max(0.f,dot(g,fill));
    float phase=1.f/(.45f+.76f*max(0.f,dot(g,view)+keyCos));
    return max(0.f,albedo)*rock*(keyCos*phase*float3(1.f,.88f,.69f)+bounce*fillCos+.006f);
}
