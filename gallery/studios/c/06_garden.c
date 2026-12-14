#include "field.h"
#include "lens.h"
#include "forms.h"

/* A stone garden under water. The moving spines are sampled at equal
 * distances on a channel, then a travelling wave steers the tail. */
#define KOI_N 128
typedef struct {V p,t,n;float w,h;} Swim;
typedef struct {int index;float length,scale,time;Swim spine[KOI_N+1];} Koi;
static V koiRoute(float a,int k){
 return v(1.008f*cosf(a)+.056f*sinf(2*a+.4f),.604f*sinf(a)+.071f*cosf(a*2+.15f),-.29f-.087f*k+.033f*cosf(3*a));
}
static void koiSwim(Koi *fish,int k,float t){
 float a=-.23f+TAU*k/3+3.20f*t;
 float l=k==0?1.47f:k==1?1.13f:1.29f;
 float f=l/1.4f;
 V nose=koiRoute(a,k),lock=unit(sub(koiRoute(a+.037f,k),koiRoute(a-.398f,k)));
 fish->length=l;fish->scale=f;fish->index=k;fish->time=t;
 for(int j=0;j<=KOI_N;j++){
  float s=j/(float)KOI_N;
  V p=koiRoute(a,k),q=koiRoute(a+.002f,k);
  V tangent=unit(sub(q,p)),normal=unit(cross(Zaxis,tangent));
  float wave=.009f*sinf(28*t-5*s+k)+.132f*s*s*s*sinf(28*t-s*9+k);
  p=mix(plus(nose,lock,-l*s),p,sm(.084f,.573f,s));
  p=plus(p,normal,wave*f);
  float width=.213f*(1-s*1.08f)*sm(-.115f,.211f,s)+.017f;
  width*=1+.032f*sinf(31*t+k)*bell((s-.225f)/.061f);
  width=lerp(.016f+.157f*sqrtf(s/.167f),width,sm(.098f,.218f,s));
  width=lerp(width,.026f,sm(.696f,.862f,s));
  float h=width*(.79f+.19f*s);
  fish->spine[j]=(Swim){p,tangent,normal,f*width,f*h};
  a-=l*.002f/(KOI_N*max(.0003f,norm(sub(q,koiRoute(a,k)))));
 }
 for(int j=1;j<KOI_N;j++){
  V t=unit(sub(fish->spine[j-1].p,fish->spine[j+1].p));
  fish->spine[j].t=t;fish->spine[j].n=unit(cross(Zaxis,t));
 }
 fish->spine[0].t=fish->spine[1].t;fish->spine[0].n=fish->spine[1].n;
 fish->spine[KOI_N].t=fish->spine[KOI_N-1].t;fish->spine[KOI_N].n=fish->spine[KOI_N-1].n;
}
static inline Swim koiPart(Koi *fish,float s){
 float f=sat(s)*KOI_N;int k=min(KOI_N-1,(int)f);float t=f-k;
 Swim a=fish->spine[k],b=fish->spine[k+1];
 return (Swim){mix(a.p,b.p,t),mix(a.t,b.t,t),mix(a.n,b.n,t),lerp(a.w,b.w,t),lerp(a.h,b.h,t)};
}
static V koiSkin(Koi *fish,float s,float alpha,float rnd){
 int k=fish->index;
 float u=s*4.63f+.22f*sinf(alpha*2.05f)+4.39f*k;
 float b=alpha*.51f+2.78f*k;
 float n=fbm(u,b);
 V cream=cl(0xfff3da),red=cl(0xf5290b),dark=cl(0x141923),amber=cl(0xffb10e);
 float scarlet=sm(.43f,.548f,n+.093f*sinf(9*u+.55f*b)+.063f*rnd);
 float spot=sm(.674f,.729f,fbm(1.47f*u,1.78f*b+37)+.054f*rnd);
 if(k==0){
  scarlet=max(scarlet,sm(.53f,.38f,len((s-.11f)*5,alpha*.65f)));
  return mix(cream,red,scarlet);
 }
 if(k==1)return mix(mix(amber,cream,sm(.70f,.82f,n)),cl(0xe26008),scarlet*.73f);
 return mix(mix(cream,dark,sm(.471f,.566f,n)),red,max(spot,sm(.108f,.021f,fabsf(s-.242f))));
}
static V koiPoint(Swim section,float alpha,float radial){
 return plus(plus(section.p,section.n,sinf(alpha)*radial*section.w),Zaxis,cosf(alpha)*radial*section.h);
}
static inline V poolAt(V p){
 Pt s=screen(p,black);return filmAt((int)s.x,(int)s.y);
}
static void koiFin(Koi *fish,int side,int which,float length,float t){
 float s0=which==2?.755f:which==1?.568f:.232f;
 Swim a=koiPart(fish,s0);
 V root=koiPoint(a,side*(which==2?.0f:1.67f),.97f);
 Pt strip[2][63];
 V c0=fish->index==1?cl(0xff9c19):cl(0xe9d8bc);
 V c1=fish->index==1?cl(0xffc558):cl(0xfffbef);
 for(int i=0;i<=24;i++){
  float g=i/24.f;
  Pt *row=strip[i&1];
  for(int j=0;j<=62;j++){
   float u=j/62.f;
   float beat=sin(t*19+fish->index+side*.55f);
   float s=s0+g*(which==2?.245f:.173f);
   Swim p=koiPart(fish,s);
   V base=which==2?p.p:koiPoint(p,side*1.75f,.99f-.32f*g);
   float rr0=which==2?(.154f*u-.001f)*g+.018f*u*(1-g):.11f*sqrtf(sat(sinf(g*PI)))*(-.1f+1.03f*u);
   float r=rr0*length*fish->scale;
   if(which!=2)r*=1+.22f*beat;
   V pos=plus(base,p.n,side*r);
   pos=plus(pos,p.t,which==2?(.124f-.146f*sinf(u*1.36f)-.021f*sinf(PI*u))*g*g:.12f*g*(u-.7f));
   pos.z+=.021f*sinf(18*t+g*7)*u+.013f;
   float vein=pow8(wav(TAU*(u*11+g*.23f)));
   V c=mix(c0,c1,sat(.31f+g*.47f+vein*.28f));
   c=mix(poolAt(pos),c,.31f+.41f*vein+.11f*(1-g));
   row[j]=screen(pos,c);
  }
  if(i)mesh(strip[1-(i&1)],row,62);
 }
}
static void koiDraw(Koi *fish,float t){
 int index=fish->index;
 for(int side=-1;side<=1;side+=2){
  koiFin(fish,side,0,1.29f,t);koiFin(fish,side,1,.71f,t);koiFin(fish,side,2,1.13f,t);
 }
 Pt strips[2][145];int rings=227;
 for(int j=0;j<=rings;j++){
  float s=.833f*j/rings;
  Swim p=koiPart(fish,s);
  Pt *row=strips[j&1];
  for(int i=0;i<=144;i++){
   float a=TAU*(i/144.f-.5f);
   float rowScale=17.f*a/PI;
   float x=fract(s*37+(int)(floorf(rowScale))*.5f),y=fract(rowScale);
   float seam=sm(.734f,.98f,fract(x+sq(y-.5f)*2.25f));
   float pat=sm(.171f,.242f,s)*sm(.81f,.73f,s);
   float rnd=rand2(floorf(s*37+(int)floorf(rowScale)*.5f),floorf(rowScale));
   V c=koiSkin(fish,s,a,rnd);
   float lip=bell((s-.182f-.019f*sq(sinf(a)))/.005f)*sm(.39f,.99f,fabsf(sinf(a)));
   float nudge=.111f*(x-.5f)*pat;
   c=mul(c,1-.407f*lip+.17f*pat*(rnd-.5f-1.07f*seam+.36f*x));
   V n=unit(plus(plus(mul(p.n,sinf(a)),Zaxis,cosf(a)),p.t,nudge+.184f*sm(.28f,.18f,s)+.711f*sm(.071f,.004f,s)));
   V q=koiPoint(p,a,1+.016f*pat*seam);
   c=shade(c,n,.17f,.038f);
   c=plus(c,cl(0xffe4bd),.12f*pat*seam*sm(-.3f,.68f,n.z));
   c=mix(c,cl(0x0c5e65),.042f+.043f*index);
   row[i]=screen(q,c);
  }
  if(j)mesh(strips[1-(j&1)],row,144);
 }
 /* The raised dorsal sail folds as each bend travels down the body. */
 Pt last[2]={0};
 rep(i,55){
  float f=i/54.f,s=.292f+.419f*f;
  Swim p=koiPart(fish,s);
  V base=koiPoint(p,0,.991f),tip=plus(base,p.n,.024f*sinf(4*f+12*t)*sin(PI*f));
  tip=plus(plus(tip,Zaxis,.071f*sin(PI*f)),p.t,-.042f);
  V c=index==1?cl(0xffb741):cl(0xf7e9cf);
  Pt a=screen(base,mul(c,.81f)),b=screen(tip,c);
  if(i)quad(last[0],last[1],a,b);
  last[0]=a;last[1]=b;
 }
 for(int side=-1;side<=1;side+=2){
  Swim h=koiPart(fish,.087f);V p=koiPoint(h,.965f*side,.986f);
  orb(p,.022f*fish->scale,cl(0xffbc5d),.23f,11);
  V eye=plus(plus(p,h.n,.0038f*side),Zaxis,.0088f);
  orb(eye,.017f*fish->scale,cl(0x080a0c),.19f,11);
  shine(plus(plus(eye,Zaxis,.016f),h.n,.004f*side),.014f,cl(0xfeffea),.87f);
  V lip=koiPoint(koiPart(fish,.014f),1.32f*side,1.f);
  V end=plus(plus(lip,h.n,.089f*side),h.t,-.073f+.016f*sin(24*t+side));
  V mid=plus(plus(lip,h.n,.066f*side),h.t,.037f);
  hair(lip,mid,end,.0053f,.00071f,cl(0xd58850),cl(0xffdf93),.92f,9);
 }
}
static void gardenFloor(float t){
 rep(j,H){
  float y=1-(j+.5f)*px;
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float f=fbm(x*2+.25f,y*1.45f+.574f);
   V c=mix(cl(0x031720),cl(0x176461),f*.96f);
   film[j*W+i]=(Pixel){c,-1000};
  }
 }
 rep(i,309){
  float x=2.27f*sran(i,43),y=1.46f*sran(i,22),r=rr(i,51,.019f,.127f);
  V c=mix(cl(0x071b2b),cl(0x225959),ran(i,27));
  soft(x+.013f,y-.021f,r*1.19f,.028f,cl(0x00212a),.68f,false);
  soft(x,y,r,.018f,c,.77f,false);
  soft(x+.011f,y+.038f,r*.63f,.037f,cl(0x72b98e),.061f,true);
 }
 rep(i,96){
  float x=sran(i,11)*2.1f,y=-1.03f+sran(i,17)*1.23f;
  if(fabsf(x)<1.23f&&y>-.86f)continue;
  blade(v(x,y,-1.18f),v(x+.123f,y+.522f,-1.01f),v(x+.278f+.068f*sinf(6*t+i),y+.292f+1.21f*ran(i,6),-.867f),v(.109f,-.014f,.062f),cl(0x052c2e),cl(0x137465),.33f,.66f,25);
 }
 veil(2,.015f,-1000);
}
static inline float rippleHeight(float x,float y,float t){
 float cloud=noise(2.83f*x+1.37f*t,3.611f*y+.324f*t);
 float h=.049f*cloud+.021f*noise(7*x+.312f*t,8*y-1.21f*t);
 rep(n,4){
  float tm=t-.078f-.222f*n;
  if(tm<0||tm>.57f)continue;
  float xx=x-1.148f*sran(n,33),yy=y-.69f*sran(n,31);
  float r=len(xx,yy)-2.01f*tm;
  h+=.0088f*sin(74*r)*bell(r/.127f)*sm(.56f,.06f,tm)*sm(0,.077f,tm);
 }
 return h;
}
static void gardenSurface(float t){
 Pixel *old=film;
 film=malloc((size_t)W*H*sizeof(Pixel));if(!film)exit(1);
 rep(j,H){
  float y=1-(j+.5f)*px;
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float h=rippleHeight(x,y,t);
   float dx=(rippleHeight(x+.004f,y,t)-h)*201,dy=(rippleHeight(x,y+.004f,t)-h)*201;
   float sx=min(W-1.1f,max(0,i+.017f*dx*H)),sy=min(H-1.1f,max(0,j-.017f*dy*H));
   int a=(int)sx,b=(int)sy,k=b*W+a;
   float u=sx-a,vv=sy-b;
   V p=mix(mix(old[k].col,old[k+1].col,u),mix(old[k+W].col,old[k+W+1].col,u),vv);
   float d=old[k].z>-10?.71f:1.04f;
   float z=x+.29f*dx+t*.095f,w=y+.26f*dy+t*.051f;
   float shade=fbm(z*2,w*2);
   float reflected=sm(.48f,.68f,shade+.114f*dx+.095f*dy);
   V canopy=mix(cl(0x0a2832),cl(0x81dcdd),reflected);
   float r=(.12f+.18f*sat(dx*.46f+dy*.37f+.51f))*(.5f+.5f*sm(.53f,1.75f,fabsf(x)));
   p=mix(p,canopy,r);
   float caustic=fabsf(sinf(15*z+3*sinf(w*6+t*3))+sinf(13*w+2*sinf(5*z-t*2)));
   p=plus(p,cl(0x57e8d5),d*.126f*sm(.28f,.014f,caustic)*(.33f+.66f*shade));
   float fleck=sm(.343f,.52f,dx+dy-.18f*fabsf(x+.27f));
   p=plus(p,cl(0xffffff),fleck*(.34f+.53f*shade));
   film[j*W+i]=(Pixel){p,-1000};
  }
 }
 free(old);
}
static void gardenPad(float x,float y,float r,float a,int seed){
 Pt strip[2][151];
 soft(x+.033f,y-.039f,r*1.07f,.072f,cl(0x04151d),.64f,false);
 float z=.004f+.0001f*seed;
 for(int i=0;i<=34;i++){
  float g=i/34.f;
  Pt *row=strip[i&1];
  for(int j=0;j<=150;j++){
   float u=j/150.f,ang=u*(TAU-.46f)+a;
   float f=ran(j/5,seed),reach=r*(.93f+.056f*sin(ang*5)+.029f*sinf(ang*17)+.043f*ran(j/2,seed))*g;
   float h=.019f*pow4(g)*wav(7*ang+seed)+.028f*g-.023f*(1-g);
   float vein=pow8(wav(ang*13+g*.29f));
   V c=mix(cl(0x0b463d),cl(0x68a846),sat(.27f+.37f*f+.28f*vein+.17f*g));
   c=mix(c,cl(0xe0cb4b),.37f*sm(.89f,1,g));
   c=mul(c,.72f+.28f*wav(3*ang)+.21f*vein+.083f*noise(33*g,81*ang));
   row[j]=flatpoint(x+reach*cosf(ang),y+reach*sinf(ang),z+h,c);
  }
  if(i)mesh(strip[1-(i&1)],row,150);
 }
 rep(i,29){
  float theta=rr(i,seed,.0f,TAU-.46f)+a,rad=r*rr(i,seed+2,.28f,.91f);
  float xx=x+cosf(theta)*rad,yy=y+sinf(theta)*rad;
  float s=rr(i,seed+4,.002f,.012f);
  soft(xx,yy,s+.001f,.001f,cl(0x063431),.71f,false);
  soft(xx-.002f,yy+.003f,s*.41f,.002f,cl(0xe3ffbe),.66f,true);
 }
}
static void gardenLotus(float x,float y,float r){
 V core=v(x,y,.064f);
 rep(i,33){
  float d=i/33.f,a=i*2.39996323f+.077f*sin(T*4),q=r*(1-.63f*d);
  V b=v(cosf(a),sinf(a),0),n=v(-sinf(a),cosf(a),0);
  V root=plus(core,Zaxis,d*.15f);
  Pt strip[2][23];
  for(int j=0;j<=29;j++){
   float t=j/29.f;
   V p=plus(root,b,t*q);
   p.z+=q*(.36f*t-.28f*sinf(t*PI));
   Pt *row=strip[j&1];
   for(int k=0;k<=22;k++){
    float u=k/11.f-1;
    V q0=plus(p,n,u*.221f*q*powf(max(0,sinf(PI*t)),.81f));
    q0.z+=q*.074f*u*u*sinf(PI*t);
    V c=mix(cl(0xffb0c5),cl(0xfff1e2),.82f*sm(.0f,.56f,t)+.15f*d);
    c=mix(c,cl(0xff6d91),.72f*sm(.51f,1.11f,t+.21f*fabsf(u)));
    c=mul(c,.74f+.14f*t+.09f*wav(12*u)+.14f*wav(a)+.16f*d);
    row[k]=screen(q0,c);
   }
   if(j)mesh(strip[1-(j&1)],row,22);
  }
 }
 rep(i,129){
  float a=i*2.39996323f,d=sqrtf(ran(i,53))*r*.29f;
  V p=add(core,v(d*cosf(a),d*sinf(a),.234f));
  orb(p,r*.026f,mix(cl(0xe36c0e),cl(0xffdd3e),ran(i,7)),.11f,5);
 }
}
void garden_shot(void){
 float t=T;
 initCamera(7.74f,1.009f,.106f,1.7f);
 lens.view=v(.021f*sin(4*t),.016f*cosf(5*t),0);
 lens.ao=.05f;lens.vignette=.24f;
 setLight(v(-.326f,.76f,.938f),v(.91f,.857f,.72f),v(.254f,.36f,.48f),v(.75f,.21f,-.24f),v(.44f,.67f,.74f));
 gardenFloor(t);
 Koi koi[3];
 rep(i,3){
  koiSwim(&koi[i],i,t);
  for(int j=0;j<98;j+=4){
   Swim q=koi[i].spine[j];
   disk(add(q.p,v(.12f,-.13f,-.53f)),q.w*.96f,.087f,cl(0x03131a),.127f,false,false);
  }
 }
 for(int i=2;i>=0;i--)koiDraw(&koi[i],t);
 pollen(33,163,cl(0xfaffb9),.34f,.11f,.6f,.0039f);
 gardenSurface(t);
 gardenPad(-1.36f,.751f,.419f,.53f+.07f*T,12);
 gardenPad(-1.717f,.36f,.28f,6.29f-.19f*T,25);
 gardenPad(-1.066f,1.092f,.329f,3.81f+.077f*T,6);
 gardenPad(-1.74f,1.073f,.254f,3.3f,4);
 gardenPad(1.488f,-.854f,.426f,2.19f+.14f*T,13);
 gardenPad(1.85f,-.409f,.348f,2.95f-.19f*T,17);
 gardenPad(1.135f,-1.109f,.259f,1.6f,6);
 gardenLotus(-1.272f+.012f*sinf(t*4),.627f,.31f);
 gardenLotus(1.385f,-.791f+.015f*cosf(t*4),.197f);
 expose();
}
