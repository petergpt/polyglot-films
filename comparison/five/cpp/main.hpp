#pragma once
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <initializer_list>
#include <utility>
#include <vector>
using std::floor, std::ceil, std::abs, std::sqrt, std::cos, std::sin, std::exp;
using std::vector, std::max, std::min;
constexpr float PI=3.14159265358979323846f, TAU=PI*2.f;
inline float sat(float x){return std::clamp(x,0.f,1.f);}
inline float sq(float a){return a*a;}
inline float smooth(float x){x=sat(x);return x*x*(3-2*x);}
inline float ss(float a,float b,float x){return smooth((x-a)/(b-a));}
inline float fract(float x){return x-floor(x);}
template <class T> inline T mix(T a,T b,float t){return a+(b-a)*t;}
inline uint32_t hash32(uint32_t i){
 i^=i>>16; i*=0x7feb352du; i^=i>>15;i*=0x846ca68bu;i^=i>>16;return i;
}
inline float rand1(uint32_t seed){return float(hash32(seed)>>8)*(1.f/16777216.f);}
inline float rand2(int x,int y){return rand1(x*12836923u+y*71937317u);}
inline float noise(float x,float y){
 int i=floor(x),j=floor(y);
 float u=smooth(x-i),v=smooth(y-j);
 return mix(mix(rand2(i,j),rand2(i+1,j),u),mix(rand2(i,j+1),rand2(i+1,j+1),u),v);
}
struct Dice{
 uint32_t seed;
 float operator()(){return rand1(++seed);}
 float operator()(float a,float b){return a+(b-a)*(*this)();}
};
struct V{
 float x=0,y=0;
 V operator+(V b)const{return{x+b.x,y+b.y};}
 V operator-(V b)const{return{x-b.x,y-b.y};}
 V operator-()const{return{-x,-y};}
 V operator*(float t)const{return{x*t,y*t};}
 V operator/(float t)const{return{x/t,y/t};}
 V& operator+=(V b){return *this=*this+b;}
 V& operator-=(V b){return *this=*this-b;}
 V& operator*=(float t){return *this=*this*t;}
 V perp()const{return{-y,x};}
};
inline V operator*(float t,V v){return v*t;}
inline float dot(V a,V b){return a.x*b.x+a.y*b.y;}
inline float cross(V a,V b){return a.x*b.y-a.y*b.x;}
inline float len2(V a){return dot(a,a);}
inline float len(V a){return sqrt(len2(a));}
inline V unit(V a){return a*(1.f/sqrt(1e-18f+len2(a)));}
inline V turn(V a,float t){float c=cos(t),s=sin(t);return{a.x*c-a.y*s,a.y*c+a.x*s};}
inline V axis(float t){return{cos(t),sin(t)};}
struct C{
 float r=0,g=0,b=0;
 C operator+(C v)const{return {r+v.r,g+v.g,b+v.b};}
 C operator-(C v)const{return {r-v.r,g-v.g,b-v.b};}
 C operator*(C v)const{return {r*v.r,g*v.g,b*v.b};}
 C operator*(float t)const{return {r*t,g*t,b*t};}
 C operator/(float t)const{return {r/t,g/t,b/t};}
 C& operator+=(C v){return *this=*this+v;}
 C& operator*=(float t){return *this=*this*t;}
};
inline C operator*(float t,C c){return c*t;}
constexpr C white{1,1,1},black{};
inline C hex(int i){return C{float(i>>16),float((i>>8)&255),float(i&255)}*(1.f/255);}
inline float lum(C c){return c.r*.2126f+c.g*.7152f+c.b*.0722f;}
struct Image{
 int w,h;
 float scale,dx,dy;
 vector<C> data;
 Image(int W,int H):w(W),h(H),scale(w/1920.f),dx(1920.f/w),dy(1080.f/h),data(w*h){}
 C& operator()(int i,int j){return data[j*w+i];}
 const C& operator()(int i,int j)const{return data[j*w+i];}
 V pt(int i,int j)const{return{(i+.5f)*dx,(j+.5f)*dy};}
 V px(V p)const{return{p.x/dx-.5f,p.y/dy-.5f};}
 C sample(float x,float y)const{
  x=std::clamp(x,0.f,w-1.f);y=std::clamp(y,0.f,h-1.f);
  int i=x,j=y,k=min(w-1,i+1),l=min(h-1,j+1);
  return mix(mix((*this)(i,j),(*this)(k,j),x-i),mix((*this)(i,l),(*this)(k,l),x-i),y-j);
 }
 C at(V p)const{V q=px(p);return sample(q.x,q.y);}
 void blend(int i,int j,C c,float a){C &v=(*this)(i,j); v=mix(v,c,a);}
 void point(V p,float radius,C col,float alpha=1,bool add=false){
  p=px(p);float r=radius*scale;
  int i0=max(0,int(ceil(p.x-r-.65f))),i1=min(w-1,int(p.x+r+.65f));
  int j0=max(0,int(ceil(p.y-r-.65f))),j1=min(h-1,int(p.y+r+.65f));
  float b=alpha*sat(2*r);
  for(int j=j0;j<=j1;++j)for(int i=i0;i<=i1;++i){
   float a=b*sat(r+.5f-sqrt(sq(p.x-i)+sq(p.y-j)));
   if(add)(*this)(i,j)+=col*a;else blend(i,j,col,a);
  }
 }
 void line(V p,V q,float width,C col,float alpha=1,bool add=false){
  p=px(p);q=px(q);
  V d=q-p;float k=1.f/(1e-10f+len2(d));
  float r=.5f*width*scale,e=max(.5f,r)+.55f;
  int j0=max(0,int(ceil(min(p.y,q.y)-e))),j1=min(h-1,int(max(p.y,q.y)+e));
  float lo=min(p.x,q.x),hi=max(p.x,q.x),s=d.y==0?0:d.x/d.y;
  float b=alpha*sat(2*r);
  r=max(.5f,r);
  for(int j=j0;j<=j1;++j){
   float a0=lo,a1=hi;
   if(abs(d.y)>2.f){
    float xc=p.x+s*(j-p.y),mx=abs(s)*e;
    a0=max(a0,xc-mx);a1=min(a1,xc+mx);
   }
   int i0=max(0,int(ceil(a0-e))),i1=min(w-1,int(a1+e));
   for(int i=i0;i<=i1;++i){
    V z={i-p.x,j-p.y}; z-=d*sat(dot(z,d)*k);
    float a=b*sat(r+.5f-len(z));
    if(add)(*this)(i,j)+=col*a;else blend(i,j,col,a);
   }
  }
 }
 void blur(int r,int n=1){
  if(r<=0)return;
  Image tmp(w,h);float f=1.f/(2*r+1);
  for(int rep=0;rep<n;++rep){
   for(int j=0;j<h;++j){
    C v=(*this)(0,j)*float(r+1);
    for(int i=1;i<=r;++i)v+=(*this)(min(w-1,i),j);
    for(int i=0;i<w;++i){
     tmp(i,j)=v*f; v+=(*this)(min(w-1,i+r+1),j)-(*this)(max(0,i-r),j);
    }
   }
   for(int i=0;i<w;++i){
    C v=tmp(i,0)*float(r+1);
    for(int j=1;j<=r;++j)v+=tmp(i,min(h-1,j));
    for(int j=0;j<h;++j){
     (*this)(i,j)=v*f; v+=tmp(i,min(h-1,j+r+1))-tmp(i,max(0,j-r));
    }
   }
  }
 }
};
inline V bez(V a,V b,V c,V d,float t){float u=1-t;return a*(u*u*u)+b*(3*u*u*t)+c*(3*u*t*t)+d*(t*t*t);}
void scene(Image&,float);
int main(int argc,char** argv){
 if(argc!=6)return 2;
 int w=atoi(argv[1]),h=atoi(argv[2]),first=atoi(argv[3]),count=atoi(argv[4]),total=atoi(argv[5]);
 if(w<1||h<1||first<0||count<0||total<first+count||!total)return 2;
 Image frame(w,h);
 vector<unsigned char> out(w*h*3);
 for(int n=first;n<first+count;++n){
  std::fill(frame.data.begin(),frame.data.end(),black);
  scene(frame,float(n)*6.f/total);
  for(int i=0;i<w*h;++i){
   auto v=frame.data[i];
   float dither=rand1(i*497341u)-.5f;
   out[3*i]=sat(v.r)*255+.5f+dither;
   out[3*i+1]=sat(v.g)*255+.5f+dither;
   out[3*i+2]=sat(v.b)*255+.5f+dither;
  }
  if(fwrite(out.data(),1,out.size(),stdout)!=out.size())return 1;
 }
 return 0;
}
