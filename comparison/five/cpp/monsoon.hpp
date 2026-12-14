#pragma once
#include "main.hpp"
namespace rain {
using Path=vector<V>;
void curve(Path& p,V b,V c,V d,int steps=16){
 V a=p.back();
 for(int j=1;j<=steps;++j)p.push_back(bez(a,b,c,d,float(j)/steps));
}
struct Draw{
 Image& im;
 void line(V a,V b,float w,C c,float alpha=1,bool emit=false){im.line(a,b,w,c,alpha,emit);}
 void stroke(const Path& p,float w,C c,float alpha=1,bool closed=false,bool emit=false){
  for(int i=1;i<int(p.size());++i)line(p[i-1],p[i],w,c,alpha,emit);
  if(closed)line(p.back(),p.front(),w,c,alpha,emit);
 }
 void cubic(V a,V b,V c,V d,float w,C col,float alpha=1){
  Path p{a};curve(p,b,c,d,27);stroke(p,w,col,alpha);
 }
 template<typename F>void shade(const Path& p,F fn,float alpha=1){
  float bottom=0,top=1080;
  for(auto q:p){bottom=max(bottom,q.y);top=min(top,q.y);}
  vector<float> xs;
  int lo=int(std::clamp(top*im.scale,0.f,float(im.h)));
  int hi=int(std::clamp(bottom*im.scale,-1.f,float(im.h-1)));
  for(int j=lo;j<=hi;++j){
   float y=(j+.5f)*im.dy;
   xs.clear();
   V a=p.back();
   for(V b:p){
    if((a.y>y)!=(b.y>y))xs.push_back((a.x+(b.x-a.x)*(y-a.y)/(b.y-a.y))*im.scale);
    a=b;
   }
   std::sort(xs.begin(),xs.end());
   for(int k=1;k<int(xs.size());k+=2){
    float x0=max(0.f,xs[k-1]),x1=min(float(im.w),xs[k]);
    if(x0>=x1)continue;
    for(int i=int(x0);i<min(im.w,int(x1)+1);++i){
     im.blend(i,j,fn(im.pt(i,j)),alpha*(min(float(i+1),x1)-max(float(i),x0)));
    }
   }
  }
 }
 void fill(const Path& p,C c,float alpha=1){shade(p,[=](V){return c;},alpha);}
 void gradient(const Path& p,V a,V b,C c,C d,float alpha=1){
  V n=(b-a)/max(.0001f,len2(b-a));
  shade(p,[=](V q){return mix(c,d,sat(dot(q-a,n)));},alpha);
 }
 void rect(float x,float y,float w,float h,C c,float alpha=1){
  fill({{x,y},{x+w,y},{x+w,y+h},{x,y+h}},c,alpha);
 }
 void disk(V q,float r,C c,float alpha=1){im.point(q,r,c,alpha);}
 void glow(V q,float r,C c,float gain){
  int i0=max(0,int((q.x-r)*im.scale)),i1=min(im.w-1,int((q.x+r)*im.scale));
  int j0=max(0,int((q.y-r)*im.scale)),j1=min(im.h-1,int((q.y+r)*im.scale));
  float f=1.f/(r*r);
  for(int j=j0;j<=j1;++j)for(int i=i0;i<=i1;++i){
   float d=f*len2(im.pt(i,j)-q);
   im(i,j)+=c*(sq(sat(1-d))*gain/(1+d*15));
  }
 }
 void oval(V c,V u,V v,C ink,float alpha=1,C border={},float width=0){
  Path p;
  for(int j=0;j<46;++j){float a=TAU*j/46;p.push_back(c+u*cos(a)+v*sin(a));}
  fill(p,ink,alpha);if(width)stroke(p,width,border,alpha,true);
 }
};
constexpr float VP=805,HORIZ=538,F=1260,eye=.409f;
constexpr C yellow{1,.62,.08},warm{1,.538,.174},bulb{1.56,1.17,.629},night{.013,.027,.052};
inline float base(float x){return HORIZ+9+abs(x-VP)*.083f;}
struct Auto{
 float t,theta,x,z,ct,st,lift;
 static float angle(float s){return .113f+.99f*ss(3.32f,5.24f,s);}
 Auto(float time):t(time),theta(angle(t)),x(-.026f),z(3.05f),ct(cos(theta)),st(sin(theta)),lift(.009f*sin(t*14.1f)+.006f*sin(27.6f*t)){
  int n=44;
  float h=(time-4)/n;
  for(int k=0;k<n;++k){
   float a=angle(4+h*(k+.5f));
   x-=3.52f*h*sin(a);z-=3.52f*h*cos(a);
  }
 }
 V project(float w,float y,float b,bool reflected=false)const{
  float depth=max(.263f,z+b*ct-w*st);
  return {VP+F*(x+w*ct+b*st)/depth,HORIZ+F*(eye+(reflected?y:-y))/depth};
 }
};
}
