// Generic single-threaded CPU forward rasterizer with tiled multisample visibility.
// The caller supplies geometry, cameras, all illumination, materials and lens settings.
#include <vector>
#include <cstdint>
#include <algorithm>
#include <cmath>
using namespace std;
struct V {
    float x,y,z;
    V operator+(V b) const{return {x+b.x,y+b.y,z+b.z};}
    V operator-(V b) const{return {x-b.x,y-b.y,z-b.z};}
    V operator*(float a) const{return {x*a,y*a,z*a};}
    V operator*(V b) const{return {x*b.x,y*b.y,z*b.z};}
    float dot(V b)const{return x*b.x+y*b.y+z*b.z;}
    V unit()const{return (*this)*(1.f/sqrtf(max(1e-12f,dot(*this))));}
};
static inline float sat(float a){return min(1.f,max(0.f,a));}
static inline float sq(float x){return x*x;}
static inline float cube(float x){return x*x*x;}
static inline float smooth(float x){x=sat(x);return x*x*(3-2*x);}
static inline V mix(V a,V b,float f){return a+(b-a)*f;}
struct Vertex { V p,n,c,tex; };
struct Face {int a,b,c,m;};
struct Material {float amb,diff,wrap,rim,spec,power,metal,emit,ao,shadow,fog,cast,opacity;};
struct Lens { V eye,r,u,d;float f,nearz; };
struct Light { V direction,r,u,o;float size,res; V key,high,low,rim,haze;float hazenear,hazefar; };
struct Options {
    Lens lens;Light light;
    float aoscale,aoextent,aogain,focus,dofnear,doffar,dofsize,bloomsize,bloomcut,bloomgain,vignette,grain,knee;
    V grade;
};
struct Point {V p,c;float radius,hard;};
struct UVZ { float x,y,z;};
struct Edge {float x,y,c;
    float operator()(float u,float v)const{return x*u+y*v+c;}
    Edge operator*(float a)const{return {x*a,y*a,c*a};}
    Edge operator+(Edge b)const{return {x+b.x,y+b.y,c+b.c};}
};
static inline Edge edge(UVZ a,UVZ b){return {a.y-b.y,b.x-a.x,a.x*b.y-b.x*a.y};}
struct Tri {
    Edge a,b,c,d;float px,py,lod;
    int x1,x2,y1,y2;
    bool setup(UVZ p,UVZ q,UVZ r,int w,int h) {
        x1=max(0,(int)min({p.x,q.x,r.x}));x2=min(w-1,(int)max({p.x,q.x,r.x}));
        if(x1>x2)return false;
        y1=max(0,(int)min({p.y,q.y,r.y}));y2=min(h-1,(int)max({p.y,q.y,r.y}));
        if(y1>y2)return false;
        a=edge(q,r);b=edge(r,p);c=edge(p,q);
        // Construct barycentric constants relative to p for small triangles.
        float area=(q.x-p.x)*(r.y-p.y)-(q.y-p.y)*(r.x-p.x);
        if(fabsf(area)<1e-6f)return false;
        float inv=1.f/area;
        a=a*inv;b=b*inv;c=c*inv;
        px=p.x;py=p.y;a.c=1.f;b.c=c.c=0;
        d=b*(q.z-p.z)+c*(r.z-p.z);d.c=p.z;
        return true;
    }
};
struct Render {
    int w,h,nv,nf,ns;
    const Vertex *v;const Face *f;const Material *m;
    const V *sky;const Options &o;const float *maps=nullptr;
    const Light &l;
    const Lens &cam;
    vector<UVZ> proj;
    vector<V> buffer;
    vector<float> depth,occlusion,map;
    Render(int w,int h,int nv,const Vertex *v,int nf,const Face *f,const Material *m,const V *sky,const Options &o):
    w(w),h(h),nv(nv),nf(nf),ns(int(o.light.res)),v(v),f(f),m(m),sky(sky),o(o),l(o.light),cam(o.lens),
    proj(nv),buffer(w*h),depth(w*h),occlusion(w*h),map(ns*ns,-1e4f){}
    UVZ project(V p)const{
        V rel=p-cam.eye;
        float z=rel.dot(cam.d);
        if(z<cam.nearz)return {0,0,-1};
        float k=cam.f/z;
        return {.5f*w+k*rel.dot(cam.r),.5f*h-k*rel.dot(cam.u),1.f/z};
    }
    UVZ shadowCoord(V p)const{
        V r=p-l.o;
        float k=ns/l.size;
        return {.5f*ns+k*r.dot(l.r),.5f*ns-k*r.dot(l.u),k*r.dot(l.direction)};
    }
    void shadowmap(){
        for(int i=0;i<nv;i++)proj[i]=shadowCoord(v[i].p);
        for(int i=0;i<nf;i++){
            Face ff=f[i];if(m[ff.m].cast<=0)continue;
            UVZ p=proj[ff.a],q=proj[ff.b],r=proj[ff.c];
            Tri tri;if(!tri.setup(p,q,r,ns,ns))continue;
            for(int y=tri.y1;y<=tri.y2;y++){
                float *line=&map[y*ns];
                for(int x=tri.x1;x<=tri.x2;x++){
                    float sx=x+.5f-tri.px,sy=y+.5f-tri.py;
                    float a=tri.a(sx,sy),b=tri.b(sx,sy);
                    if(a>=0&&b>=0&&a+b<=1)line[x]=max(line[x],p.z*a+q.z*b+r.z*(1-a-b));
                }
            }
        }
    }
    float blocked(V p,V n,float nl)const{
        UVZ st=shadowCoord(p+n*((2.1f-1.4f*nl)*l.size/ns));
        int x=int(st.x),y=int(st.y);
        if(x<4||x>=ns-4||y<4||y>=ns-4)return 0;
        float z=st.z+1.4f;
        const float *a=&map[y*ns+x];
        float gain=0;
        for(int j=-2;j<=2;j+=2){
            const float *r=a+j*ns;
            gain+=sat((r[-2]-z)*.4f)+sat((r[0]-z)*.4f)+sat((r[2]-z)*.4f);
        }
        return gain*(1.f/9);
    }
    float texture(int id,V uv,float lod)const{
        const float *base=&maps[(id-1)*87381];
        auto lookup=[&](int level){
            int n=256>>level;
            auto map=base+((65536-n*n)*4/3);
            float x=(uv.x-floorf(uv.x))*n,y=(uv.y-floorf(uv.y))*n;
            int i=int(x)&(n-1),j=int(y)&(n-1),a=(i+1)&(n-1),b=(j+1)&(n-1);
            float s=x-floorf(x),t=y-floorf(y);
            float top=map[j*n+i]*(1-s)+map[j*n+a]*s;
            float bottom=map[b*n+i]*(1-s)+map[b*n+a]*s;
            return top+(bottom-top)*t;
        };
        int k=int(lod);
        float u=lookup(k),v=lookup(min(8,k+1));
        return u+(v-u)*(lod-k);
    }
    V shade(int i,const Tri& t,float sx,float sy,float &dist)const{
        if(i<0){dist=1e4f;return sky[min(h-1,int(sy*.5f))];}
        const Face &ft=f[i];
        const Vertex &a=v[ft.a],&b=v[ft.b],&c=v[ft.c];
        const auto &mat=m[ft.m];
        sx-=t.px;sy-=t.py;
        float ua=t.a(sx,sy)*proj[ft.a].z,ub=t.b(sx,sy)*proj[ft.b].z,uc=t.c(sx,sy)*proj[ft.c].z;
        dist=1.f/max(1e-8f,ua+ub+uc);
        float u=ua*dist, vv=ub*dist;
        V base=c.c+(a.c-c.c)*u+(b.c-c.c)*vv;
        if(a.tex.z>0){
            V coord=c.tex+(a.tex-c.tex)*u+(b.tex-c.tex)*vv;
            base=base*texture(int(a.tex.z),coord,t.lod);
        }
        V result=base*mat.emit;
        if(mat.amb+mat.diff>0){
            V p=c.p+(a.p-c.p)*u+(b.p-c.p)*vv;
            V n=(c.n+(a.n-c.n)*u+(b.n-c.n)*vv).unit();
            V viewer=(cam.eye-p).unit();
            float nv=n.dot(viewer);
            if(nv<0){ n=n*(-1); nv=-nv; }
            float nl=n.dot(l.direction);
            float direct=sat((nl+mat.wrap)/(1+mat.wrap));
            float illum=(mat.shadow>0)?1.f-mat.shadow*blocked(p,n,sat(nl)):1.f;
            V amb=mix(l.low,l.high,.5f+.5f*n.y)*mat.amb;
            V lambert=l.key*(illum*direct*mat.diff);
            result=result+base*(amb+lambert);
            float fres=cube(sat(1-nv));
            result=result+l.rim*(mat.rim*fres*(.24f+.76f*sat(nl+.3f))*(.4f+.6f*illum));
            if(mat.spec>0){
                V half=(viewer+l.direction).unit();
                float hl=sat(n.dot(half));
                if(hl>.5f)result=result+l.key*(mat.spec*powf(hl,mat.power)*illum);
            }
            if(mat.metal>0){
                V refl=n*(2*nv)-viewer;
                float sky=smooth((refl.y+.035f)*20.f);
                V reflected=mix(l.low,l.high,sky);
                float shine=sq(sat(1-fabsf(refl.y-.22f)*4))+sq(sat(1-fabsf(refl.y+.46f)*13));
                result=result+reflected*(mat.metal*(.4f+.6f*sky+1.6f*shine)*(.55f+.45f*fres));
            }
        }
        return mix(result,l.haze,sat((dist-l.hazenear)/(l.hazefar-l.hazenear))*mat.fog);
    }
    void draw(){
        constexpr int T=64;
        int tw=(2*w+T-1)/T,th=(2*h+T-1)/T;
        vector<vector<int>> tiles(tw*th);
        vector<Tri> tr(nf);vector<int> overlay;
        for(int i=0;i<nv;i++){auto q=project(v[i].p);proj[i]={q.x*2,q.y*2,q.z};}
        for(int i=0;i<nf;i++){
            auto ff=f[i];auto a=proj[ff.a],b=proj[ff.b],c=proj[ff.c];
            auto &t=tr[i];
            if(a.z<0||b.z<0||c.z<0||!t.setup(a,b,c,2*w,2*h))continue;
            V ua=v[ff.a].tex;
            if(ua.z>0){
                V ub=v[ff.b].tex-ua,uc=v[ff.c].tex-ua;
                V px=ub*t.b.x+uc*t.c.x,py=ub*t.b.y+uc*t.c.y;
                t.lod=max(0.f,min(8.f,9.f+.5f*log2f(max(1.e-10f,max(px.dot(px),py.dot(py))))));
            }
            if(m[ff.m].opacity<1){ overlay.push_back(i);continue; }
            for(int j=t.y1/T;j<=t.y2/T;j++)
                for(int k=t.x1/T;k<=t.x2/T;k++)tiles[j*tw+k].push_back(i);
        }
        float zbuf[T*T];int which[T*T];
        for(int ty=0;ty<th;ty++)for(int tx=0;tx<tw;tx++){
            int x0=tx*T,y0=ty*T,xm=min(2*w,x0+T),ym=min(2*h,y0+T);
            fill(zbuf,zbuf+T*T,0.f);fill(which,which+T*T,-1);
            for(int i:tiles[ty*tw+tx]){
                const Tri& t=tr[i];
                int xl=max(t.x1,x0),xr=min(t.x2,xm-1),yl=max(t.y1,y0),yr=min(t.y2,ym-1);
                for(int y=yl;y<=yr;y++){
                    int k=(y-y0)*T+xl-x0;
                    float sy=y+.5f-t.py;
                    for(int x=xl;x<=xr;x++,k++){
                        float sx=x+.5f-t.px;float a=t.a(sx,sy),b=t.b(sx,sy);
                        if(a<-.00002f||b<-.00002f||a+b>1.00002f)continue;
                        float z=t.d(sx,sy);
                        if(z>zbuf[k]){zbuf[k]=z;which[k]=i;}
                    }
                }
            }
            for(int y=y0;y<ym;y+=2)for(int x=x0;x<xm;x+=2){
                int b=(y-y0)*T+x-x0;
                int i=which[b],j=which[b+1],k=which[b+T],p=which[b+T+1];
                int d=(y/2)*w+x/2;
                float dist;
                if(i==j&&j==k&&k==p){
                    if(i<0){buffer[d]=sky[y/2];depth[d]=1e4f;continue;}
                    buffer[d]=shade(i,tr[i],x+1,y+1,dist);depth[d]=dist;occlusion[d]=m[f[i].m].ao;
                }else{
                    V col{};float nearest=1e4f,ao=0;
                    for(int a=0;a<4;a++){
                        int q=which[b+(a&1)+(a>>1)*T];
                        col=col+shade(q,tr[max(0,q)],x+(a&1)+.5f,y+(a>>1)+.5f,dist);
                        nearest=min(nearest,dist);
                        if(q>=0)ao+=m[f[q].m].ao;
                    }
                    buffer[d]=col*.25f;depth[d]=nearest;occlusion[d]=.25f*ao;
                }
            }
        }
        // Order-dependent, antialiased translucent geometry. Inputs are supplied back-to-front.
        for(int i:overlay){
            const Tri &t=tr[i];
            float alpha=m[f[i].m].opacity;
            for(int y=t.y1/2;y<=t.y2/2;y++)for(int x=t.x1/2;x<=t.x2/2;x++){
                int k=y*w+x;
                float uu=0,vv=0,samples=0;
                for(int q=0;q<4;q++){
                    float px=x*2+.5f+(q&1),py=y*2+.5f+(q>>1);
                    float a=t.a(px-t.px,py-t.py),b=t.b(px-t.px,py-t.py);
                    if(a>=0&&b>=0&&a+b<=1&&t.d(px-t.px,py-t.py)*depth[k]>=.999998f){
                        uu+=px;vv+=py;samples++;
                    }
                }
                if(samples>0){
                    float z;
                    V result=shade(i,t,uu/samples,vv/samples,z);
                    buffer[k]=mix(buffer[k],result,samples*alpha*.25f);
                }
            }
        }
    }
    void ao(){
        for(int y=0;y<h;y++)for(int x=0;x<w;x++){
            int i=y*w+x;
            if(occlusion[i]<=0)continue;
            float d=depth[i],scale=cam.f*o.aoscale/d;
            float amt=0;
            constexpr float dirs[][2]={{.20f,0},{0,.22f},{.34f,.3f},{.32f,-.37f},{.72f,.14f},{-.15f,.71f},{.64f,.72f},{.76f,-.68f}};
            for(int j=0;j<8;++j){
                int dx=int(roundf(dirs[j][0]*scale)),dy=int(roundf(dirs[j][1]*scale));
                if(min(x,w-1-x)<abs(dx)||min(y,h-1-y)<abs(dy))continue;
                float r=d/cam.f*(.6f+sqrtf(float(dx*dx+dy*dy)));
                int k=dx+dy*w;
                auto tap=[&](int k){
                    float dz=d-depth[k];
                    return dz/(fabsf(dz)+r)*sat(1-fabsf(dz)/o.aoextent);
                };
                amt+=sat(tap(i+k)+tap(i-k)-.06f);
            }
            buffer[i]=buffer[i]*(1-o.aogain*occlusion[i]*amt*.125f);
        }
    }
    void splats(int count,const Point *p){
        for(int i=0;i<count;i++){
            auto q=project(p[i].p);
            if(q.z<=0)continue;
            float r=max(.75f,cam.f*p[i].radius*q.z),d=1.f/q.z,inv=1.f/(r*r);
            int x0=max(0,int(q.x-r)),x1=min(w-1,int(q.x+r)),y0=max(0,int(q.y-r)),y1=min(h-1,int(q.y+r));
            for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
                int j=y*w+x;
                if(d-depth[j]>max(.002f,p[i].radius*.2f))continue;
                float a=1-(sq(x+.5f-q.x)+sq(y+.5f-q.y))*inv;
                if(a>0)buffer[j]=buffer[j]+p[i].c*sq(sat(a*p[i].hard));
            }
        }
    }
    static void blur(vector<V> &b,int w,int h,int r){
        if(!r)return;
        vector<V> c(w*h);
        r=min(r,min(w,h)/2);
        float scale=1.f/(1+2*r);
        for(int y=0;y<h;y++){
            const V *line=&b[y*w];
            V sum=line[0]*float(r);
            for(int i=0;i<=r;i++)sum=sum+line[i];
            for(int x=0;x<w;x++){
                c[y*w+x]=sum*scale;
                sum=sum+line[min(w-1,x+r+1)]-line[max(0,x-r)];
            }
        }
        vector<V> sum(w);
        for(int i=-r;i<=r;i++)for(int x=0;x<w;x++)sum[x]=sum[x]+c[max(i,0)*w+x];
        for(int y=0;y<h;y++){
            for(int x=0;x<w;x++){
                b[y*w+x]=sum[x]*scale;
                sum[x]=sum[x]+c[min(h-1,y+r+1)*w+x]-c[max(0,y-r)*w+x];
            }
        }
    }
    void finish(unsigned char *out){
        int s=4,bw=(w+s-1)/s,bh=(h+s-1)/s;
        vector<V> bloom(bw*bh);
        vector<V> soft(bw*bh),weight(bw*bh);
        for(int y=0;y<h;y++)for(int x=0;x<w;x++){
            int i=(y/s)*bw+x/s;V c=buffer[y*w+x];
            float alpha=smooth((fabsf(depth[y*w+x]-o.focus)-o.dofnear)/o.doffar);
            soft[i]=soft[i]+c*alpha;weight[i].x+=alpha;
            float intensity=sat((c.dot({.26f,.59f,.15f})-o.bloomcut)*2.f);
            bloom[i]=bloom[i]+c*(intensity/(s*s));
        }
        for(int i=0;i<2;i++){
            blur(bloom,bw,bh,int(.5f+o.bloomsize*bw));
            blur(soft,bw,bh,int(.5f+o.dofsize*bw));
            blur(weight,bw,bh,int(.5f+o.dofsize*bw));
        }
        auto sample=[&](const vector<V>& a,int x,int y){
            float u=max(0.f,(x+.5f)/s-.5f),v=max(0.f,(y+.5f)/s-.5f);
            int i=min(bw-1,int(u)),j=min(bh-1,int(v)),k=min(bw-1,i+1),p=min(bh-1,j+1);
            return mix(mix(a[j*bw+i],a[j*bw+k],u-i),mix(a[p*bw+i],a[p*bw+k],u-i),v-j);
        };
        for(int y=0;y<h;y++)for(int x=0;x<w;x++){
            int i=y*w+x;
            float delta=depth[i]-o.focus;
            float blurAmt=smooth((fabsf(delta)-o.dofnear)/o.doffar);
            V c=buffer[i];
            if(blurAmt>0){float alpha=sample(weight,x,y).x;if(alpha>.004f)c=mix(c,sample(soft,x,y)*(1.f/alpha),blurAmt);}
            float vign=1-o.vignette*(sq((x+.5f)/w-.5f)+sq((y+.5f)/h-.5f));
            c=(c+sample(bloom,x,y)*o.bloomgain)*o.grade*vign;
            uint32_t q=uint32_t(i)*2654435761u;q^=q>>16;q*=2246822519u;q^=q>>13;
            float grain=(float(q&65535)/65535.f-.5f)*o.grain;
            auto encode=[&](float t)->unsigned char{
                if(t>o.knee)t=1.f-sq(1-o.knee)/(t+1-2*o.knee);
                return (unsigned char)(sat(t+grain)*255+.5f);
            };
            out[i*3]=encode(c.x);out[i*3+1]=encode(c.y);out[i*3+2]=encode(c.z);
        }
    }
};
extern "C" __attribute__((visibility("default"))) void render_frame(
    int w,int h,int nv,const Vertex *v,int nf,const Face *f,int np,const Point *p,
    const Material *materials,const Options *opts,const V *sky,unsigned char *out,const float *maps){
    Render r(w,h,nv,v,nf,f,materials,sky,*opts);
    r.maps=maps;
    r.shadowmap();r.draw();r.ao();r.splats(np,p);r.finish(out);
}
