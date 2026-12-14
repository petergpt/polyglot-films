// Depth: a small software rasteriser and participating-medium compositor for Lua.
// No pre-made meshes or image I/O. Geometry, cameras and materials come from the script.
#include <lua.h>
#include <lauxlib.h>
#include <lualib.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include <time.h>
#include <assert.h>

typedef float V __attribute__((ext_vector_type(3)));
typedef float Q __attribute__((ext_vector_type(4)));
#define v(x,y,z) ((V){x,y,z})
#define q(x,y,z,w) ((Q){x,y,z,w})
#define vec(k) v(k,k,k)
#define black vec(0.f)
#define one vec(1.f)
#define TAU 6.28318530718f
static inline float minf(float a,float b){return a<b?a:b;}
static inline float maxf(float a,float b){return a>b?a:b;}
static inline float clamp(float x){return maxf(0,minf(1,x));}
static inline float sq(float x){return x*x;}
static inline float pow4(float x){x*=x;return x*x;}
static inline float pow8(float x){x=pow4(x);return x*x;}
static inline float dot(V a,V b){V c=a*b;return c.x+c.y+c.z;}
static inline float peak(V a){return maxf(a.x,maxf(a.y,a.z));}
static inline V cross(V a,V b){return a.yzx*b.zxy-a.zxy*b.yzx;}
static inline V norm(V a){return a*(1.f/sqrtf(1e-14f+dot(a,a)));}
static inline float len(V a){return sqrtf(dot(a,a));}
#define mix(x,y,t) ((x)+((y)-(x))*(t))
static inline float blend(float a,float b,float t){return mix(a,b,t);}
static inline V lerp(V a,V b,float t){return mix(a,b,t);}
static inline uint32_t hash(uint32_t x){
    x ^= x>>16; x *= 0x7feb352d; x ^= x>>15; x *= 0x846ca68b; return x^(x>>16);
}
static inline float u01(uint32_t x){return (float)hash(x)*2.32830643654e-10f;}
static inline float smooth(float a){return a*a*(3.f-2.f*a);}
static inline float noise(float x,float y,float z){
    float x0=floorf(x), y0=floorf(y), z0=floorf(z);
    float u=smooth(x-x0),w=smooth(y-y0),k=smooth(z-z0);
    uint32_t n=(uint32_t)(int)x0+((uint32_t)(int)y0)*3571u+((uint32_t)(int)z0)*51787u;
    float a=blend(blend(u01(n),u01(n+1u),u),blend(u01(n+3571u),u01(n+3572u),u),w);
    n+=51787u; float b=blend(blend(u01(n),u01(n+1u),u),blend(u01(n+3571u),u01(n+3572u),u),w);
    return blend(a,b,k);
}
static float fbm(float x,float y,float z,int oct){
    float a=0,t=1,d=0;
    for(int i=0;i<oct;i++){
        a+=noise(x,y,z)*t;d+=t;t*=.52f;
        float xx=x*1.673f+y*1.135f,yy=y*1.673f-x*1.135f;
        x=xx+5.17f;y=yy-12.3f;z=z*2.03f+8.454f;
    }
    return a/d;
}
static void *grow(void *p,size_t count,size_t size){
    void *ptr=realloc(p,count*size);
    if(!ptr){fprintf(stderr,"allocation failed\n");exit(4);}return ptr;
}
#define append(arr,n,cap) ( (n)<(cap) ? &(arr)[(n)++] : ((cap)=(cap)*2+128,(arr)=grow(arr,cap,sizeof(*arr)), &(arr)[(n)++]) )
#define arg(k) ((float)lua_tonumber(L,k))
#define opt(k,d) ((float)luaL_optnumber(L,k,d))
static inline V argvec(lua_State *L,int k){return v(arg(k),arg(k+1),arg(k+2));}
static float value(lua_State *L,int index,const char *key,float d){
    lua_getfield(L,index,key);float t=lua_isnil(L,-1)?d:arg(-1);lua_pop(L,1);return t;
}
static float at(lua_State *L,int index,int k){
    lua_rawgeti(L,index,k);float t=arg(-1);lua_pop(L,1);return t;
}
static V vector(lua_State *L,int index,const char *key,V def){
    lua_getfield(L,index,key);V t=lua_isnil(L,-1)?def:v(at(L,-1,1),at(L,-1,2),at(L,-1,3));lua_pop(L,1);return t;
}
static int lnoise(lua_State *L){lua_pushnumber(L,fbm(arg(1),arg(2),arg(3),(int)opt(4,1)));return 1;}

typedef struct { V a,b,c,p; } M;
static const M ident={ {1,0,0},{0,1,0},{0,0,1},{0,0,0} };
static inline V apply(M m,V x){return m.a*x.x+m.b*x.y+m.c*x.z;}
static inline V move(M m,V x){return m.p+apply(m,x);}
static inline M cofactor(M m){return (M){cross(m.b,m.c),cross(m.c,m.a),cross(m.a,m.b),black};}
static M matrix(lua_State *L,int index){
    if(lua_isnoneornil(L,index))return ident;
    return (M){ v(at(L,index,1),at(L,index,5),at(L,index,9)),v(at(L,index,2),at(L,index,6),at(L,index,10)),
                v(at(L,index,3),at(L,index,7),at(L,index,11)),v(at(L,index,4),at(L,index,8),at(L,index,12)) };
}
typedef struct { V p,n; Q c; float u,t,e; } Vertex;
typedef struct {int w,h,nu,nv;Vertex *data;V centre;float rad;} Mesh;
typedef struct { int w,h; Q *pixels; } Texture;
typedef struct {
    float shine,spec,rim,back,emit,opacity,caustic,shadow,ambient,unlit,rough,frequency,bump,wrap,mirror,glass;
    int texture;
} Material;
typedef struct {Mesh *mesh; M transform; Material mat; V tint; float alpha,depth;} Instance;
typedef struct {V pos,colour;float range;} Light;
typedef struct {V p,c;float radius,alpha,depth,hard;int kind; } Sprite;
static Mesh *meshes;
static Material *mats;
static Texture *tex;
static int nm,cm,ns,cs,nt,ct,keepm,keeps,keept;
static Instance *batch;
static Sprite *points;
// Analytic subpixel coverage for fine, tapered fibres.
typedef struct { V start,end,c; float r0,r1,alpha; } Fibre;
static Fibre *fibres;
static int nf,cf;
static int ni,ci,np,cp;
static Light lights[8];
static int nlights;
static int W,H;
static V eye,look,right,up,sun,top,haze,key,fill,shaftTint,shineTint,absorb;
static float fov,f,invF,timeS,coefficient,caustic,causticScale,shaft,breaks,sky,focus,lens,exposure,vignette,bloom,contrast,scatter,grain;
static float sx,sy;
static int shadowSize;
static V shadowAt,lightX,lightY;
static float shadowScale;
static int debug;
static clock_t t0;

