#pragma once
#include "velo.h"
namespace bird {
const V ivory(251,243,227),down(233,228,219),blue(183,186,198),whitecap(255,251,239),graphite(37,46,65),black(21,24,40),amber(249,129,26),feet(225,77,19),carmine(161,38,16);
V skull(V d){return act.skull(d);}
V torso(V d){return act.body(d);}
// Curved ovoid feathers. The blade bends along the rachis and curls toward its edges.
void plume(V p,V a,V b,V q,V edge,float width,float thick,V c,V tip,int mat=snow,int steps=12,int facets=10,float asym=0){
 int o=verts.size();
 for(int i=0;i<=steps;++i){
  float u=i/(float)steps;V pos=bez(p,a,b,q,u);
  V dir=unit((a-p)*(1-u)*(1-u)+(b-a)*(2*u*(1-u))+(q-b)*(u*u));
  V N=unit(cross(dir,edge));
  V wide=unit(cross(N,dir));float scale=std::pow(max(.0006f,sin(pi*u)),.64f)*(1.19f-.47f*u);
  for(int j=0;j<facets;++j){
   float t=j*tau/facets,f=cos(t);
   V at=pos+wide*(width*scale*f*(1+asym*f))+N*(thick*scale*(sin(t)-.26f*f*f));
   V color=mix(c,tip,sstep(.08f,.94f,u));
   vert(at,{},color*(.95f+.05f*sat(1.4f-abs(f))),mat);
  }
 }
 surface(o,steps,facets,true);
}
void legs(float side){
 V pedal=cycle::pedal(side);
 float a=cycle::pedalPitch(side);
 auto foot=[&](float x,float y,float z){return pedal+rotZ({x,y,z*side},a);};
 V heel=foot(-.068f,.052f,0);
 V hip=torso({-.187f,1.448f,side*.137f}),knee=torso({.045f+.085f*side*cos(act.ang),1.084f+.043f*side*sin(act.ang),side*.161f});
 V line=heel-knee;float length=norm(line);
 float L1=.426f,L2=.431f;
 float near=(length*length+L1*L1-L2*L2)/(2*length);
 V hock=knee+unit(line)*near+unit(cross(line,Z))*sqrt(max(.00001f,L1*L1-near*near));
 V c=side<0?V(202,66,16):feet;
 V y=side<0?V(228,109,21):amber;
 // Trousers feathered through the rear-facing joint.
 bead(hip,.167f,down,snow,25);
 arc(hip,hip+V(.182f,-.114f,.049f*side),knee+V(-.047f,.089f,0),knee,.156f,down,snow,28,23,.084f);
 bead(knee,.084f,down,snow,19);
 V ankle=mix(knee,hock,.434f);
 arc(knee,mix(knee,hock,.17f),mix(knee,hock,.28f),ankle,.084f,down,snow,14,18,.052f);
 for(int i=0;i<10;++i){
  V off=rotX(Y,i*tau/10)*.048f;
  V start=mix(knee,hock,.08f)+off;
  V end=mix(knee,hock,.5f+rnd(i)*.19f)+off*.73f;
  plume(start,start+V(-.015f,-.034f,0),mix(start,end,.65f)+off*.36f,end,rotX(Z,i*tau/10),.031f,.018f,down,ivory,snow,8,8);
 }
 rod(ankle,hock,.042f,c,skin,20,.028f);
 bead(hock,.041f,c,skin,18);
 // Scales are part of the tapered skin surface, avoiding overlapping bands.
 auto scale=[](float u){return sstep(.36f,.65f,u)*sstep(.97f,.871f,u)*sq(.5f+.5f*cos(tau*u*23));};
 hose([&](float u){
   return bez(hock,hock+(heel-hock)*.36f+V(-.022f,-.014f,0),mix(hock,heel,.79f),heel,u);
  },[&](float u){return .03f+.005f*u+.00076f*scale(u);},[&](float u){
   return mix(y,c,.064f+.62f*scale(u));},skin,92,18);
 ball(heel,{.058f,.040f,.06f},y,skin,20,13,a);
 // Four fully webbed toes. The membrane scallops between their tips.
 auto finger=[&](float u,float span){
  float tip=.164f-.033f*span*span;
  float x=mix(-.076f,tip,u);
  float f=std::sin(pi*1.5f*(span+1));
  x-=.032f*f*f*pow4(u);
  float h=.031f-.01f*u-.020f*sstep(.786f,1.f,u)+.009f*sq(span)*u-.006f*f*f*u;
  return foot(x,h,span*(.033f+.097f*u));
 };
 int off=verts.size();
 for(int i=0;i<=18;++i)for(int j=0;j<=30;++j){
  float u=i/18.f,s=j/15.f-1;
  vert(finger(u,s),{},mix(c,y,.2f+u*.8f),skin);
 }
 surface(off,18,31,false);
 for(int j=0;j<4;++j){
  float f=j/1.5f-1;
  hose([&](float u){return finger(u,f);},[](float u){return .018f-.01f*u;},[&](float u){return mix(y,c,sstep(.6f,.98f,u));},skin,19,10);
  V tip=finger(1,f);
  arc(tip,tip+V(.008f,-.005f,0),tip+V(.012f,-.013f,0),tip+V(.008f,-.024f,0),.009f,graphite,beak,7,7,.001f);
 }
}
void body(){
 // A continuous loft from the rump through the sternum and up the S of the neck.
 V knots[]={torso({-1.218,1.609,0}),torso({-.824,1.661,0}),torso({-.276,1.686,0}),
  torso({.052,1.712,0}),torso({.149,1.913,0}),torso({.076,2.133,0}),
  torso({.093,2.302,0}),skull({-.058,.017,0}),skull({.102,.023,0})};
 V widths[]={{.002,.002},{.263,.212},{.446,.352},{.387,.317},{.256,.242},
  {.202,.182},{.211,.186},{.209,.176},{.049,.052}};
 auto curve=[](const V* k,float u){
  int i=std::min(7,std::max(0,(int)u));
  V a=k[std::max(i-1,0)],b=k[i],c=k[i+1],d=k[std::min(i+2,8)];
  float t=u-i;
  return b+.5f*t*(c-a+t*(2*a-5*b+4*c-d+t*(3*(b-c)+d-a)));
 };
 auto neck=[&](float u,float a){
  V p=curve(knots,u),r=curve(widths,u);
  V facing=unit(cross(curve(knots,u+.003f)-curve(knots,u-.003f),Z));
  return p+facing*(r.x*cos(a))+Z*(r.y*sin(a));
 };
 longForm([&](float q,float a){
  float u=8*q;
  float tone=sstep(.44f,1.f,cos(a))*sstep(3.65f,1.96f,u);
  return PV(neck(u,a),mix(ivory,V(188,188,201),tone*.63f));
 },snow,104,58);
 for(int j=0;j<15;++j){
  float u=3.827f+j*.192f;
  float ruf=act.squall*(.82f+.28f*sin(36*act.t+j*1.34f));
  for(float s:{-1.f,1.f}){
   V p=neck(u,pi-.508f*s);
   V tip=p+V(-.089f-rnd(j)*.029f-.067f*ruf,-.118f+.058f*ruf+.022f*randc(67+j),.013f*s);
   plume(p+V(.058,.061,0),p+V(-.053,.037,0),mix(p,tip,.77f)+Y*.027f,tip,Z,.073,.037,down,ivory,snow,11,10);
  }
 }
 for(int j=0;j<4;++j)for(float s:{-1.f,1.f}){
  float u=4.23f-.163f*j,a=s*(.673f+.068f*j);
  V p=neck(u,a);
  V tip=neck(u-.704f,a+.07f*s)+V(.002f,-.043f,.028f*s);
  plume(p+V(-.042,.039,-.016f*s),p+V(.047,.037,.006f*s),tip+V(.023,.019,.019f*s),
    tip,V(.91f,0,-.688f*s),.064f,.025f,ivory,down);
 }
 // Tail fan.
 for(int j=-5;j<=5;++j){
  float f=j*.2f;
  V p=torso({-.685f,1.603f,.111f*f});
  float flutter=.014f*sin(14*act.t+j*.62f)+act.squall*.051f*sin(28*act.t+j*.74f);
  V tip=torso({-1.37f+.104f*f*f,1.648f+.071f*(1-f*f)+flutter+.128f*act.squall,.271f*f});
  plume(p,p+V(-.286f,.105f,0),tip+V(.15f,-.025f,0),tip,Z,.069f,.031f,blue,ivory,snow,15,10);
 }
}
void bill(){
 float open=.179f*pulse(act.t,3.061f,3.36f,3.66f,4.32f)+.027f*pulse(act.t,5.13f,5.34f,5.44f,5.69f);
 float wobble=.014f*sin(2*act.ang-1)+.004f*sin(11*act.t)+act.squall*.045f*sin(19*act.t);
 auto x=[](float u){return -.056f+1.358f*u;};
 auto y=[](float u){return -.032f-.144f*u-.019f*sin(pi*u*1.7f)-.021f*sstep(.911f,1.f,u)+.036f*sstep(.085f,0,u);};
 auto width=[](float u){return (.261f-.188f*sstep(.031f,.72f,u)-.014f*u)*sqrt(sat((1-u)*14));};
 auto gap=[&](float u){return (.014f+.017f*sstep(.214f,0,u)+open*(.2f*u+.8f*sstep(.091f,1,u)))*sstep(.0f,.063f,u);};
 auto sag=[&](float u){
  float t=sat(u),s=std::pow(max(.00001f,sin(pi*t)),.77f);
  return (.359f+wobble-.29f*open)*s*(1.47f-1.02f*t)+.027f;
 };
 // Upper mandible, translucent vermilion at the hook.
 auto upper=[&](float u,float a){
  float h=cos(a);float depth=.094f+.071f*sstep(.36f,.08f,u)-.055f*sstep(.38f,1,u);
  depth*=sqrt(sat((1-u)*16));
  V p=skull({x(u),y(u)+depth*(h>0?h:h*.151f),width(u)*sin(a)});
  V c=mix(V(223,75,15),V(255,169,37),sstep(-.04f,.75f,h));
  c=mix(c,V(237,66,14),sstep(.845f,1,u));
  return PV(p,c);
 };
 longForm(upper,beak,96,52);
 // Dark seam and inside the bill, visible when the bird gasps.
 longForm([&](float u,float a){
  float w=width(u)*1.012f;
  V p=skull({x(u),y(u)-.018f-gap(u)+.008f*cos(a)*sqrt(sat((1-u)*18)),w*sin(a)});
  return PV(p,mix(V(65,17,25),V(106,22,24),u));
 },matte,72,24);
 longForm([&](float u,float a){
  float t=(.746f-.487f*sstep(.002f,.107f,open))*u;
  float w=width(t)*.983f*sqrt(sat((1-u)*3.1f));
  V p=skull({x(t),y(t)-.011f-gap(t)*.5f+cos(a)*.59f*gap(t)*sqrt(sat(1-u*u)),w*sin(a)});
  return PV(p,V(100,25,27));
 },matte,27,22);
 // Thin throat skin. Directional pleats pull towards the tip.
 int first=verts.size();
 for(int i=0;i<=91;++i)for(int j=0;j<=56;++j){
  float u=i/91.f,a=(j/56.f-.5f)*pi,side=sin(a),h=cos(a);
  float f=sin(37*a+10*u-9*u*u+sin(9*a+3*u));
  float k=sin(77*a+18*u-7*u*u);
  float bulge=1+(.015f*f+.005f*k)*sin(pi*u);
  float W=width(u)*(.936f+h*(.37f+.066f*sin(9*act.t))*sin(pi*u))*bulge;
  V p=skull({x(u)-.063f*h*sin(pi*u),y(u)-.018f-gap(u)-sag(u)*h*bulge,W*side});
  V c=mix(V(254,162,24),V(235,78,18),sstep(.11f,.92f,h));
  c=mix(c,V(245,57,18),sstep(.27f,.06f,u)*.65f+.35f*sstep(.65f,.99f,u));
  c+=V(3,7,2)*f+V(1,2,1)*k;
  vert(p,{},c,gel);
 }
 surface(first,91,57,false);
 for(float s:{-1.f,1.f}){
  hose([&](float u){return skull({x(u),y(u)-gap(u)-.029f,s*.94f*width(u)});},[](float u){return .019f-.008f*u;},[&](float u){return mix(amber,V(239,89,16),u);},beak,66,10);
  hose([&](float u){return skull({x(u),y(u)+.001f,s*width(u)});},[](float u){return .0095f-.004f*u;},[&](float u){return mix(V(255,182,44),V(255,123,28),u);},beak,66,10);
  // A continuous lower rim catches the light on the closed seam.
  hose([&](float u){
   return skull({x(u),y(u)-.012f-gap(u),s*.955f*width(u)});
  },[](float u){return .002f+.004f*sqrt(sat(1-u));},[](float){return V(112,30,18);},skin,70,7);
  // A nasal opening on the actual upper surface.
  int o=verts.size();
  for(int j=0;j<=5;++j)for(int k=0;k<27;++k){
   float f=j/5.f,e=k*tau/27.f;
   float u=.293f+.028f*f*cos(e);
   float a=s*(.873f+.101f*f*sin(e));
   V n=unit(act.skull({.115f,cos(a),.69f*sin(a)})-act.head);
   V p=upper(u,a).first+n*(.0008f+.0021f*sq(f));
   vert(p,n,j>4?V(226,87,21):V(114,42,15),skin);
  }
  strip(o,5,27,true);
 }
 auto hook=[&](float u){return skull(bez(V(1.151,-.139,0),V(1.265,-.131,0),V(1.382,-.196,0),V(1.268,-.286,0),u));};
 hose(hook,[](float u){return .0002f+.046f*std::pow(max(.0001f,sin(pi*u)),.79f);},
  [](float u){return mix(V(241,88,17),V(237,49,8),u);},beak,32,24);
}
void face(float s){
 float blink=act.blink;
 V eye(.051f,.067f,.217f*s);
 float R=.108f;
 auto toHead=[&](V a){a.z*=s;return skull(eye+a);};
 // Apricot skin surrounding a glossy spherical eye.
 V mask=skull(eye+V(-.014f,-.012f,-s*.028f));
 ball(mask,{.157f,.146f,.074f},V(245,147,43),skin,40,26,.187f+act.headPitch,act.look);
 V socket=skull(eye+V(-.003f,0,.007f*s));
 ball(socket,{.127f,.124f,.071f},V(117,43,23),skin,38,25,act.headPitch,act.look);
 bead(skull(eye),R,V(255,245,212),snow,42);
 float eyeTurn=.43f-.29f*pulse(act.t,.08f,.52f,1.28f,2.03f)-.81f*pulse(act.t,2.67f,3.27f,3.71f,4.27f)+.109f*act.brave;
 V look=unit({eyeTurn,.034f+.19f*act.alarm+.134f*act.brave+.035f*sin(4.18f*act.t),1});
 auto onEye=[&](V a){return toHead(a*R);};
 V right=unit(cross(Y,look)),up=unit(cross(look,right));
 auto disc=[&](float a,float r){
  return look*cos(r)+(right*cos(a)+up*sin(a))*sin(r);
 };
 int off=verts.size();int rings=23,steps=49;
 for(int i=0;i<=rings;++i)for(int j=0;j<steps;++j){
  float u=i/(float)rings,a=j*tau/steps;
  float scale=.663f+.088f*act.alarm;
  V n=disc(a,u*scale);
  V c=mix(V(6,13,24),V(47,150,162),sstep(.62f,.673f,u));
  c=mix(c,V(18,53,68),sstep(.86f,.92f,u));
  if(u>.63f){
   c*=.98f-.36f*sin(a)+.104f*sin(25*a);
   c+=V(68,43,12)*sstep(.749f,.633f,u);
  }
  V p=toHead(n*(R+.0018f));
  vert(p,unit(p-skull(eye)),c,glass);
 }
 strip(off,rings,steps,true);
 for(int j=0;j<2;++j){
  auto p=onEye(unit(look+(j?right*.204f-up*.178f:-right*.204f+up*.209f)));
  if(blink<.6f)bead(p,j?.0075f:.0167f,white*1.6f,emissive,16);
 }
 // Lids move on the globe. Their edges meet low on the eye.
 for(int j:{-1,1}){
  auto lid=[&](float f,float u){
   float a=f*1.37f;
   float shut=.26f+.075f*act.brave;
   float edge=j>0?1.041f+.125f*act.alarm-.116f*act.brave:-1.045f-.085f*act.alarm;
   edge=mix(edge,-shut,blink);
   float h=mix(edge,j*pi*.5f,u);
   return toHead(V(sin(a),cos(a)*sin(h),cos(a)*cos(h))*(R+.0068f));
  };
  int o=verts.size();
  for(int i=0;i<=13;++i)for(int k=0;k<=32;++k){
   float f=k/16.f-1;
   V p=lid(f,i/13.f);
   vert(p,unit(p-skull(eye)),mix(V(235,120,27),V(254,191,87),i/13.f),skin);
  }
  strip(o,13,33,false);
  hose([&](float u){return lid(2*u-1,0);},[&](float u){return .002f+(j>0?.005f:.002f)*sin(pi*u);},[](float){return V(63,35,33);},skin,33,8);
 }
 float lift=.026f*act.alarm-.018f*blink+.009f*act.brave;
 V a=skull(eye+V(-.174f,.085f+lift,-.064f*s)),b=skull(eye+V(-.047f,.185f+lift,.033f*s));
 V c=skull(eye+V(.074f,.17f+lift,-.002f*s)),d=skull(eye+V(.139f,.079f+lift,-.067f*s));
 plume(a,b,c,d,Z,.053f,.033f,down,ivory,snow,19,14);
}
void head(){
 V p=skull({});
 ball(p,{.331f,.292f,.254f},ivory,snow,55,38,act.headPitch,act.look);
 for(float s:{-1.f,1.f})for(int i=0;i<5;++i){
  V root=skull({-.069f-.009f*i,.111f-.042f*i,.184f*s});
  V tip=skull({-.386f+.022f*i-.055f*act.squall,.032f-.053f*i+act.squall*.044f*sin(19*act.t+i*.42f),.13f*s});
  plume(root,root+V(-.123f,.02f,.046f*s),tip+V(.1f,.045f,.048f*s),tip,Y,.061f,.029f,down,ivory);
 }
 for(int j=0;j<8;++j){
  float a=j/7.f;
  float lift=.071f*act.squall*sin(18*act.t+a)+.01f*act.breathe;
  V root=skull({.12f-.138f*a,.175f,.257f*(a-.5f)});
  V q=skull({-.383f-.105f*sin(pi*a)-.066f*act.squall,.207f+.073f*cos(7*a)+lift,.304f*(a-.5f)});
  plume(root,root+V(-.238f,.212f,.0f),q+V(.10f,-.075f,.0f),q,Z,.075f,.037f,ivory,whitecap,snow,17,12);
 }
 bill();face(-1);face(1);
}
}
