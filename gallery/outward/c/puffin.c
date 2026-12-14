/* Sea Thrift | Outward
   A seabird beneath the last light of an Atlantic evening.
   World Y rises from the turf. +X points to the tip of the bill.
   All meshes, plumage, reflections and wind are built each exposure. */
#ifdef __APPLE__
#include <pthread/qos.h>
#endif
#include "lens.h"
static float F,flurry,breath,blink,parting,look,focus;
static Basis base,head;
typedef struct{float y,x,a,b;} Rib;
static const Rib profile[]={
 {.145f,-.24f,0,0},{.162f,-.245f,.145f,.121f},{.223f,-.26f,.302f,.214f},
 {.339f,-.26f,.433f,.282f},{.488f,-.212f,.473f,.338f},{.638f,-.16f,.464f,.367f},
 {.784f,-.092f,.425f,.357f},{.915f,-.056f,.383f,.339f},{1.027f,-.051f,.337f,.299f},
 {1.126f,-.035f,.323f,.283f},{1.233f,-.004f,.344f,.306f},{1.354f,.015f,.362f,.324f},
 {1.445f,.012f,.345f,.309f},{1.548f,.003f,.291f,.259f},{1.627f,-.006f,.203f,.188f},
 {1.665f,-.015f,.105f,.098f},{1.678f,-.016f,0,0}
};
#define LAST 16
#define EYER .055f
#define EYEA .131f
#define EYEY 11.275f
#define PUPIL .0346f
typedef struct {float x,y,scale;} Track;
static Track tr;
static V centerEye;
static float key(float a,float b){return sm(a,b,F);}
static float pulse(float a,float w){return bell((F-a)/w);}
static V hairlight(V n,int bright){
 float rim=pow4(sat(dot(n,lens.rim)+.226f));
 return mul(cl(0xffc579),rim*(bright?.36f:.32f));
}
static float spline(float a,float b,float c,float d,float u){
 return b+.5f*u*(c-a+u*(2*a-5*b+4*c-d+u*(3*(b-c)+d-a)));
}
static Rib rib(float u){
 int i=(int)min(LAST-1,max(0,floorf(u)));float t=u-i;
 Rib a=profile[i>0?i-1:i],b=profile[i],c=profile[i+1],d=profile[i+1<LAST?i+2:i+1];
 #define HERM(k) spline(a.k,b.k,c.k,d.k,t)
 Rib r={HERM(y),HERM(x),HERM(a),HERM(b)};
 #undef HERM
 float lift=breath*bell((r.y-.78f)/.34f);
 r.a+=lift*.013f;r.b+=lift*.010f;
 return r;
}
static V rest(float u,float a){
 Rib r=rib(u);
 return v(r.x+r.a*sinf(a),r.y,r.b*cosf(a));
}
static V flesh(V p){
 return mix(place(base,p),place(head,p),sm(.864f,1.229f,p.y));
}
static V shell(float u,float a){return flesh(rest(u,a));}
static Surface skin(float u,float a){
 V p=shell(u,a);
 V x=unit(sub(shell(u,a+.003f),shell(u,a-.003f)));
 V y=unit(sub(shell(u+.004f,a),shell(u-.004f,a)));
 V n=unit(cross(x,y));
 return (Surface){p,n,x,cross(n,x)};
}
/* A profile of log magnification keeps the pull continuous even through
   the pupil. Dollying and lens breathing share the change of scale. */