static int lmesh(lua_State *L){
    int nu=luaL_checkinteger(L,1),nv=luaL_checkinteger(L,2);
    if(nu<1||nv<1||nu>8192||nv>8192||nu*nv>2000000) return luaL_error(L,"invalid grid");
    luaL_checktype(L,3,LUA_TFUNCTION);
    int wrapU=lua_toboolean(L,4),wrapV=lua_toboolean(L,5);
    int w=nu+1,h=nv+1;
    Mesh *m=append(meshes,nm,cm);
    *m=(Mesh){w,h,nu,nv,grow(NULL,w*h,sizeof(Vertex)),black,0};
    Vertex *a=m->data;
    V lo=vec(1e10f),hi=vec(-1e10f);
    for(int j=0;j<h;j++)for(int i=0;i<w;i++){
        float u=(float)i/nu,t=(float)j/nv;
        lua_pushvalue(L,3);lua_pushnumber(L,u);lua_pushnumber(L,t);lua_pushinteger(L,i);lua_pushinteger(L,j);
        lua_call(L,4,10);
        V p=argvec(L,-10);
        Q c=lua_isnil(L,-7)?q(1,1,1,1):q(arg(-7),arg(-6),arg(-5),opt(-4,1));
        a[j*w+i]=(Vertex){p,black,c,opt(-3,u),opt(-2,t),arg(-1)};
        lua_pop(L,10);
        for(int k=0;k<3;k++){lo[k]=minf(lo[k],p[k]);hi[k]=maxf(hi[k],p[k]);}
    }
    m->centre=(lo+hi)*.5f;m->rad=len(hi-lo)*.5f;
    for(int j=0;j<h;j++)for(int i=0;i<w;i++){
        int l=i>0?i-1:wrapU?nu-1:0,r=i<nu?i+1:wrapU?1:nu;
        int b=j>0?j-1:wrapV?nv-1:0,t=j<nv?j+1:wrapV?1:nv;
        V dx=a[j*w+r].p-a[j*w+l].p,dy=a[t*w+i].p-a[b*w+i].p;
        if(dot(dx,dx)<1e-13f){int k=j<nv?j+1:j-1;dx=a[k*w+r].p-a[k*w+l].p;}
        if(dot(dy,dy)<1e-13f){int k=i<nu?i+1:i-1;dy=a[t*w+k].p-a[b*w+k].p;}
        a[j*w+i].n=norm(cross(dx,dy));
    }
    lua_pushinteger(L,nm);return 1;
}
static int ltexture(lua_State *L){
    int w=luaL_checkinteger(L,1),h=luaL_checkinteger(L,2);
    if(w<1||h<1||w>4096||h>4096)return luaL_error(L,"invalid texture");
    luaL_checktype(L,3,LUA_TFUNCTION);
    Texture *t=append(tex,nt,ct);
    *t=(Texture){w,h,grow(NULL,w*h,sizeof(Q))};
    for(int j=0;j<h;j++)for(int i=0;i<w;i++){
        lua_pushvalue(L,3);lua_pushnumber(L,(i+.5)/w);lua_pushnumber(L,(j+.5)/h);lua_call(L,2,4);
        t->pixels[j*w+i]=q(arg(-4),arg(-3),arg(-2),opt(-1,1));lua_pop(L,4);
    }
    lua_pushinteger(L,nt);return 1;
}
static int lmaterial(lua_State *L){
    luaL_checktype(L,1,LUA_TTABLE);
    Material *m=append(mats,ns,cs);
    *m=(Material){
        value(L,1,"shine",.5f),value(L,1,"spec",.17f),value(L,1,"rim",.08f),
        value(L,1,"back",.075f),value(L,1,"emit",0),value(L,1,"opacity",1),
        value(L,1,"caustic",1),value(L,1,"shadow",1),value(L,1,"ambient",1),
        value(L,1,"unlit",0),value(L,1,"rough",0),value(L,1,"frequency",5),
        value(L,1,"bump",0),value(L,1,"wrap",.16f),value(L,1,"mirror",0),value(L,1,"glass",0),
        (int)value(L,1,"texture",0)
    };
    if(m->texture<0||m->texture>nt)return luaL_error(L,"invalid texture number");
    lua_pushinteger(L,ns);return 1;
}
static int ldraw(lua_State *L){
    int i=luaL_checkinteger(L,1)-1,j=luaL_checkinteger(L,2)-1;
    if(i<0||i>=nm||j<0||j>=ns)return luaL_error(L,"invalid mesh or material");
    Mesh *m=&meshes[i];M t=matrix(L,3);
    V c=move(t,m->centre)-eye;
    float z=dot(c,look),radius=m->rad*sqrtf(maxf(dot(t.a,t.a),maxf(dot(t.b,t.b),dot(t.c,t.c))));
    if(z+radius<.055f)return 0;
    float frustum=(2*radius+z*invF*sx);
    int outside=fabsf(dot(c,right))>frustum||fabsf(dot(c,up))>2*radius+z*invF*sy;
    if(outside&&(!shadowSize||!mats[j].shadow))return 0;
    Instance *b=append(batch,ni,ci);
    // Store indices via offsets until all Lua geometry for this frame is allocated.
    *b=(Instance){(Mesh*)(uintptr_t)(i+1),t,mats[j],lua_isnoneornil(L,4)?one:argvec(L,4),opt(7,1),outside?-1e10f:z};
    return 0;
}
static int lsprite(lua_State *L){
    V p=argvec(L,1);float d=dot(p-eye,look);
    if(d<.08f)return 0;
    float r=arg(4);
    if(fabsf(dot(p-eye,right))>d*invF*sx+r||fabsf(dot(p-eye,up))>d*invF*sy+r)return 0;
    Sprite *s=append(points,np,cp);
    *s=(Sprite){p,argvec(L,5),r,opt(8,1),d,opt(10,1),(int)opt(9,0)};
    return 0;
}
static int lfibre(lua_State *L){
    Fibre *s=append(fibres,nf,cf);
    *s=(Fibre){argvec(L,1),argvec(L,4),argvec(L,9),arg(7),arg(8),opt(12,1)};
    return 0;
}
static int llight(lua_State *L){
    if(nlights>=8)return luaL_error(L,"8 omnidirectional lights at most");
    lights[nlights++]=(Light){argvec(L,1),argvec(L,5),arg(4)};return 0;
}
static int lkeep(lua_State *L){(void)L;keepm=nm;keeps=ns;keept=nt;return 0;}
static int lbegin(lua_State *L){
    luaL_checktype(L,1,LUA_TTABLE);
    for(int i=keepm;i<nm;i++)free(meshes[i].data);
    for(int i=keept;i<nt;i++)free(tex[i].pixels);
    nm=keepm;ns=keeps;nt=keept;
    ni=0;np=0;nf=0;nlights=0;
    t0=clock();
    eye=vector(L,1,"eye",black); look=norm(vector(L,1,"at",v(0,0,1))-eye);
    right=norm(cross(vector(L,1,"up",v(0,1,0)),look));up=cross(look,right);
    float a=value(L,1,"roll",0);
    V rotated=right*cosf(a)+up*sinf(a);up=up*cosf(a)-right*sinf(a);right=rotated;
    sun=norm(vector(L,1,"sun",v(.3f,.85f,.35f)));
    top=vector(L,1,"top",v(.15f,.91f,1.2f));haze=vector(L,1,"haze",v(.003f,.14f,.29f));
    key=vector(L,1,"key",v(.81f,1,1.25f));fill=vector(L,1,"fill",v(.14f,.27f,.35f));
    shaftTint=vector(L,1,"shaftTint",top);
    shineTint=vector(L,1,"glint",v(1.35f,1.4f,1.5f));
    absorb=vector(L,1,"absorb",v(2.8f,1.12f,.83f));
    fov=value(L,1,"fov",65);
    f=sx/tanf(fov*(TAU/720.f));invF=1.f/f;
    timeS=value(L,1,"time",0);coefficient=value(L,1,"density",.063f);
    caustic=value(L,1,"caustic",.65f);causticScale=1.f/value(L,1,"causticSize",4);
    shaft=value(L,1,"shafts",.55f);breaks=value(L,1,"breaks",0);sky=value(L,1,"sky",1);
    focus=value(L,1,"focus",6);lens=value(L,1,"lens",.006f)*W;
    exposure=value(L,1,"exposure",1);vignette=value(L,1,"vignette",.38f);
    bloom=value(L,1,"bloom",.26f);contrast=value(L,1,"contrast",1.03f);
    scatter=value(L,1,"scatter",.1f);grain=value(L,1,"grain",.85f);
    shadowSize=(int)value(L,1,"shadows",W>1000?1536:768);
    if(shadowSize<0||shadowSize>4096)return luaL_error(L,"invalid shadow map");
    shadowAt=vector(L,1,"shadowAt",eye+look*focus);
    shadowScale=shadowSize/value(L,1,"shadowWidth",16);
    lightX=norm(cross(sun,v(0,0,1)));lightY=norm(cross(lightX,sun));
    return 0;
}
// Periodic fields used for refracted light, surface shimmer and granular finishes.
#define FIELD_N 512
#define mask (FIELD_N-1)
#define cell(x,y) (((x)&mask)+(((y)&mask)*FIELD_N))
static V flow[FIELD_N*FIELD_N];
static float fine[FIELD_N*FIELD_N],ripple[FIELD_N*FIELD_N],aux[FIELD_N*FIELD_N];
static inline float field(const float *img,float x,float y){
    int i=(int)floorf(x),j=(int)floorf(y);
    float u=x-i,t=y-j;
    float a=img[cell(i,j)],b=img[cell(i+1,j)],c=img[cell(i,j+1)],d=img[cell(i+1,j+1)];
    return blend(blend(a,b,u),blend(c,d,u),t);
}
static inline V wave(float x,float y){
    int i=(int)floorf(x),j=(int)floorf(y);
    float u=x-i,t=y-j;
    return lerp(lerp(flow[cell(i,j)],flow[cell(i+1,j)],u),lerp(flow[cell(i,j+1)],flow[cell(i+1,j+1)],u),t);
}
static void initFields(void){
    // A sum of travelling modes. Store height and the two components of its gradient.
    for(int k=0;k<64;k++){
        int a=1+(int)(u01(1432+k)*(k/2+5)),b=1+(int)(u01(7421+k)*(k/3+4));
        b=(k&1)?b:-b;
        float normf=1.f/sqrtf(a*a+b*b);
        float phase=TAU*u01(k+1234);
        float weight=normf/(1+.18f*k);
        for(int j=0;j<FIELD_N;j++)for(int i=0;i<FIELD_N;i++){
            float x=TAU*(i*a+j*b)/FIELD_N+phase;
            V delta=v(a*cosf(x),b*cosf(x),5*sinf(x));
            flow[i+j*FIELD_N]+=weight*delta;
        }
    }
    for(int j=0;j<FIELD_N;j++)for(int i=0;i<FIELD_N;i++){
        float a=0;
        for(int k=0;k<6;k++){
            int s=32>>k;
            float x=(float)i/s,y=(float)j/s;
            int ix=(int)x,iy=(int)y;
            float u=smooth(x-ix),w=smooth(y-iy);
            #define rand2(p,t) (u01((uint32_t)(((p)*s)&mask)+((uint32_t)(((t)*s)&mask))*FIELD_N+k*7453)-.5f)
            a+=blend(blend(rand2(ix,iy),rand2(ix+1,iy),u),blend(rand2(ix,iy+1),rand2(ix+1,iy+1),u),w)/(1+k*.68f);
            #undef rand2
        }
        fine[i+j*FIELD_N]=a;
    }
}
static void makeRipple(void){
    memset(ripple,0,sizeof(ripple));
    if(caustic<.001f&&sky<.001f)return;
    float px=timeS*22.7f,py=timeS*12.4f;
    for(int j=0;j<FIELD_N;j++)for(int i=0;i<FIELD_N;i++){
        V a=wave(i+px,j-py);
        V b=wave(-j-py+123.f,i-px*.72f+57);
        V c=wave(j+px*.29f,i+py*.8f);
        V p=v(i,j,0)+a*5.81f+v(b.y,-b.x,0)*3.82f+v(c.y,c.x,0)*2.35f;
        int x=(int)floorf(p.x),y=(int)floorf(p.y);
        float u=p.x-x,w=p.y-y;
        ripple[cell(x,y)]+=(1-u)*(1-w);
        ripple[cell(x+1,y)]+=u*(1-w);
        ripple[cell(x,y+1)]+=(1-u)*w;
        ripple[cell(x+1,y+1)]+=u*w;
    }
    for(int j=0;j<FIELD_N;j++)for(int i=0;i<FIELD_N;i++)
        aux[cell(i,j)]=(ripple[cell(i-1,j)]+2*ripple[cell(i,j)]+ripple[cell(i+1,j)])*.25f;
    for(int j=0;j<FIELD_N;j++)for(int i=0;i<FIELD_N;i++)
        ripple[cell(i,j)]=(aux[cell(i,j-1)]+2*aux[cell(i,j)]+aux[cell(i,j+1)])*.25f;
}
static float *shadow;
static int capShadow;
static inline float shadowAmount(V p,float ndl){
    V a=p-shadowAt;
    float x=dot(a,lightX)*shadowScale+shadowSize*.5f-.5f,y=dot(a,lightY)*shadowScale+shadowSize*.5f-.5f;
    if(x<.1f||y<.1f||x>=shadowSize-1||y>=shadowSize-1)return 1;
    float bias=.94f/(shadowScale*maxf(.135f,ndl));
    float z=dot(a,sun)+bias;
    float fade=1.1f/bias;
    int i=(int)x,j=(int)y;
    float *s=shadow+i+j*shadowSize;
    float u=x-i,w=y-j;
    float occ=blend(blend(clamp((s[0]-z)*fade),clamp((s[1]-z)*fade),u),
                    blend(clamp((s[shadowSize]-z)*fade),clamp((s[shadowSize+1]-z)*fade),u),w);
    float edge=minf(minf(x,shadowSize-x),minf(y,shadowSize-y));
    return 1-.93f*occ*clamp(edge/(.12f*shadowSize));
}
#define FOGCOUNT 10
#define STEP 4
typedef struct {V base;float shafts[FOGCOUNT];} Fog;
static Fog *fog;
static int fw,fh;
static V trans[2049];
static Q *buffer;
static V *image;
static unsigned char *rgb;
static inline V viewRay(float x,float y){
    return look+right*((x-sx)*invF)+up*((sy-y)*invF);
}
static inline V transmission(float d){
    float u=minf(2047.999f,d*320.f);
    int i=(int)u;
    return lerp(trans[i],trans[i+1],u-i);
}
static inline float hazeStripe(Fog *a,int i,float u){return blend(a->shafts[i],a->shafts[i+1],u);}
static inline V medium(V col,int x,int y,float d){
    V tr=transmission(d);
    Fog *p=fog+((x/STEP)+(y/STEP)*fw);
    float u=(float)(x%STEP)/STEP,w=(float)(y%STEP)/STEP;
    V base=lerp(lerp(p[0].base,p[1].base,u),lerp(p[fw].base,p[fw+1].base,u),w);
    float z=minf(FOGCOUNT-1.0001f,d*3.f);
    int iz=(int)z;float t=z-iz;
    float sh=blend(blend(hazeStripe(p,iz,t),hazeStripe(p+1,iz,t),u),
                   blend(hazeStripe(p+fw,iz,t),hazeStripe(p+fw+1,iz,t),u),w);
    return col*tr+base*(one-tr)+shaftTint*sh;
}
static void atmosphere(void){
    for(int i=0;i<2049;i++){
        V c=absorb*(-i/320.f);
        trans[i]=v(expf(c.x),expf(c.y),expf(c.z));
    }
    float shutter=timeS*14;
    for(int j=0;j<fh;j++)for(int i=0;i<fw;i++){
        V ray=viewRay(i*STEP+.5f,j*STEP+.5f),dir=norm(ray);
        Fog *p=fog+i+fw*j;
        float mu=clamp(dot(dir,sun));
        float h=clamp((dir.y+.25f)*.85f);
        p->base=haze*(.5f+.95f*h)+top*sky*(.26f*h*h+.18f*pow8(mu));
        float phase=(.68f+.7f*mu*mu)*shaft;
        float separation=0;
        if(breaks>0){
            // Horizontal variation in incident radiance from breaks in a wavy ceiling.
            V radial=dir-sun*dot(dir,sun);
            V axis=norm(cross(sun,v(0,1,0)));
            V lateral=norm(cross(sun,axis));
            float angle=atan2f(dot(radial,axis),dot(radial,lateral));
            float a=angle*97.f;
            float bars=field(fine,a+11.f,.27f*shutter)+.62f*field(fine,a*3.2f-14.f,-.36f*shutter)
                      +.35f*field(fine,7.1f*a+27,shutter*.78f);
            separation=breaks*sq(clamp((bars+.1f)*1.32f))*(.11f+.89f*sq(mu));
        }
        float sum=0;p->shafts[0]=0;
        if(shaft<.001f){memset(p->shafts,0,sizeof(p->shafts));continue;}
        float x=dot(eye,lightX),y=dot(eye,lightY);
        float dx=dot(ray,lightX)/(12*coefficient),dy=dot(ray,lightY)/(12*coefficient);
        // Integrate 36 steps of filtered illumination along the sightline.
        float tr=.028f;
        for(int k=1;k<FOGCOUNT;k++){
            for(int l=0;l<4;l++){
                float a=x+dx*.5f,b=y+dy*.5f;
                float pattern=field(fine,a*15.7f+shutter,b*16.3f-shutter*.67f)
                             +field(fine,a*5.4f-shutter*.57f,b*6.3f+shutter*.21f)*.91f;
                float beam=clamp((pattern-.125f)*2.9f);
                float occ=shadowSize?shadowAmount(eye+ray*((4*k+l-3.5f)/(12*coefficient)),1):1;
                sum+=tr*(.055f+beam*beam+separation)*occ;
                tr*=.925f;x+=dx;y+=dy;
            }
            p->shafts[k]=sum*phase;
        }
    }
}
static void skyBackground(void){
    for(int y=0;y<H;y++)for(int x=0;x<W;x++){
        Q *p=buffer+x+y*W;
        if(p->w>0)continue;
        V c=medium(black,x,y,8);
        if(sky>.001f){
            V d=norm(viewRay(x+.5f,y+.5f));
            float h=clamp((d.y+.055f)*1.75f);
            if(h>0){
                float t=1.f/(d.y+.24f);
                float a=d.x*t*300+eye.x*8,b=d.z*t*300+eye.z*8;
                V n=wave(a+timeS*18,b-timeS*12);
                V n2=wave(b+timeS*23,a+timeS*13);
                float mu=clamp(dot(norm(d+.055f*v(n.x-n2.y,n.z*.5f,n.y+n2.x)),sun));
                float glint=pow8(pow8(mu));
                float r=field(ripple,a,b);
                float shade=clamp(.32f+.034f*(n.z+n2.z)+.055f*r);
                c+=sky*h*h*(top*(shade+.66f*glint)+shineTint*sq(sq(glint))*.219f);
            }
        }
        *p=q(c.x,c.y,c.z,0);
    }
}
static inline Q sampleTex(Texture *t,float u,float w){
    float x=(u-floorf(u))*t->w-.5f,y=(w-floorf(w))*t->h-.5f;
    int i=(int)floorf(x),j=(int)floorf(y);
    float a=x-i,b=y-j;
    int k=i+1<t->w?i+1:0,l=j+1<t->h?j+1:0;
    if(i<0)i=t->w-1;if(j<0)j=t->h-1;
    const Q *p=t->pixels;
    Q c=p[i+j*t->w],d=p[k+j*t->w],e=p[i+l*t->w],f1=p[k+l*t->w];
    Q top=c+(d-c)*a, bottom=e+(f1-e)*a;
    return top+(bottom-top)*b;
}
static inline V illuminate(Material *m,V p,V normal,V view,V base,float u,float t,float glow){
    if(m->unlit>.99f)return base*(1+glow+m->emit);
    if(dot(normal,view)<0)normal=-normal;
    float roughness=1;
    if(m->rough>0||m->bump>0){
        float a=u*m->frequency*512,b=t*m->frequency*512;
        float rough=field(fine,a,b);
        roughness=maxf(.1f,1+rough*m->rough);
        base*=roughness;
        if(m->bump>0){
            V n=v(rough,field(fine,b+34,-a+73),field(fine,a+86,b+166));
            normal=norm(normal+n*m->bump);
        }
    }
    float cost=clamp(dot(normal,view)),sunAngle=dot(normal,sun);
    float diffuse=clamp((sunAngle+m->wrap)/(1+m->wrap));
    float edge=pow4(1-cost);
    float diffuseBack=clamp(-sunAngle)*m->back;
    float lum=1;
    if(caustic>.001f&&m->caustic>.001f){
        float a=dot(p,lightX)*causticScale*FIELD_N,b=dot(p,lightY)*causticScale*FIELD_N;
        float m0=field(ripple,a,b),m1=field(ripple,b*.43f+61,a*.43f+timeS*2.7f);
        float c=minf(5,.65f*m0+.35f*m1);
        lum*=maxf(.06f,1+caustic*m->caustic*(c-.88f));
    }
    float vis=shadowSize&&m->shadow>0?shadowAmount(p,fabsf(sunAngle)):1;
    lum*=blend(1,vis,smooth(clamp((fabsf(sunAngle)-.02f)*3.5f)));
    V direct=key*lum;
    V halfD=norm(sun+view);
    float h=clamp(dot(normal,halfD));
    float shine=pow8(h);
    float p32=pow4(shine);
    shine=m->shine<.5f?blend(shine,p32,2*m->shine):blend(p32,pow4(p32),2*m->shine-1);
    V lit=fill*(.48f+.72f*clamp(normal.y*.5f+.5f))*m->ambient+direct*(diffuse+diffuseBack);
    V surface=base*lit;
    surface+=direct*shine*m->spec*(.8f+1.5f*edge);
    surface+=(top*.22f+key*lum*.38f)*m->rim*edge;
    if(m->mirror>.001f){
        V r=normal*(2*cost)-view;
        float h=clamp(.45f+.65f*r.y);
        float glint=clamp(dot(r,sun));
        V env=haze*.2f+top*(.55f*sq(h))+3.f*direct*pow8(pow8(glint));
        surface=lerp(surface,base*env,m->mirror*(.31f+.69f*edge));
    }
    for(int i=0;i<nlights;i++){
        V l=lights[i].pos-p;
        float d2=dot(l,l);
        float range=lights[i].range;
        float fall=clamp(1-d2/(range*range));
        if(fall<.001f)continue;
        l*=1.f/sqrtf(d2+1e-8f);
        float spec=pow8(clamp(dot(normal,norm(l+view))));
        V c=lights[i].colour*sq(fall)/(1+12*d2/(range*range));
        surface+=c*(base*(.12f+.88f*clamp(dot(normal,l)))+m->spec*sq(spec));
    }
    return surface+base*(m->emit+glow);
}
// Screen-space transmission through thin convex dielectrics. Sample the
// opaque image and reflect a moving, rippled sky at glancing angles.
static V dielectric(Material *m,V n,V ray,V dye,float x,float y,float depth) {
    V view=-norm(ray);
    n=-n;
    float incidence=clamp(dot(n,view)), edge=pow4(1-incidence);
    float d=m->glass*f*depth*(.52f+1.47f*edge);
    float X=maxf(0,minf(W-1.001f,x-d*dot(n,right))), Y=maxf(0,minf(H-1.001f,y+d*dot(n,up)));
    int i=(int)X,j=(int)Y;
    float u=X-i,w=Y-j; V *b=image+i+j*W;
    V through=lerp(lerp(b[0],b[1],u),lerp(b[W],b[W+1],u),w);
    V reflect=n*(2*incidence)-view;
    float height=clamp(.31f+.861f*reflect.y);
    float a=reflect.x*391+timeS*16,b0=reflect.z*214+reflect.y*144-timeS*9;
    float glint=clamp(dot(reflect,sun));
    float sparkle=field(ripple,a,b0);
    float strip=clamp(1-6.7f*fabsf(reflect.y-.64f));
    float shine=(.59f+.31f*sparkle)*height+.27f*strip;
    V env=top*shine+key*(3.8f*pow8(pow8(glint))+.17f*strip*strip);
    float fresnel=.103f+.797f*edge;
    float caustic=sq(clamp(1-6.31f*fabsf(incidence-.347f)));
    float lip=sq(clamp(1-7.4f*fabsf(incidence-.159f)));
    float wall=sq(clamp(1-4.91f*fabsf(incidence-.527f)));
    V transmitted=through*lerp(one,dye,.19f+.61f*edge)+.051f*dye;
    V result=lerp(transmitted,env,fresnel)+key*(.17f*pow8(glint))+.075f*m->rim*dye*pow4(1-incidence);
    result *= 1.f-.67f*lip-.463f*wall;
    result += m->rim*caustic*(.279f*one+.597f*dye)*(.77f+.263f*sparkle);
    result += key*(.269f*strip+.437f*sq(strip));
    return result;
}

