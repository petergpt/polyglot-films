#pragma once
#include "main.hpp"
namespace court {
struct W{
 float x=0,y=0,z=0;
 W operator+(W q)const{return{x+q.x,y+q.y,z+q.z};}
 W operator-(W q)const{return{x-q.x,y-q.y,z-q.z};}
 W operator-()const{return{-x,-y,-z};}
 W operator*(float t)const{return{x*t,y*t,z*t};}
 W operator/(float t)const{return{x/t,y/t,z/t};}
 W& operator+=(W q){return *this=*this+q;}
 W& operator-=(W q){return *this=*this-q;}
};
constexpr W X{1,0,0},Y{0,1,0},Z{0,0,1};
float dot(W a,W b){return a.x*b.x+a.y*b.y+a.z*b.z;}
W cross(W a,W b){return{a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x};}
float len(W p){return sqrt(dot(p,p));}
W unit(W p){return p*(1.f/sqrt(dot(p,p)+1e-15f));}
W yaw(W v,float theta){float c=cos(theta),s=sin(theta);return {c*v.x+s*v.z,v.y,-s*v.x+c*v.z};}
W pitch(W v,float theta){float c=cos(theta),s=sin(theta);return {v.x,c*v.y-s*v.z,s*v.y+c*v.z};}
W roll(W v,float theta){float c=cos(theta),s=sin(theta);return {c*v.x-s*v.y,s*v.x+c*v.y,v.z};}
constexpr float cameraY=626,cameraZ=2360,fp=2290,tilt=.12811f;
const float ca=cos(tilt),sa=sin(tilt);
struct Projected{V q;float z;};
Projected project(W p){
 float y=cameraY-p.y,z=cameraZ-p.z;
 float depth=z*ca+y*sa;
 return {{960+fp*p.x/depth,540+fp*(y*ca-z*sa)/depth},depth};
}
W floorPoint(V p){
 float s=(p.y-540)/fp,z=cameraY/(s*ca+sa);
 return {(p.x-960)*z/fp,0,cameraZ-z*(ca-s*sa)};
}
constexpr C ruby{.74,.028,.041},wine{.392,.009,.043},skin{.851,.476,.308},gold{1,.694,.216},hair{.086,.037,.048};
const W light=unit(W{-.684f,.932f,.46f}),halfV=unit(light+Z);
enum Kind{SATIN,SKIN,METAL,HAIR,STONE,LEAF,PETAL};
C lightAt(C albedo,W n,Kind kind,W pos={}){
 float k=dot(light,n),h=sat(dot(halfV,n)),rim=sq(1-abs(n.z));
 float diffuse=sat(k),bounce=sat(-n.y);
 switch(kind){
  case SATIN:{
   float spec=powf(h,28)+.14f*powf(h,9);
   return albedo*(.42f+.76f*diffuse+.1f*bounce)+C{.39,.15,.125}*spec+C{.128,.034,.057}*rim+C{.024,.003,.022};
  }
  case SKIN:
   return albedo*(.59f+.53f*sat(.19f+.86f*k)+.045f*bounce)+C{.14,.096,.059}*powf(h,29)+C{.076,.036,.044}*rim;
  case METAL:{
   float highlight=powf(h,14)+.74f*powf(sat(dot(n,unit(W{.74f,.26f,.54f}))),23);
   return albedo*(.53f+.64f*diffuse+.26f*rim)+C{1.22,.947,.677}*highlight;
  }
  case HAIR:return albedo*(.42f+.73f*diffuse)+C{.113,.074,.057}*(powf(h,14)+.48f*rim);
  case STONE:{
   float air=ss(-600,-6200,pos.z)*.31f;
   return mix(albedo*(.65f+.43f*diffuse+.1f*bounce)+C{.048,.028,.037},C{.95,.831,.664},air);
  }
  case LEAF:return albedo*(.64f+.52f*diffuse+.13f*bounce);
  default:return albedo*(.61f+.64f*abs(k))+C{.185,.054,.046}*rim;
 }
}
struct Vertex{W p;C c;};
struct Canvas{
 Image image;
 vector<float> depth;
 int width,height;
 float scale;
 bool reflection=true;
 Canvas(int w,int h):image(w,h),depth(w*h),width(w),height(h),scale(w/1920.f){}
 struct Fragment{V p;float depth;C rgb;};
 Fragment fragment(Vertex v,bool flip)const{
  W p=v.p;
  if(flip)p.y=-p.y;
  auto [q,z]=project(p);
  return {image.px(q),z,v.c};
 }
 void raster(Fragment a,Fragment b,Fragment c,bool flip){
  V u=b.p-a.p,v=c.p-a.p;
  float area=cross(u,v);
  if(abs(area)<1e-7f)return;
  int xl=max(0,int(ceil(min({a.p.x,b.p.x,c.p.x})))),xr=min(width-1,int(floor(max({a.p.x,b.p.x,c.p.x}))));
  int yl=max(0,int(ceil(min({a.p.y,b.p.y,c.p.y})))),yr=min(height-1,int(floor(max({a.p.y,b.p.y,c.p.y}))));
  if(xl>xr||yl>yr)return;
  float inv=1.f/area;
  float da=v.y*inv,db=-u.y*inv;
  for(int j=yl;j<=yr;++j){
   V q=V{float(xl),float(j)}-a.p;
   float s=cross(q,v)*inv,t=cross(u,q)*inv;
   int idx=j*width+xl;
   for(int i=xl;i<=xr;++i,s+=da,t+=db,++idx){
    if(min(s,t)<-.00001f||s+t>1.00001f)continue;
    float d=a.depth+(b.depth-a.depth)*s+(c.depth-a.depth)*t;
    if(depth[idx]!=0 && d>=abs(depth[idx]))continue;
    image.data[idx]=a.rgb+(b.rgb-a.rgb)*s+(c.rgb-a.rgb)*t;
    depth[idx]=flip?-d:d;
   }
  }
 }
 void tri(Vertex a,Vertex b,Vertex c){
  raster(fragment(a,0),fragment(b,0),fragment(c,0),0);
  if(reflection)raster(fragment(a,1),fragment(b,1),fragment(c,1),1);
 }
 void quad(W a,W b,W c,W d,C ink){
  tri({a,ink},{b,ink},{c,ink});tri({a,ink},{c,ink},{d,ink});
 }
 template<class Pos,class Shade>
 void grid(int nx,int ny,Pos position,Shade shade,bool wrap=true,bool flip=false){
  int w=nx+1,h=ny+1;
  vector<W> pt(w*h);
  vector<Fragment> front(w*h),below;
  if(reflection)below.resize(w*h);
  for(int j=0;j<h;++j)for(int i=0;i<w;++i)pt[j*w+i]=position(i/float(nx),j/float(ny));
  for(int j=0;j<h;++j)for(int i=0;i<w;++i){
   int k=j*w+i;
   int left=i?i-1:wrap?nx-1:0,right=i<nx?i+1:wrap?1:nx;
   W u=pt[j*w+right]-pt[j*w+left];
   W v=pt[min(ny,j+1)*w+i]-pt[max(0,j-1)*w+i];
   W n=unit(cross(u,v));
   C ink=shade(i/float(nx),j/float(ny),pt[k],flip?-n:n);
   front[k]=fragment({pt[k],ink},false);
   if(reflection)below[k]=fragment({pt[k],ink},true);
  }
  for(int j=0;j<ny;++j)for(int i=0;i<nx;++i){
   int k=j*w+i;
   raster(front[k],front[k+1],front[k+w+1],false);
   raster(front[k+w+1],front[k+w],front[k],false);
   if(reflection){
    raster(below[k],below[k+1],below[k+w+1],true);
    raster(below[k+w+1],below[k+w],below[k],true);
   }
  }
 }
 void sphere(W c,W rx,W ry,W rz,C ink,Kind kind,int n=16){
  grid(n,max(5,n/2),[&](float u,float v){
   float a=u*TAU,b=(v-.5f)*3.14089f;
   return c+ry*sin(b)+(rx*sin(a)+rz*cos(a))*cos(b);
  },[&](float,float,W p,W normal){return lightAt(ink,normal,kind,p);});
 }
 void ball(W c,float r,C ink,Kind kind,int n=12){sphere(c,X*r,Y*r,Z*r,ink,kind,n);}
 void rod(W a,W b,float r,float s,C ink,Kind kind,int count=11){
  W dir=unit(b-a),front=abs(dir.z)<.9f?Z:X,U=unit(cross(dir,front)),V=cross(U,dir);
  grid(count,1,[&](float u,float v){return mix(a,b,v)+(U*sin(TAU*u)+V*cos(TAU*u))*mix(r,s,v);},
   [&](float,float,W p,W n){return lightAt(ink,n,kind,p);});
 }
 template<class Shape>
 void pipe(int nx,int ny,Shape path,float radius,C ink,Kind kind,bool loop=false){
  grid(nx,ny,[&](float u,float v){
   W a=path(v),n=unit(path(min(1.f,v+.0002f))-path(max(0.f,v-.0002f)));
   W hint=abs(n.y)<.94f?Y:Z;
   W r=unit(cross(n,hint)),s=cross(r,n);
   return a+(r*sin(u*TAU)+s*cos(u*TAU))*radius;
  },[&](float,float,W p,W n){return lightAt(ink,n,kind,p);});
 }
};
}