static float filmScale(void){
 static const float cue[][3]={
 {0,2.14f,-.052f},{12,1.115f,-.061f},{23,.536f,-.074f},
 {35,.203f,-.084f},{47,.080f,-.070f},{58,.046f,-.032f},
 {77,.0324f,-.0105f},{95,.0291f,-.0030f},{143,.02625f,-.0020f}};
 int i=0;while(i<7&&F>cue[i+1][0])i++;
 const float *a=cue[i],*b=cue[i+1];float h=b[0]-a[0],t=(F-a[0])/h;
 return expf(lerp(logf(a[1]),logf(b[1]),s3(t))+t*(1-t)*h*((1-t)*a[2]-t*b[2]));
}
static void action(int index){
 frame=index;F=frame;T=F/24.f;px=2.f/H;
 flurry=.35f+.21f*sinf(T*4.57f)+.564f*pulse(76,10)+.43f*pulse(118,6);
 breath=.65f*sinf(4.1f*T-1.8f)+.51f*pulse(76,8)-.45f*pulse(88,9);
 blink=max(key(38,42)-key(43,48),key(119,122)-key(123,127));
 parting=.051f*pulse(80,3)+.146f*pulse(86,4.6f)+.029f*pulse(130,4);
 look=key(59,72)-key(86,102);
 float nod=-.152f*pulse(58,5)+.183f*pulse(79,8)-.147f*pulse(92,5)+.104f*pulse(111,9)-.045f*pulse(137,5);
 float yaw=-.045f+.024f*sinf(T*1.5f)-.79f*look-.186f*pulse(55,7)-.201f*pulse(111,9)-.11f*key(124,143);
 float cant=-.142f*look+.039f*sinf(T*3.2f)+.124f*pulse(67,5);
 base=turn(at(black),.022f*breath+.027f*pulse(91,7),-.238f+.015f*cosf(T*2.73f),.017f*sinf(T*2.1f));
 V pivot=v(-.043f,1.092f,0);
 head=turn(at(place(base,pivot)),.021f+.023f*sinf(T*4.51f)+nod,yaw,cant);
 head.o=sub(head.o,dir(head,pivot));
 head.o=plus(head.o,Yaxis,.015f*breath+.017f*pulse(78,6));
 centerEye=plus(shell(EYEY,EYEA),head.z,.017f);
 float r=filmScale(),focal=9.15f-3.6f*key(0,100);
 float zoom=r/PUPIL;
 focus=centerEye.z+.016f;
 initCamera(focal,zoom,focus,.0001f);
 lens.dof=.91f+1.06f*key(50,90);
 lens.ao=.15f;
 lens.wrap=.38f;
 setLight(v(.35f,.73f,.57f),v(.607f,.494f,.372f),v(.448f,.492f,.571f),v(-.92f,.52f,-.195f),v(1.26f,.788f,.342f));
 float travel=key(28,85);
 float goalX=.038f-.047f*sin(T*.957f)+.04f*look;
 V goal=v(goalX,.882f+.018f*sinf(1.12f*T),.196f);
 lens.view=mix(centerEye,goal,travel);
 Pt center=screen(centerEye,black);
 float R=PUPIL*projection(centerEye.z);
 float shrink=max(0,1-R);
 float mag=R>=1?1:R>.8f?1-2.5f*sq(shrink):R+.10f;
 mag=min(mag,1.165f*R);
 if(index==0)mag=1;
 tr=(Track){center.x/W,center.y/H,mag};
}

#include "bird.h"
#include "shore.h"
#include "glass.h"

static void expose(void){
 rep(y,H){
  float b=1-(y+.5f)*px;
  rep(x,W){
   int i=y*W+x;float a=(x+.5f-W*.5f)*px;
   V c=optical(x,y);
   float tint=1-.126f*(a*a*.247f+.57f*b*b);
   c=plus(mul(c,1.039f*tint),white,-.0085f);
   float grain=(hashf(i+9617)-.5f)*.0175f;
   rgb[i*4]=byte(roll(c.x)+grain);
   rgb[i*4+1]=byte(roll(c.y)+grain);
   rgb[i*4+2]=byte(roll(c.z)+grain);
   rgb[i*4+3]=255;
  }
 }
}
static int draw(int index){
 action(index);
 if(index==0)memset(rgb,0,(size_t)4*W*H);
 else{
  if(frame>=33)shore();
  else rep(i,W*H)film[i]=(Pixel){cl(0x566578),-1000};
  if(frame>6)bird();
  if(frame>=44){garden();drift();}
  expose();
  iris();
 }
 return fwrite(rgb,4,(size_t)W*H,stdout)==(size_t)W*H?0:1;
}
int main(int argc,char **argv){
 #ifdef __APPLE__
 pthread_set_qos_class_self_np(QOS_CLASS_UTILITY,0);
 #endif
 if(argc==2&&!strcmp(argv[1],"track")){
  W=1920;H=1080;
  rep(i,48){action(i);printf("%.11g %.11g %.11g 0\n",tr.x,tr.y,tr.scale);}
  return 0;
 }
 if(argc!=5)return 2;
 W=atoi(argv[1]);H=atoi(argv[2]);
 int first=atoi(argv[3]),count=atoi(argv[4]);
 if(W<1||H<1||W>8192||H>8192||first<0||first>143||count<1||count>144-first)return 2;
 film=malloc(sizeof(Pixel)*(size_t)W*H);rgb=malloc(4*(size_t)W*H);
 if(!film||!rgb)return 3;
 rep(i,count)if(draw(first+i))return 4;
 free(film);free(rgb);
 return fflush(stdout)?5:0;
}
