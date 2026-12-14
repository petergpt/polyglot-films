#include <metal_stdlib>
using namespace metal;
struct Shot {int w,h,frame,total; float t;};
#define ARGS constant Shot& s [[buffer(0)]], device uchar *rgb [[buffer(1)]], device float4 *A [[buffer(2)]], device float4 *B [[buffer(3)]], device float4 *D [[buffer(4)]], uint2 ij [[thread_position_in_grid]]
#define PI 3.14159265359f
#define TAU 6.28318530718f
#define E(a,b,x) smoothstep(0.f,1.f,((x)-(a))/((b)-(a)))
#define SQ(x) ((x)*(x))
inline float2 rot(float2 p,float a){float c=cos(a),z=sin(a);return float2(c*p.x-z*p.y,z*p.x+c*p.y);}
inline float2 perp(float2 p){return float2(-p.y,p.x);}
inline float sq(float2 p){return dot(p,p);}
inline float sq(float3 p){return dot(p,p);}
inline float gauss(float d){return exp(-d*d);}
inline float h1(float p){float x=fract(p*.1031f); x*=x+33.33f; return fract(x*(x+x));}
inline float hash(float2 p){
    float3 q=fract(float3(p.x,p.y,p.x)*float3(.1031f,.1030f,.0973f));
    q+=dot(q,q.yzx+33.33f); return fract((q.x+q.y)*q.z);
}
inline float2 hash2(float2 p){
    float3 q=fract(float3(p.x,p.y,p.x)*float3(.1031f,.1030f,.0973f));
    q+=dot(q,q.yzx+33.33f); return fract((q.xx+q.yz)*q.zy);
}
inline float noise(float2 p){
    float2 i=floor(p),f=fract(p);f=f*f*(3-2*f);
    return mix(mix(hash(i),hash(i+float2(1,0)),f.x),mix(hash(i+float2(0,1)),hash(i+1.f),f.x),f.y);
}
inline float fb(float2 p){
    float z=0.f,a=.53f;
    for(int i=0;i<4;i++){z+=a*noise(p);p=rot(p,.72f)*2.08f+2.36f;a*=.5f;}
    return z;
}
inline float seg(float2 p,float2 a,float2 b){float2 v=b-a; return length(p-a-v*saturate(dot(p-a,v)/max(dot(v,v),1e-10f)));}
inline float smoothMin(float a,float b,float k){float z=max(k-abs(a-b),0.f);return min(a,b)-z*z*.25f/k;}
inline float rect(float2 p,float2 h){float2 q=abs(p)-h;return length(max(q,0.f))+min(0.f,max(q.x,q.y));}
inline float2 pos(uint2 ij, constant Shot& s){return (float2(ij)+.5f-.5f*float2(s.w,s.h))/float(s.h);}
inline float4 readAt(device float4 *a,float2 p,constant Shot& s){
    p=clamp(p,float2(0.f),max(float2(0.f),float2(s.w,s.h)-1.001f));
    int i=int(p.y)*s.w+int(p.x),x=min(s.w-1,1),y=s.h>1?s.w:0;
    float2 t=fract(p);return mix(mix(a[i],a[i+x],t.x),mix(a[i+y],a[i+y+x],t.x),t.y);
}
inline void writeRGB(device uchar *rgb,uint i,float3 c){uchar3 b=uchar3(saturate(c)*255.f+.5f);rgb[3*i]=b.r;rgb[3*i+1]=b.g;rgb[3*i+2]=b.b;}