// Perspective-correct attribute interpolation with explicit crossing of the near plane.
typedef struct { V p,n; Q col,uv; } Projected;
static Projected *scratch;
static int scratchCap;
static int ntris;
#define NEAR .0625f
static inline Projected project(Projected a){
    float d=1.f/a.p.z;
    a.p=v(sx+a.p.x*d*f,sy-a.p.y*d*f,d);
    a.n*=d;a.col*=d;a.uv*=d;
    return a;
}
static inline Projected split(Projected a,Projected b){
    float r=(NEAR-a.p.z)/(b.p.z-a.p.z);
    return (Projected){lerp(a.p,b.p,r),lerp(a.n,b.n,r),a.col+(b.col-a.col)*r,a.uv+(b.uv-a.uv)*r};
}
static inline __attribute__((always_inline)) void triangle(const Projected *A,const Projected *B,const Projected *C,Material *m,int pass){
    V a=A->p,b=B->p,c=C->p;
    int width=pass?W:shadowSize,height=pass?H:shadowSize;
    float lx=minf(a.x,minf(b.x,c.x)),hx=maxf(a.x,maxf(b.x,c.x)),
          ly=minf(a.y,minf(b.y,c.y)),hy=maxf(a.y,maxf(b.y,c.y));
    int x0=(int)maxf(0,ceilf(lx-.5f)),x1=(int)minf(width-1,floorf(hx-.5f));
    int y0=(int)maxf(0,ceilf(ly-.5f)),y1=(int)minf(height-1,floorf(hy-.5f));
    if(x1<x0||y1<y0)return;
    float area=(b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x);
    if(fabsf(area)<1.e-7f)return;
    float inv=1.f/area;
    float dbx=(c.y-a.y)*inv,dby=(a.x-c.x)*inv,dcx=(a.y-b.y)*inv,dcy=(b.x-a.x)*inv;
    ntris++;
    for(int y=y0;y<=y1;y++){
        float w0=(y+.5f-a.y)*dby,k0=(y+.5f-a.y)*dcy;
        float first=x0+.5f-a.x;
        for(int x=x0;x<=x1;x++){
            float w=w0+first*dbx,k=k0+first*dcx,u=1-w-k;
            first+=1;
            if(w<-.00001f||k<-.00001f||u<-.00001f)continue;
            float depth=u*a.z+w*b.z+k*c.z;
            int ix=x+width*y;
            if(!pass){
                if(depth>shadow[ix])shadow[ix]=depth;
                continue;
            }
            Q *dst=&buffer[ix];
            if(depth<=dst->w)continue;
            float z=1.f/depth;
            Q col=(A->col*u+B->col*w+C->col*k)*z;
            Q uv=(A->uv*u+B->uv*w+C->uv*k)*z;
            V n=norm(A->n*u+B->n*w+C->n*k);
            if(m->texture)col*=sampleTex(&tex[m->texture-1],uv.x,uv.y);
            float alpha=clamp(col.w*m->opacity);
            if(alpha<.001f)continue;
            V r=viewRay(x+.5f,y+.5f);
            if(pass==2&&m->glass>.00001f){
                if(dot(n,r)<0)continue;
                V c=dielectric(m,n,r,col.xyz,(float)x,(float)y,depth);
                dst->xyz=lerp(dst->xyz,c,alpha);continue;
            }
            V p=eye+r*z;
            V radiance=illuminate(m,p,n,-norm(r),col.xyz,uv.x,uv.y,uv.z);
            V colour=medium(radiance,x,y,z*coefficient);
            if(pass==2||alpha<.997f)dst->xyz=lerp(dst->xyz,colour,alpha);
            else *dst=q(colour.x,colour.y,colour.z,depth);
        }
    }
}
static void clipped(const Projected *A,const Projected *B,const Projected *C,Material *m,int pass){
    const Projected *t[]={A,B,C};
    Projected ring[4];int n=0;
    for(int i=0;i<3;i++){
        Projected v0=*t[i],v1=*t[(i+1)%3];
        if(v0.p.z>=NEAR)ring[n++]=project(v0);
        if((v0.p.z>=NEAR)!=(v1.p.z>=NEAR))ring[n++]=project(split(v0,v1));
    }
    if(n>=3)triangle(ring,ring+1,ring+2,m,pass);
    if(n==4)triangle(ring,ring+2,ring+3,m,pass);
}
static void drawInstance(Instance *item,int pass){
    Mesh *mesh=item->mesh; Material *m=&item->mat;
    M mat=item->transform;
    int count=mesh->w*mesh->h;
    if(count>scratchCap){scratchCap=count;scratch=grow(scratch,count,sizeof(*scratch));}
    V centre=move(mat,mesh->centre);
    float radius=mesh->rad*sqrtf(maxf(dot(mat.a,mat.a),maxf(dot(mat.b,mat.b),dot(mat.c,mat.c))));
    int clip=0;
    if(pass==0){
        if(!m->shadow||m->opacity*item->alpha<.6f)return;
        V c=centre-shadowAt;
        if(fabsf(dot(c,lightX))>radius+shadowSize*.5f/shadowScale||fabsf(dot(c,lightY))>radius+shadowSize*.5f/shadowScale)return;
        if(radius*shadowScale<.32f)return;
        for(int i=0;i<count;i++){
            V p=move(mat,mesh->data[i].p)-shadowAt;
            scratch[i].p=v(dot(p,lightX)*shadowScale+shadowSize*.5f,dot(p,lightY)*shadowScale+shadowSize*.5f,dot(p,sun));
        }
    }else{
        if(item->depth<-1.e8f)return;
        M normals=cofactor(mat);
        Q tint=q(item->tint.x,item->tint.y,item->tint.z,item->alpha);
        for(int i=0;i<count;i++){
            Vertex *a=mesh->data+i;
            V p=move(mat,a->p)-eye;
            V pos=v(dot(p,right),dot(p,up),dot(p,look));
            if(pos.z<NEAR)clip=1;
            scratch[i]=(Projected){pos,norm(apply(normals,a->n)),a->c*tint,q(a->u,a->t,a->e,0)};
        }
        if(!clip)for(int i=0;i<count;i++)scratch[i]=project(scratch[i]);
    }
    int nu=mesh->nu,nv=mesh->nv;
    for(int j=0;j<nv;j++)for(int i=0;i<nu;i++){
        Projected *a=scratch+i+j*(nu+1),*b=a+1,*d=a+(nu+1),*c=d+1;
        if(!pass){triangle(a,b,c,m,0);triangle(a,c,d,m,0);}
        else if(clip){clipped(a,b,c,m,pass);clipped(a,c,d,m,pass);}
        else {triangle(a,b,c,m,pass);triangle(a,c,d,m,pass);}
    }
}
static int instanceSort(const void *a,const void *b){
    const Instance *x=a,*y=b;
    int A=x->mat.opacity*x->alpha<.999f,B=y->mat.opacity*y->alpha<.999f;
    if(A!=B)return A-B;
    return ((x->depth>y->depth)-(x->depth<y->depth))*(A?-1:1);
}
static int pointSort(const void *a,const void *b){
    float x=((const Sprite*)a)->depth,y=((const Sprite*)b)->depth;return (y>x)-(y<x);
}
static void drawFibres(void){
    for(int i=0;i<nf;i++){
        Fibre s=fibres[i];
        V a=s.start-eye,b=s.end-eye;
        float d=dot(a,look),e=dot(b,look);
        if(d<.08f||e<.08f)continue;
        float ax=sx+dot(a,right)*f/d, bx=sx+dot(b,right)*f/e;
        float ay=sy-dot(a,up)*f/d, by=sy-dot(b,up)*f/e;
        float dx=bx-ax, dy=by-ay;
        float ra=s.r0*f/d, rb=s.r1*f/e;
        float r=maxf(ra,rb)+1;
        int x0=maxf(0,minf(ax,bx)-r), x1=minf(W-1,maxf(ax,bx)+r);
        int y0=maxf(0,minf(ay,by)-r), y1=minf(H-1,maxf(ay,by)+r);
        float inv=1.f/maxf(.0001f,dx*dx+dy*dy);
        for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
            float u=x+.5f-ax,w=y+.5f-ay;
            float t=clamp((u*dx+w*dy)*inv);
            float depth=blend(1/d,1/e,t);
            Q *p=buffer+x+y*W;
            if(depth<=p->w)continue;
            float distance=sqrtf(sq(u-t*dx)+sq(w-t*dy));
            float radius=blend(ra,rb,t);
            float weight=s.alpha*minf(clamp(2*radius),clamp(radius+.5f-distance));
            if(weight<.005f)continue;
            p->xyz=lerp(p->xyz,medium(s.c,x,y,coefficient/depth),weight);
            if(weight>.131f)p->w=depth;
        }
    }
}
static void particles(void){
    if(np)qsort(points,np,sizeof(*points),pointSort);
    for(int i=0;i<np;i++){
        Sprite s=points[i];
        V p=s.p-eye;
        float z=s.depth,inv=1.f/z;
        float x0=sx+dot(p,right)*inv*f,y0=sy-dot(p,up)*inv*f;
        float r0=s.radius*inv*f;
        float coc=lens*fabsf(inv-1/focus);
        float r=maxf(1.03f,sqrtf(r0*r0+sq(coc)));
        float opacity=s.alpha*minf(1,r0*r0/(r*r));
        int l=(int)maxf(0,x0-r),h=(int)minf(W-1,x0+r),
            b=(int)maxf(0,y0-r),t=(int)minf(H-1,y0+r);
        float invR=1.f/r;
        V colour=s.c*transmission(z*coefficient);
        for(int y=b;y<=t;y++)for(int x=l;x<=h;x++){
            Q *d=buffer+x+y*W;
            if(d->w>inv)continue;
            float a=(x+.5f-x0)*invR,e=(y+.5f-y0)*invR;
            float u=a*a+e*e;
            if(u>=1)continue;
            float fade=1-u;
            if(s.kind==0){
                float weight=opacity*clamp(fade*s.hard);
                d->xyz+=colour*weight;
            }else if(s.kind==1){
                float weight=opacity*sq(fade);
                d->xyz=lerp(d->xyz,medium(s.c,x,y,z*coefficient),clamp(weight));
            }else if(s.kind==2){
                float glare=sq(clamp(1-8*(sq(a+.37f)+sq(e+.53f))));
                float arc=pow8(u)*.78f+.44f*pow8(u*u);
                d->xyz=lerp(d->xyz,colour*.3f,.13f*opacity*fade);
                d->xyz+=colour*opacity*(arc+1.7f*glare)*clamp(10*fade);
            }else{
                float glow=opacity*sq(fade)/(1+u*s.hard);
                d->xyz+=colour*glow;
            }
        }
    }
}
static int ao[12][2];
static inline int bound(int x,int hi){return x<0?0:x>=hi?hi-1:x;}
static void occlusion(void){
    if(scatter<.01f)return;
    for(int i=0;i<12;i++){
        float a=i*2.39996f,r=1+(W*.0125f)*(i+.5f)/12;
        ao[i][0]=roundf(cosf(a)*r);ao[i][1]=roundf(sinf(a)*r);
    }
    for(int y=0;y<H;y++)for(int x=0;x<W;x++){
        Q *p=buffer+x+y*W;
        if(p->w==0)continue;
        float occ=0;
        float z=1/p->w;
        for(int j=0;j<12;j++){
            float d=buffer[bound(x+ao[j][0],W)+bound(y+ao[j][1],H)*W].w;
            float diff=d*z-1;
            occ+=clamp((diff-.002f)*90)*clamp(1-diff*5.4f);
        }
        p->xyz*=1-scatter*occ/12*clamp(1-z*coefficient*.72f);
    }
}
static V *blur1,*blur2;
static int bw,bh;
static void diffuseBloom(int stride){
    for(int y=0;y<bh;y++)for(int x=0;x<bw;x++){
        int i=x+y*bw;
        V a=blur1[i];
        a+=.75f*(blur1[bound(x-stride,bw)+y*bw]+blur1[bound(x+stride,bw)+y*bw]);
        a+=.33f*(blur1[bound(x-2*stride,bw)+y*bw]+blur1[bound(x+2*stride,bw)+y*bw]);
        blur2[i]=a*(1.f/3.16f);
    }
    for(int y=0;y<bh;y++)for(int x=0;x<bw;x++){
        int i=x+y*bw;
        V a=blur2[i];
        a+=.75f*(blur2[bound(y-stride,bh)*bw+x]+blur2[bound(y+stride,bh)*bw+x]);
        a+=.33f*(blur2[bound(y-2*stride,bh)*bw+x]+blur2[bound(y+2*stride,bh)*bw+x]);
        blur1[i]=a*(1.f/3.16f);
    }
}
static void lensPass(void){
    // Focus blur, mild edge antialiasing, two scales of bloom.
    float kernel[12][2];
    for(int i=0;i<12;i++){
        float a=i*2.39996f,r=sqrtf((i+1)/12.f);
        kernel[i][0]=cosf(a)*r;kernel[i][1]=sinf(a)*r;
    }
    memset(blur1,0,bw*bh*sizeof(*blur1));
    for(int y=0;y<H;y++)for(int x=0;x<W;x++){
        int i=x+y*W;
        Q p=buffer[i];
        float r=minf(.024f*W,lens*fabsf(p.w-1/focus));
        V col=p.xyz;
        if(r>1.15f){
            V sum=col;
            float weight=1;
            for(int k=0;k<12;k++){
                int xx=bound(x+(int)roundf(kernel[k][0]*r),W),yy=bound(y+(int)roundf(kernel[k][1]*r),H);
                Q b=buffer[xx+yy*W];
                float w=1-clamp((b.w-p.w)*focus*5.f);
                sum+=b.xyz*w;weight+=w;
            }
            col=lerp(col,sum/weight,clamp(r-1.15f));
        }
        if(x>0&&x<W-1&&y>0&&y<H-1){
            V h=buffer[i-1].xyz+buffer[i+1].xyz,vv=buffer[i-W].xyz+buffer[i+W].xyz;
            V av=(h+vv)*.25f;
            float diff=len(av-p.xyz);
            float w=.115f+.31f*clamp(1.9f*diff);
            col=lerp(col,av,w*clamp(1.7f-r*.72f));
        }
        image[i]=col;
        float bright=peak(col);
        float w=.08f+.92f*clamp((bright-.35f)*1.1f);
        blur1[(x>>2)+(y>>2)*bw]+=col*(w*(1.f/16));
    }
    diffuseBloom(1);diffuseBloom(2);diffuseBloom(4);
    for(int y=0;y<H;y++)for(int x=0;x<W;x++){
        int i=x+y*W;
        float u=(float)(x&3)*.25f,t=(float)(y&3)*.25f;
        V *a=blur1+(x>>2)+(y>>2)*bw;
        V halo=lerp(lerp(a[0],a[1],u),lerp(a[bw],a[bw+1],u),t);
        float dist=sq((x-sx)/sx)+sq((y-sy)/sy);
        float gain=exposure*maxf(.15f,1-vignette*(.33f*dist+.1f*dist*dist));
        V col=(image[i]+bloom*halo)*gain;
        col=col*(one+.066f*col)/(one+col);
        float g=(u01(i+((uint32_t)(timeS*250)*19013u))-.5f)*grain;
        rgb[4*i+3]=255;
        for(int k=0;k<3;k++){
            float a=sqrtf(clamp(col[k]));
            float d=clamp((a-.37f)*contrast+.37f);
            rgb[4*i+k]=(unsigned char)minf(255,maxf(0,d*255.f+.5f+g));
        }
    }
}
// A screen-space mesh can prescribe a linear combination of the local
// colour and an overlay. The fourth component gives total foreground coverage.
// Lua supplies all coordinates, weights and pigments. Output is straight RGBA.
static void layerTriangle(Vertex *A,Vertex *B,Vertex *C) {
    V a=A->p,b=B->p,c=C->p;
    V lo=v(minf(a.x,minf(b.x,c.x)),minf(a.y,minf(b.y,c.y)),0);
    V hi=v(maxf(a.x,maxf(b.x,c.x)),maxf(a.y,maxf(b.y,c.y)),0);
    int x0=maxf(0,ceilf(lo.x-.5f)),x1=minf(W-1,floorf(hi.x-.5f));
    int y0=maxf(0,ceilf(lo.y-.5f)),y1=minf(H-1,floorf(hi.y-.5f));
    if(x0>x1||y0>y1)return;
    float det=(b.x-a.x)*(c.y-a.y)-(c.x-a.x)*(b.y-a.y);
    if(fabsf(det)<1.e-9f)return;
    float dx0=(c.y-a.y)/det,dy0=(a.x-c.x)/det;
    float dx1=(a.y-b.y)/det,dy1=(b.x-a.x)/det;
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
        float dx=x+.5f-a.x,dy=y+.5f-a.y;
        float v=dx*dx0+dy*dy0,w=dx*dx1+dy*dy1,u=1-v-w;
        if(u<-.00008f||v<-.00008f||w<-.00008f)continue;
        Q src=A->c*u+B->c*v+C->c*w;
        int i=x+y*W;
        float blendLocal=a.z*u+b.z*v+c.z*w;
        V colour=(src.xyz+image[i]*blendLocal)/maxf(.000001f,src.w);
        for(int k=0;k<3;k++)rgb[4*i+k]=(unsigned char)(clamp(colour[k])*255+.5f);
        rgb[4*i+3]=(unsigned char)(clamp(src.w)*255+.5f);
    }
}
static void layer(Mesh *m) {
    for(int i=0;i<W*H;i++)image[i]=v(rgb[4*i],rgb[4*i+1],rgb[4*i+2])*(1.f/255);
    for(int k=0;k<m->w*m->h;k++){m->data[k].p.x*=W;m->data[k].p.y*=H;}
    for(int j=0;j<m->nv;j++)for(int i=0;i<m->nu;i++){
        Vertex *a=m->data+j*m->w+i,*b=a+1,*d=a+m->w,*c=d+1;
        layerTriangle(a,b,c);layerTriangle(a,d,c);
    }
}
static int clearFrame(lua_State *L) {
    size_t n=(size_t)W*H*4;memset(rgb,0,n);
    if(fwrite(rgb,1,n,stdout)!=n)return luaL_error(L,"frame write failed");
    return 0;
}
static void tick(const char *label){
    if(!debug)return;
    clock_t now=clock();
    fprintf(stderr," %s %.1f",label,(now-t0)*(1000./CLOCKS_PER_SEC));t0=now;
}
static int lfinish(lua_State *L){
    ntris=0;
    for(int i=0;i<ni;i++)batch[i].mesh=meshes+((uintptr_t)batch[i].mesh-1);
    if(ni)qsort(batch,ni,sizeof(*batch),instanceSort);
    tick("lua");
    makeRipple();
    memset(buffer,0,W*H*sizeof(*buffer));
    tick("light");
    if(shadowSize){
        if(capShadow<shadowSize){capShadow=shadowSize;shadow=grow(shadow,shadowSize*shadowSize,sizeof(float));}
        for(int j=0;j<shadowSize*shadowSize;j++)shadow[j]=-1.e7f;
        for(int i=0;i<ni;i++)drawInstance(batch+i,0);
    }
    tick("shadow");
    atmosphere();
    tick("medium");
    int p=0;
    for(;p<ni;p++){
        if(batch[p].mat.opacity*batch[p].alpha<.999f)break;
        drawInstance(batch+p,1);
    }
    tick("opaque");
    skyBackground();
    occlusion();
    drawFibres();
    tick("sky");
    if(p<ni)for(int i=0;i<W*H;i++)image[i]=buffer[i].xyz;
    for(;p<ni;p++)drawInstance(batch+p,2);
    particles();
    tick("alpha");
    lensPass();
    tick("lens");
    if(debug)fprintf(stderr,"  %d objects, %d projected faces\n",ni,ntris);
    int maskID=(int)opt(1,0);
    if(maskID>nm)return luaL_error(L,"invalid layer mesh");
    if(maskID>0){layer(meshes+maskID-1);tick("overlay");}
    size_t n=(size_t)W*H*4;
    if(fwrite(rgb,1,n,stdout)!=n)return luaL_error(L,"failed to write RGB frame");
    return 0;
}
static const luaL_Reg api[]={
    {"clear",clearFrame},{"mesh",lmesh},{"texture",ltexture},{"material",lmaterial},{"draw",ldraw},
    {"begin",lbegin},{"keep",lkeep},{"finish",lfinish},{"noise",lnoise},
    {"sprite",lsprite},{"fibre",lfibre},{"light",llight},{NULL,NULL}
};
static int trace(lua_State *L){luaL_traceback(L,L,lua_tostring(L,-1),1);return 1;}
int main(int argc,char **argv){
    if(argc!=5){fprintf(stderr,"usage: ./render WIDTH HEIGHT FIRST COUNT\n");return 2;}
    W=atoi(argv[1]);H=atoi(argv[2]);sx=W*.5f;sy=H*.5f;
    if(W<2||H<2||W*H>33554432||atoi(argv[3])<0||atoi(argv[4])<0||atoi(argv[3])+atoi(argv[4])>144)return 2;
    debug=getenv("PELAGIC_TIME")!=NULL;
    fw=(W+STEP-1)/STEP+1;fh=(H+STEP-1)/STEP+1;
    bw=(W+3)/4+1;bh=(H+3)/4+1;
    blur1=grow(NULL,bw*bh,sizeof(*blur1));blur2=grow(NULL,bw*bh,sizeof(*blur2));
    fog=grow(NULL,fw*fh,sizeof(*fog));buffer=grow(NULL,W*H,sizeof(*buffer));
    image=grow(NULL,W*H,sizeof(*image));rgb=grow(NULL,W*H,4);
    initFields();
    lua_State *L=luaL_newstate();
    luaL_openlibs(L);luaL_newlib(L,api);lua_setglobal(L,"depth");
    lua_pushcfunction(L,trace);
    if(luaL_loadfile(L,"undertow.lua")!=LUA_OK){fprintf(stderr,"%s\n",lua_tostring(L,-1));return 1;}
    for(int k=1;k<5;k++)lua_pushinteger(L,atoi(argv[k]));
    if(lua_pcall(L,4,0,1)!=LUA_OK){fprintf(stderr,"%s\n",lua_tostring(L,-1));return 1;}
    lua_close(L);return 0;
}
