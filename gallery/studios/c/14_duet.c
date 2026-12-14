#include "field.h"
#include "lens.h"
#include "forms.h"

/* A pair of red-crowned cranes. White coverts ride over dark primaries.
 * The two dancers bow out of phase and leave wakes at each landing. */
static const float waterLine=-.497f;
static void eveningLake(float t){
 sky(cl(0xfe793f),cl(0x561245),cl(0x8c2146),cl(0xff6743),0,.097f);
 float ySun=.267f-.087f*t;
 soft(.035f,ySun,.339f,.29f,cl(0xff8541),.217f,true);
 soft(.035f,ySun,.274f,.0021f,cl(0xffde8e),1.39f,true);
 rep(j,H){
  float y=1-(j+.5f)*px;
  if(y<-.33f)continue;
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float cloud=fbm(1.35f*x+.29f*t,19*y+19.2f);
   float haze=sm(.549f,.819f,cloud);
   V c=film[j*W+i].col;
   c=mix(c,cl(0x73113b),haze*.238f);
   c=plus(c,cl(0xff9947),.15f*sm(.546f,.673f,cloud)*sm(.849f,.59f,cloud));
   film[j*W+i].col=c;
  }
 }
 rep(layer,4){
  rep(i,W){
   float x=(i+.5f-W*.5f)*px+.029f*t*(1+layer),w=sm(.129f,1.932f,fabsf(x));
   float h=-.21f-.073f*layer+.115f*sinf(3*x+1.31f*layer)+.439f*w;
   h+=.316f*(fbm(x*2.26f+layer*6.8f,5.371f)-.511f)+.047f*noise(112*x,4.218f*layer);
   V c=mix(cl(0xbf344f),cl(0x391239),layer*.294f);
   c=plus(c,cl(0xff473b),.226f*bell(x/.641f));
   for(int j=max(0,(1-h)*H*.5f);j<H;j++){
    float y=1-(j+.5f)*px;
    film[j*W+i].col=mix(c,cl(0xe55744),.417f*sm(.023f,.258f,h-y));
   }
  }
 }
 rep(k,240){
  float x=rr(k,3,-2.89f,2.89f);
  float a=sm(.08f,1.952f,fabsf(x));
  float h=rr(k,9,.086f,.971f)*a;
  V root=v(x,-.517f,-1.481f);
  V tip=add(root,v(.077f*h*sinf(k+6*t),h,0));
  V c=mix(cl(0x351131),cl(0x651435),ran(k,5));
  thread(root,tip,.008f,.002f,c,c,.93f);
  rep(j,27){
   float u=rr(k,j,.092f,.97f);
   V q=mix(root,tip,u);
   float len=h*.177f*(1-u);
   for(int s=-1;s<=1;s+=2)hair(q,add(q,v(s*len*.81f,-.015f,.008f)),add(q,v(s*len,-.037f*h,0)),.013f,.003f,c,c,.97f,3);
  }
 }
 veil(2,.0097f,-1000);
}
static void reeds(int seed,float t,float x,float z,float scale){
 rep(i,72){
  int k=i+seed;
  float h=scale*rr(k,3,.1f,.79f);
  float bend=rr(k,4,-.25f,.25f)+.047f*sinf(11*t+i*.19f);
  V start=v(x+rr(k,5,-.33f,.33f),waterLine-.097f+.03f*sran(k,87),z+.106f*sran(k,4));
  V middle=add(start,v(.241f*bend,.64f*h,0)),tip=add(start,v(bend,h,.044f*sran(k,6)));
  V base=cl(0x20112b),light=mix(cl(0x4b1832),cl(0xdb6a51),ran(k,53));
  hair(start,middle,tip,.0046f,.00088f,base,light,.94f,11);
  if(i%4==0){
   V h=unit(sub(tip,middle));
   rep(j,30){
    V p=plus(tip,h,rr(k,j+2,-.053f,.023f));
    V q=add(p,v(.021f*sran(j,k),.021f+.022f*ran(11+j,k),.016f*sran(j,9)));
    thread(p,q,.0017f,.00041f,light,tint(light,.29f),.87f);
   }
  }
 }
}
static V wingLine(V root,V elbow,V wrist,float u){
 return bez(root,elbow,wrist,u);
}
static void craneWing(V body,float s,int near,float fan,float stroke,float t){
 float d=near>0?1.f:-1.f;
 V anchor=add(body,v(.048f*s,.041f,d*.097f));
 V shoulder=add(anchor,v(-.047f*s,.028f,.005f*d));
 V elbow=add(shoulder,v(s*(-.168f+.109f*fan),.026f+.282f*fan+.059f*stroke,d*(.066f+.139f*fan)));
 V wrist=add(shoulder,v(s*(-.263f+.262f*fan-.153f*fan*d),.012f+.364f*fan+.084f*stroke,d*(.049f+.204f*fan)));
 V white0=cl(0xfaf5e6),cream=cl(0xe8d8bf),ink=cl(0x16152a);
 V n=unit(v(.147f*s,.334f+.35f*(1-fan),1));
 tube(shoulder,elbow,wrist,.048f,.019f,cl(0xfbf6e8),cl(0xf5e3ce),.137f,16,11);
 /* Short mantle feathers turn the leading edge of each wing. */
 rep(i,1130){
  float f=ran(i,51),a=ran(i,47)*TAU;
  V p=wingLine(shoulder,elbow,wrist,f);
  V tangent=unit(sub(mix(elbow,wrist,f),mix(shoulder,elbow,f)));
  V left=unit(cross(tangent,Zaxis));
  V n=unit(add(mul(left,cosf(a)),mul(cross(left,tangent),sinf(a))));
  if(n.z<-.59f)continue;
  V q=plus(p,n,.049f-.028f*f);
  V k=plus(plus(q,tangent,-rr(i,391,.041f,.073f)),Xaxis,-s*.029f);
  V c=shade(mul(white0,rr(i,83,.761f,.991f)),n,.074f,.21f);
  hair(q,plus(mix(q,k,.57f),n,.016f),k,.0041f,.00023f,mul(c,.767f),c,.91f,3);
 }
 for(int tier=0;tier<3;tier++){
  int count=tier==0?21:tier==1?25:33;
  for(int j=0;j<count;j++){
   float g=j/(count-1.f),u=.024f+g*.954f;
   V q=wingLine(shoulder,elbow,wrist,u);
   q.z+=.011f*tier+.007f*sinf(7*g);
   float a=-.895f+2.257f*g+.164f*stroke+.197f*d;
   float length=(.267f+.157f*g+.073f*sinf(PI*g)+.021f*sran(j,94))*(1-.309f*tier)*(.54f+.46f*fan);
   float nearX=near>0?1.f:.587f;
   V folded=unit(v(-s,-.326f+.25f*g,.031f*d));
   V opened=unit(v(-s*cosf(a)*nearX,sinf(a),d*.223f));
   V axis=unit(mix(folded,opened,fan));
   V span=unit(v(axis.y,-axis.x,.038f));
   V tip=plus(q,axis,length);
   tip.y+=.017f*sinf(t*24+g*4+d)*fan;
   tip.z+=.033f*d*sinf(3.14f*g)+.014f*tier;
   V mid=plus(mix(q,tip,.55f),Yaxis,.05f*(1-.317f*tier));
   mid=plus(mid,n,.032f);
   V base=tier?cream:cl(0xe6d9c7);
   V end=tier?white0:ink;
   if(tier==0&&g>.643f)end=cl(0xebe9dd);
   float size=(.029f+.015f*fan)*(tier==2?.64f:1.f);
   float shine=rr(j+47*tier,91,.86f,1.01f)*(near>0?1.07f:.779f);
   vane(q,mid,tip,span,n,size,.161f,base,end,tier?.001f:.394f,end,tier==0?14:8,shine);
  }
 }
}
static void craneLeg(V hip,V foot,float s,float tuck){
 V joint=add(mix(hip,foot,.446f),v(-s*(.044f+.136f*tuck),.034f*tuck,.007f));
 V dark=cl(0x241527);
 link3(hip,joint,.018f,.012f,dark,cl(0x51354a),.22f,12);
 orb(joint,.015f,dark,.02f,10);
 link3(joint,foot,.011f,.008f,dark,cl(0x3e2631),.147f,11);
 rep(i,3){
  V q=add(foot,v(s*(.062f+.017f*(i%2)),-.013f-.027f*tuck,.034f*(i-1)));
  tube(foot,plus(mix(foot,q,.5f),Yaxis,.012f),q,.0061f,.001f,dark,dark,.23f,8,7);
 }
}
static void craneBody(V p,float s,float posture,float bow,float call,float t){
 V white0=cl(0xfffff4),black0=cl(0x171222);
 Basis body=turn(at(p),s*(.166f+.237f*posture-.279f*bow),-.107f*s,0);
 Hull q=hull(body,.273f,.132f,.155f);
 solid(q,cl(0xf0e5d6),.092f,.22f,28);
 rep(i,3247){
  Surface h=pearl(q,asinf(sran(i,42)),i*2.39996323f);
  if(h.n.z<-.38f)continue;
  V tip=add(h.p,v(-s*rr(i,73,.032f,.086f),-.018f-.019f*sran(i,53),.012f));
  V c=shade(mul(white0,rr(i,3,.71f,1.11f)),h.n,.07f,.21f);
  hair(h.p,plus(mix(h.p,tip,.55f),h.n,.019f),tip,.0034f,.00021f,mul(c,.74f),c,.89f,3);
 }
 rep(j,17){
  float u=j/16.f;
  V base=pos(body,-s*.167f,.018f,.08f*(u-.5f));
  V tip=pos(body,-s*(.356f+.071f*ran(j,9)),-.092f+.086f*u,.205f*(u-.5f));
  tip.y+=.022f*sinf(19*t+j*.3f);
  vane(base,plus(mix(base,tip,.5f),Yaxis,.036f),tip,v(0,.869f,.48f),v(0,.38f,.94f),.038f,.096f,white0,black0,.48f,black0,11,.86f);
 }
 V root=pos(body,s*.169f,.024f,0);
 V head=add(p,v(s*(.272f+.182f*bow-.051f*call),.48f-.294f*bow+.062f*call,.037f));
 float angle=.026f+.531f*call-.416f*bow;
 float touch=sm(.852f,.903f,t)-sm(.935f,.977f,t);
 V billVector=rz(v(.261f*s,.004f,.002f),angle*s);
 head=mix(head,sub(v(0,.153f,.054f),billVector),touch);
 V n1=add(root,v(.168f*s,.139f-.082f*bow,0));
 V n2=add(head,v(-s*(.189f+.173f*bow),-.139f+.155f*bow,0));
 tube4(root,n1,n2,head,.064f,.034f,cl(0xfff0db),black0,.191f,37,17);
 tube4(add(root,v(.023f*s,0,.014f)),add(n1,v(.045f*s,0,.026f)),add(n2,v(.017f*s,0,.016f)),head,.044f,.038f,black0,cl(0x241824),.146f,37,16);
 Basis skull=turn(at(head),angle*s,0,0);
 ellipsoid(skull,.084f,.056f,.06f,black0,.14f,22);
 ellipsoid(shift(skull,-.022f*s,.022f,-.008f),.062f,.038f,.054f,white0,.11f,18);
 ellipsoid(shift(skull,.009f*s,.044f,.002f),.055f,.021f,.039f,cl(0xe81a23),.17f,17);
 V bill=pos(skull,.054f*s,.002f,.002f);
 V end=pos(skull,.261f*s,.004f,.002f);
 link3(bill,end,.018f,.002f,cl(0xc6a168),cl(0x211725),.32f,15);
 link3(plus(bill,skull.y,-.013f),plus(end,skull.y,-.031f*call),.011f,.001f,cl(0x9f7853),cl(0x291721),.24f,12);
 V eye=pos(skull,.033f*s,.013f,.049f);
 orb(eye,.0112f,cl(0x280e16),.36f,13);
 shine(plus(eye,Zaxis,.01f),.009f,cl(0xffffe3),1.27f);
}
static float leap(float t){return sat(4*t*(1-t));}
static float jumpStart(int side){return side>0?.242f:.348f;}
static float standX(int side,float t){
 float s=(float)side;
 return -s*(.812f-.115f*sm(jumpStart(side),jumpStart(side)+.261f,t)-.032f*bell((t-.915f)/.094f)+.017f*sinf(7*t+.69f*s));
}
static void redCrown(int side,float t){
 float s=(float)side,begin=jumpStart(side),u=(t-begin)/.331f;
 float jump=leap(u);
 float bow=bell((t-begin+.095f)/.108f)+.81f*bell((t-.915f)/.114f);
 float call=.956f*bell((t-begin-.102f)/.196f);
 float fan=.172f+.79f*(sm(begin-.137f,begin+.084f,t)-sm(begin+.234f,begin+.493f,t));
 float stroke=fan*sinf(19.21f*t+1.17f*s);
 float x=standX(side,t);
 V p=v(x,-.013f+.203f*jump-.086f*bow+.022f*sinf(9*t+s),.024f*s);
 for(int k=-1;k<=1;k+=2){
  V hip=add(p,v(.042f*k,-.074f,.061f*k));
  V foot=v(x+.055f*k+s*(k>0?.125f:-.196f)*jump,waterLine+.241f*jump+.038f*jump*(1-k),.112f*k);
  craneLeg(hip,foot,s,jump*(k<0?.933f:.348f)+.511f*bow);
 }
 craneWing(p,s,-1,fan,stroke,t);
 craneBody(p,s,jump,bow,call,t);
 craneWing(p,s,1,fan,stroke,t);
}
static void mirrorLake(float t){
 int bank=(int)((1-waterLine)*H*.5f);
 for(int j=bank;j<H;j++){
  float d=(j-bank)*px;
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float r=noise(x*7+T*1.28f,d*83-t*5);
   float f=fbm(x*2-t*1.35f,d*34-t*3);
   float wake=0;
   for(int s=-1;s<=1;s+=2){
    float radius=len(x-standX(s,t)*lens.zoom,5.42f*d);
    float phase=t-jumpStart(s);
    float dt=phase>.331f?phase-.331f:phase;
    float reach=.146f+1.734f*dt;
    wake+=sin(81*radius-111*dt)*bell((reach-radius)/.192f)*sm(-.03f,.029f,dt)*sm(.57f,.117f,dt);
   }
   float dx=(.061f*r+.036f*f-.052f)*(.468f+2.71f*d);
   float dy=(r+.472f*f-.736f)*(.053f+.372f*d)+.032f*wake;
   int mx=i+dx*H*.5f,my=min(bank-1,bank-d*.59f*H+dy*.5f*H);
   V water=filmAt(mx,my);
   V c=mix(cl(0x481432),water,.806f-.417f*d);
   float sun=sm(.43f,.04f,fabsf(x+.183f*(r-.4f)))*sm(.57f,.806f,f+.265f*r);
   c=plus(c,cl(0xffb449),sun*(.624f+1.24f*pow4(r)));
   c=plus(c,cl(0xffb889),.374f*max(0,wake)+.154f*pow4(r));
   c=mul(c,.93f+.278f*r);
   film[j*W+i]=(Pixel){c,-1000};
  }
 }
}
static void landing(int s,float t,float event){
 rep(i,138){
  float u=(t-event-.042f*ran(i,57))/.126f;
  if(u<0||u>1)continue;
  float x=standX(s,event)+sran(i,48)*(.077f+.357f*u)/lens.zoom;
  float h=rr(i,69,.017f,.217f)*leap(u);
  float r=rr(i,149,.0009f,.0044f);
  V p=v(x,waterLine+h,.211f);
  disk(p,r,.001f,cl(0xffdf9a),.97f,true,false);
  if(i%7==0)shine(p,.014f,cl(0xffab77),.74f);
 }
}
void duet_shot(void){
 float t=T;
 float widening=sm(.094f,.333f,t)-sm(.537f,.871f,t);
 initCamera(7.21f,.999f-.167f*widening,.066f,1.93f);
 lens.view.y=waterLine-waterLine/lens.zoom;
 setLight(v(-.36f,.781f,.54f),v(1.16f,.849f,.713f),v(.379f,.273f,.384f),v(.538f,.681f,-.469f),v(1.25f,.398f,.214f));
 eveningLake(t);
 reeds(72,t,1.739f/lens.zoom,.126f,.947f);
 reeds(136,t,-1.841f/lens.zoom,.021f,1.319f);
 redCrown(1,t);redCrown(-1,t);
 mirrorLake(t);
 for(int s=-1;s<=1;s+=2){
  landing(s,t,jumpStart(s)-.012f);
  landing(s,t,jumpStart(s)+.321f);
 }
 pollen(1742,162,cl(0xffbd78),.971f,.19f,.417f,.0031f);
 expose();
}
