#line 1 "base.cl"
// Pelican Express  /  OpenCL C 1.2
// Metres in bike space. X runs with the coast, Y upwards, Z towards the camera.
#define PI 3.14159265359f
#define TAU 6.28318530718f
#define V(a,b,c) ((float3)(a,b,c))
#define Q(a,b) ((float2)(a,b))
#define X V(1,0,0)
#define Y V(0,1,0)
#define Z V(0,0,1)
#define O ((float3)(0.f))
#define C(hex) (V(((0x##hex)>>16)&255,((0x##hex)>>8)&255,(0x##hex)&255)/255.f)
#define sat(v) clamp((v),0.f,1.f)
#define sm(a,b,x) smoothstep((float)(a),(float)(b),(float)(x))
#define sq(a) ((a)*(a))
inline float bell(float x){return exp(-x*x);}
inline float2 norm2(float2 d){return d*rsqrt(max(1.e-15f,dot(d,d)));}
inline float3 unit(float3 d){return d*rsqrt(max(1.e-16f,dot(d,d)));}
inline float3 turn(float3 p,float3 axis,float a){return p*cos(a)+cross(axis,p)*sin(a)+axis*(dot(p,axis)*(1.f-cos(a)));}
inline float3 polar(float a){return V(cos(a),sin(a),0);}
inline float fract1(float x){return x-floor(x);}
inline float hash(uint x){
    x ^= x>>16; x*=0x7feb352du;x^=x>>15;x*=0x846ca68bu;x^=x>>16;
    return (float)(x&16777215u)*(1.f/16777216.f);
}
inline float3 hash3(uint i){return V(hash(3*i+777),hash(3*i+19),hash(3*i+145));}
inline float rand2(int2 cell){return hash((uint)cell.x*131713u+(uint)cell.y*682183u);}
inline float noise(float2 uv){
    int2 b=convert_int2(floor(uv));float2 f=uv-floor(uv); f=f*f*(3.f-2.f*f);
    return mix(mix(rand2(b),rand2(b+(int2)(1,0)),f.x),mix(rand2(b+(int2)(0,1)),rand2(b+(int2)(1,1)),f.x),f.y);
}
inline float fbm(float2 uv){
    return noise(uv)*.54f+noise(uv*2.09f)*.27f+noise(uv*4.37f)*.13f+noise(uv*9.82f)*.06f;
}
inline float3 curve(float3 a,float3 b,float3 c,float3 d,float t){
    float s=1.f-t;return a*(s*s*s)+b*(3*s*s*t)+c*(3*s*t*t)+d*(t*t*t);
}
inline float3 tangent(float3 a,float3 b,float3 c,float3 d,float t){
    float s=1.f-t;return unit((b-a)*(s*s)+(c-b)*(2*s*t)+(d-c)*(t*t));
}
inline float bez(float4 w,float t){
    float s=1.f-t;return dot(w,(float4)(s*s*s,3*s*s*t,3*s*t*t,t*t*t));
}
typedef struct {
    int4 counts,dims;
    float t,dist,pedal,spin;
    float thrust,alert,gust,spread,ruffle,pride,yaw,focal;
    float3 eye,right,up,aim;
    float3 sun,su,sv;
} Scene;
enum { OVOID=1,TUBE,HOOP,PLUME,MUZZLE,WEB };
enum { SPOKE=1,LACQUER,RUBBER,BRASS,STEEL,LEATHER,ENAMEL,
       DOWN,FEATHER,QUILL,POUCH,BILL,IRIS,SKIN,GLASS,LINEN };
