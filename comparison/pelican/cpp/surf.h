#pragma once
// A marching breaker, a torn sheet at the coping and a ballistic fan of droplets.
namespace sea {
struct Breaker {
 float u,alpha,age,speed,root;
 Breaker(float f){
  u=f;
  alpha=std::pow(max(0.f,1-f*f),1.16f);
  float hit=2.889f+.112f*f*f+.132f*f+.029f*noise(f*5,19);
  age=act.t-hit;
  float texture=.574f*noise(11*f,22)+.293f*noise(29*f,31)+.138f*noise(73*f,5);
  speed=alpha*(3.68f+3.15f*texture);
  root=11.807f-act.road-.793f+2.29f*u;
 }
 V position(float v)const{
  float t=max(0.f,age);
  float x=root+v*(t*.792f+.072f*sin(u*10+v*3));
  float h=age<0?-.756f+alpha*1.319f*sstep(-.514f,0,age):-.756f+alpha*1.319f+speed*t-6.41f*t*t;
  float y=mix(-.431f,max(-.53f,h),v);
  float z=-2.079f+min(0.f,age)*6.25f-.712f*(1-v)*(1-v)-.073f*sin(u*13+v*2);
  z+=sstep(0,.358f,age)*.271f*v;
  return {x,y,z};
 }
};
void breaker(){
 if(act.t<2.2f||act.t>4.08f)return;
 int o=verts.size(),N=182,M=26;
 for(int i=0;i<=N;++i){
  float u=i*2.f/N-1;
  Breaker b(u);
  for(int j=0;j<=M;++j){
   float v=j/float(M);
   V q=b.position(v);
   float noise1=noise(u*29+v*.22f,v*4.2f+act.t*1.7f);
   float noise2=noise(u*85+v*.663f,v*13.2f);
   q.y+=.089f*noise1*v;q.z+=.181f*noise2*v;
   V tint=mix(V(32,126,162),V(128,206,201),sstep(.33f,.93f,v)+.35f*(noise1-.45f));
   float foam=sstep(.88f,.991f,v+.251f*noise2-.046f)+sstep(.792f,.93f,noise1+.133f*noise2)*.78f;
   tint=mix(tint,V(255,239,208),sat(foam));
   vert(q,{},tint,emissive);
  }
 }
 strip(o,N,M+1,false);
}
struct Drop{
 V p,dir;float r,weight,stretch,hot;V col;
 void spray(vector<V>&pixels,bool coarse){
  V a=cam.project(p);if(a.z<.5f)return;
  float radius=cam.lens*r/a.z;
  float amount=weight*min(1.f,1.49f*radius);
  radius=max(coarse?1.f:.69f,radius);
  V dv=cam.project(p+dir*.008f)-a;
  float sign=std::min(norm(dv)*.54f,radius*1.87f)*stretch;
  float len=radius+sign;
  float s=1/max(1e-4f,norm({dv.x,dv.y,0}));
  float nx=dv.x*s,ny=dv.y*s;
  if(nx*nx+ny*ny<.85f)nx=1,ny=0;
  int x1=max(0,(int)(a.x-len)),x2=min(cam.w-1,(int)(a.x+len));
  int y1=max(0,(int)(a.y-len)),y2=min(cam.h-1,(int)(a.y+len));
  if(x1>x2||y1>y2)return;
  float bright=hot*sstep(.25f,1.f,radius);
  for(int y=y1;y<=y2;++y)for(int x=x1;x<=x2;++x){
   float dx=x+.5f-a.x,dy=y+.5f-a.y;
   float t=(dx*nx+dy*ny)/len,b=(dx*ny-dy*nx)/radius;
   float d=t*t+b*b;if(d>=1)continue;
   int id=y*cam.w+x;
   if(a.z>buf.data[id].z+.016f)continue;
   float light=sat(.56f-.44f*(dx+dy)/radius);
   float f=amount*(coarse?sstep(1,.016f,d):sstep(1,.393f,d));
   V c=col+V(76,62,39)*((light-.38f)*.76f+bright*(.45f+.55f*light));
   pixels[id]=mix(pixels[id],c,f);
  }
 }
};
void spray(vector<V>&pixels){
 if(act.t<2.39f||act.t>4.637f)return;
 // Whitewater on the spilling lip, with pockets of dark water below it.
 for(int j=0;j<4700;++j){
  int k=13512+j*61;
  float f=randc(k),r=rnd(k+1);
  Breaker b(f);
  float v=1-.31f*sq(rnd(k+2));
  V q=b.position(v);
  float age=sstep(-.2f,.265f,b.age);
  q.x+=randc(k+3)*.105f;q.y+=randc(k+4)*(.11f*age+.057f);q.z=min(-1.992f,q.z+.188f*rnd(k+5));
  if(q.y<.297f||q.y>3.7f)continue;
  float radius=(.016f+.081f*r*r)*(.68f+.63f*age);
  float shade=sstep(.72f,1,v)+.31f*randc(k+6);
  V color=mix(V(76,158,179),V(245,244,221),shade);
  Drop{q,{1,2,0},radius,.77f,.12f,.11f,color}.spray(pixels,true);
 }
 // Broken groups keep the high spray in streaks, then fall away independently.
 for(int j=0;j<218;++j){
  int id=3182+j*79;
  float u=randc(id);
  Breaker b(u);
  float strength=rnd(id+1);
  float lateral=1.12f+randc(id+2)*1.85f;
  float toward=1.31f+randc(id+3)*1.74f;
  float speed=(3.3f+4.84f*strength)*(.47f+.53f*b.alpha);
  float launch=.118f*rnd(id+4);
  for(int n=0;n<37;++n){
   int k=id*77+n*11;
   float age=b.age-launch-.046f*rnd(k)-.082f*sq(rnd(k+1));
   if(age<0)continue;
   float burst=sstep(.014f,.38f,age);
   float lift=speed*(.62f+.435f*rnd(k+2));
   float x=lateral+.34f*randc(k+3)+.391f*burst*randc(k+4);
   float z=toward+.61f*randc(k+5);
   float height=.46f+age*(lift-5.61f*age);
   V p={b.root+x*age+.033f*randc(k+6),height,-2.117f+z*age};
   if(height<.32f)continue;
   V dir(x,lift-10.6f*age,z);
   float r=(.004f+.027f*pow4(rnd(k+7)))*(.727f+.523f*(1-burst));
   float relief=sstep(.09f,.36f,age);
   float glint=pow4(rnd(k+8));
   V color=mix(V(157,202,207),V(247,236,197),.2f+.65f*rnd(k+9));
   float a=(1-sstep(.66f,1.29f,age))*sstep(.27f,.5f,height);
   Drop{p,dir,r,a*.936f,.95f,glint+relief*.48f,color}.spray(pixels,false);
  }
 }
 // A few sun-bright droplets blow past the camera side of the wings.
 for(int i=0;i<710;++i){
  int k=i*91+512;
  float age=act.t-2.974f-.296f*rnd(k);
  if(age<0)continue;
  V v(1.11f+3.313f*rnd(k+1),3.494f+3.716f*rnd(k+2),2.18f+2.03f*rnd(k+3));
  V p=V(10.29f-act.road+1.744f*randc(k+4),.53f,-1.878f)+v*age-Y*(4.84f*age*age);
  if(p.y<.085f)continue;
  Drop{p,v-Y*(9.65f*age),.0036f+.006f*rnd(k+6),.8f,1.42f,.86f,V(231,218,174)}.spray(pixels,false);
 }
}
}
