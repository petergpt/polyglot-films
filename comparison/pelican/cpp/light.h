// A small four-sample scan converter and studio light rig.
#pragma once
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <algorithm>
#include <array>
#include <vector>
#include <chrono>
using std::min; using std::max; using std::abs;
using std::sin; using std::cos; using std::sqrt;
using std::vector;
constexpr float pi=3.14159265359f, tau=2*pi;
float sat(float a){return min(1.f,max(a,0.f));}
float sq(float a){return a*a;}
float sstep(float a,float b,float t){float u=sat((t-a)/(b-a));return u*u*(3-2*u);}
template<class T>T mix(T a,T b,float u){return a+(b-a)*u;}
float pulse(float t,float a,float b,float c,float d){return sstep(a,b,t)*sstep(d,c,t);}
float pow4(float a){return sq(sq(a));}
float pow8(float a){return sq(pow4(a));}
float pow16(float a){return sq(pow8(a));}
uint32_t hash(unsigned n){n^=n>>16;n*=0x7feb352dU;n^=n>>15;n*=0x846ca68bU;return n^(n>>16);}
float rnd(unsigned n){return (hash(n)>>8)*(1.f/16777216.f);}
float randc(unsigned n){return 2*rnd(n)-1;}
struct V {
 float x,y,z;
 V(float x=0,float y=0,float z=0):x(x),y(y),z(z){}
 V operator+(V b)const{return {x+b.x,y+b.y,z+b.z};}
 V operator-(V b)const{return {x-b.x,y-b.y,z-b.z};}
 V operator-()const{return {-x,-y,-z};}
 V operator*(V b)const{return {x*b.x,y*b.y,z*b.z};}
 V operator*(float b)const{return {x*b,y*b,z*b};}
 V operator/(float b)const{return *this*(1/b);}
 V& operator+=(V b){return *this=*this+b;}
 V& operator*=(float a){return *this=*this*a;}
};
const V X(1,0,0),Y(0,1,0),Z(0,0,1),white(255,255,255);
V operator*(float f,V a){return a*f;}
float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
V cross(V a,V b){return {a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x};}
float norm(V a){return sqrt(dot(a,a));}
V unit(V a){return a*(1/sqrt(max(1.e-16f,dot(a,a))));}
V rotZ(V a,float t){return {a.x*cos(t)-a.y*sin(t),a.x*sin(t)+a.y*cos(t),a.z};}
V rotY(V a,float t){return {a.x*cos(t)+a.z*sin(t),a.y,a.z*cos(t)-a.x*sin(t)};}
V rotX(V a,float t){return {a.x,a.y*cos(t)-a.z*sin(t),a.y*sin(t)+a.z*cos(t)};}
V pol(float t){return {cos(t),sin(t),0};}
V bez(V a,V b,V c,V d,float t){float s=1-t;return a*(s*s*s)+b*(3*t*s*s)+c*(3*s*t*t)+d*(t*t*t);}
float bez(float a,float b,float c,float d,float t){float s=1-t;return a*(s*s*s)+b*(3*t*s*s)+c*(3*s*t*t)+d*(t*t*t);}
struct Cam {
 V eye,rt,up,fw,aim;
 float lens,dist,ht,az;
 int w,h;
 void place(V target,float d,float elev,float yaw,float height,int width,int rows){
  w=width;h=rows;aim=target;dist=d;ht=height;az=yaw;
  eye=aim+rotY(rotX(Z,-elev),yaw)*d;
  fw=unit(aim-eye);rt=unit(cross(fw,Y));up=cross(rt,fw);
  lens=h*d/ht;
 }
 V project(V p)const{
  V r=p-eye;float z=dot(fw,r),s=lens/max(.12f,z);
  return {w*.5f+dot(rt,r)*s,h*.5f-dot(up,r)*s,z};
 }
};
Cam cam;
enum Material {snow,ink,quill,beak,skin,gel,coal,glass,paint,metal,leather,rubber,matte,emissive,water,foam};
struct Vertex {V p,n,c;int m;V screen;float ao=1;V uv;};
struct Face {int a,b,c;};
vector<Vertex> verts;
vector<Face> faces;
V direct,fill;
float lean=0;
V inBike(V p){return rotX(p,lean);}
int vert(V p,V n,V c,int m){verts.push_back({inBike(p),inBike(n),c,m,{},1,{}});return (int)verts.size()-1;}
void tri(int a,int b,int c){faces.push_back({a,b,c});}
void quad(int a,int b,int c,int d){tri(a,b,c);tri(a,c,d);}
struct Shadow {
 int n;
 float scale;
 V l,r,u;
 vector<float> z;
 V uv(V p)const{
  p=p-V(0,1.51f,0);
  return {dot(p,r)*scale+.5f*n,dot(p,u)*scale+.5f*n,dot(p,l)};
 }
 void build(int size,float extent,V L,int nv,int nf){
  n=size;scale=n/extent;l=unit(L);r=unit(cross(Y,l));u=cross(r,l);
  z.assign(n*n,-100);
  for(int i=0;i<nv;++i)verts[i].screen=uv(verts[i].p);
  for(int i=0;i<nf;++i){
   auto f=faces[i];V a=verts[f.a].screen,b=verts[f.b].screen,c=verts[f.c].screen;
   int x0=max(0,(int)std::ceil(min(a.x,min(b.x,c.x)))),x1=min(n-1,(int)max(a.x,max(b.x,c.x)));
   int y0=max(0,(int)std::ceil(min(a.y,min(b.y,c.y)))),y1=min(n-1,(int)max(a.y,max(b.y,c.y)));
   if(x0>x1||y0>y1)continue;
   V h=b-a,k=c-a;
   float det=h.x*k.y-h.y*k.x;
   if(abs(det)<1e-6f)continue;
   float da=k.y/det,db=-h.y/det,dc=-k.x/det,dd=h.x/det;
   for(int y=y0;y<=y1;++y){
    float A=(x0-a.x)*da+(y-a.y)*dc,B=(x0-a.x)*db+(y-a.y)*dd;
    float *out=z.data()+y*n;
    for(int x=x0;x<=x1;++x,A+=da,B+=db)
      if(A>=0&&B>=0&&A+B<=1)out[x]=max(out[x],a.z+h.z*A+k.z*B);
   }
  }
 }
 float light(V p,float bias=.006f)const{
  V h=uv(p);int x=(int)h.x,y=(int)h.y;
  if(x<3||x>=n-3||y<3||y>=n-3)return 1;
  const float* o=z.data()+y*n+x;
  float d=h.z+bias;float blocked=0;
  for(int j=-2;j<=2;j+=2){const float* line=o+j*n;
   blocked+=int(line[-2]>d)+int(line[2]>d)+int(line[0]>d);
  }
  return 1-blocked*(1.f/9);
 }
};
Shadow sun,bounce;
// Integrate occlusion over the sphere. The low pass runs on the mesh, respecting body parts.
void interreflection(int nv,int nf){
 Shadow depth;
 vector<float> blocked(nv),total(nv),smooth(nv);
 for(auto &v:verts)if(dot(v.n,cam.eye-v.p)<0)v.n=-v.n;
 const int count=23;
 for(int s=0;s<count;++s){
  float h=(s+.5f)*2/count-1;
  float r=sqrt(1-h*h);
  V d(r*cos(2.399963f*s),h,r*sin(2.399963f*s));
  depth.build(658,4.74f,d,nv,nf);
  for(int j=0;j<nv;++j){
   auto &v=verts[j];float w=dot(v.n,d);if(w<.035f)continue;
   V q=v.screen;
   int x=int(q.x+.5f),y=int(q.y+.5f);
   if(x<0||x>=depth.n||y<0||y>=depth.n)continue;
   float z=depth.z[x+depth.n*y]-q.z;
   float amount=sstep(.006f,.014f,z*w)*sstep(.81f,.23f,z);
   blocked[j]+=amount*w;total[j]+=w;
  }
 }
 for(int j=0;j<nv;++j)verts[j].ao=blocked[j]/max(.01f,total[j]);
 for(int repeat=0;repeat<2;++repeat){
  std::fill(smooth.begin(),smooth.end(),0);
  std::fill(total.begin(),total.end(),0);
  for(int i=0;i<nf;++i){
   auto f=faces[i];
   float v=verts[f.a].ao+verts[f.b].ao+verts[f.c].ao;
   for(int id:{f.a,f.b,f.c}){smooth[id]+=v;total[id]+=3;}
  }
  for(int j=0;j<nv;++j)verts[j].ao=mix(verts[j].ao,smooth[j]/max(1.f,total[j]),.74f);
 }
 for(auto&v:verts)v.ao=1-sat(v.ao);
}
V shade(const Vertex& v){
 V n=v.n,p=v.p,C=v.c;
 if(v.m==emissive)return C;
 V view=unit(cam.eye-p);
 float nv=dot(n,view);
 if(nv<0){n=-n; nv=-nv;}
 float rim=pow4(1-sat(nv));
 float nd=dot(n,direct),nf=dot(n,fill);
 float key=sun.light(p+n*.005f,.009f);
 float soft=bounce.light(p+n*.009f,.013f);
 float day=sat(.31f+.69f*nd);
 float front=sat(.22f+.78f*nf);
 float ambient=sat(.5f+.5f*n.y);
 float sunlit=day*key, lit=front*soft;
 V spec=V(1,.92f,.74f);
 V il=mix(V(.455f,.464f,.561f),V(.633f,.747f,.887f),ambient)
  +V(.695f,.444f,.191f)*sunlit + V(.323f,.278f,.227f)*lit;
 float h=sat(dot(n,unit(direct+view))),g=sat(dot(n,unit(fill+view)));
 float shine=pow16(h),broad=pow16(g);
 V reflection=n*(2*nv)-view;
 float r=reflection.y;
 float outline=sat(.3f+nd)*rim*key;
 V gild=V(1,.718f,.347f);
 V result;
 switch(v.m){
  case snow:case quill:case ink:{
   float chalk=(v.m==ink?.30f:1);
   result=C*il+gild*((19+15*chalk)*shine*key+58*outline)
     +V(17,16,20)*broad*soft+V(31,42,51)*rim;
   break;
  }
  case beak:case skin:case gel:{
   float wet=v.m==gel?.15f:v.m==skin?.26f:.52f;
   result=C*(il+V(.115f,.049f,.015f))+gild*(outline*89+key*shine*(24+163*wet*pow4(shine)))
     +spec*(soft*broad*(16+118*wet*pow8(broad)))+V(48,22,9)*rim;
   break;
  }
  case glass:{
   float glint=sstep(.4f,.84f,r);
   result=C*(il+.08f*X)+V(79,115,138)*(glint*.39f+rim*.65f)+spec*(300*pow8(shine)+155*pow8(broad));
   break;
  }
  case metal:case paint:{
   float horizon=sstep(-.18f,.085f,r);
   V env=mix(V(96,78,71)+V(99,83,62)*sstep(-.18f,-.55f,r),V(204,226,247)-V(77,86,80)*sat(r),horizon);
   env+=spec*(166*sq(sstep(.18f,.044f,abs(r-.24f)))+114*sstep(.08f,.016f,abs(r+.50f)));
   float strip=sstep(.21f,.048f,abs(reflection.x+.55f*reflection.z))*(.25f+.75f*sat(r+.25f));
   V hot=spec*(soft*(75*broad+495*pow4(broad))+key*(184*shine+451*pow4(shine))+78*strip);
   if(v.m==metal)result=(C*(env*(1.f/225))+hot+V(60,44,32)*sunlit)*(.72f+.17f*soft+.11f*key);
   else result=C*(il+V(.11f,.01f,.025f))+env*(.01f+rim*.65f+.31f*sq(sstep(.12f,.026f,abs(r-.22f))))+hot*.86f;
   break;
  }
  case leather:result=C*il+spec*(key*shine*49+soft*broad*29+rim*41);break;
  case rubber:result=C*il+V(62,66,75)*(.47f*rim+.47f*shine*key+.29f*broad*soft)+spec*(outline*63);break;
  case water:case foam:result=C+spec*(35*rim+181*pow4(shine))+gild*(18*sunlit);break;
  default:result=C*il;break;
 }
 float ao=1-v.ao;
 result=result*(V(1,1,1)-V(.51f,.542f,.48f)*ao);
 if(v.m==snow||v.m==ink||v.m==quill){
  // Subsurface backscatter at the tips of the flight feathers.
  float thin=key*(.21f+.79f*v.ao)*sstep(.838f,.13f,nv);
  float warm=sstep(-.53f,.58f,nd)*thin;
  result+=V(39,22,5)*warm+V(11,16,21)*(thin-warm);
 }
 return result;
}
inline float channel(float a){float d=max(0.f,a-218);return max(0.f,a-d+37*d/(37+d));}
inline V roll(V c){return {channel(c.x),channel(c.y),channel(c.z)};}
inline uint32_t pack(V c){return uint32_t(max(0.f,min(255.f,c.x)))+(uint32_t(max(0.f,min(255.f,c.y)))<<8)+(uint32_t(max(0.f,min(255.f,c.z)))<<16);}
inline V unpack(uint32_t c){return V(c&255,(c>>8)&255,(c>>16)&255);}
struct Sample{float z;uint32_t rgb;};
struct Buffer{
 vector<Sample> data;
 int w,h,span;
 void setup(int W,int H){
  w=W;h=H;span=w*h;
  data.assign(span*4,{99,0});
 }
 // Scan along the longest axis of a triangle, avoiding large empty bounds on wire spokes.
 template<bool swapXY,bool tuft> void scan(V a,V b,V c,V col,V ca,V cb,V uv={},V ua={},V ub={}){
  if(swapXY){std::swap(a.x,a.y);std::swap(b.x,b.y);std::swap(c.x,c.y);}
  V o=a,h1=b-a,h2=c-a;
  float det=h1.x*h2.y-h1.y*h2.x;
  if(abs(det)<1e-6f)return;
  float da=h2.y/det,db=-h1.y/det,dc=-h2.x/det,dd=h1.x/det;
  float dz=h1.z*da+h2.z*db;
  V dx=ca*da+cb*db;
  V du=ua*da+ub*db;
  if(a.y>b.y)std::swap(a,b);
  if(b.y>c.y)std::swap(b,c);
  if(a.y>b.y)std::swap(a,b);
  float d1=(c.x-a.x)/(c.y-a.y);
  float d2=b.y==a.y?0:(b.x-a.x)/(b.y-a.y);
  float d3=b.y==c.y?0:(c.x-b.x)/(c.y-b.y);
  int sy=swapXY?w:h,sx=swapXY?h:w,ys=swapXY?1:w,xs=swapXY?w:1;
  int lo=max(0,(int)a.y),hi=min(sy-1,(int)c.y);
  for(int k=0;k<4;++k){
   const float ox=(k*2+1)*.125f,oy=(3-4*(k&1)+((k>=2)?2:0)+2)*.125f;
   float px=swapXY?oy:ox,py=swapXY?ox:oy;
   Sample* base=data.data()+k*span;
   for(int y=lo;y<=hi;++y){
    float yy=y+py;
    if(yy<a.y||yy>=c.y)continue;
    float x1=a.x+(yy-a.y)*d1;
    float x2=yy<b.y?a.x+(yy-a.y)*d2:b.x+(yy-b.y)*d3;
    int l=max(0,(int)std::ceil(min(x1,x2)-px)),r=min(sx,(int)std::ceil(max(x1,x2)-px));
    if(l>=r)continue;
    float A=(l+px-o.x)*da+(yy-o.y)*dc, B=(l+px-o.x)*db+(yy-o.y)*dd;
    float z=o.z+h1.z*A+h2.z*B;V C=col+ca*A+cb*B;
    auto dst=base+y*ys+l*xs;
    V P=uv+ua*A+ub*B;
    for(int x=l;x<r;++x,dst+=xs,z+=dz,C+=dx,P+=du)
     if(z<dst->z){
      dst->z=z;
      if constexpr(tuft){
       // The pinna splits at a fine, raised shaft. The barbs run towards the tip.
       float rim=abs(P.x),run=P.y;
       float vane=sstep(.023f,.249f,run)*sstep(.991f,.883f,run)*P.z;
       float shaft=sstep(.061f,.009f,rim)*(.54f+.46f*run);
       float phase=(run-.181f*rim+.039f*rim*rim)*126.91f*P.z;
       float tooth=sin(phase)*.76f+sin(phase*1.78f)*.25f;
       float resolution=sstep(310,1490,cam.h);
       float light=vane*(15.f*shaft+tooth*3.57f*resolution);
       V c2=C+V(.98f,1,1.07f)*light;
       dst->rgb=pack({max(0.f,min(255.f,c2.x)),max(0.f,min(255.f,c2.y)),max(0.f,min(255.f,c2.z))});
      }else dst->rgb=pack(C);
     }
   }
  }
 }
 void draw(){
  for(auto &v:verts){v.screen=cam.project(v.p);v.c=roll(shade(v));}
  for(auto f:faces){
   auto &a=verts[f.a],&b=verts[f.b],&c=verts[f.c];
   V A=a.screen,B=b.screen,C=c.screen;
   float dx=max(A.x,max(B.x,C.x))-min(A.x,min(B.x,C.x));
   float dy=max(A.y,max(B.y,C.y))-min(A.y,min(B.y,C.y));
   if(a.uv.z>0){
    if(dy>dx)scan<true,true>(A,B,C,a.c,b.c-a.c,c.c-a.c,a.uv,b.uv-a.uv,c.uv-a.uv);
    else scan<false,true>(A,B,C,a.c,b.c-a.c,c.c-a.c,a.uv,b.uv-a.uv,c.uv-a.uv);
   }else if(dy>dx)scan<true,false>(A,B,C,a.c,b.c-a.c,c.c-a.c);
   else scan<false,false>(A,B,C,a.c,b.c-a.c,c.c-a.c);
  }
 }
} buf;
