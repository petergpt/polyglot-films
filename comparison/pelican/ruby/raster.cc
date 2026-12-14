// General purpose, CPU-only, indexed triangle rasterizer. Input matrices,
// lights, environment, surfaces and lens settings are provided by the caller.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <vector>
using namespace std;
struct V {
  float x,y,z;
  V operator+(V a)const{return {x+a.x,y+a.y,z+a.z};}
  V operator-(V a)const{return {x-a.x,y-a.y,z-a.z};}
  V operator*(V a)const{return {x*a.x,y*a.y,z*a.z};}
  V operator*(float a)const{return {x*a,y*a,z*a};}
  float dot(V a)const{return x*a.x+y*a.y+z*a.z;}
  float mag()const{return dot(*this);}
  V unit()const{return *this*(1.f/sqrtf(max(mag(),1e-14f)));}
};
inline float sat(float x){return min(max(x,0.f),1.f);}
inline float cube(float x){return x*x*x;}
inline V mix(V a,V b,float f){return a+(b-a)*f;}
inline float pow2(float x){return x*x;}
inline V upper(V a,float l){return {max(a.x,l),max(a.y,l),max(a.z,l)};}
struct M {
  V x,y,z;
  V mul(V a) const{return x*a.x+y*a.y+z*a.z;}
  V dot(V a) const{return {a.dot(x),a.dot(y),a.dot(z)};}
};
struct Vertex {V p,n,c;float u,v;};
struct Tri {int a,b,c;};
struct Mesh {vector<Vertex> v;vector<Tri> t;};
static vector<Mesh> mesh;
struct Tex {
  vector<vector<float>> maps;
  int size;
  inline float at(float u,float v,int level) const {
    int l=min(int(maps.size())-1,max(0,level));
    int w=size>>l,mask=w-1;
    const float *d=maps[l].data();
    float x=u*w,y=v*w;
    int i=floorf(x),j=floorf(y);
    float a=x-i,b=y-j;
    int x0=i&mask,x1=(i+1)&mask,y0=(j&mask)*w,y1=((j+1)&mask)*w;
    return ((1-a)*d[y0+x0]+a*d[y0+x1])*(1-b)+((1-a)*d[y1+x0]+a*d[y1+x1])*b;
  }
};
static vector<Tex> tex;
extern "C" void geometry(int id,int nv,int ni,const Vertex* pv,const Tri* pt){
  if(mesh.size()<=id)mesh.resize(id+1);
  mesh[id].v.assign(pv,pv+nv);
  mesh[id].t.assign(pt,pt+ni);
  if(nv>0&&pv[0].n.mag()<.1f){
    auto &v=mesh[id].v;
    for(auto t:mesh[id].t){
      V a=v[t.b].p-v[t.a].p,b=v[t.c].p-v[t.a].p;
      V q={a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x};
      v[t.a].n=v[t.a].n+q;v[t.b].n=v[t.b].n+q;v[t.c].n=v[t.c].n+q;
    }
  }
}
extern "C" void texture(int id,int n,const float* data){
  if(tex.size()<=id)tex.resize(id+1);
  auto& t=tex[id];t.maps.clear();t.size=n;
  t.maps.emplace_back(data,data+n*n);
  while(n>1){
    vector<float> d(n*n/4); auto &s=t.maps.back();
    for(int j=0;j<n/2;j++)for(int i=0;i<n/2;i++){
      int a=2*j*n+2*i;d[j*n/2+i]=(s[a]+s[a+1]+s[a+n]+s[a+n+1])*.25f;
    }
    t.maps.push_back(std::move(d));n/=2;
  }
}
struct Params {
  V eye; M basis; float focal;
  V sun,suncolor,sky,ground,fill,fillcolor,edge,air;
  float fogstart,fog;
  V shadowcenter;M shadow; float shadowspan,shadowpixels,bias,penumbra;
  float aperture,focus,blurstart,blurmax,ao,ao_radius,bloom,knee,vignette,grain;
};
struct Instance {
  float model;V center; M local,normal;V color;
  float gloss,spec,fuzz,emit,cast,receive,occlusion,metal,pattern,contrast;
};
constexpr int TILE=48;
struct Screen {V p,n,c;float u,v;};
struct Face {int i,j,k,material;};
struct Pixel {V c;float depth;};
struct Guide {int8_t x,y,z;uint8_t ao;};
struct Frame {
  int w,h,nx,ny,s;
  const Params &g;
  const Instance* objects;
  vector<vector<int>> bins;
  vector<Face> faces;
  vector<Screen> vertices;
  vector<Pixel> pixels;
  vector<Guide> guides;
  vector<float> shadow;
  Frame(int W,int H,const Params &p,const Instance *items):w(W),h(H),nx((W+TILE-1)/TILE),ny((H+TILE-1)/TILE),s(int(p.shadowpixels)),g(p),objects(items),
   bins(nx*ny),pixels(w*h),guides(w*h),shadow(s*s,-1e6f) {}
  void shadowdraw(V a,V b,V c){
    V p=b-a,q=c-a;
    float d=p.x*q.y-p.y*q.x;
    if(fabsf(d)<1e-6f)return;
    int x0=max(0,int(min({a.x,b.x,c.x}))),x1=min(s-1,int(max({a.x,b.x,c.x})));
    int y0=max(0,int(min({a.y,b.y,c.y}))),y1=min(s-1,int(max({a.y,b.y,c.y})));
    float dx=q.y/d,dy=-q.x/d,ex=-p.y/d,ey=p.x/d;
    for(int y=y0;y<=y1;y++){
      float ay=y-a.y;
      for(int x=x0;x<=x1;x++){
        float ax=x-a.x,i=dx*ax+dy*ay,j=ex*ax+ey*ay;
        if(i>=0&&j>=0&&i+j<=1){
          float &z=shadow[y*s+x];z=max(z,a.z+i*p.z+j*q.z);
        }
      }
    }
  }
  void setup(int n){
    vector<V> light;
    int maxv=0;
    for(int i=0;i<n;i++)maxv+=mesh[int(objects[i].model)].v.size();
    vertices.reserve(maxv);faces.reserve(maxv*2);
    float ss=s/g.shadowspan;
    for(int i=0;i<n;i++){
      auto &o=objects[i];auto &m=mesh[int(o.model)];
      int base=vertices.size();bool cast=o.cast>0;
      if(cast)light.resize(m.v.size());
      vertices.resize(base+m.v.size());
      for(int k=0;k<m.v.size();k++){
        auto &v=m.v[k];V world=o.local.mul(v.p)+o.center;
        V eye=g.basis.dot(world-g.eye);
        float iz=1.f/eye.z;
        V pt={eye.x*iz*g.focal+.5f*w,-eye.y*iz*g.focal+.5f*h,iz};
        vertices[base+k]={pt,o.normal.mul(v.n).unit(),v.c*o.color,v.u,v.v};
        if(cast){
          V a=g.shadow.dot(world-g.shadowcenter);
          light[k]={a.x*ss+s*.5f,a.y*ss+s*.5f,a.z};
        }
      }
      for(auto t:m.t){
        if(cast)shadowdraw(light[t.a],light[t.b],light[t.c]);
        V a=vertices[base+t.a].p,b=vertices[base+t.b].p,c=vertices[base+t.c].p;
        if(a.z<=0||b.z<=0||c.z<=0)continue;
        float x0=max(0.f,min({a.x,b.x,c.x})),x1=min(float(w-1),max({a.x,b.x,c.x}));
        float y0=max(0.f,min({a.y,b.y,c.y})),y1=min(float(h-1),max({a.y,b.y,c.y}));
        if(x0>=w||x1<0||y0>=h||y1<0)continue;
        int f=faces.size();
        faces.push_back({base+t.a,base+t.b,base+t.c,i});
        for(int y=int(y0)/TILE;y<=int(y1)/TILE;y++)
          for(int x=int(x0)/TILE;x<=int(x1)/TILE;x++)bins[y*nx+x].push_back(f);
      }
    }
  }
  float visibility(V world,V normal,float nl)const{
    V p=g.shadow.dot(world-g.shadowcenter+normal*(g.bias*(1.f-nl)));
    float x=p.x*s/g.shadowspan+s*.5f,y=p.y*s/g.shadowspan+s*.5f;
    float r=g.penumbra;
    if(x<r+1||y<r+1||x>=s-2-r||y>=s-2-r)return 1;
    float test=p.z+g.bias;
    float total=0;
    for(int j=-1;j<=1;j++){
      float by=y+j*r;int y0=int(by);float v=by-y0;
      for(int i=-1;i<=1;i++){
        float bx=x+i*r;int x0=int(bx);float u=bx-x0;
        const float *a=&shadow[y0*s+x0];
        total+=((a[0]<test)*(1-u)+(a[1]<test)*u)*(1-v)+((a[s]<test)*(1-u)+(a[s+1]<test)*u)*v;
      }
    }
    return total*(1.f/9);
  }
  struct Fragment {V color,n;float depth,occ;};
  Fragment shade(int idx,float x,float y) const {
    auto f=faces[idx];auto &a=vertices[f.i],&b=vertices[f.j],&c=vertices[f.k];auto &o=objects[f.material];
    V p=b.p-a.p,q=c.p-a.p;
    float d=p.x*q.y-p.y*q.x,ax=x-a.p.x,ay=y-a.p.y;
    float i=(ax*q.y-ay*q.x)/d,j=(ay*p.x-ax*p.y)/d;
    float depth=1.f/(a.p.z+i*p.z+j*q.z);
    i*=b.p.z*depth;j*=c.p.z*depth;float k=1.f-i-j;
    V color=a.c*k+b.c*i+c.c*j;
    if(o.pattern>=0){
      auto &map=tex[int(o.pattern)];
      float u=a.u*k+b.u*i+c.u*j,v=a.v*k+b.v*i+c.v*j;
      float du=b.u-a.u,dv=b.v-a.v,eu=c.u-a.u,ev=c.v-a.v;
      float mx=max({fabsf(du*q.y-eu*p.y),fabsf(dv*q.y-ev*p.y),fabsf(eu*p.x-du*q.x),fabsf(ev*p.x-dv*q.x)});
      float lod=mx*map.size/fabsf(d);
      int level=lod<1.75f ? 0 : int(log2f(lod)+.12f);
      color=color*(1.f+map.at(u,v,level)*o.contrast);
    }
    if(o.emit>=1 && !g.fog)return {color*o.emit,{},depth,0};
    V normal=(a.n*k+b.n*i+c.n*j).unit();
    V delta=g.basis.mul({(x-.5f*w)/g.focal,(.5f*h-y)/g.focal,1.f});
    V world=delta*depth+g.eye;
    V view=delta.unit()*-1.f;
    float nv=normal.dot(view);
    if(nv<0){normal=normal*-1.f;nv=-nv;}
    if(o.emit<1){
      float nl=normal.dot(g.sun),nf=normal.dot(g.fill);
      float vis=o.receive>0&&nl>-.33f?visibility(world,normal,nl):1.f;
      float sun=sat((nl+.31f)*.78f)*vis;
      V amb=mix(g.ground,g.sky,.5f*normal.y+.5f)+g.fillcolor*sat(nf*.88f+.12f);
      V light=amb+g.suncolor*sun;
      float rim=cube(1.f-nv)*sat((.48f+nl)*1.45f);
      V result=color*(light*(1.f-o.emit)+V{1,1,1}*o.emit);
      result=result+g.edge*((rim+.14f*sat(nl)*sat(nl))*o.fuzz*(.5f+.5f*vis));
      if(o.spec>0.f){
        float sunshine=powf(sat(normal.dot((view+g.sun).unit())),o.gloss);
        float soft=powf(sat(normal.dot((view+g.fill).unit())),o.gloss*.38f);
        float r=normal.y*(2.f*nv)-view.y;
        float band=sat(1.f-abs(r-.13f)*8.f);
        V reflected=g.sky*(.58f+max(0.f,r)*.55f+band*.72f)+g.edge*(sat(-r)*.27f);
        result=result+ (g.edge*(sunshine*vis*1.7f)+g.sky*(.44f*soft)+reflected*(.18f*cube(1.f-nv)))*o.spec;
        if(o.metal>0)result=mix(result,result*reflected+reflected*color*.4f,o.metal);
      }
      color=result;
    }else color=color*o.emit;
    float fog=sat((depth-g.fogstart)*g.fog);
    color=mix(color,g.air,fog);
    return {color,normal,depth,o.occlusion};
  }
  template<int N>void tile(int tx,int ty,const float* X,const float* Y){
    float z[TILE*TILE*N];
    int id[TILE*TILE*N];
    int x0=tx*TILE,y0=ty*TILE,tw=min(TILE,w-x0),th=min(TILE,h-y0);
    fill_n(z,N*TILE*th,0.f);fill_n(id,N*TILE*th,-1);
    for(int f:bins[ty*nx+tx]){
      Face t=faces[f];auto a=vertices[t.i].p,b=vertices[t.j].p,c=vertices[t.k].p;
      int l=max(x0,int(min({a.x,b.x,c.x}))),r=min(x0+tw-1,int(max({a.x,b.x,c.x})));
      int u=max(y0,int(min({a.y,b.y,c.y}))),v=min(y0+th-1,int(max({a.y,b.y,c.y})));
      V p=b-a,q=c-a;
      float d=p.x*q.y-p.y*q.x;
      if(fabsf(d)<1e-7f)continue;
      float dx=q.y/d,dy=-q.x/d,ex=-p.y/d,ey=p.x/d;
      for(int y=u;y<=v;y++){
        for(int x=l;x<=r;x++){
          int pix=((y-y0)*TILE+(x-x0))*N;
          for(int h=0;h<N;h++){
            float ax=(x-a.x)+X[h],ay=(y-a.y)+Y[h];
            float i=dx*ax+dy*ay,j=ex*ax+ey*ay;
            float iz=a.z+i*p.z+j*q.z;
            if(i>=-1e-6f&&j>=-1e-6f&&i+j<=1.000001f&&iz>z[pix+h]){
              z[pix+h]=iz;id[pix+h]=f;
            }
          }
        }
      }
    }
    for(int y=0;y<th;y++)for(int x=0;x<tw;x++){
      int px=(y*TILE+x)*N;
      V sum={},no={};float occ=0,dep=1e6f;int used=0;
      for(int i=0;i<N;i++)if(!(used&(1<<i))&&id[px+i]>=0){
        int m=1;float sx=X[i],sy=Y[i];
        for(int j=i+1;j<N;j++)if(id[px+i]==id[px+j]){
          used|=1<<j;m++;sx+=X[j];sy+=Y[j];
        }
        auto fragment=shade(id[px+i],x0+x+sx/m,y0+y+sy/m);
        sum=sum+fragment.color*float(m);
        if(fragment.depth<dep){
          dep=fragment.depth;no=g.basis.dot(fragment.n);occ=fragment.occ;
        }
      }
      int k=(y+y0)*w+x+x0;
      pixels[k]={sum*(1.f/N),dep};
      guides[k]={int8_t(no.x*126),int8_t(no.y*126),int8_t(no.z*126),uint8_t(sat(occ)*255.f)};
    }
  }
  void contacts(){
    V taps[16];
    for(int i=0;i<16;i++){
      float r=.06f+.94f*pow2((i+.5f)/16.f);
      taps[i]={r*cosf(i*2.4f),r*sinf(i*2.4f),0};
    }
    for(int y=0;y<h;y++)for(int x=0;x<w;x++){
      int k=y*w+x;Guide guide=guides[k];
      if(!guide.ao)continue;
      V n={guide.x/126.f,guide.y/126.f,guide.z/126.f};
      float depth=pixels[k].depth;
      float dp=depth/g.focal,inv=1.f/g.ao_radius;
      float r=g.ao_radius/dp;
      float shade=0.f;
      float nx=(x-.5f*w)/g.focal,ny=(.5f*h-y)/g.focal;
      for(auto tap:taps){
        int dx=int(roundf(tap.x*r)),dy=int(roundf(tap.y*r));
        if(x+dx<0||y+dy<0||x+dx>=w||y+dy>=h)continue;
        float dz=pixels[k+dy*w+dx].depth-depth;
        if(fabsf(dz)>g.ao_radius)continue;
        V v={dx*dp+nx*dz,-dy*dp+ny*dz,dz};
        float len=sqrtf(v.mag()+.000001f);
        shade+=sat((v.dot(n)-.0015f)/len-.065f)*sat(1-len*inv);
      }
      float amount=sat(shade*g.ao*(guide.ao/255.f)*(1.f/16));
      pixels[k].c=pixels[k].c*(1.f-amount);
    }
  }
  void blur(){
    int D=w<1200?1:w<2400?2:3;
    int a=(w+D-1)/D,b=(h+D-1)/D;
    vector<Pixel> tmp(a*b);vector<V> out(a*b);
    float far=g.focus+g.blurstart;
    for(int j=0;j<b;j++)for(int i=0;i<a;i++){
      V sum={};float count=0;
      for(int y=j*D;y<min(h,j*D+D);y++)for(int x=i*D;x<min(w,i*D+D);x++){
        auto p=pixels[y*w+x];
        if(p.depth>far){sum=sum+p.c;count+=1;}
      }
      tmp[j*a+i]={sum,count};
    }
    int r=max(1,int(g.blurmax/D));
    for(int j=0;j<b;j++)for(int i=0;i<a;i++){
      V sum={};float count=0;
      for(int x=max(0,i-r);x<=min(a-1,i+r);x++){
        auto p=tmp[j*a+x];sum=sum+p.c;count+=p.depth;
      }
      out[j*a+i]=count>0?sum*(1.f/count):V{};
    }
    for(int j=0;j<b;j++)for(int i=0;i<a;i++){
      V sum={};float count=0;
      for(int y=max(0,j-r);y<=min(b-1,j+r);y++){
        auto c=out[y*a+i];if(c.mag()>0){sum=sum+c;count++;}
      }
      tmp[j*a+i].c=count>0?sum*(1.f/count):V{};
    }
    for(int y=0;y<h;y++)for(int x=0;x<w;x++){
      auto &p=pixels[y*w+x];
      if(p.depth<=far)continue;
      float u=max(0.f,(x-.5f*(D-1))/D),v=max(0.f,(y-.5f*(D-1))/D);
      int i=int(u),j=int(v),i1=min(a-1,i+1),j1=min(b-1,j+1);
      V c=mix(mix(tmp[j*a+i].c,tmp[j*a+i1].c,u-i),mix(tmp[j1*a+i].c,tmp[j1*a+i1].c,u-i),v-j);
      if(c.mag()>0)p.c=mix(p.c,c,sat((p.depth-far)*g.aperture));
    }
  }
  static float film(float x,float knee){
    float high=max(x-knee,0.f);return min(x,knee)+high*(1.f-knee)/(1.f-knee+high);
  }
  void finish(uint8_t *rgb){
    int D=max(3,w/180),a=(w+D-1)/D,b=(h+D-1)/D;
    vector<V> img(a*b),tmp(a*b);
    for(int y=0;y<h;y++)for(int x=0;x<w;x++){
      V v=pixels[y*w+x].c;
      int i=(y/D)*a+x/D;
      img[i]=img[i]+upper(v-V{.83f,.83f,.83f},0.f)*(1.f/(D*D));
    }
    for(int pass=0;pass<3;pass++){
      int r=pass+2;
      for(int y=0;y<b;y++)for(int x=0;x<a;x++){
        V s={};
        for(int i=-r;i<=r;i++)s=s+img[y*a+min(a-1,max(x+i,0))];
        tmp[y*a+x]=s*(1.f/(2*r+1));
      }
      for(int y=0;y<b;y++)for(int x=0;x<a;x++){
        V s={};
        for(int i=-r;i<=r;i++)s=s+tmp[min(b-1,max(y+i,0))*a+x];
        img[y*a+x]=s*(1.f/(2*r+1));
      }
    }
    uint32_t seed=456789123;
    for(int y=0;y<h;y++)for(int x=0;x<w;x++){
      float u=max(0.f,(x+.5f)/D-.5f),v=max(0.f,(y+.5f)/D-.5f);
      int i=int(u),j=int(v),i1=min(a-1,i+1),j1=min(b-1,j+1);
      V glow=mix(mix(img[j*a+i],img[j*a+i1],u-i),mix(img[j1*a+i],img[j1*a+i1],u-i),v-j);
      float vig=1.f-g.vignette*(pow2((x-w*.5f)/w)+pow2((y-h*.5f)/h));
      V c=(pixels[y*w+x].c+glow*g.bloom)*vig;
      seed^=seed<<13;seed^=seed>>17;seed^=seed<<5;
      float noise=(int(seed&65535)-32768)*(g.grain/65536);
      *rgb++=uint8_t(sat(film(c.x,g.knee)+noise)*255.f+.5f);
      *rgb++=uint8_t(sat(film(c.y,g.knee)+noise)*255.f+.5f);
      *rgb++=uint8_t(sat(film(c.z,g.knee)+noise)*255.f+.5f);
    }
  }
  void render(int n,uint8_t *rgb){
    setup(n);
    const float x4[]={.375f,.875f,.125f,.625f},y4[]={.125f,.375f,.625f,.875f};
    for(int y=0;y<ny;y++)for(int x=0;x<nx;x++)tile<4>(x,y,x4,y4);
    contacts();
    if(g.aperture>0)blur();
    finish(rgb);
  }
};
extern "C" void raster(int w,int h,int count,const Params* g,const Instance* o,uint8_t *rgb){
  Frame(w,h,*g,o).render(count,rgb);
}
