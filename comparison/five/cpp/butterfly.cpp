#include "main.hpp"

// Elongated scales in imbricate rows. The same material coordinates are
// queried for the uncovered wing and the rays leaving the water.
namespace {
struct Scale{
 float x,y,w,tilt,pitch,bend,flute,hue,gain,phase,seed;
 Scale(int i,int j) {
  Dice r{hash32(i*18389u+j*667u)};
  x=(i+.49f*(j&1))*139+r(-8,8); y=j*93.f+r(-15,15);
  w=r(68,85); tilt=r(-.13,.13); pitch=r(14,19);
  bend=r(-.0006f,.0006f);flute=r(2.1f,3.8f);
  hue=r(-.11,.11);gain=r(.68,1.14);phase=r(0,6.28);seed=r(-100,100);
 }
 float distance(float u,float v,float& h,float& a)const{
  h=v-y;
  a=(u-x-h*(tilt+h*bend))/(w*(1+.00031f*h-.000011f*h*h));
  float z=sq(a);
  float lobes=.5f+.5f*cos(TAU*(flute*a+phase+.04f*sin(17*a)));
  float notch=(8+5*sin(9*a+phase))*sq(lobes)*lobes;
  float tip=48-z*(18+25*z*z)-notch+3*sin(a*7+phase);
  return min((1-abs(a))*w,tip-h);
 }
};
struct Field{
 vector<Scale> grid;
 Field(){for(int j=-24;j<=24;++j)for(int i=-24;i<=24;++i)grid.emplace_back(i,j);}
 const Scale &get(int i,int j)const{return grid[(j+24)*49+i+24];}
};
C pigment(float x){
 C midnight{.045f,.061f,.19f},sapphire{.073f,.26f,.82f},aqua{.045,.74,.97},
 jade{.022,.77,.53},forest{.068,.304,.228},bronze{.64,.293,.075},gold{1,.724,.193};
 if(x<.25f)return mix(midnight,sapphire,ss(-.09,.25,x));
 if(x<.51f)return mix(sapphire,aqua,ss(.25,.51,x));
 if(x<.73f)return mix(aqua,jade,ss(.51,.73,x));
 if(x<.93f)return mix(jade,forest,ss(.73,.93,x));
 if(x<1.10f)return mix(forest,bronze,ss(.93,1.10,x));
 return mix(bronze,gold,ss(1.10,1.27,x));
}
struct Wing{
 Field field;
 float t,pixel;
 float phase,theta,s,co,si;
 V origin;
 Wing(float time,float px):t(time),pixel(px) {
  phase=t*2.17f; theta=.027f*sin(phase*.76f);
  s=1+.016f*sin(t*1.93f);
  co=cos(theta);si=sin(theta);
  origin={960+20*sin(phase*.77f),540+19*sin(phase*.89f-.62f)};
 }
 V forward(V p)const{
  p=p-V{960,540};
  return origin+V{co*p.x-si*p.y,si*p.x+co*p.y}*s;
 }
 C sample(V p,float px)const{
  p=(p-origin)/s;
  V world{co*p.x+si*p.y,-si*p.x+co*p.y};
  float u0=world.x*.926f+world.y*.378f, v0=world.y*.926f-world.x*.378f;
  float glide=.00394f*u0+.0025f*v0-phase;
  float bend=sin(glide);
  float u=u0+29*sin(.00349f*v0+.0008f*u0)+11*bend;
  float v=v0+.000075f*sq(u0)-11*sin(.0031f*u0+.001f*v0)+8*bend;
  // Test the foremost scallop first. A previous row casts a soft contact shadow.
  int j0=int(floor((v-67)/93))+1;
  float nearest=-200,h=0,a=0,edge=0;
  const Scale* sc=nullptr;
  float ragged=.94f*(noise(u*.45f,v*.47f)-.5f);
  for(int j=j0;j<j0+3 && !sc;++j){
   int i=int(floor(u/139.f-.49f*(j&1)+.5f));
   const Scale* first=&field.get(i,j);
   int dk=u<first->x?-1:1;
   for(int k=0;k<2;++k){
    const Scale& m=first[k*dk];
    edge=m.distance(u,v,h,a)+ragged;
    if(edge>=0){sc=&m;break;}
    nearest=max(nearest,edge);
   }
  }
  if(!sc)return {.014,.027,.055};
  auto &q=*sc;
  float groove=a*q.pitch+.017f*sin(h*.087f+q.phase)+.023f*sin(29*a+.04f*h);
  float k=TAU*groove;
  float amberStripe=.53f*ss(300.f,44.f,abs(u0-530.f+.22f*v0+47*sin(.009f*v0)));
  float diffraction=.525f+.00049f*u0+.138f*sin(.0044f*u0+.002f*v0+1.7f)+.242f*bend+q.hue+amberStripe;
  diffraction+=.096f*a+.069f*sin(3.5f*a+q.phase+.029f*h);
  float shine=ss(-.31f,.98f,cos(glide+.58f*a+q.hue));
  C rgb=pigment(diffraction);
  float grain=noise(u*.79f,v*.73f);
  float pitch=px*q.pitch/q.w;
  float aa=ss(.97f,.11f,pitch);
  float rib=.5f+.5f*cos(k);
  float irid=.5f+.5f*cos(k+.86f);
  float crossbar=.5f+.5f*cos(h*2.9f+1.8f*sin(groove*19.1f)+.6f*grain);
  float matrix=.35f+.69f*rib+.43f*sq(rib)*sq(rib)-.21f*sq(1-rib)*(1-crossbar);
  float structure=mix(.797f,matrix,aa);
  float edgeGlow=ss(4.f,.55f,edge);
  float fleck=sq(sq(irid))*sq(irid)*aa;
  float energy=q.gain*(.8f+.45f*shine)*(.9f+.12f*sin(q.phase+.05f*h+2*a));
  energy*=.61f+.39f*ss(-125,15,h);
  energy*=.84f+.16f*ss(1,.78,abs(a));
  energy*=.24f+.76f*ss(1,-29,nearest);
  energy*=1+(grain-.5f)*.32f*aa;
  C sheen=mix(C{.52,.88,1},C{1,.85,.51},ss(.85f,1.21f,diffraction));
  C c=(rgb*structure+sheen*(.055f+(.09f+.31f*shine)*fleck))*energy;
  c+=sheen*((.18f+.3f*rib)*edgeGlow*energy);
  return c+C{.009,.016,.038};
 }
};
struct Drop{
 V centre;
 float radius;
 V along;
 float stretch;
 void field(V p,float& f,V& g)const{
  V d=p-centre;
  float u=dot(d,along)/stretch,v=dot(d,along.perp())*stretch;
  f=.5f*(radius-(u*u+v*v)/radius);
  g=(along*(u/stretch)+along.perp()*(v*stretch))/radius;
 }
};
struct Water{
 Drop d[3];
 float r[3]={148,88,78};
 float t;
 V path(float t)const{return{330+208*t+10*sin(3.14159f*t/1.5f),201+109*t+12*sin(2.23f*t-.25f)};}
 Water(const Wing& wing):t(wing.t){
  float a=2,b=3.5f;
  float rA=r[0],rB=std::cbrt(rA*rA*rA+r[1]*r[1]*r[1]);
  V c=wing.forward(path(t));
  V dir=turn(unit(V{2,1}),wing.theta);
  float vol=rA*rA*rA,wobble=.025f*sin(7*t);
  for(int i=1;i<=2;++i){
   float hit=i==1?a:b,dt=t-hit, f=ss(0,.36f,dt);
   V center=wing.forward(path(hit))+dir*((r[i]+(i==1?rA:rB)+4)*wing.s);
   d[i]={mix(center,c,f),max(.01f,r[i]*wing.s*(1-f)),dir,1.f+.13f*ss(-.027f,.08f,dt)};
   vol+=r[i]*r[i]*r[i]*f;
   float k=max(0.f,dt-.055f);
   wobble+=.178f*sin(24*k)*exp(-3.54f*k);
   c+=dir*(32*sin(PI*ss(0,.46f,dt)));
  }
  d[0]={c,std::cbrt(vol)*wing.s,turn(dir,.2f*sin(8*t)),1+wobble};
 }
 C surface(const Wing& wing,V p)const{
  float px=wing.pixel;
  float f=-1e7f,R=0, neck=0;
  V g;
  for(auto &drop:d){
   float r=drop.radius;
   if(r<1 || len2(p-drop.centre)>4.2f*sq(r))continue;
   float b;V n;drop.field(p,b,n);
   float h=sat(.5f+.5f*(b-f)/23.f);
   neck=max(neck,4*h*(1-h));
   f=mix(f,b,h)+23*h*(1-h);
   R=mix(R,r,h);g=mix(g,n,h);
  }
  if(f<-100.f)return wing.sample(p,px);
  V sun=unit(V{-.64f,-.78f});
  float cosL=dot(unit(g),sun);
  C base;
  if(f<px){
   float penumbra=ss(1.24f,-.2f,cosL);
   base=wing.sample(p,px);
   base*=1-(.16f+.62f*penumbra)*ss(-R*(.09f+.4f*penumbra),1,f);
   base+=C{.5,.86,1}*(ss(-R*.24f,0,f)*ss(.44f,1,cosL)*.19f);
   if(f<0)return base;
  }
  float q=sat(2*f/R),z=sqrt(q);
  V n=g*min(1.f,.999f/max(.0001f,len(g)));
  float warp=.445f+.09f*q+.46f*ss(.27f,.014f,q);
  V lens=p-n*(R*warp);
  float footprint=px*(.55f+5.f*neck+ss(.29f,.19f,q)*4.f);
  C transmitted=wing.sample(lens,footprint);
  // Three paths for short and long wavelengths diverge near the rim.
  if(q<.31f){
   V dispersion=n*(1.85f*(1-q/.31f));
   transmitted.r=wing.sample(lens+dispersion,footprint).r;
   transmitted.b=wing.sample(lens-dispersion,footprint).b;
  }
  float dark=1-.87f*ss(.37f,.034f,q);
  float focus=ss(.015f,.15f,q)*ss(.54f,.14f,q)*sq(sat(-cosL+.18f));
  C wet=transmitted*(dark*(1.02f+.92f*focus));
  wet+=C{.72,.95,1}*(focus*.53f+.036f+.033f*sat(cosL));
  // Window through a canopy, reflected in the convex top surface.
  V refl{2*n.x*z,2*n.y*z};
  float canopy=.5f+.5f*sin(refl.x*17.1f+2*sin(16*refl.y)+.7f*sin(27*refl.x+.61f*t));
  float sky=ss(.12f,-.5f,refl.y+.28f*canopy);
  wet=mix(wet,C{.64,.88,1},(.11f+.49f*sq(1-z))*sky);
  wet+=C{.68,.91,1}*((.09f+.77f*sat(cosL))*ss(6,.35f,f));
  V light=turn(n-V{-.365f+.019f*sin(1.5f*t),-.51f+.023f*cos(t)},-.5f);
  float patch=sq(light.x/.177f)+sq(light.y/.094f);
  float glint=sq((light.x-.22f)/.053f)+sq((light.y+.023f)/.043f);
  float arc=ss(.045f,0,abs(len(n)-.87f))*ss(.82f,.99f,cosL);
  wet+=C{.93f,.995f,1.f}*(.83f*ss(1.37f,.53f,patch)+.19f*ss(4,0,patch)+1.6f*ss(1.42f,.46f,glint)+.83f*arc);
  float caustic=sq((light.x+.12f)/.32f)+sq((light.y-1.44f)/.053f);
  wet+=C{.65,.89,1}*(ss(1,.1f,caustic)*.71f);
  return f<px?mix(base,wet,ss(0,px,f)):wet;
 }
};
}
void scene(Image& im,float t){
 Wing wing(t,im.dx); Water water(wing);
 for(int j=0;j<im.h;++j)for(int i=0;i<im.w;++i){
  V p=im.pt(i,j);
  // Two displaced samples suppress crawling on the crossbars as the wing flexes.
  V dx{im.dx*.212f,im.dy*.18f};
  im(i,j)=(water.surface(wing,p-dx)+water.surface(wing,p+dx))*.5f;
 }
 // The smallest dew grains stay pinned to the scales away from the roll.
 Dice random{12945};
 for(int i=0;i<129;++i){
  V centre{random(0,1920),random(0,1080)};
  float radius=2+25*sq(sq(random()));
  if(abs(centre.y-.515f*centre.x-36)<212)continue;
  V p=wing.forward(centre);
  V a=im.px(p);
  int n=ceil(radius*im.scale*1.45f);
  for(int y=max(0,int(a.y)-n);y<=min(im.h-1,int(a.y)+n);++y)
  for(int x=max(0,int(a.x)-n);x<=min(im.w-1,int(a.x)+n);++x){
   V z=(im.pt(x,y)-p)/radius;
   float r=len(z);
   if(r>1.43f)continue;
   C c=im(x,y);
   c*=1-.61f*ss(1.2f,.45f,len(z-V{.22f,.23f}));
   if(r<1){
    C spot=wing.sample(p+z*(radius*.53f),im.dx*.56f);
    spot*=.98f-.76f*ss(.63f,.95f,r);
    spot+=C{.72,.94,1}*(.12f+ss(.48f,.07f,len(z+V{.4f,.48f}))+.91f*ss(.31f,.05f,len(z-V{.33f,.61f}))+.29f*ss(.88f,1,r));
    c=mix(c,spot,ss(1,1-im.dx/radius,r));
   }
   im(x,y)=c;
  }
 }
 Image soft=im;
 soft.blur(std::max(1,int(4*im.scale)),2);
 for(int j=0;j<im.h;++j)for(int i=0;i<im.w;++i){
  V p=im.pt(i,j)-V{960,540};
  float z=abs(p.y-.42f*p.x+69*sin(t*1.2f))*.00118f;
  float vignette=1-.22f*(sq(p.x/1150)+sq(p.y/810));
  C c=mix(im(i,j),soft(i,j),ss(.19f,.87f,z)*.956f);
  im(i,j)=c*vignette+C{.004,.003,.006};
 }
}
