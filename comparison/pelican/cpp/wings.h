#pragma once
#include "bird.h"
namespace bird {
// Map carpal edge to trailing fan. Each feather carries its own flight delay.
struct Wing{
 float s;
 V fan(float u,float v)const{
  float delay=.115f*u+.054f*v;
  float lift=act.flight(delay);
  V lead=bez({.247f,1.745f,.159f},{.12f,2.16f,.216f},{-.546f,2.068f,.266f},{-.787f,1.871f,.235f},u);
  V drift=bez({-.024f,1.437f,.232f},{-.514f,1.267f,.347f},{-1.183f,1.397f,.216f},{-1.427f,1.728f,.146f},u);
  V shut=mix(lead,drift,v);
  shut.z+=.145f*sin(pi*u)*sin(2.42f*v+.44f)+.066f*sin(pi*v);
  shut.x+=.082f*sin(pi*v)*(.48f-u);
  shut.y+=.035f*sin(pi*v);
  V wingRoot(.201f,1.881f,.211f);
  V front,back;
  float t=act.t;
  if(s>0){
   front=bez(wingRoot,{.198f,2.289f,.76f},{-.146f,2.486f,1.43f},{-.395f,2.477f,1.69f},u);
   if(u<.57f)back=bez({-.514f,1.581f,.217f},{-.814f,1.754f,.611f},{-1.352f,1.661f,1.242f},{-1.564f,1.968f,1.583f},u/.57f);
   else back=bez({-1.564f,1.968f,1.583f},{-1.889f,2.319f,1.808f},{-1.346f,2.717f,1.975f},{-.853f,2.811f,2.14f},(u-.57f)/.43f);
  }else{
   front=bez(wingRoot,{.641f,1.99f,.65f},{.964f,1.822f,1.39f},{1.39f,1.953f,1.614f},u);
   if(u<.48f)back=bez({-.498f,1.566f,.223f},{-.121f,1.422f,.626f},{.399f,1.34f,1.047f},{.966f,1.333f,1.47f},u/.48f);
   else back=bez({.966f,1.333f,1.47f},{1.821f,1.255f,1.772f},{2.457f,1.67f,1.877f},{2.478f,2.193f,2.031f},(u-.48f)/.52f);
  }
  V spread=mix(front,back,v);
  spread.y+=.067f*sin(pi*v)+u*(.103f*sin(8*t-4*u+1.5f*v)*s+.134f*act.rock);
  spread.z+=.125f*sin(pi*v);
  V p=mix(shut,spread,lift);
  float extension=lift*(1-lift)*4*u;
  p.z+=extension*(s<0?.921f:.21f);
  p.y+=extension*(s<0?-.031f:-.031f);
  p.x-=extension*(s<0?.35f:.21f);
  p.y+=.014f*u*(1-lift)*sin(8*t-2*u);
  p.z*=s;
  return torso(p);
 }
 void flight(int j,int count,int layer){
  float u=(j+.53f+.169f*randc(j*271+layer))/count;
  float primary=sstep(.45f,.68f,u);
  bool outer=layer==0;
  int seed=j+100*layer+(s>0?0:400);
  float wide=(outer?1.02f:1.29f)/count;
  float end=(outer?1.f:layer==1?.719f:layer==2?.472f:.233f)+randc(seed)*.042f;
  if(!outer)end-=.143f*primary;
  float root=outer?.128f:layer==1?.091f:layer==2?.034f:-.021f;
  float phase=rnd(19+seed)*.84f+u*7.5f;
  float wind=(sin(28*act.t-phase)+.62f*cos(39*act.t-1.15f*phase))*.025f*act.squall;
  int N=outer?22:12,M=outer?14:10;
  int first=verts.size();
  for(int i=0;i<=N;++i){
   float q=i/float(N),v=mix(root,end,q);
   float sweep=(outer?.049f:.013f)+.008f*randc(seed);
   float f=u-sweep*sin(pi*q);
   V c=fan(f,v);
   V g=fan(f+.008f,v)-fan(f-.008f,v),d=fan(f,v+.007f)-fan(f,v-.007f);
   V normal=unit(cross(g,d))*s;
   float spread=act.flight(.115f*u+.054f*v);
   V guide=s>0 ? unit(V(-.071f,-.16f*spread,1)) : rotY(-Z,-pi*spread);
   V n=unit(normal*.52f+guide);
   V across=unit(cross(d,n))*s;
   n=unit(cross(across,d))*s;
   float move=spread*(s>0?.363f:.89f);
   across=unit(mix(across,unit(g),move));
   if(!outer&&s<0)n=unit(mix(n,Z,.61f*spread));
   float round=std::pow(max(.0002f,sin(pi*q)),outer?.544f:.428f);
   float w=wide*round*std::min(2.05f,std::max(.88f,norm(g)/.016f));
   if(!outer&&s<0)w*=1-.161f*spread;
   if(!outer&&s>0)w*=1-.19f*primary*spread;
   w*=1-.56f*primary*sstep(.364f,.819f,q)*act.hold;
   float thickness=(outer?.025f:.026f)*round;
   float offset=(outer?.019f:layer==1?.055f:layer==2?.081f:.098f);
   c+=n*(offset+wind*q*q);
   c.y+=wind*q*q;
   float dark=outer?primary*sstep(.502f-.106f*primary,.603f-.141f*primary,q):0;
   V color=mix(mix(V(186,187,195),ivory,sstep(.143f,.839f,q)),mix(graphite,V(14,19,35),q*q),dark);
   color*=.98f+.039f*randc(seed);
   for(int k=0;k<M;++k){
    float e=(k+.5f)*tau/M,x=cos(e);
    V p=c+across*(x*w)+n*(thickness*(sin(e)-.51f*x*x)-x*.014f*round);
    V paint=color*(1-.081f*x*x);
    if(k==M/4&&outer)paint+=V(8,8,9)*round;
    int id=vert(p,{},paint,dark>.55f?ink:quill);
    verts[id].uv={x,q,outer?1.f:.62f};
   }
  }
  surface(first,N,M,true);
 }
 void make(){
  // A rounded leading edge and a muscular inner core, articulated with the flight feathers.
  int o=verts.size();
  for(int i=0;i<=37;++i)for(int j=0;j<26;++j){
   float u=i/37.f,a=j*tau/26;
   float v=.26f-.246f*cos(a);
   V c=fan(u*.958f,v);
   c.z+=s*.052f*sin(a)*sqrt(max(.002f,sin(pi*u)));
   vert(c,{},mix(down,ivory,.5f+.5f*sin(a)),snow);
  }
  surface(o,37,26,true);
  for(int layer=0;layer<=3;++layer){
   int count=layer==0?22:layer==1?17:layer==2?15:12;
   for(int j=0;j<count;++j)flight(j,count,layer);
  }
 }
};
void make(){
 legs(-1);legs(1);
 body();Wing{-1}.make();Wing{1}.make();head();
}
}
