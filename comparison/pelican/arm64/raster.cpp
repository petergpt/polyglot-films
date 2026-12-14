// Single-threaded, generic software rasterizer. Scene authoring lives in rider.S.
// Accepts closed or open grids in object coordinates. A fourth vertex component
// modulates albedo. Normals come from central differences in transformed space.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
using namespace std;
using V=float __attribute__((ext_vector_type(3)));
using P=float __attribute__((ext_vector_type(4)));
using C=uint32_t;
static inline float dot(V a,V b){V d=a*b;return d.x+d.y+d.z;}
static inline V cross(V a,V b){return a.yzx*b.zxy-a.zxy*b.yzx;}
static inline V unit(V a){return a*(1.f/sqrtf(dot(a,a)+1e-20f));}
static inline float sat(float x){return min(1.f,max(0.f,x));}
static inline float sq(float x){return x*x;}
static inline float pow8(float x){x*=x;x*=x;return x*x;}
static inline V rgb(C a){return V{float(a>>16&255),float(a>>8&255),float(a&255)};}
static inline V clip(V a){return __builtin_elementwise_max(V{}, __builtin_elementwise_min(V{255,255,255},a));}
static inline C pack(V a){a=clip(a); return (C(a.x)<<16)|(C(a.y)<<8)|C(a.z);}
static inline C hash32(C x){x^=x>>16;x*=0x7feb352d;x^=x>>15;x*=0x846ca68b;x^=x>>16;return x;}
struct Matrix {V x,y,z,o; V point(V p)const{return x*p.x+y*p.y+z*p.z+o;}};
struct Material {C color;float metal,gloss,wrap,emit,opacity,rough; int flags;};
struct Camera{V eye,target,key,light,sky,floor,fog,post,grade;};
static Camera cam;
static V rightv,upv,forwardv,sx,sy;
static float scale,sscale;
struct Vertex{V world,n,lit,ambient;float x,y,d,s,t,z;};
struct Batch{size_t a;int rows,cols;Material mat;};
static vector<Vertex> all;
static vector<Batch> batches;
static vector<float> shadow,depth;
static vector<C> frame;
static int W,H,OW,OH,S,SN;
static float fade;
extern "C" void setup(const Camera* view){
    cam=*view;
    forwardv=unit(cam.target-cam.eye);
    rightv=unit(cross(forwardv,V{0,1,0}));
    upv=cross(rightv,forwardv);
    scale=H*sqrtf(dot(cam.target-cam.eye,cam.target-cam.eye))/cam.post.x;
    cam.key=unit(cam.key); sx=unit(cross(cam.key,V{0,1,0}));sy=cross(sx,cam.key);
    sscale=SN/cam.post.y;
}
extern "C" void gradient(float lo,float hi,C bot,C top){
    int a=max(0,int(ceilf(H*(1-hi)-.5f))),b=min(H,int(ceilf(H*(1-lo)-.5f)));
    for(int y=a;y<b;y++){
        float v=sat((1.f-(y+.5f)/H-lo)/(hi-lo));
        fill_n(frame.data()+y*W,W,pack(rgb(bot)*(1-v)+rgb(top)*v+.5f));
    }
}
extern "C" void lightspot(float x,float y,float rad,float softness,C color,float opacity){
    x*=W;y=(1-y)*H;rad*=H;
    const V c=rgb(color);
    for(int j=max(0,int(y-rad));j<min(H,int(y+rad+1));j++){
        C *row=frame.data()+j*W;
        for(int i=max(0,int(x-rad));i<min(W,int(x+rad+1));i++){
            float d=sat((1.f-(sq(j+.5f-y)+sq(i+.5f-x))/sq(rad))/softness);
            float a=d*d*opacity;
            if(a>0)row[i]=pack(rgb(row[i])*(1.f-a)+c*a+.5f);
        }
    }
}
static V illuminate(V w,V n,const Material &m,float a,V &ambient){
    V base=rgb(m.color)*a;
    if(m.flags&1)return ambient=base*m.emit;
    V e=unit(cam.eye-w);
    if(dot(n,e)<0)n=-n;
    float ndv=sat(dot(n,e)),ndl=dot(n,cam.key);
    float diffuse=sat((ndl+m.wrap)/(1+m.wrap));
    float hemi=.5f+.5f*n.y;
    V env=cam.sky*(.17f+.83f*hemi)+cam.floor*(1-hemi);
    float rim=sq(1-ndv);
    ambient=base*(env+m.emit+(.084f*ndv+.026f*rim));
    V c=ambient+base*cam.light*diffuse;
    V refl=2.f*ndv*n-e;
    float envY=sat(refl.y*.5f+.5f);
    float highlight=pow8(sat(dot(refl,cam.key)));
    if(m.gloss>.28f)highlight*=sq(highlight);
    V spec=cam.light*(highlight*(300.f+520.f*m.metal)+rim*(max(0.f,ndl+.35f))*70.f);
    spec+=cam.sky*(pow8(sat(dot(refl,unit(V{-.7f,.85f,.25f}))))*185.f+pow8(envY)*126.f);
    if(m.metal>0){
        float band=.18f+envY*.85f+.57f*expf(-sq((envY-.58f)*10));
        V reflected=base*(band*(.65f*cam.sky+.66f*cam.light)+.09f);
        c+=m.metal*(reflected-c);
        ambient+=m.metal*(reflected*.77f-ambient);
    }
    c+=spec*m.gloss+cam.light*(rim*(m.wrap*85.f+.4f)*sat(.3f+ndl));
    if(m.flags&2){
        float haze=1.f-expf(-max(0.f,dot(w-cam.eye,forwardv)-cam.post.z)*fade);
        c+=(cam.fog-c)*haze;
    }
    return __builtin_elementwise_min(c,V{510,510,510});
}
extern "C" void mesh(const Matrix *transform,const P* grid,int rows,int cols,const Material *mat,int open){
    int stride=cols+1;
    size_t a=all.size();all.resize(a+(rows+1)*stride);
    Vertex *data=all.data()+a;
    const Matrix M=*transform;
    batches.push_back({a,rows,cols,*mat});
    for(int i=0;i<=(rows+1)*stride-1;i++){
        Vertex& v=data[i]; V w=M.point(grid[i].xyz); v.world=w;
        V p=w-cam.eye; float d=dot(p,forwardv);
        v.d=d>0.05f?1/d:-1;
        v.x=.5f*W+scale*dot(p,rightv)*v.d;
        v.y=.5f*H-scale*dot(p,upv)*v.d;
        V q=w-cam.target;
        v.s=.5f*SN+sscale*dot(q,sx);v.t=.5f*SN+sscale*dot(q,sy);v.z=dot(q,cam.key);
    }
    for(int i=0;i<=rows;i++)for(int j=0;j<=cols;j++){
        int k=i*stride+j;
        Vertex& v=data[k];
        V p=data[k+(i<rows?stride:0)].world-data[k-(i?stride:0)].world;
        V q=data[k+(j<cols?1:open?0:1-cols)].world-data[k-(j?1:open?0:1-cols)].world;
        v.n=unit(cross(p,q));
        v.lit=illuminate(v.world,v.n,*mat,grid[k].w,v.ambient);
    }
}
struct Raster{float x,y,d;V c,s,a;};
static inline Raster getvertex(const Vertex& v,bool sh){
    if(sh)return {v.s,v.t,v.z,{},{},{}};
    return {v.x,v.y,v.d,v.lit,V{v.s,v.t,v.z},v.ambient};
}
static inline float inshadow(V p){
    int x=int(p.x),y=int(p.y);
    if((unsigned)(x-2)>=(unsigned)(SN-4)||(unsigned)(y-2)>=(unsigned)(SN-4))return 0;
    const float *q=shadow.data()+y*SN+x;
    float z=p.z+(.014f+4.5f/sscale);
    float n=(q[-1-SN]>z)+(q[-1+SN]>z)+(q[+1-SN]>z)+(q[+1+SN]>z);
    float w=(q[-1]>z)+(q[+1]>z)+(q[-SN]>z)+(q[+SN]>z);
    return (n+w+2.f*(q[0]>z))*.1f;
}
template<bool sh>
static inline void triangle(Raster a,Raster b,Raster c,const Material&m){
    const int w=sh?SN:W,h=sh?SN:H;
    if(!sh&&min(a.d,min(b.d,c.d))<=0)return;
    if(a.y>b.y)swap(a,b);
    if(b.y>c.y)swap(b,c);
    if(a.y>b.y)swap(a,b);
    int y0=max(0,int(ceilf(a.y-.5f))),y1=min(h,int(ceilf(c.y-.5f)));
    if(y0>=y1||max(a.x,max(b.x,c.x))<.5f||min(a.x,min(b.x,c.x))>=w-.5f)return;
    float dx=b.x-a.x,dy=b.y-a.y,ex=c.x-a.x,ey=c.y-a.y;
    float denom=dx*ey-dy*ex;
    if(fabsf(denom)<1e-6f)return;
    float inv=1.f/denom,ds=((b.d-a.d)*ey-(c.d-a.d)*dy)*inv;
    float dt=((c.d-a.d)*dx-(b.d-a.d)*ex)*inv;
    V cs=((b.c-a.c)*ey-(c.c-a.c)*dy)*inv,ct=((c.c-a.c)*dx-(b.c-a.c)*ex)*inv;
    V baseX=((b.a-a.a)*ey-(c.a-a.a)*dy)*inv,baseY=((c.a-a.a)*dx-(b.a-a.a)*ex)*inv;
    // Project the light buffer with reciprocal depth, so the shadow makes
    // continuous contact even on big oblique receiving triangles.
    if(!sh&&(m.flags&4)){
        V tri=cross(b.s-a.s,c.s-a.s);
        float bias=min(.066f,(abs(tri.x)+abs(tri.y))/(abs(tri.z)+1e-4f)*1.4f/sscale);
        a.s.z+=bias;b.s.z+=bias;c.s.z+=bias;
        a.s*=a.d;b.s*=b.d;c.s*=c.d;
    }
    V ps=((b.s-a.s)*ey-(c.s-a.s)*dy)*inv,pt=((c.s-a.s)*dx-(b.s-a.s)*ex)*inv;
    float slope=ex/ey,s1=dy>0?dx/dy:0,s2=c.y>b.y?(c.x-b.x)/(c.y-b.y):0;
    for(int y=y0;y<y1;y++){
        float v=y+.5f-a.y, x=a.x+v*slope,q=v<dy?a.x+v*s1:b.x+(v-dy)*s2;
        int x0=max(0,int(ceilf(min(x,q)-.5f))),x1=min(w,int(ceilf(max(x,q)-.5f)));
        float u=x0+.5f-a.x,d=a.d+ds*u+dt*v;
        V col=a.c+cs*u+ct*v,sv=a.s+ps*u+pt*v,base=a.a+baseX*u+baseY*v;
        int start=y*w+x0;
        if constexpr(sh){
            for(int i=start;i<y*w+x1;i++,d+=ds)shadow[i]=max(d,shadow[i]);
        }else{
            for(int i=start;i<y*w+x1;i++,d+=ds,col+=cs,sv+=ps,base+=baseX){
                if(d<=depth[i])continue;
                V value=col;
                if(m.flags&4)value+=(base*.928f-col)*inshadow(sv*(1.f/d));
                if(m.opacity<1)value=value*m.opacity+rgb(frame[i])*(1.f-m.opacity);
                if(m.rough>0)value+=(int(hash32(i)&255)-127.f)*m.rough;
                frame[i]=pack(value+.5f);
                if(m.opacity>=.95f)depth[i]=d;
            }
        }
    }
}
template<bool sh>
static void raster(){
    for(auto& b:batches){
        if(sh&&!(b.mat.flags&8))continue;
        auto z=all.data()+b.a;
        int n=b.cols+1;
        for(int r=0;r<b.rows;r++)for(int c=0;c<b.cols;c++){
            int k=r*n+c;
            auto p=getvertex(z[k],sh),q=getvertex(z[k+1],sh),s=getvertex(z[k+n+1],sh),t=getvertex(z[k+n],sh);
            triangle<sh>(p,q,s,b.mat);
            triangle<sh>(p,s,t,b.mat);
        }
    }
}
// Compositing barrier. Optional separable defocus in units of frame height.
static void defocus(float radius){
    int r=min(36,int(radius*H+.5f));
    if(!r)return;
    // Keep only a sliding window of horizontal rows, not a second frame.
    int n=2*r+1;
    vector<C> tmp(n*W);
    vector<V> sums(W);
    float factor=1.f/n;
    auto readrow=[&](int y,int slot){
        const C* in=frame.data()+y*W;
        C* out=tmp.data()+slot*W;
        V s=rgb(*in)*r;
        for(int i=0;i<=r;i++)s+=rgb(in[i]);
        for(int x=0;x<W;x++){
            out[x]=pack(s*factor+.5f);
            sums[x]+=rgb(out[x]);
            s+=rgb(in[min(W-1,x+r+1)])-rgb(in[max(0,x-r)]);
        }
    };
    for(int j=0;j<n;j++)readrow(max(0,j-r),j);
    for(int y=0;y<H;y++){
        int slot=y%n;
        for(int x=0;x<W;x++){
            frame[y*W+x]=pack(sums[x]*factor+.5f);
            sums[x]-=rgb(tmp[slot*W+x]);
        }
        if(y+1<H)readrow(min(H-1,y+r+1),slot);
    }
}
extern "C" void resolve(float blur){
    raster<true>();raster<false>();
    all.clear();batches.clear();defocus(blur);
}
// The opposite depth taps of a locally flat surface cancel. Sample several
// radii to pick up both narrow contact shadows and larger concavities.
struct Tap {int k; float factor;};
static Tap samples[128][20];
static void initContact(){
    for(int t=0;t<128;t++)for(int i=0;i<20;i++){
        float u=(i+(hash32(t*20+i)&255)*.00391f)/20;
        float radius=.00175f+.0195f*u*u;
        float angle=2.3999632f*i+.024543693f*t;
        float r=max(2.f,H*radius);
        int dx=int(roundf(r*cosf(angle))),dy=int(roundf(r*sinf(angle)));
        samples[t][i]={dy*W+dx,1.f/radius};
    }
}
static inline float contact(float z,int k){
    if(z<.04f)return 0;
    float raw=0,inv=1.f/(cam.post.x*z*z);
    for(auto s:samples[hash32(k)&127]){
        float scale=s.factor*inv;
        float a=(depth[k+s.k]-z)*scale,b=(depth[k-s.k]-z)*scale;
        if(abs(a)>5.5f||abs(b)>5.5f)continue;
        raw+=sat((a/(.46f+abs(a))+b/(.46f+abs(b))-.078f)*.89f);
    }
    return min(.6f,raw*.05f);
}
static void finish(){
    vector<unsigned char> line(OW*3);
    const int border=max(3,int(H*.025f)+1);
    initContact();
    vector<unsigned char> ao(OW*OH);
    for(int y=0;y<OH;y++)for(int x=0;x<OW;x++){
        int sx=x*S+S/2,sy=y*S+S/2;
        if(sx>border&&sy>border&&sx<W-border&&sy<H-border){
            int k=sy*W+sx;
            ao[y*OW+x]=int(255.f*contact(depth[k],k)+.5f);
        }
    }
    // Low-resolution irradiance for a broad, soft highlight bloom.
    const int R=std::max(2,H/140),mw=(W+R-1)/R,mh=(H+R-1)/R;
    vector<V> a(mw*mh),b(mw*mh);
    for(int y=0;y<H;y+=2)for(int x=0;x<W;x+=2){
        V c=rgb(frame[y*W+x]);
        float q=sat((dot(c,V{.25f,.64f,.11f})-191)*.016f);
        a[y/R*mw+x/R]+=c*(q*4.f/(R*R));
    }
    for(int t=0;t<4;t++){
        for(int y=1;y<mh-1;y++)for(int x=1;x<mw-1;x++){
            int i=y*mw+x;
            b[i]=(a[i-mw]+a[i+mw]+a[i+1]+a[i-1]+a[i]*2.f)/6.f;
        }
        a.swap(b);
    }
    for(int y=0;y<OH;y++){
        for(int x=0;x<OW;x++){
            V c={};
            for(int j=0;j<S;j++)for(int i=0;i<S;i++){
                int k=(y*S+j)*W+x*S+i;
                c+=rgb(frame[k]);
            }
            c*=1.f/(S*S);
            int sx=x*S+S/2,sy=y*S+S/2;
            int idx=y*OW+x;
            if(x>0&&y>0&&x<OW-1&&y<OH-1){
                auto p=ao.data()+idx;
                float oc=(4*p[0]+2*(p[-1]+p[1]+p[-OW]+p[OW])+
                    p[-OW-1]+p[-OW+1]+p[OW-1]+p[OW+1])/(16.f*255.f);
                c*=1-cam.grade.x*oc;
            }
            float u=(sx+.5f)/R-.5f,v=(sy+.5f)/R-.5f;
            int i=int(floorf(u)),j=int(floorf(v));
            if(i>=0&&i<mw-1&&j>=0&&j<mh-1){
                u-=i;v-=j;
                int k=j*mw+i;
                V bloom=(a[k]*(1-u)+a[k+1]*u)*(1-v)+(a[k+mw]*(1-u)+a[k+mw+1]*u)*v;
                c+=cam.grade.z*bloom*(1.f-c/285.f);
            }
            float vign=sq((x+.5f)/OW-.5f)+sq((y+.5f)/OH-.5f);
            c*=1.f-vign*cam.grade.y;
            c+=(int(hash32(y*OW+x)&255)-127)*.012f;
            c=clip(c+.5f);
            line[3*x]=c.x;line[3*x+1]=c.y;line[3*x+2]=c.z;
        }
        if(fwrite(line.data(),1,line.size(),stdout)!=line.size())exit(1);
    }
}
extern "C" void shot(float);
int main(int argc,char **argv){
    if(argc!=7||atoi(argv[1])!=6)return 2;
    OW=atoi(argv[2]);OH=atoi(argv[3]);
    int first=atoi(argv[4]),n=atoi(argv[5]),total=atoi(argv[6]);
    if(OW<=0||OH<=0||first<0||n<=0||total<first+n)return 2;
    S=OW<720?3:2; W=OW*S;H=OH*S;SN=OW<1200?1024:2048;fade=.024f;
    frame.resize(W*H);depth.resize(W*H);shadow.resize(SN*SN);
    all.reserve(380000);
    for(int i=first;i<first+n;i++){
        fill(frame.begin(),frame.end(),0);fill(depth.begin(),depth.end(),0);fill(shadow.begin(),shadow.end(),-1e6f);
        all.clear();batches.clear();shot(6.f*i/total);
        raster<true>();raster<false>();finish();
    }
}
