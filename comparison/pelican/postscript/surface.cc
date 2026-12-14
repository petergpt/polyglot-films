// A miniature immediate-mode renderer. Input is a stream of mathematical
// surfaces and rendering state. No clock, hierarchy or scene is known here.
#include <vector>
#include <algorithm>
#include <cstdlib>
#include <cstdio>
#include <cmath>
#include <cstdint>
using namespace std;
constexpr float pi=3.14159265359f;
struct V{
 float x,y,z;
 V operator+(V b)const{return {x+b.x,y+b.y,z+b.z};}
 V operator-(V b)const{return {x-b.x,y-b.y,z-b.z};}
 V operator-()const{return {-x,-y,-z};}
 V operator*(V b)const{return {x*b.x,y*b.y,z*b.z};}
 V operator*(float s)const{return {x*s,y*s,z*s};}
 V operator/(float s)const{return *this*(1/s);}
};
float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
V cross(V a,V b){return {a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x};}
V unit(V v){return v*(1/sqrtf(max(1e-21f,dot(v,v))));}
float sat(float x){return max(0.f,min(1.f,x));}
V mix(V a,V b,float t){return a+(b-a)*t;}
V color(int hex){return V{float(hex>>16&255),float(hex>>8&255),float(hex&255)}*(1.f/255.f);}
struct Input{
 int c=32;
 void skip(){while(c>=0&&c<=32)c=getchar_unlocked();}
 int cmd(){skip();int r=c;c=getchar_unlocked();return r;}
 float f(){
  skip();bool neg=c=='-';if(neg||c=='+')c=getchar_unlocked();
  if(!(c>='0'&&c<='9')&&c!='.'){fprintf(stderr,"Missing numeric argument (%c)\n",c);exit(2);}
  int n=0;while(c>='0'&&c<='9'){n=n*10+c-'0';c=getchar_unlocked();}
  float v=n;
  if(c=='.'){float k=.1f;c=getchar_unlocked();while(c>='0'&&c<='9'){v+=(c-'0')*k;k*=.1f;c=getchar_unlocked();}}
  if(c=='e'||c=='E'){c=getchar_unlocked();v*=powf(10,f());}
  return neg?-v:v;
 }
 V vec(){return {f(),f(),f()};} V col(){return color((int)f());}
} in;
struct Material{V base; float gloss,power,metal,edge; int flags; float freq,tilt,amplitude;};
struct Vertex{V p,n,c,s;float u,v;};
struct Tri{int a,b,c,m;};
struct Ring{V p,u,v,c;};
struct Gradient{float f;V c;};
struct Spot{V dir,c;float r0,r1,soft;};
struct Camera{
 V eye,right,up,forward;float scale,cx,cy;
 void init(V e,V target,V h,float w,float ht,float vertical,bool persp){
  eye=e;V d=target-eye;
  forward=unit(d);right=unit(cross(forward,h));up=cross(right,forward);
  cx=w*.5f;cy=ht*.5f;scale=ht/vertical*(persp?sqrtf(dot(d,d)):1.f);
 }
 V project(V p,bool persp=true)const{
  V d=p-eye;float z=dot(d,forward);float k=persp?scale/max(.01f,z):scale;
  return {cx+dot(d,right)*k,cy-dot(d,up)*k,z};
 }
 V ray(float x,float y)const{return unit(forward+(right*(x-cx)-up*(y-cy))/scale);}
} camera,light;
constexpr int B=32;
int W,H,tilesX,tilesY,dim;
vector<Vertex> verts;
vector<Tri> tris;
vector<Material> mats;
vector<vector<int>> tiles;
vector<float> zmap,depth;
vector<V> paint;
vector<unsigned char> pixels;
vector<Gradient> sky;
vector<Spot> spots;
struct Weight{V pos,u,v,amount;};
vector<Weight> weights;
V inverse(V a){return a/dot(a,a);}
V keyDir,key,fillDir,fillLight,topLight,lowLight,rim,fog;
float fogStart,fogEnd,threshold,glow,vignette,noise,ambientOccl,shadowStrength;
int active=0;
int point(V p,V n,V col,float u=0,float v=0){
 verts.push_back({p,n,col,camera.project(p),u,v});return int(verts.size()-1);
}
void tri(int a,int b,int c){
 const V sa=verts[a].s,sb=verts[b].s,sc=verts[c].s;
 if(min({sa.z,sb.z,sc.z})<.02f)return;
 int l=max(0,int(floorf(min({sa.x,sb.x,sc.x})))),r=min(W-1,int(max({sa.x,sb.x,sc.x})));
 int t=max(0,int(floorf(min({sa.y,sb.y,sc.y})))),bot=min(H-1,int(max({sa.y,sb.y,sc.y})));
 if(l>r||t>bot)return;
 int id=tris.size();
 tris.push_back({a,b,c,active});
 for(int j=t/B;j<=bot/B;j++) for(int i=l/B;i<=r/B;i++)tiles[j*tilesX+i].push_back(id);
}
void quad(int a,int b,int c,int d){tri(a,b,c);tri(a,c,d);}
void grid(int m,int n,int start,bool periodic=false,bool calculate=true){
 for(int j=0;j<n;j++) for(int i=0;i<m;i++){
  int s=start+j*m+i;
  if(calculate){
   V dx=verts[s+(i<m-1?1:periodic?2-m:0)].p-verts[s-(i>0?1:periodic?2-m:0)].p;
   V dy=verts[s+(j<n-1?m:0)].p-verts[s-(j>0?m:0)].p;
   verts[s].n=unit(cross(dx,dy));
  }
  if(i&&j)quad(s-m-1,s-m,s,s-1);
 }
}
V spline(V a,V b,V c,V d,float t){
 return b+((c-a)+((a*2-b*5+c*4-d)+(b*3-a-c*3+d)*t)*t)*(.5f*t);
}
struct Curve{float cs,sn;};
vector<Curve> circles[257];
const vector<Curve>& circle(int m){
 auto &r=circles[m];
 if(r.empty()){
  for(int i=0;i<m;i++){float f=i*2*pi/m;r.push_back({cosf(f),sinf(f)});}
  r.push_back(r[0]);
 }
 return r;
}
void mesh(){
 int m=in.f(),n=in.f(),start=verts.size();
 for(int j=0;j<n;j++) for(int i=0;i<m;i++){
  V p=in.vec();int c=in.f();point(p,{},c<0?mats[active].base:color(c),float(i)/(m-1),float(j)/(n-1));
 }
 grid(m,n,start);
}
void loft(){
 int m=in.f(),q=in.f(),count=in.f(),s=verts.size();
 if(m<3||m>256||q<1||count<2){fprintf(stderr,"Invalid surface %d %d %d\n",m,q,count);exit(2);}
 vector<Ring> rings;rings.reserve(count);
 for(int i=0;i<count;i++){
  V p=in.vec(),a=in.vec(),b=in.vec();int c=in.f();
  rings.push_back({p,a,b,c<0?mats[active].base:color(c)});
 }
 auto &cs=circle(m);int n=q*(count-1)+1;
 for(int j=0;j<n;j++){
  int h=min(j/q,count-2);float t=float(j-h*q)/q;
  auto &a=rings[max(0,h-1)],&b=rings[h],&c=rings[h+1],&d=rings[min(h+2,count-1)];
  V p=spline(a.p,b.p,c.p,d.p,t),u=spline(a.u,b.u,c.u,d.u,t),v=spline(a.v,b.v,c.v,d.v,t);
  V tint=mix(b.c,c.c,t);
  for(int i=0;i<=m;i++)point(p+u*cs[i].cs+v*cs[i].sn,{},tint,cs[i].cs,float(j)/(n-1));
 }
 grid(m+1,n,s,true);
}
void ball(){
 int m=in.f(),n=max(3,(m+1)/2),s=verts.size();V p=in.vec(),a=in.vec(),b=in.vec(),c=in.vec();
 V ca=cross(b,c),cb=cross(c,a),cc=cross(a,b);
 auto &cs=circle(m);
 for(int j=0;j<=n;j++){
  float t=pi*(float(j)/n-.5f),k=cosf(t),y=sinf(t);
  for(int i=0;i<=m;i++){
   float x=cs[i].cs*k,z=cs[i].sn*k;
   point(p+a*x+b*y+c*z,unit(ca*x+cb*y+cc*z),mats[active].base,x,y);
  }
 }
 grid(m+1,n+1,s,true,false);
}
void rod(){
 int m=in.f();V p=in.vec(),q=in.vec();float ra=in.f(),rb=in.f();
 V w=unit(q-p),u=unit(cross(w,fabsf(w.y)<.7f?V{0,1,0}:V{1,0,0})),v=cross(w,u);
 V tilt=w*((ra-rb)/sqrtf(max(1e-12f,dot(q-p,q-p))));
 auto &cs=circle(m);V col=mats[active].base;
 int l=point(p,-w,col),r=point(q,w,col);
 for(int i=0;i<=m;i++){
  V dir=u*cs[i].cs+v*cs[i].sn,a=p+dir*ra,b=q+dir*rb,n=unit(dir+tilt);
  int s=point(a,n,col);point(b,n,col);point(a,-w,col);point(b,w,col);
  if(i){quad(s-4,s-3,s+1,s);tri(l,s-2,s+2);tri(r,s-1,s+3);}
 }
}
void torus(){
 int m=in.f(),n=in.f(),s=verts.size();V p=in.vec(),u=in.vec(),v=in.vec();
 float r=in.f(),h=in.f();V w=unit(cross(u,v));
 auto &cs=circle(m);auto &ct=circle(n);
 for(int j=0;j<=m;j++){
  V d=u*cs[j].cs+v*cs[j].sn,axis=unit(d);
  for(int i=0;i<=n;i++){
   V off=axis*(ct[i].cs*r)+w*(ct[i].sn*h);
   V nn=unit(axis*(ct[i].cs*h)+w*(ct[i].sn*r));
   point(p+d+off,nn,mats[active].base,ct[i].cs,float(j)/m);
  }
 }
 grid(n+1,m+1,s,true,false);
}
void shadows(){
 zmap.assign(dim*dim,1e10f);
 vector<V> screen;screen.reserve(verts.size());
 for(auto &v:verts)screen.push_back(light.project(v.p,false));
 for(auto& t:tris){
  if(!(mats[t.m].flags&1))continue;
  V a=screen[t.a],b=screen[t.b],c=screen[t.c];
  int l=max(0,int(min({a.x,b.x,c.x}))),r=min(dim-1,int(max({a.x,b.x,c.x})));
  int u=max(0,int(min({a.y,b.y,c.y}))),d=min(dim-1,int(max({a.y,b.y,c.y})));
  if(l>r||u>d)continue;
  V p=b-a,q=c-a;float area=p.x*q.y-p.y*q.x;
  if(fabsf(area)<.001f)continue;
  float inv=1/area;float bx=q.y*inv,by=-q.x*inv,cx=-p.y*inv,cy=p.x*inv;
  for(int y=u;y<=d;y++){
   float j=y+.5f-a.y;
   float v=by*j+bx*(l+.5f-a.x),w=cy*j+cx*(l+.5f-a.x);
   for(int x=l;x<=r;x++,v+=bx,w+=cx)if(v>=0&&w>=0&&v+w<=1){
    float &z=zmap[y*dim+x];z=min(z,a.z+v*p.z+w*q.z);
   }
  }
 }
}
float visibility(V p,float cosine){
 V proj=light.project(p,false);
 int i=int(proj.x),j=int(proj.y);if(i<3||j<3||i>=dim-3||j>=dim-3)return 1;
 float bias=(.7f+1.8f*(1-sat(cosine)))/light.scale;
 float z=proj.z-bias;
 float weight=0,blocked=0;
 for(int y=-1;y<=1;y++){
  float wy=1.75f-fabsf(j+y+.5f-proj.y);
  for(int x=-1;x<=1;x++){
   float w=wy*(1.75f-fabsf(i+x+.5f-proj.x));
   weight+=w;blocked+=z>zmap[(j+y)*dim+i+x]?w:0;
  }
 }
 return 1-shadowStrength*blocked/weight;
}
V background(int x,int y){
 V d=camera.ray(x+.5f,y+.5f);
 V c=sky[0].c;
 for(size_t i=1;i<sky.size();i++){
  auto &a=sky[i-1],&b=sky[i];
  if(d.y<b.f){c=mix(a.c,b.c,sat((d.y-a.f)/(b.f-a.f)));break;}
  c=b.c;
 }
 for(auto &s:spots){
  V v=d-s.dir;float a=dot(v,v);
  if(a<s.r1*s.r1){
   float t=sat((s.r1-sqrtf(a))/(s.r1-s.r0));
   c=c+s.c*(s.soft==1?t:powf(t,s.soft));
  }
 }
 return c;
}
V shade(int id,float x,float y,float& dep){
 if(id<0){dep=1e6f;return background(x,y);}
 Tri t=tris[id];const auto &m=mats[t.m];
 auto &a=verts[t.a],&b=verts[t.b],&c=verts[t.c];
 V s=b.s-a.s,r=c.s-a.s;float dx=x-a.s.x,dy=y-a.s.y;
 float u=dx*r.y-dy*r.x,v=dy*s.x-dx*s.y,w=(s.x*r.y-s.y*r.x)-u-v;
 u/=b.s.z;v/=c.s.z;w/=a.s.z;
 float inv=1/(u+v+w);u*=inv;v*=inv;w*=inv;
 V base=a.c*w+b.c*u+c.c*v;
 dep=a.s.z*w+b.s.z*u+c.s.z*v;
 if(m.freq>0){
  float h=a.v*w+b.v*u+c.v*v,k=a.u*w+b.u*u+c.u*v;
  float phase=(h-fabsf(k)*m.tilt)*m.freq;
  base=base*(1+m.amplitude*(sinf(phase)+.44f*sinf(phase*1.781f+.4f)+.261f*sinf(phase*2.761f+1.29f)));
 }
 V rgb=base;
 if(!(m.flags&4)){
  V p=a.p*w+b.p*u+c.p*v,N=unit(a.n*w+b.n*u+c.n*v),Vw=unit(camera.eye-p);
  if(m.flags&32)for(auto &a:weights){
   V d=p-a.pos;float u=dot(d,a.u),v=dot(d,a.v),w=sat(1-u*u-v*v);
   base=base-base*a.amount*(w*w);
  }
  float nv=dot(N,Vw);if(nv<0){N=-N;nv=-nv;}
  float ndl=dot(N,keyDir),ndf=dot(N,fillDir);
  float shadow=(m.flags&2)?visibility(p,ndl):1;
  float wrap=sat((ndl+.19f)*.84f);
  V direct=key*(wrap*shadow)+fillLight*sat((ndf+.32f)*.76f);
  V ambient=mix(lowLight,topLight,sat(N.y*.49f+.5f));
  float grazing=1-nv;grazing*=grazing;
  float rimLight=sat((ndl+.53f)*.9f);
  V spec={};
  if(m.gloss>.001f){
   float l=powf(sat(dot(N,unit(keyDir+Vw))),m.power);
   float f=powf(sat(dot(N,unit(fillDir+Vw))),m.power*.7f);
   spec=(key*(2.1f*l*shadow)+fillLight*(f*1.6f))*m.gloss;
   if(m.metal>.001f){
    float refl=2*N.y*nv-Vw.y;
    float a=sat((refl+.08f)*8.f);
    V skyReflect=mix(lowLight*.48f,topLight*1.8f,a);
    skyReflect=skyReflect+V{.51f,.47f,.4f}*sat(1-fabsf(refl-.1f)*6.f);
    ambient=mix(ambient,skyReflect,m.metal);
    spec=spec*mix({1,1,1},base,m.metal*.6f);
   }
  }
  rgb=base*(ambient*(shadow*.14f+.86f)+direct)+spec+rim*(grazing*m.edge*rimLight*(.72f*shadow+.28f));
 }
 if(m.flags&16)rgb=rgb+base*.224f;
 if(!(m.flags&8))rgb=mix(rgb,fog,sat((dep-fogStart)/(fogEnd-fogStart)));
 return rgb;
}
struct Hit{float r;int id;};
constexpr float sx[4]={.375f,.875f,.125f,.625f};
constexpr float sy[4]={.125f,.375f,.625f,.875f};
void drawTile(int tx,int ty){
 int left=tx*B,top=ty*B,right=min(left+B,W),bottom=min(top+B,H);
 Hit hits[B*B*4];
 for(Hit &h:hits)h={0,-1};
 for(int id:tiles[ty*tilesX+tx]){
  Tri t=tris[id]; V a=verts[t.a].s,b=verts[t.b].s,c=verts[t.c].s;
  int l=max(left,int(min({a.x,b.x,c.x}))),r=min(right-1,int(max({a.x,b.x,c.x})));
  int u=max(top,int(min({a.y,b.y,c.y}))),d=min(bottom-1,int(max({a.y,b.y,c.y})));
  V p=b-a,q=c-a;float area=p.x*q.y-p.y*q.x;
  if(fabsf(area)<1e-6f)continue;
  float inv=1/area,bx=q.y*inv,by=-q.x*inv,cx=-p.y*inv,cy=p.x*inv;
  float iz=1/a.z,br=1/b.z-iz,cr=1/c.z-iz;
  for(int y=u;y<=d;y++){
   Hit *ptr=&hits[((y-top)*B+l-left)*4];
   for(int x=l;x<=r;x++,ptr+=4){
    float w=x-a.x,h=y-a.y;
    for(int i=0;i<4;i++){
     float v=bx*(w+sx[i])+by*(h+sy[i]),k=cx*(w+sx[i])+cy*(h+sy[i]);
     float z=iz+br*v+cr*k;
     if(v>=-1e-5f&&k>=-1e-5f&&v+k<=1.00001f&&z>ptr[i].r)ptr[i]={z,id};
    }
   }
  }
 }
 for(int y=top;y<bottom;y++)for(int x=left;x<right;x++){
  int idx=y*W+x;Hit* h=&hits[((y-top)*B+x-left)*4];
  if(h[0].id==h[1].id&&h[0].id==h[2].id&&h[0].id==h[3].id){
   paint[idx]=shade(h[0].id,x+.5f,y+.5f,depth[idx]);
  }else{
   V rgb{};float zmax=1e6f;
   for(int i=0;i<4;i++){
    float z;rgb=rgb+shade(h[i].id,x+sx[i],y+sy[i],z);zmax=min(zmax,z);
   }
   paint[idx]=rgb*.25f;depth[idx]=zmax;
  }
 }
}
float film(float x){
 x=max(0.f,x);
 return x<.855f?x:.855f+.145f*(1.f-1.f/(1.f+(x-.855f)*6.9f));
}
// A depth-aware ambient term. Pair opposing taps so flat sloping planes
// cancel. Pre-filter at a fixed fraction of image height for soft contact.
void ambient(){
 if(ambientOccl<=0)return;
 int d=max(1,H/734),w=(W+d-1)/d,h=(H+d-1)/d;
 vector<float> a(w*h),b(w*h),z(w*h);
 for(int j=0;j<h;j++)for(int i=0;i<w;i++)
  z[j*w+i]=depth[min(H-1,j*d+d/2)*W+min(W-1,i*d+d/2)];
 float scale=float(H)/d;
 struct Tap{int dx,dy;float distanceSq;};
 vector<Tap> taps;
 for(int k=0;k<20;k++){
  float angle=k*2.39996f;
  float rr=1+scale*.029f*(k/20.f)*(k/20.f);
  int x=roundf(cosf(angle)*rr),y=roundf(sinf(angle)*rr);
  taps.push_back({x,y,(x*x+y*y)*16.f/(scale*scale)});
 }
 int r=2+int(.03f*scale);
 for(int j=r;j<h-r;j++)for(int i=r;i<w-r;i++){
  int k=j*w+i;float c=z[k];
  if(c>fogStart+1)continue;
  float occ=0;
  for(auto t:taps){
   int v=t.dy*w+t.dx;
   float l=c-z[k-v],r=c-z[k+v];
   float da=l/sqrtf(max(1e-9f,l*l+t.distanceSq))*sat(1-fabsf(l)*3.4f);
   float db=r/sqrtf(max(1e-9f,r*r+t.distanceSq))*sat(1-fabsf(r)*3.4f);
   occ+=sat(da+db-.039f);
  }
  a[k]=occ*ambientOccl/taps.size();
 }
 for(int step:{1,w}){
  for(int j=3;j<h-3;j++)for(int i=3;i<w-3;i++){
   int k=j*w+i;float sum=0,total=0;
   for(int q=-3;q<=3;q++){
    int t=k+q*step;
    float m=(4-abs(q))*sat(1-fabsf(z[t]-z[k])*7);
    sum+=a[t]*m;total+=m;
   }
   b[k]=sum/total;
  }
  swap(a,b);
 }
 for(int y=0;y<H;y++){
  float fy=max(0.f,(y-d*.5f)/d);int j=int(fy),j1=min(h-1,j+1);fy-=j;
  for(int x=0;x<W;x++){
   int k=y*W+x;if(depth[k]>fogStart+1)continue;
   float fx=max(0.f,(x-d*.5f)/d);int i=int(fx),i1=min(w-1,i+1);fx-=i;
   float sum=0,total=.004f;
   auto sample=[&](int t,float m){
    float wt=m*sat(1-fabsf(z[t]-depth[k])*6);
    sum+=a[t]*wt;total+=wt;
   };
   sample(j*w+i,(1-fx)*(1-fy));sample(j*w+i1,fx*(1-fy));
   sample(j1*w+i,(1-fx)*fy);sample(j1*w+i1,fx*fy);
   paint[k]=paint[k]*(1.f-sum/total);
  }
 }
}
void finish(){
 int d=max(1,H/225),w=(W+d-1)/d,h=(H+d-1)/d;
 vector<V> low(w*h),tmp(w*h);
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){
  auto &src=paint[y*W+x];
  auto &dst=low[(y/d)*w+x/d];
  float lum=src.x*.33f+src.y*.52f+src.z*.15f;
  dst=dst+src*(sat((lum-threshold)*4)*glow/(d*d));
 }
 for(int step:{1,2,4,6}){
  for(int y=0;y<h;y++)for(int x=0;x<w;x++)tmp[y*w+x]=
    (low[y*w+max(0,x-step)]+low[y*w+min(w-1,x+step)]+low[y*w+x]*2)*.25f;
  for(int y=0;y<h;y++)for(int x=0;x<w;x++)low[y*w+x]=
    (tmp[max(0,y-step)*w+x]+tmp[min(h-1,y+step)*w+x]+tmp[y*w+x]*2)*.25f;
 }
 for(int y=0;y<H;y++){
  float b=max(0.f,(y+.5f)/d-.5f);int j=int(b),r=min(h-1,j+1);b-=j;
  float v=(y+.5f-H*.5f)/H;
  for(int x=0;x<W;x++){
   float a=max(0.f,(x+.5f)/d-.5f);int i=int(a),s=min(w-1,i+1);a-=i;
   float u=(x+.5f-W*.5f)/H;
   int k=y*W+x;
   V cn=mix(mix(low[j*w+i],low[j*w+s],a),mix(low[r*w+i],low[r*w+s],a),b);
   V rgb=(paint[k]+cn)*(1-vignette*(u*u+v*v));
   uint32_t n=uint32_t(k)*0x9e3779b1u;n^=n>>16;n*=0x21f0aaadu;n^=n>>15;
   float jitter=(float(n&65535)/65535-.5f)*noise;
   pixels[k*3+0]=int(sat(film(rgb.x)+jitter)*255+.5f);
   pixels[k*3+1]=int(sat(film(rgb.y)+jitter)*255+.5f);
   pixels[k*3+2]=int(sat(film(rgb.z)+jitter)*255+.5f);
  }
 }
 fwrite(pixels.data(),1,pixels.size(),stdout);fflush(stdout);
}
void render(){
 shadows();
 for(int j=0;j<tilesY;j++)for(int i=0;i<tilesX;i++)drawTile(i,j);
 ambient();finish();
}
int main(int argc,char**argv){
 if(argc!=3)return 2;
 W=atoi(argv[1]);H=atoi(argv[2]);if(W<1||H<1)return 2;
 tilesX=(W+B-1)/B;tilesY=(H+B-1)/B;
 tiles.resize(tilesX*tilesY);paint.resize(W*H);depth.resize(W*H);pixels.resize(W*H*3);
 verts.reserve(250000);tris.reserve(440000);
 for(;;){
  int command=in.cmd();
  switch(command){
  case EOF:return 0;
  case 'F':{
    verts.clear();tris.clear();mats.clear();spots.clear();sky.clear();weights.clear();
    for(auto &list:tiles)list.clear();
    V e=in.vec(),target=in.vec(),up=in.vec();float height=in.f();
    camera.init(e,target,up,W,H,height,true);break;
  }
  case 'L':{
    keyDir=unit(in.vec());key=in.vec();fillDir=unit(in.vec());fillLight=in.vec();
    topLight=in.vec();lowLight=in.vec();rim=in.vec();
    V target=in.vec();float span=in.f();dim=in.f();shadowStrength=in.f();
    light.init(target+keyDir*span,target,{0,1,0},dim,dim,span,false);break;
  }
  case 'P':{
    fog=in.col();fogStart=in.f();fogEnd=in.f();threshold=in.f();glow=in.f();
    vignette=in.f();noise=in.f();ambientOccl=in.f();break;
  }
  case 'G':{Gradient g={in.f(),in.col()};sky.push_back(g);break;}
  case 'A':{Spot g={unit(in.vec()),in.vec(),in.f(),in.f(),in.f()};spots.push_back(g);break;}
  case 'D':{Weight w={in.vec(),inverse(in.vec()),inverse(in.vec()),in.vec()};weights.push_back(w);break;}
  case 'M':{
    Material m={in.col(),in.f(),in.f(),in.f(),in.f(),int(in.f()),0,0,0};
    active=mats.size();mats.push_back(m);break;
  }
  case 'N':{
    auto &m=mats[active];m.freq=in.f();m.tilt=in.f();m.amplitude=in.f();break;
  }
  case 'S':ball();break;
  case 'R':rod();break;
  case 'T':torus();break;
  case 'C':loft();break;
  case 'Q':mesh();break;
  case 'E':render();break;
  default:
   fprintf(stderr,"Bad renderer token '%c'\n",command);
   for(int i=0;i<1200&&in.c>=0;i++){fputc(in.c,stderr);in.c=getchar_unlocked();}
   return 2;
  }
 }
}
