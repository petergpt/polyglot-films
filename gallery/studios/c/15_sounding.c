#include "field.h"
#include "lens.h"
#include "forms.h"

/* A humpback dives away from the boat. Water lifts off the moving
 * trailing edge and falls under gravity from its point of release. */
static const float ocean=-.334f;
typedef struct {V p,across,axis,n;float lift,bank,t;} Pose;
static Pose dive(float t){
 float raise=sm(.029f,.536f,t),drop=sm(.624f,1.046f,t);
 float angle=-.143f+1.827f*sm(.07f,.704f,t)+.394f*drop;
 float yaw=.816f-.724f*raise-.183f*drop;
 float bank=.128f*sinf(6.4f*t+.24f)-.056f;
 V p=v(.561f-.542f*raise-.232f*drop,ocean-.359f+.932f*raise-1.21f*drop,.853f-.765f*raise-.63f*drop);
 V axis=ry(v(0,sinf(angle),cosf(angle)),yaw);
 V across=ry(rx(rz(Xaxis,bank),-angle),yaw);
 V n=unit(cross(across,axis));
 return (Pose){p,across,axis,n,raise,bank,t};
}
static void fjordSky(float t){
 rep(j,H){
  float y=1-(j+.5f)*px;
  if(y<-.037f){
   rep(i,W)film[j*W+i]=(Pixel){cl(0x234455),-1000};
   continue;
  }
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float dx=x-1.021f,dy=y-.358f;
   float light=bell(dx/.73f)*bell(dy/.472f);
   float a=fbm(1.73f*x+t*.26f,.71f+3.68f*y);
   float b=fbm(3.96f*x+.099f*t+1.95f*a,12.89f*y+.18f*a);
   float cloud=sm(.301f,.747f,.672f*a+.411f*b)*sm(.039f,.647f,y+.049f);
   V c=mix(cl(0xe2c299),cl(0x405367),sm(.001f,1.13f,y));
   c=mix(c,cl(0x203648),cloud*.86f);
   c=plus(c,cl(0xffc58a),light*(.96f-.71f*cloud));
   c=plus(c,cl(0xffeaab),sm(.126f,.117f,len(dx,dy))*(1.16f-.89f*cloud));
   float rays=pow4(noise(17*dx+.82f*t,4.16f)+.037f);
   c=plus(c,cl(0xffdeb1),.193f*rays*sm(.675f,.281f,y));
   film[j*W+i]=(Pixel){c,-1000};
  }
 }
 rep(layer,3){
  rep(i,W){
   float x=(i+.5f-W*.5f)*px-.046f*t;
   float a=fbm(x*(2.2f+layer*.56f)+7.3f*layer,6.53f);
   float h=.074f-.039f*layer+(.091f+.55f*sm(.081f,1.78f,fabsf(x-.73f)))*a;
   h+=.174f*bell((x+1.08f-.179f*layer)/.269f);
   float ridge=noise(x*6+7.124f*layer,1.46f);
   for(int j=max(0,(1-h)*H*.5f);j<H;j++){
    float y=1-(j+.5f)*px;if(y<-.019f)break;
    float crags=noise(x*24+13*y,3.17f*layer+5.321f*y);
    V c=mix(cl(0x24384b),cl(0x86949e),ridge*.39f+crags*.378f);
    c=mix(c,cl(0xfbf3df),.75f*sm(.079f,.022f,h-y+.094f*crags)*sm(.132f,.31f,y));
    float air=sm(.147f,.0f,y)+.56f*bell((x-1.047f)/.781f);
    c=mix(c,cl(0xffcf98),.313f*air);
    film[j*W+i].col=mix(film[j*W+i].col,c,.43f+.164f*layer);
   }
  }
 }
 veil(2,.0063f,-1000);
}
static float seaNoise(float x,float z,float t){
 float a=.49f*sinf(x*4.118f+z*13.37f-13.94f*t)+.311f*sinf(x*8.739f-z*17.49f-21*t);
 float b=noise(x*9.51f-.819f*t,z*15.87f+3.16f*t);
 return .019f*a+.027f*(b-.5f);
}
static void heave(float t,Pose pose){
 float y0=lens.view.y;
 for(int j=max(0,.989f*H*.5f);j<H;j++){
  float fy=1-(j+.5f)*px;
  float z=lens.focal*(1-(ocean-y0)/min(-.001f,fy));
  float z0=max(-5.21f,z);
  float tr=sat(1+fy*2.41f);
  rep(i,W){
   float fx=(i+.5f-W*.5f)*px;
   float x=fx*(1-z0/lens.focal);
   float w=seaNoise(x,z0,t);
   float q=noise(6.43f*x+1.79f*t,fy*71+5*t+9*w);
   float a=noise(17*x+.786f*t,fy*139+13*t+38*w);
   float b=noise(42*fx+1.48f*t,fy*311-15.21f*t+61*w);
   float chop=.41f*q+.32f*a+.27f*b+3.6f*w;
   float tilt=sm(.413f,.771f,chop);
   float gold=bell((fx-.992f+.22f*(a-.51f))/(.431f-.307f*fy));
   V c=mix(cl(0x081e2e),cl(0x316076),sat(chop*.91f));
   V sky=mix(cl(0x7398a5),cl(0xf2b16d),gold);
   c=mix(c,sky,.627f*tilt);
   c=plus(c,cl(0xffe39d),gold*sm(.686f,.816f,chop)*2.23f);
   c=plus(c,cl(0xb2eaff),.218f*sm(.646f,.893f,a*b+.46f*q));
   float shade=bell((x-pose.p.x)/.724f)*sm(-.089f,-.277f,fy)*sm(-.861f,-.294f,fy);
   c=mul(c,1-.431f*shade);
   float r=len(x-pose.p.x,(z0-pose.p.z)*.543f);
   float wake=bell((r-.59f-.35f*t)/.379f);
   float foam=wake*sm(.45f,.776f,q*.41f+a*.341f+b*.346f);
   c=mix(c,cl(0xc4dfd9),foam*.744f);
   c=mix(c,cl(0xdbb787),tr*.36f*gold);
   if(fy>-.043f)c=mix(film[j*W+i].col,c,sm(.006f,-.025f,fy));
   c=mul(c,1-.124f*bell((fx-pose.p.x)/(.417f+.094f*a))*bell((fy+.641f)/.32f));
   float zw=lens.focal*(1-(ocean+w-y0)/min(-.001f,fy));
   film[j*W+i]=(Pixel){c,max(-99.f,zw)};
  }
 }
}
static void gull(float x,float y,float scale,float t,int seed){
 float flap=sin(19*t+seed);
 V p=v(x,y,-2.391f);
 V c=cl(0x172636);
 link3(add(p,v(-.184f*scale,0,.021f)),add(p,v(.392f*scale,.044f*scale,0)),.077f*scale,.018f*scale,c,c,.13f,6);
 for(int s=-1;s<=1;s+=2){
  V wrist=add(p,mul(v(s*.423f,.209f+.229f*flap,.083f*s),scale));
  V tip=add(p,mul(v(s*.889f,.495f*flap+.076f,.093f*s),scale));
  hair(p,wrist,tip,.056f*scale,.002f*scale,c,c,.97f,8);
 }
}
static void whaleBack(Pose pose){
 float t=pose.t,raise=pose.lift;
 V end=pose.p;
 V base=v(-2.47f+2.086f*raise,ocean-.247f-1.18f*raise,-1.88f-1.28f*t);
 V k1=v(-1.03f+.796f*raise,ocean+.101f-1.16f*raise,-1.42f-1.192f*t);
 V k2=plus(end,pose.axis,-1.31f);
 k2.y+=.77f*(1-raise);
 Pt strip[2][111];
 for(int i=0;i<=166;i++){
  float u=i/166.f;
  V p=cubic(base,k1,k2,end,u);
  V d=unit(sub(bez(k1,k2,end,u),bez(base,k1,k2,u)));
  V x=unit(cross(Yaxis,d));
  if(dot(x,pose.across)<0)x=mul(x,-1);
  x=unit(mix(x,pose.across,sm(.348f,.946f,u)*raise));
  V y=unit(cross(d,x));
  float r=.139f+.423f*sm(.971f,.095f,u)+.106f*sm(.832f,1.f,u);
  float tall=r*(.829f+.164f*sm(.61f,1.f,u))*(1-.977f*sm(.872f,1.f,u));
  Pt *row=strip[i&1];
  for(int j=0;j<=110;j++){
   float a=TAU*j/110;
   float wet=.67f*noise(41*u,6*a)+.33f*noise(114*u,33*a);
   float fin=.184f*bell((u-.405f)/.048f)*bell((fabsf(a-PI)-PI)/.112f);
   V q=plus(plus(p,x,r*sinf(a)),y,tall*cosf(a)+fin);
   V n=unit(add(mul(x,sinf(a)),mul(y,cosf(a))));
   V c=mix(cl(0x081724),cl(0x455767),.46f*wet+.17f*sm(.643f,.917f,u));
   c=shade(c,n,.54f,.018f);
   float spec=pow4(sat(dot(n,unit(v(.59f,.681f,.337f)))));
   c=plus(c,cl(0xffdeb1),spec*(.318f+.251f*wet));
   c=mix(c,cl(0xdaebdd),sm(.851f,.971f,wet)*.315f);
   row[j]=screen(q,c);
  }
  if(i)mesh(strip[1-(i&1)],row,110);
 }
}
static V fluke(Pose pose,float s,float u,float w){
 float x=s*u*1.247f;
 float ridge=noise(u*45+8*s,7.36f);
 float outer=powf(u,4.7f);
 float trailing=.174f+.164f*sm(.0f,.093f,u)+.108f*sm(.343f,.86f,u)+.112f*outer;
 trailing+=.042f*(ridge-.5f)*sm(.0f,.048f,u)*sm(1.f,.899f,u);
 float leading=-.496f+.747f*sqrtf(u+.0011f)+.149f*u*u+.157f*outer;
 float f=lerp(leading,trailing,w);
 float z=.158f*(1-.885f*u)*sinf(PI*w)+.102f*u*u*sinf(9*pose.t+1.041f*s)-.159f*outer;
 float bow=.18f*outer*cosf(5.16f*pose.t+1.f)+.044f*sinf(5.981f*pose.t+s)*u;
 V p=plus(plus(pose.p,pose.across,x),pose.axis,f+bow);
 p=plus(p,pose.n,z);
 return p;
}
static void blades(Pose pose,int s){
 Pt strip[2][97];
 for(int i=0;i<=294;i++){
  float u=i/294.f;
  Pt *row=strip[i&1];
  for(int j=0;j<=96;j++){
   float w=j/96.f;
   V p=fluke(pose,s,u,w);
   V n=unit(cross(sub(fluke(pose,s,min(1,u+.002f),w),fluke(pose,s,max(0,u-.002f),w)),sub(fluke(pose,s,u,w+.003f),fluke(pose,s,u,w-.003f))));
   if(n.z<0)n=mul(n,-1);
   float f=noise(12*u+1.385f*s,5*w),a=noise(48*u+5.426f*s,33*w);
   float c0=fbm(4.381f*u+81*s,1.57f*w);
   float pale=sm(.423f,.583f,c0+.104f*a+.243f*(w-.45f))*sm(.019f,.29f,u)*sm(.96f,.771f,w);
   V c=mix(cl(0x0d1e2d),cl(0x344d59),.364f*f+.29f*a);
   c=mix(c,cl(0xc7dad4),pale*(.309f+.231f*a+.369f*ran(i,j)));
   c=mix(c,cl(0x647680),sm(.752f,.936f,w)*a*.393f);
   c=shade(c,n,.344f,.057f);
   c=mix(cl(0x10202e),c,sm(0,.068f,u));
   float edge=sm(.958f,.989f,w)*(.24f+.42f*f);
   c=plus(c,cl(0xffdea0),edge*(.467f+.47f*sm(-1,1,p.x)));
   c=plus(c,cl(0x98ced7),.173f*pow4(a)*sm(.453f,.961f,w));
   row[j]=screen(p,c);
  }
  if(i)mesh(strip[1-(i&1)],row,96);
 }
 rep(i,475){
  float u=rr(i,45,.042f,.944f),w=rr(i,382,.152f,.957f);
  V p=fluke(pose,s,u,w);
  V q=fluke(pose,s,u+.022f*sran(i,77),w-rr(i,18,.012f,.129f));
  V c=mix(cl(0xccd2c9),cl(0x708d90),ran(i,11));
  thread(plus(p,Zaxis,.002f),plus(q,Zaxis,.001f),.0013f,.00022f,c,c,.387f*ran(i,9));
 }
}
static V runoff(float t,float delay,float s,float u,float w){
 Pose birth=dive(t-delay);
 V p=fluke(birth,s,u,w);
 V prior=fluke(dive(t-delay-.002f),s,u,w);
 V q=plus(p,sub(p,prior),127.f*delay);
 q.y-=9.63f*delay*delay;
 q.x-=.176f*delay;
 q.z+=.043f+.184f*delay;
 return q;
}
static void cascade(float t,int s){
 float intensity=sm(.116f,.334f,t)-sm(.679f,.947f,t);
 if(intensity<.001f)return;
 rep(i,3550){
  int k=i+190*s;
  float u=rr(k,473,.076f,.999f),w=ran(k,71)>.398f?.021f:.992f;
  float delay=fract(ran(k,9)+t*rr(k,711,2.51f,4.11f))*.326f;
  V p=runoff(t,delay,s,u,w);
  if(p.y<ocean-.041f)continue;
  float r=rr(k,41,.00036f,.00223f);
  V q=runoff(t,delay+.004f,s,u,w);
  V c=mix(cl(0x9bd9ea),cl(0xffedc1),sat(.351f+.43f*p.x));
  thread(p,q,r,r*.42f,c,c,intensity*rr(k,13,.184f,.78f));
  if(i%13==0)shine(q,r*3.74f,c,.657f*intensity);
 }
}
static void foam(float t,Pose pose){
 rep(i,6613){
  float a=TAU*ran(i,602),s=cosf(a)<0?-1:1;
  float dt=fract(ran(i,3)+t*rr(i,18,2.58f,6.328f));
  float patch=.46f+.54f*noise(a*4.7f,t*3.41f);
  float x=pose.p.x+cosf(a)*rr(i,72,.143f,1.174f)*(.851f+.227f*patch)+.05f*sinf(a*14+9*t);
  float z=pose.p.z+.594f*sinf(a)*patch+.47f*dt;
  float burst=bell((t-.261f)/.181f)+.841f*bell((t-.903f)/.103f);
  float y=ocean+seaNoise(x,z,t)+.014f+4*dt*(1-dt)*(.015f+.261f*burst*pow4(ran(i,63)));
  V q=v(x+s*dt*.121f,y,z);
  float r=rr(i,49,.00067f,.0059f);
  V c=mix(cl(0x80acbf),cl(0xf8f5e6),ran(i,15));
  disk(q,r,.0015f,c,.641f*patch,false,false);
  if(i%16==0)shine(q,.012f,cl(0xffeac7),.624f);
 }
}
static void blow(float t){
 if(t>.316f)return;
 rep(i,570){
  float p=ran(i,7),u=.176f+.761f*p+1.29f*t;
  float x=-1.989f+.44f*t-.096f*u*u+u*rr(i,26,-.17f,.17f);
  float y=-.036f+.768f*u+.094f*sinf(i*1.3f)+.092f*sran(i,6);
  float d=rr(i,5,.016f,.116f)*u;
  float a=.044f*sm(.27f,.038f,t)*sm(1.09f,.16f,u);
  disk(v(x,y,-1.966f),d*.49f,d,cl(0xb4deef),a,true,false);
 }
}
void sounding_shot(void){
 float t=T;
 Pose pose=dive(t);
 initCamera(5.17f,.997f,.141f,.166f);
 lens.view.y=.009f*sinf(t*9);
 setLight(v(.874f,.883f,.193f),v(.733f,.617f,.503f),v(.442f,.606f,.721f),v(.316f,.701f,-.713f),v(.916f,.687f,.51f));
 fjordSky(t);
 rep(i,24){
  float x=rr(i,98,-4.283f,2.01f)+t*rr(i,7,.89f,2.72f);
  float y=rr(i,75,.222f,1.12f)+.139f*sinf(7*t+i);
  gull(x,y,rr(i,6,.038f,.093f),t,i);
 }
 blow(t);
 heave(t,pose);
 whaleBack(pose);
 for(int s=-1;s<=1;s+=2)blades(pose,s);
 for(int s=-1;s<=1;s+=2)cascade(t,s);
 foam(t,pose);
 expose();
}
