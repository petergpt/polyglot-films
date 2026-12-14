// Single-threaded tiled software rasterizer. Draws coloured grids and billboards
// specified by the caller. Row-major framebuffer, R column-major attributes.
#define R_NO_REMAP
#include <Rinternals.h>
#include <algorithm>
#include <vector>
#include <cmath>
#include <cstdio>
#include <cstdint>
using std::vector;
using std::min;
using std::max;
struct V {
    float x=0,y=0,z=0;
    V()=default;
    V(float a,float b,float c):x(a),y(b),z(c){}
    explicit V(const double* d):x(d[0]),y(d[1]),z(d[2]){}
    V operator+(V b)const{return {x+b.x,y+b.y,z+b.z};}
    V operator-(V b)const{return {x-b.x,y-b.y,z-b.z};}
    V operator*(V b)const{return {x*b.x,y*b.y,z*b.z};}
    V operator*(float b)const{return {x*b,y*b,z*b};}
    float dot(V b)const{return x*b.x+y*b.y+z*b.z;}
    V cross(V b)const{return {y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x};}
    V unit()const{return *this*(1.f/sqrtf(dot(*this)+1e-24f));}
    V root()const{return {sqrtf(max(0.f,x)),sqrtf(max(0.f,y)),sqrtf(max(0.f,z))};}
};
static float sat(float a){return min(1.f,max(0.f,a));}
static float sq(float a){return a*a;}
static V mix(V a,V b,float t){return a+(b-a)*t;}
struct Vertex { V p,c,n; float x,y,d,u,v; };
struct Material{
    float light,shine,gloss,edge,wrap,casts,receives,occlusion;
    int tex;
    float amount;
    Material(const double* a):light(a[0]),shine(a[1]),gloss(a[2]),edge(a[3]),
        wrap(a[4]),casts(a[5]),receives(a[6]),occlusion(a[7]),tex(int(a[8])),amount(a[9]){}
};
struct Face {int a,b,c,mat;float ax,ay,bx,by;};
struct Texture {
    int w=0,h=0;
    vector<float> data;
    float get(float u,float v)const{
        u=(u-floorf(u))*w;v=(v-floorf(v))*h;
        int x=int(u)%w, y=int(v)%h,j=x+1==w?0:x+1,k=y+1==h?0:y+1;
        float a=u-floorf(u),b=v-floorf(v);
        return ((1-a)*data[x+y*w]+a*data[j+y*w])*(1-b)+((1-a)*data[x+k*w]+a*data[j+k*w])*b;
    }
};
static Texture tex[32];
static vector<V> frame;
static vector<float> depth,shadow;
static vector<Vertex> verts;
static vector<Face> faces;
static vector<Material> mat;
static V cam,fw,rt,up,key,fill,keycol,fillcol,sky,ground,rim,spec,skyr,shadowU,shadowV,shadowO;
static float focal,nearClip,shadowScale,shadowBias,shadowSoft,aoRadius,aoStrength;
static int w,h,nbx,nby,sm;
static constexpr int B=24,N=4;
static vector<vector<int>> bins;
static constexpr float sx[]={.375,.875,.125,.625},sy[]={.125,.375,.625,.875};
static int asint(SEXP x){return Rf_asInteger(x);}
extern "C" SEXP rtx(SEXP i,SEXP t){
    Texture& T=tex[asint(i)];
    T.w=Rf_nrows(t);T.h=Rf_ncols(t);T.data.assign(REAL(t),REAL(t)+T.w*T.h);
    return R_NilValue;
}
extern "C" SEXP startcanvas(SEXP config){
    const double* a=REAL(config);
    w=a[0];h=a[1];focal=h*a[2];cam=V(a+3);fw=(V(a+6)-cam).unit();rt=fw.cross({0,1,0}).unit();up=rt.cross(fw);
    nearClip=a[9];key=V(a+10).unit();fill=V(a+13).unit();keycol=V(a+16);fillcol=V(a+19);
    sky=V(a+22);ground=V(a+25);rim=V(a+28);spec=V(a+31);skyr=V(a+34);
    sm=a[37];shadowScale=sm/a[38];shadowO=V(a+39);shadowBias=a[42];shadowSoft=a[43];
    shadowU=key.cross({0,1,0}).unit();shadowV=shadowU.cross(key).unit();
    shadow.assign(sm*sm,-1e7f);
    aoRadius=a[44];aoStrength=a[45];
    nbx=(w+B-1)/B;nby=(h+B-1)/B;bins.resize(nbx*nby);
    frame.assign(w*h,V());depth.assign(w*h,1e6f);
    return R_NilValue;
}
struct LPoint{float x,y,z;};
static void cast(LPoint a,LPoint b,LPoint c){
    float abx=b.x-a.x,aby=b.y-a.y,acx=c.x-a.x,acy=c.y-a.y;
    float D=abx*acy-acx*aby;
    if(fabsf(D)<0.0002f)return;
    int xl=max(0,int(ceilf(min({a.x,b.x,c.x})))),xh=min(sm-1,int(max({a.x,b.x,c.x})));
    int yl=max(0,int(ceilf(min({a.y,b.y,c.y})))),yh=min(sm-1,int(max({a.y,b.y,c.y})));
    if(xl>xh||yl>yh)return;
    D=1/D; float ux=acy*D,uy=-acx*D,vx=-aby*D,vy=abx*D;
    for(int y=yl;y<=yh;y++){
        float u=ux*(xl-a.x)+uy*(y-a.y),v=vx*(xl-a.x)+vy*(y-a.y);
        float* r=shadow.data()+y*sm;
        for(int x=xl;x<=xh;x++,u+=ux,v+=vx)if(u>=0&&v>=0&&u+v<=1)
            r[x]=max(r[x],a.z+(b.z-a.z)*u+(c.z-a.z)*v);
    }
}
static float visibility(V p,float ndl){
    p=p-shadowO;
    float u=p.dot(shadowU)*shadowScale+sm*.5f,v=p.dot(shadowV)*shadowScale+sm*.5f;
    if(u<6||u>=sm-6||v<6||v>=sm-6)return 1;
    float d=p.dot(key)+shadowBias*(1.8f-ndl);
    float f=0;
    for(int t=0;t<9;t++){
        float x=u+((t%3)-1)*shadowSoft,y=v+((t/3)-1)*shadowSoft;
        int i=int(x),j=int(y);x-=i;y-=j;
        const float* a=shadow.data()+j*sm+i;
        f+=(1-y)*((a[0]<d)*(1-x)+(a[1]<d)*x)+y*((a[sm]<d)*(1-x)+(a[sm+1]<d)*x);
    }
    return f/9;
}
static void addtri(int ai,int bi,int ci,int m){
    const Vertex &a=verts[ai],&b=verts[bi],&c=verts[ci];
    if(min({a.d,b.d,c.d})<=0)return;
    float x0=min({a.x,b.x,c.x}),x1=max({a.x,b.x,c.x});
    float y0=min({a.y,b.y,c.y}),y1=max({a.y,b.y,c.y});
    if(x1<0||y1<0||x0>=w||y0>=h)return;
    float dx=b.x-a.x,dy=b.y-a.y,ex=c.x-a.x,ey=c.y-a.y,D=dx*ey-dy*ex;
    if(fabsf(D)<0.0005f)return;
    int k=int(faces.size());D=1/D;
    faces.push_back({ai,bi,ci,m,ey*D,-ex*D,-dy*D,dx*D});
    int xa=max(0,int(x0)/B),xb=min(nbx-1,int(x1)/B),ya=max(0,int(y0)/B),yb=min(nby-1,int(y1)/B);
    for(int y=ya;y<=yb;y++)for(int x=xa;x<=xb;x++)bins[y*nbx+x].push_back(k);
}
extern "C" SEXP grid(SEXP nr,SEXP nc,SEXP wrap,SEXP pos,SEXP col,SEXP uv,SEXP surface){
    int n=asint(nr),m=asint(nc),wr=asint(wrap),base=int(verts.size()),mi=int(mat.size());
    int count=Rf_nrows(pos),cw=Rf_nrows(col),uvl=Rf_nrows(uv);
    if(!count||count%(n*m)||n<2||m<2||!cw||!uvl)Rf_error("Invalid grid");
    const double* P=REAL(pos),*C=REAL(col),*U=REAL(uv);
    Material prop(REAL(surface));mat.push_back(prop);
    bool sh=sm&&prop.casts>0;
    vector<LPoint> proj(sh?count:0);
    verts.resize(base+count);auto v=verts.data()+base;
    for(int i=0;i<count;i++){
        V p{float(P[i]),float(P[i+count]),float(P[i+count*2])};
        int j=i%cw,k=i%uvl;
        V q=p-cam;float z=q.dot(fw);float d=z>nearClip?1/z:-1;
        v[i]={p,V{float(C[j]),float(C[j+cw]),float(C[j+2*cw])},{},w*.5f+q.dot(rt)*d*focal,
              h*.5f-q.dot(up)*d*focal,d,float(U[k]),float(U[k+uvl])};
        if(sh){p=p-shadowO;proj[i]={p.dot(shadowU)*shadowScale+.5f*sm,p.dot(shadowV)*shadowScale+.5f*sm,p.dot(key)};}
    }
    for(int l=0;l<count;l+=m*n)for(int j=0;j<m;j++)for(int i=0;i<n;i++){
        int k=l+j*n+i;
        int jp=j==m-1?(wr&2?1-m:0):1, jm=j==0?(wr&2?m-1:0):-1;
        int ip=i==n-1?(wr&1?1-n:0):1, im=i==0?(wr&1?n-1:0):-1;
        if(prop.light){
            V a=v[k+ip].p-v[k+im].p,b=v[k+jp*n].p-v[k+jm*n].p;
            v[k].n=a.cross(b).unit();
        }
        if(jp&&ip){
            int b=k+ip,c=k+jp*n,d=c+ip;
            if(sh){cast(proj[k],proj[b],proj[c]);cast(proj[c],proj[b],proj[d]);}
            addtri(base+k,base+b,base+c,mi);addtri(base+c,base+b,base+d,mi);
        }
    }
    return R_NilValue;
}
static V shade(const Face &f,float x,float y,float& z){
    auto& a=verts[f.a];auto& b=verts[f.b];auto& c=verts[f.c];
    auto& s=mat[f.mat];
    x-=a.x;y-=a.y;
    float r=f.ax*x+f.ay*y,t=f.bx*x+f.by*y;
    z=1/((1-r-t)*a.d+r*b.d+t*c.d);r*=z*b.d;t*=z*c.d;float u=1-r-t;
    V base=a.c*u+b.c*r+c.c*t;
    if(s.tex){
        float l=tex[s.tex].get(a.u*u+b.u*r+c.u*t,a.v*u+b.v*r+c.v*t);
        base=base*(1+s.amount*l);
    }
    if(!s.light)return base;
    V p=a.p*u+b.p*r+c.p*t;
    V n=(a.n*u+b.n*r+c.n*t).unit(),eye=(cam-p).unit();
    float ndv=n.dot(eye);
    if(ndv<0){ndv=-ndv;n=n*(-1);}
    float nl=n.dot(key),nf=n.dot(fill);
    float vis=1;
    if(s.receives&&nl> -s.wrap)vis=1-s.receives*(1-visibility(p,max(0.f,nl)));
    V light=mix(ground,sky,.5f+n.y*.5f)+keycol*(sat((nl+s.wrap)/(1+s.wrap))*vis)
        +fillcol*sat((nf+s.wrap)/(1+s.wrap));
    V result=base*light.root();
    float edge=sq(sq(1-ndv));
    if(s.shine){
        V reflection=n*(2*ndv)-eye;
        float h1=sat(reflection.dot(key)),h2=sat(reflection.dot(fill));
        V highlights=spec*(powf(h1,s.gloss)*vis)+skyr*(powf(h2,s.gloss*.47f)+sat((reflection.y-.1f)*5)*.19f+edge*.65f);
        result=result+highlights*s.shine;
    }
    if(s.edge)result=result+rim*((.10f+.90f*sat(nl+.34f))*sq(1-ndv)*s.edge*(.4f+.6f*vis));
    return result;
}
static void tile(int x0,int y0,vector<int>& ids){
    if(ids.empty())return;
    int x1=min(x0+B,w),y1=min(y0+B,h);
    struct Pixel{float d[N];int id[N];};
    Pixel samples[B*B];
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
        auto& p=samples[(y-y0)*B+x-x0];
        float d=1/depth[y*w+x];for(int j=0;j<N;j++){p.d[j]=d;p.id[j]=-1;}
    }
    for(int i:ids){
        const Face& f=faces[i];
        const Vertex &a=verts[f.a],&b=verts[f.b],&c=verts[f.c];
        int xl=max(x0,int(min({a.x,b.x,c.x}))),xh=min(x1-1,int(max({a.x,b.x,c.x})));
        int yl=max(y0,int(min({a.y,b.y,c.y}))),yh=min(y1-1,int(max({a.y,b.y,c.y})));
        for(int y=yl;y<=yh;y++){
            Pixel* p=samples+(y-y0)*B+xl-x0;
            for(int x=xl;x<=xh;x++,p++){
                float dx=x-a.x,dy=y-a.y;
                for(int k=0;k<N;k++){
                    float u=f.ax*(dx+sx[k])+f.ay*(dy+sy[k]);
                    float v=f.bx*(dx+sx[k])+f.by*(dy+sy[k]);
                    float d=a.d+u*(b.d-a.d)+v*(c.d-a.d);
                    if(u>=0&&v>=0&&u+v<=1&&d>p->d[k]){p->d[k]=d;p->id[k]=i;}
                }
            }
        }
    }
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
        auto& p=samples[(y-y0)*B+x-x0];int j=y*w+x;
        if((p.id[0]&p.id[1]&p.id[2]&p.id[3])<0)continue;
        V col;float z=depth[j];
        if(p.id[0]==p.id[1]&&p.id[0]==p.id[2]&&p.id[0]==p.id[3]){
            col=shade(faces[p.id[0]],x+.5f,y+.5f,z);
        }else{
            for(int k=0;k<N;k++){
                if(p.id[k]<0){col=col+frame[j];continue;}
                float dz;col=col+shade(faces[p.id[k]],x+sx[k],y+sy[k],dz);z=min(z,dz);
            }
            col=col*.25f;
            // Internal triangle seams share one continuous depth field.
            // Preserve the nearer surface at silhouettes and depth jumps.
            if(p.id[0]>=0&&p.id[1]>=0&&p.id[2]>=0&&p.id[3]>=0){
                float dl=min({p.d[0],p.d[1],p.d[2],p.d[3]});
                if(dl*z>.997f)z=4.f/(p.d[0]+p.d[1]+p.d[2]+p.d[3]);
            }
        }
        depth[j]=z;frame[j]=col;
    }
    ids.clear();
}
static void ambient(float lo,float hi){
    if(!aoStrength)return;
    float u[16],v[16];
    for(int i=0;i<16;i++){
        float a=2.399963f*i,rad=(i+1)/16.f;
        u[i]=cosf(a)*rad;v[i]=sinf(a)*rad;
    }
    for(int y=0;y<h;y++)for(int x=0;x<w;x++){
        int k=y*w+x;float d=depth[k];
        if(d>hi||d<lo)continue;
        float radius=aoRadius*focal/d,sum=0;
        float dx=0,dy=0;
        if(x>0&&x+1<w){
            float a=d-depth[k-1],b=depth[k+1]-d;dx=fabsf(a)<fabsf(b)?a:b;
        }
        if(y>0&&y+1<h){
            float a=d-depth[k-w],b=depth[k+w]-d;dy=fabsf(a)<fabsf(b)?a:b;
        }
        float zscale=focal/d;
        for(int i=0;i<16;i++){
            int ox=int(roundf(u[i]*radius)),oy=int(roundf(v[i]*radius));
            if(x+ox<0||x+ox>=w||y+oy<0||y+oy>=h)continue;
            float dz=d-depth[k+ox+w*oy];
            float delta=dz+dx*ox+dy*oy;
            float dist=sqrtf(sq(ox/zscale)+sq(oy/zscale)+sq(dz));
            sum+=sat((delta*.85f-.001f)/(dist+.001f)-.08f)*sat(1.18f-dist/aoRadius);
        }
        frame[k]=frame[k]*(1-aoStrength*sum/16);
    }
}
static void blur(vector<V>& im,int width,int height,int r,int steps){
    if(!r)return;
    vector<V> tmp(im.size());float div=1.f/(2*r+1);
    for(int p=0;p<steps;p++){
        for(int y=0;y<height;y++){
            V s;int k=y*width;
            for(int i=-r;i<=r;i++)s=s+im[k+min(width-1,max(0,i))];
            for(int x=0;x<width;x++){
                tmp[k+x]=s*div;
                s=s+im[k+min(width-1,x+r+1)]-im[k+max(0,x-r)];
            }
        }
        for(int x=0;x<width;x++){
            V s;
            for(int i=-r;i<=r;i++)s=s+tmp[x+min(height-1,max(0,i))*width];
            for(int y=0;y<height;y++){
                im[x+y*width]=s*div;
                s=s+tmp[x+min(height-1,y+r+1)*width]-tmp[x+max(0,y-r)*width];
            }
        }
    }
}
extern "C" SEXP finishlayer(SEXP args){
    auto a=REAL(args);
    for(int y=0;y<nby;y++)for(int x=0;x<nbx;x++)tile(x*B,y*B,bins[y*nbx+x]);
    if(a[1]>a[0])ambient(a[0],a[1]);
    blur(frame,w,h,a[2],a[3]);
    if(a[4])std::fill(depth.begin(),depth.end(),1e6f);
    faces.clear();verts.clear();mat.clear();
    return R_NilValue;
}
extern "C" SEXP discs(SEXP arr){
    int n=Rf_nrows(arr);
    for(int k=0;k<n;k++){
        const double* a=REAL(arr)+k;
        V p{float(a[0]),float(a[n]),float(a[2*n])};V c{float(a[3*n]),float(a[4*n]),float(a[5*n])};
        V d=p-cam;float z=d.dot(fw);if(z<=nearClip)continue;
        float x=w*.5f+d.dot(rt)*focal/z,y=h*.5f-d.dot(up)*focal/z;
        float rx=a[6*n]*focal/z,ry=a[7*n]*focal/z,alpha=a[8*n],soft=a[9*n],add=a[10*n];
        if(rx<=0||ry<=0||alpha<=0)continue;
        int xl=max(0,int(x-rx-1)),xh=min(w-1,int(x+rx+1));
        int yl=max(0,int(y-ry-1)),yh=min(h-1,int(y+ry+1));
        float fall=max(1.f/max(.1f,min(rx,ry)),soft);
        for(int j=yl;j<=yh;j++)for(int i=xl;i<=xh;i++){
            int id=j*w+i;if(depth[id]<z)continue;
            float r=sq((i+.5f-x)/rx)+sq((j+.5f-y)/ry);
            float t=sat((1-r)/fall);t=t*t*(3-2*t)*alpha;
            frame[id]=frame[id]*(1-(1-add)*t)+c*t;
        }
    }
    return R_NilValue;
}
static inline unsigned char byte(float x,float knee){
    if(x>knee)x=knee+(x-knee)*(1-knee)/(x+1-2*knee);
    return (unsigned char)(int(sat(x)*255+.5f));
}
extern "C" SEXP outputframe(SEXP args){
    auto a=REAL(args);float threshold=a[0],bloom=a[1],vignette=a[3],grain=a[4],knee=a[5];
    int s=6,ww=(w+s-1)/s,hh=(h+s-1)/s;
    vector<V> bright(ww*hh);
    for(int y=0;y<h;y++)for(int x=0;x<w;x++){
        V c=frame[y*w+x];float b=sat((c.dot({.27f,.62f,.11f})-threshold)*3);
        int k=x/s+y/s*ww;bright[k]=bright[k]+c*(b/(s*s));
    }
    blur(bright,ww,hh,max(1,int(h*a[2]/s)),3);
    vector<unsigned char> row(w*3);
    uint32_t seed=7919;
    for(int y=0;y<h;y++){
        float v=(y+.5f)/s-.5f;int j=max(0,int(v));float fy=max(0.f,v-j);
        auto p=bright.data()+j*ww,q=bright.data()+min(hh-1,j+1)*ww;
        for(int x=0;x<w;x++){
            float u=(x+.5f)/s-.5f;int i=max(0,int(u));float fx=max(0.f,u-i);
            int k=min(ww-1,i+1);
            V b=mix(mix(p[i],p[k],fx),mix(q[i],q[k],fx),fy);
            float g=1-vignette*(sq((2.f*x/w-1))+sq((2.f*y/h-1)));
            seed^=seed<<13;seed^=seed>>17;seed^=seed<<5;
            float noise=(float(seed)*2.3283064e-10f-.5f)*grain;
            V c=(frame[y*w+x]+b*bloom)*g+V{noise,noise,noise};
            row[x*3]=byte(c.x,knee);row[x*3+1]=byte(c.y,knee);row[x*3+2]=byte(c.z,knee);
        }
        if(fwrite(row.data(),1,row.size(),stdout)!=row.size())Rf_error("Broken output pipe");
    }
    fflush(stdout);
    return R_NilValue;
}
