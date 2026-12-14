// Shared OpenCL drawing and sampling operations. Screen coordinates are measured in picture heights.
#define STAGE(NAME) kernel void NAME(global uchar* rgb, global float4* A, global float4* B, global float4* scratch, int W, int H, float t)
#define PIXEL int x=get_global_id(0), y=get_global_id(1), idx=y*W+x; float2 uv=V2(x+.5f,y+.5f); float2 p=(uv-.5f*V2(W,H))/(float)H
#define V2(...) ((float2)(__VA_ARGS__))
#define V3(...) ((float3)(__VA_ARGS__))
#define V4(...) ((float4)(__VA_ARGS__))
#define PI 3.14159265359f
#define TAU 6.28318530718f
#define sat(a) clamp((a),0.f,1.f)
float fpart(float a){return a-floor(a);}
float2 fpart2(float2 a){return a-floor(a);}
float ss(float a,float b,float u){float z=sat((u-a)/(b-a)); return z*z*(3.f-2.f*z);}
float sq(float x){return x*x;}
float norm2(float2 p){return dot(p,p);}
float2 rot(float2 p,float a){float c=cos(a), s=sin(a);return V2(c*p.x-s*p.y,s*p.x+c*p.y);}
float2 perp(float2 p){return V2(-p.y,p.x);}
float gaussian(float x){return exp(-x*x);}
float smin(float a,float b,float k){float h=sat(.5f+.5f*(b-a)/k);return mix(b,a,h)-k*h*(1.f-h);}
float smax(float a,float b,float k){return -smin(-a,-b,k);}
uint bits(uint n){n^=n>>16;n*=0x7feb352du;n^=n>>15;n*=0x846ca68bu; return n^(n>>16);}
float hash(uint n){return (float)(bits(n)>>8)*(1.f/16777216.f);}
float rand2(int x,int y){return hash(0xb5297a4du*(uint)x+0x68e31da4u*(uint)y);}
float noise(float2 p){
    int i=(int)floor(p.x),j=(int)floor(p.y); float2 a=fpart2(p);a=a*a*(3.f-2.f*a);
    return mix(mix(rand2(i,j),rand2(i+1,j),a.x),mix(rand2(i,j+1),rand2(i+1,j+1),a.x),a.y);
}
float fbm(float2 p){
    float f=.53f*noise(p);p=V2(1.76f*p.x-1.13f*p.y,1.13f*p.x+1.76f*p.y)+11.f;
    f+=.27f*noise(p);p=V2(1.76f*p.x-1.13f*p.y,1.13f*p.x+1.76f*p.y)+11.f;
    f+=.13f*noise(p); return f+.07f*noise(p*2.06f+15.f);
}
float seg(float2 p,float2 a,float2 b){float2 d=b-a;return length(p-a-d*sat(dot(p-a,d)/fmax(1.e-12f,dot(d,d))));}
float box(float2 p,float2 size){float2 d=fabs(p)-size;return length(fmax(d,0.f))+fmin(fmax(d.x,d.y),0.f);}
int indexAt(int x,int y,int W,int H){return clamp(y,0,H-1)*W+clamp(x,0,W-1);}
float4 sampleAt(global float4* tex,float2 uv,int W,int H){
    float2 a=uv-.5f;int i=(int)floor(a.x),j=(int)floor(a.y);float2 k=fpart2(a);
    return mix(mix(tex[indexAt(i,j,W,H)],tex[indexAt(i+1,j,W,H)],k.x),mix(tex[indexAt(i,j+1,W,H)],tex[indexAt(i+1,j+1,W,H)],k.x),k.y);
}
void finishPixel(global uchar* rgb,int idx,float3 color){
    float dither=hash((uint)idx)-.5f;
    vstore3(convert_uchar3_sat_rte(sat(color)*255.f+dither),idx,rgb);
}
