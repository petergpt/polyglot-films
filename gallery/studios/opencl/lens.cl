// Polyglot food studio | OpenCL C 1.2
// A film-plane unit is half the frame height. All radiance is linear.
typedef float2 v2;
typedef float3 v3;
typedef float4 v4;
#define V(x,y) ((v2)(x,y))
#define C(x,y,z) ((v3)(x,y,z))
#define W(x,y,z,w) ((v4)(x,y,z,w))
#define PI 3.141592654f
#define TAU 6.283185307f
#define sat(x) clamp((x),0.f,1.f)
#define blur(a,b,x) smoothstep((float)(a),(float)(b),(float)(x))
#define inv(a,b,x) (1.f-blur((a),(b),(x)))
#define L(a,b) dot((a),(b))
#define refl(a,n) ((a)-2.f*dot((a),(n))*(n))
#define sq(x) ((x)*(x))
inline float frac(float x){return x-floor(x);}
inline float modf1(float x,float p){return x-p*floor(x/p);}
inline v2 f2(v2 x){return x-floor(x);}
inline v3 f3(v3 x){return x-floor(x);}
inline float fifth(float x){return x*x*x*x*x;}
inline float pow4(float x){return x*x*x*x;}
inline float cub(float x){return x*x*x;}
inline float expo(float x){return native_exp(-x*x);}
inline float length2(v2 p){return dot(p,p);}
inline float length3(v3 p){return dot(p,p);}
inline float vmax(v3 p){return fmax(p.x,fmax(p.y,p.z));}
inline float vmin(v3 p){return fmin(p.x,fmin(p.y,p.z));}
inline v2 dir(float a){return V(native_cos(a),native_sin(a));}
inline v2 rot(v2 p,float a){v2 d=dir(a); return V(p.x*d.x-p.y*d.y,p.x*d.y+p.y*d.x);}
inline v3 rx(v3 p,float a){p.yz=rot(p.yz,a);return p;}
inline v3 ry(v3 p,float a){p.zx=rot(p.zx,a);return p;}
inline v3 rz(v3 p,float a){p.xy=rot(p.xy,a);return p;}
inline float sm(float a,float b,float k){float h=sat(.5f+.5f*(b-a)/k);return mix(b,a,h)-k*h*(1.f-h);}
inline float sx(float a,float b,float k){return -sm(-a,-b,k);}
inline float sdfBox(v3 p,v3 h){v3 d=fabs(p)-h;return fmin(vmax(d),0.f)+length(fmax(d,0.f));}
inline float sdBox2(v2 p,v2 h){v2 d=fabs(p)-h;return fmin(fmax(d.x,d.y),0.f)+length(fmax(d,0.f));}
inline float sdSeg(v3 p,v3 a,v3 b){v3 ab=b-a;return length(p-a-sat(dot(p-a,ab)/dot(ab,ab))*ab);}
inline float sdSeg2(v2 p,v2 a,v2 b){v2 ab=b-a;return length(p-a-sat(dot(p-a,ab)/dot(ab,ab))*ab);}
inline v2 sphere(v3 p,v3 d,float r){
    float u=-dot(p,d),disc=u*u-dot(p,p)+r*r;
    if(disc<0.f)return V(1e5f,-1.f);
    return u+sqrt(disc)*V(-1.f,1.f);
}
inline v3 refr(v3 d,v3 n,float ior){
    float k=-dot(d,n),h=1.f-ior*ior*(1.f-k*k);
    return h<=0.f ? refl(d,n) : ior*d+(k*ior-sqrt(h))*n;
}
inline float fres(float ndv,float f0){return mix(f0,1.f,fifth(sat(1.f-ndv)));}
inline float phong(v3 r,v3 l,float sharp){return native_powr(fmax(0.000001f,dot(r,l)),sharp);}
inline v3 camera(v3 o,v3 look,v2 uv,float focal){
    v3 f=normalize(look-o),u=normalize(cross(f,C(0,1,0))),v=cross(u,f);
    return normalize(f*focal+u*uv.x+v*uv.y);
}
// Integer scramble avoids precision loss on fine geometry and repeated jets.
inline uint scramble(uint a){
    a^=a>>16; a*=0x7feb352du; a^=a>>15; a*=0x846ca68bu; a^=a>>16;
    return a;
}
inline float unit(uint a){return convert_float(a >> 8) * 5.96046447754e-8f;}
inline float h1(int i){return unit(scramble(as_uint(i)));}
inline float h2(v2 q){
    int2 i=convert_int2_rtn(q);
    return unit(scramble(as_uint(i.x)*0x8da6b343u ^ as_uint(i.y)*0xd8163841u));
}
inline float h3(v3 q){
    int3 i=convert_int3_rtn(q);
    return unit(scramble(as_uint(i.x)*0x8da6b343u ^ as_uint(i.y)*0xd8163841u ^ as_uint(i.z)*0xcb1ab31fu));
}
inline v2 h22(v2 q){
    int2 i=convert_int2_rtn(q); uint a=as_uint(i.x)*0x8da6b343u ^ as_uint(i.y)*0xd8163841u;
    return V(unit(scramble(a)),unit(scramble(a+19937u)));
}
inline v3 h13(int a){return C(h1(a*3+1),h1(a*3+2),h1(a*3+3));}
inline float n2(v2 q){
    v2 i=floor(q),f=f2(q); f=f*f*(3.f-2.f*f);
    return mix(mix(h2(i),h2(i+V(1,0)),f.x),mix(h2(i+V(0,1)),h2(i+1.f),f.x),f.y);
}
inline float n3(v3 p){
    v3 i=floor(p),f=f3(p);f=f*f*(3.f-2.f*f);
    return mix(mix(mix(h3(i),h3(i+C(1,0,0)),f.x),mix(h3(i+C(0,1,0)),h3(i+C(1,1,0)),f.x),f.y),
               mix(mix(h3(i+C(0,0,1)),h3(i+C(1,0,1)),f.x),mix(h3(i+C(0,1,1)),h3(i+1.f),f.x),f.y),f.z);
}
inline float fb(v2 p){float v=0.f,k=.55f;for(int i=0;i<5;i++){v+=k*n2(p);p=V(1.6f*p.x+1.27f*p.y,-1.27f*p.x+1.6f*p.y)+12.f;k*=.46f;}return v;}
inline float fb3(v3 p){float v=0.f,k=.56f;for(int i=0;i<4;i++){v+=k*n3(p);p=p.zxy*2.12f+3.71f;k*=.45f;}return v;}
// Fast nearest two cells with site jitter. xy = center offset, z = identity, w = distance to border.
inline v4 cells(v2 p,float jitter){
    v2 g=floor(p),f=p-g,z=0.f;
    float a=10.f,b=10.f,seed=0.f;
    for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){
        v2 off=V(i,j),site=h22(g+off),d=f-off-.5f-(site-.5f)*jitter;
        float v=dot(d,d);
        if(v<a){ b=a;a=v;z=d;seed=site.x; }else b=fmin(b,v);
    }
    return W(z.x,z.y,seed,sqrt(b)-sqrt(a));
}
// Area lights approximated in reflected directions. Width and height in tangent space.
inline float panel(v3 r,v3 axis,float w,float h,float edge){
    float facing=dot(r,axis);
    v3 u=normalize(cross(axis,C(0,1,0))),v=cross(u,axis);
    return blur(0.f,.15f,facing)*inv(-edge,edge,sdBox2(V(dot(r,u),dot(r,v))/fmax(facing,.001f),V(w,h)));
}
inline v3 boxes(v3 r,float soft){
    return C(1,.96f,.9f)*(5.f*panel(r,normalize(C(-.76f,.45f,.44f)),.44f,.73f,soft)
            +6.f*panel(r,normalize(C(.82f,.4f,-.44f)),.1f,.85f,soft))
            +C(.72f,.88f,1.f)*(3.8f*panel(r,normalize(C(.49f,.85f,.27f)),.84f,.12f,soft)
            +2.8f*panel(r,normalize(C(-.88f,-.16f,-.52f)),.065f,.73f,soft))
            +C(1.f,.9f,.75f)*(.18f+1.1f*sat(.6f+r.y)*sat(.6f+r.y));
}
inline float bokeh(v2 uv,float radius,float edge){
    float d=length(uv)-radius;
    return inv(-edge,edge,d)*(.78f+.27f*expo((d+edge*1.2f)/(edge+radius*.12f)));
}
