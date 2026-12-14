#pragma once
#include "dance.h"
// Cherry enamel touring roadster, 36 by 18 transmission.
namespace cycle {
struct Wire{V p,axis,root,end;};
vector<Wire> wires;
const V chrome(226,229,233),gun(90,101,114),brass(247,183,76),tyre(23,27,39),ox(118,44,26),saddle(87,33,22),cream(241,209,159);
const V red(222,16,25),scarlet(245,27,18),deep(148,7,22);
const V rear(-.754f,.412f,0),front(.799f,.412f,0),crank(.0f,.485f,0);
const V seat(-.236f,1.235f,0),bar(.543f,1.170f,0);
V pedal(float s){return crank+pol(act.ang)*(.179f*s)+Z*(s*.177f);}
float pedalPitch(float s){return .151f*s*sin(act.ang-.68f)-.052f;}
void sleeve(V a,V b,float radius=.024f){
 rod(a,b,radius,red,paint,24);
 V d=unit(b-a);
 for(int j:{-1,1}){
  V root=j==-1?a:b;
  V e=-j*d;
  rod(root,root+e*.056f,radius*1.22f,deep,paint,22,radius*1.04f);
  rod(root+e*.048f,root+e*.052f,radius*1.083f,brass,metal,20);
  rod(root+e*.059f,root+e*.061f,radius*1.025f,brass,metal,20);
 }
}
void wheel(int right){
 V p=right?front:rear;
 float steering=right?(.018f*act.stride-.085f*act.rock):0;
 V u=rotY(X,steering),side=cross(u,Y);
 auto rim=[&](float r,float width,V c,int mat,float z=0,int faces=12){
  hoop(p+side*z,u,Y,r,width,c,mat,164,faces);
 };
 // Deep, dark tread and a thin raised tan sidewall around a polished box rim.
 rim(.382f,.030f,tyre,rubber,0,22);
 for(int s:{-1,1}){
  rim(.375f,.0075f,cream,rubber,s*.023f,10);
  rim(.388f,.0025f,V(79,72,67),rubber,s*.0278f,8);
  rim(.36f,.0072f,chrome,metal,s*.0115f,11);
  rim(.354f,.0035f,brass,metal,s*.009f,8);
  rim(.399f,.0017f,V(32,36,45),rubber,s*.024f,7);
 }
 rim(.355f,.009f,gun,metal);
 rod(p-side*.093f,p+side*.093f,.019f,chrome,metal,24);
 for(int s:{-1,1}){
  auto hub=[&](float z,float thick,float r,V c,int facets=22){
   rod(p+side*(s*z),p+side*(s*(z+thick)),r,c,metal,facets);
  };
  hub(.029f,.009f,.041f,chrome);hub(.038f,.01f,.034f,gun);
  hub(.088f,.014f,.022f,brass,6);hub(.102f,.006f,.013f,chrome,8);
  bead(p+side*(s*.107f),.010f,gun,metal);
 }
 for(int i=0;i<22;++i){
  int s=(i&1)?-1:1;
  float a=i*tau/22+act.wheel;
  auto dir=[&](float t){return u*cos(t)+Y*sin(t);};
  V root=p+side*(s*.035f)+dir(a+((i%4<2)?.59f:-.59f))*.031f;
  V end=p+dir(a)*.35f;
  wires.push_back({inBike(p),inBike(side),inBike(root),inBike(end)});
  rod(mix(root,end,.946f),end,.0025f,chrome,metal,7);
  if(i==0)rod(p+dir(a+.13f)*.331f,p+dir(a+.13f)*.35f,.0037f,brass,metal,8);
 }
 float start=right?.942f:.35f,stop=right?2.94f:3.53f;
 // Rolled edges on an enamel mudguard.
 int base=verts.size();
 for(int i=0;i<=104;++i){
  float a=mix(start,stop,i/104.f);V dir=cos(a)*u+sin(a)*Y;
  for(int j=0;j<=12;++j){
   float f=(j-6)/6.f;
   V normal=unit(dir+side*f*.62f);
   vert(p+dir*(.444f-.013f*f*f)+side*(.043f*f),normal,j==2||j==10?scarlet:red,paint);
  }
 }
 strip(base,104,13,false);
 for(int s:{-1,1}){
  hoop(p+side*(s*.042f),u,Y,.431f,.0039f,deep,paint,98,8,start,stop);
  hoop(p+side*(s*.028f),u,Y,.4385f,.00145f,brass,metal,98,7,start,stop);
  float a=stop-.238f;
  V end=p+(u*cos(a)+Y*sin(a))*.431f+side*(.041f*s);
  rod(p+side*(.079f*s),end,.0037f,chrome,metal,8);
  bead(end,.0061f,brass,metal);
 }
 if(!right){
  ball(p+V(-.443f,.027f,0),V(.022f,.039f,.036f),gun,metal,18,12);
  ball(p+V(-.456f,.027f,0),V(.018f,.031f,.027f),V(242,18,8),glass,18,12);
 }
}
void gears(){
 // Radius solves 104 roller pitches around the common tangents and wrap arcs.
 constexpr float r=.1130490992f,l=r/2,z=.071f;
 V p=crank+Z*z,q=rear+Z*z;
 auto gear=[&](V h,float radius,int teeth,float phase){
  ring(h,radius-.0095f,.009f,chrome,metal,100,10);
  ring(h+Z*.004f,radius-.018f,.00265f,brass,metal,80,8);
  for(int i=0;i<teeth;++i){
   float a=i*tau/teeth+phase;
   V d=pol(a);
   box(h+d*(radius-.002f),d*.007f,pol(a+.5f*pi)*.0043f,Z*.0035f,chrome,metal);
  }
  for(int i=0;i<5;++i){
   V d=pol(i*tau/5+phase);
   rod(h+d*.009f,h+d*(radius-.014f),.014f,chrome,metal,12,.009f);
   bead(h+d*(radius-.023f)+Z*.009f,.0053f,gun,metal,9);
  }
 };

 V d=p-q;float D=norm(d);
 float alpha=std::atan2(d.y,d.x),beta=std::acos((l-r)/D);
 float a=alpha+beta,b=alpha-beta;
 V A=pol(a),B=pol(b);
 float L=norm(p+A*r-q-A*l),R=2*beta*r,S=(tau-2*beta)*l;
 float path=2*L+R+S;
 auto chain=[&](float t){
  t-=std::floor(t/path)*path;
  if(t<L)return mix(q+A*l,p+A*r,t/L);
  if((t-=L)<R)return p+pol(a-t/r)*r;
  if((t-=R)<L)return mix(p+B*r,q+B*l,t/L);
  return q+pol(b-(t-L)/l)*l;
 };
 gear(p,r,36,act.ang+a+L/r+pi/36);gear(q,l,18,act.wheel+a+pi/18);
 const int links=104;
 for(int i=0;i<links;++i){
  float t=i*(path/links)-act.ang*r;
  V start=chain(t),finish=chain(t+path/links);
  rod(start,finish,.0058f,V(52,48,51),metal,7,-1,false);
  V pin=start+Z*.007f;
  rod(pin,finish+Z*.007f,.0042f,i&1?gun:brass,metal,7,-1,false);
  rod(pin,pin+Z*.004f,.0034f,chrome,metal,6);
 }
 for(float s:{1.f,-1.f}){
  V foot=pedal(s),source=crank+Z*(s*.106f),wrist=foot-Z*(s*.071f);
  rod(crank,source,.031f,gun,metal);
  rod(source,wrist,.0195f,chrome,metal,20,.012f);
  rod(source,source+Z*(s*.021f),.023f,chrome,metal,20);
  bead(source+Z*(s*.023f),.014f,brass,metal);
  rod(wrist,foot+Z*(s*.069f),.011f,chrome,metal);
  V along=rotZ(X,pedalPitch(s)),normal=rotZ(Y,pedalPitch(s));
  for(float x:{-.046f,.046f}){
   box(foot+along*x,along*.011f,normal*.014f,Z*.069f,tyre,rubber);
   box(foot+along*x-Z*.001f,along*.012f,normal*.005f,Z*.063f,brass,metal);
  }
  for(float z1:{-.065f,.065f}){
   box(foot+Z*z1,along*.057f,normal*.012f,Z*.005f,chrome,metal);
   box(foot+Z*(z1*1.09f),along*.035f,normal*.007f,Z*.003f,V(255,124,13),beak);
  }
 }
}
void details(){
 V A=crank+unit(seat-crank)*.662f,B=bar+(front-bar)*.231f;
 sleeve(crank,A,.028f);sleeve(crank,B,.030f);sleeve(A,bar,.025f);sleeve(B,bar,.036f);
 for(int s:{-1,1}){
  V axle=rear+Z*(s*.082f);
  rod(crank+Z*(s*.037f),axle,.0145f,red,paint,18,.01f);
  rod(A+Z*(s*.025f),axle,.0145f,red,paint,18,.01f);
  bead(axle,.021f,deep,paint);
  V shoulder=B+V(.013f,-.042f,s*.062f);
  arc(shoulder,shoulder+V(.057f,-.224f,0),front+V(-.125f,.054f,.084f*s),front+Z*(.084f*s),.021f,red,paint,28,19,.013f);
  rod(shoulder,shoulder+V(.011f,-.044f,0),.0225f,chrome,metal);
  bead(front+Z*(.084f*s),.021f,deep,paint);
 }
 rod(B+V(.013f,-.042f,-.069f),B+V(.013f,-.042f,.069f),.023f,chrome,metal);
 rod(A,seat,.021f,chrome,metal);
 rod(seat+V(-.104f,-.045f,-.049f),seat+V(.047f,-.036f,-.049f),.007f,gun,metal);
 for(int s:{-1,1}){
  V p=seat+V(-.111f,-.038f,s*.054f);
  hose([&](float u){return p+V(.024f*cos(8*pi*u),.064f*u,.024f*sin(8*pi*u));},[](float){return .004f;},[&](float){return chrome;},metal,60,6);
  arc(p,seat+V(-.06f,-.084f,.026f*s),seat+V(.073f,-.062f,.027f*s),seat+V(.12f,.008f,.022f*s),.0067f,chrome,metal);
 }
 // Hand-tooled leather saddle.
 longForm([=](float u,float a){
  V loc=seat+V(.37f*u-.181f,.014f+.023f*sq(u-.5f)*4,0);
  float w=(.131f-.088f*sstep(.22f,.68f,u))*sqrt(sat(u*7)*sat((1-u)*12));
  return PV(loc+V(0,(.031f+.008f*(1-u))*cos(a),w*sin(a)),cos(a)<-.3f?saddle:ox);
 },leather,42,22);
 for(int s:{-1,1})for(int i=0;i<4;++i)bead(seat+V(-.12f+.024f*i,.019f,.13f*s),.005f,brass,metal,8);
 V stem(.504f,1.334f,0),centre(.65f,1.361f,0);
 rod(bar,stem,.019f,chrome,metal,24);rod(bar,bar+V(-.009f,.038f,0),.031f,brass,metal);
 rod(stem,centre,.019f,chrome,metal,22);bead(stem,.024f,chrome,metal);
 rod(centre-Z*.052f,centre+Z*.052f,.023f,brass,metal);
 for(int s:{-1,1}){
  V elbow=centre+V(-.012f,.031f,.264f*s);
  arc(centre,centre+Z*(s*.183f),centre+V(.099f,.06f,.253f*s),elbow,.0147f,chrome,metal,24,16);
  V d=unit({-.94f,-.228f,.18f*s});
  rod(elbow,elbow+.163f*d,.0205f,saddle,leather,20,.0247f);
  for(int j=0;j<13;++j){
   float f=j/13.f;
   rod(elbow+d*(.012f+.146f*f),elbow+d*(.018f+.146f*f),.0215f+.004f*f,ox,leather,16);
  }
  rod(elbow,elbow+.012f*d,.023f,brass,metal);bead(elbow+.165f*d,.024f,brass,metal);
  arc(elbow,elbow+V(.0f,-.084f,0),elbow+V(-.097f,-.075f,0),elbow+V(-.142f,-.104f,0),.0075f,chrome,metal,14,9);
  bead(elbow+V(-.142f,-.104f,0),.009f,chrome,metal);
  arc(elbow,elbow+V(.224f,-.004f,.025f*s),bar+V(.353f,-.258f,.134f*s),B+V(.02f,-.034f,.06f*s),.0045f,tyre,rubber,28,7);
 }
 ball(centre+V(.005f,.043f,.157f),{.048f,.034f,.048f},brass,metal,28,16);
 bead(centre+V(.005f,.079f,.157f),.008f,gun,metal);
 // Dynamo lamp and slotted mounting.
 V lamp(.771f,1.112f,0);
 rod(bar+V(.03f,-.11f,0),lamp,.011f,gun,metal);
 ball(lamp,{.089f,.066f,.066f},deep,paint,30,18,.09f);
 rod(lamp+X*.048f,lamp+X*.066f,.064f,chrome,metal,36);
 ball(lamp+X*.063f,{.018f,.055f,.055f},V(252,218,139),glass,26,16);
}
void make(){wires.clear();wheel(0);wheel(1);details();gears();}
}