// kind = shape, material, meridian count, axial count.
// idx = first vertex, first triangle, shape number, sub-exposure or 0.
typedef struct {
    float4 a,b,c,d,e,f,g,color;
    int4 kind,idx;
} Surface;
typedef struct {
    float4 p,v,l,n;
} Vertex;
typedef struct {global Surface *s;int ns,nv,nf;} Pen;
inline float3 viewPoint(Scene g,float3 p){
    float3 q=p-g.eye;
    float inv=1.f/dot(g.aim,q);
    return V(g.dims.x*.5f+g.focal*inv*dot(g.right,q),g.dims.y*.5f-g.focal*inv*dot(g.up,q),inv);
}
inline float3 lightPoint(Scene g,float3 p){
    p-=1.65f*Y;float scale=g.dims.z/5.6f;
    return V(g.dims.z*.5f+scale*dot(g.su,p),g.dims.z*.5f+scale*dot(g.sv,p),6.f+dot(g.sun,p));
}
inline float3 rayAt(Scene g,float2 xy){
    float2 a=(xy-.5f*convert_float2(g.dims.xy))/g.focal;
    return unit(g.aim+a.x*g.right-a.y*g.up);
}
inline void plot(Pen *p, Surface s,int k,int mat,float3 paint,int w,int h){
    s.kind=(int4)(k,mat,w,h);s.color.xyz=paint;
    s.idx=(int4)(p->nv,p->nf,p->ns,0);
    if(p->ns<6144)p->s[p->ns]=s;
    p->ns++;p->nv+=(w+1)*(h+1);p->nf+=w*h*2;
}
inline void oval(Pen *p,int m,float3 rgb,float3 center,float3 u,float3 v,float3 w,float power,float taper,int tiles){
    Surface s={0};
    s.a.xyz=center;s.b.xyz=u;s.c.xyz=v;s.d.xyz=w;
    s.e.xy=Q(power,taper);plot(p,s,OVOID,m,rgb,tiles,tiles*2/3);
}
inline void ell(Pen *p,int m,float3 rgb,float3 center,float3 rad,int tiles){
    oval(p,m,rgb,center,X*rad.x,Y*rad.y,Z*rad.z,1,0,tiles);
}
inline void gem(Pen *p,int m,float3 rgb,float3 center,float rad,int tiles){
    ell(p,m,rgb,center,(float3)rad,tiles);
}
inline void path(Pen *p,int m,float3 rgb,float3 a,float3 b,float3 c,float3 d,float3 ref,float4 width,float4 depth,int w,int h){
    Surface s={0};s.a.xyz=a;s.b.xyz=b;s.c.xyz=c;s.d.xyz=d;s.e.xyz=ref;s.f=width;s.g=depth;
    plot(p,s,TUBE,m,rgb,w,h);
}
inline void tube(Pen *p,int m,float3 rgb,float3 a,float3 b,float3 c,float3 d,float r,int w,int h){
    float3 ref=fabs(unit(d-a).z)<.84f?Z:Y; 
    path(p,m,rgb,a,b,c,d,ref,(float4)r,(float4)r,w,h);
}
inline void bar(Pen *p,int m,float3 rgb,float3 a,float3 b,float r,int w){
    tube(p,m,rgb,a,mix(a,b,.333333f),mix(a,b,.666667f),b,r,w,1);
}
inline void loop(Pen *p,int m,float3 rgb,float3 center,float3 u,float3 v,float r,float thick,float broad,float start,float end,int w,int h){
    Surface s={0};s.a.xyz=center;s.b.xyz=u*r;s.c.xyz=v*r;s.d.xyz=unit(cross(u,v));
    s.e=(float4)(thick,broad,start,end);
    plot(p,s,HOOP,m,rgb,w,h);
}
inline void ring(Pen *p,int m,float3 rgb,float3 center,float r,float thick,int w,int h){
    loop(p,m,rgb,center,X,Y,r,thick,thick,0,TAU,w,h);
}
inline void plume(Pen *p,int m,float3 rgb,float3 a,float3 b,float3 c,float3 d,float3 outer,float width,float thick,float tip,float twist,int w,int h){
    Surface s={0};s.a.xyz=a;s.b.xyz=b;s.c.xyz=c;s.d.xyz=d;s.e.xyz=outer;s.f=(float4)(width,thick,tip,twist);
    plot(p,s,PLUME,m,rgb,w,h);
}
