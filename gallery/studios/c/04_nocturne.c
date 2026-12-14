#include "field.h"
#include "lens.h"
#include "forms.h"

/* A barn owl catches a sound under snow. The facial disk is a curved,
 * heart-shaped surface, continuous from the crown to the hooked beak.
 * Its vanes grow radially from each eye rather than from the scalp. */
static V noctLocal(float theta,float radius){
 float sx=sinf(theta),cy=cosf(theta),r=radius;
 float top=sm(.58f,.89f,cy)*bell(sx/.248f);
 float chin=sm(-.55f,-.93f,cy)*bell(sx/.45f);
 float x=sx*(.638f+.122f*cy)*r;
 float y=.036f+r*(cy*.55f+.016f*sx*sx-.178f*top-.069f*chin);
 float f=fabsf(x);
 float socket=bell(len((f-.253f)/.195f,(y-.073f)/.162f));
 float ridge=bell(x/.111f)*bell((y+.031f)/.348f);
 float z=.506f-.191f*r*r-.050f*socket+.064f*ridge+.022f*bell((y+.263f)/.181f);
 return v(x,y,z);
}
static V noctCrown(float a,float t){
 V rim=noctLocal(a,1);
 float k=t*PI*.5f;
 float x=.735f*sinf(a)*cosf(k),y=.659f*cosf(a)*cosf(k);
 float s=sm(0,.33f,t);
 return v(lerp(rim.x,x,s),lerp(rim.y,y,s),.315f-.922f*sinf(k)+.114f*sinf(t*PI));
}
static V noctPlume(V p,float r,float seed,float d){
 float X=fabsf(p.x),Y=p.y;
 float w=bell((X-.254f)/.191f)*bell((Y-.069f)/.141f);
 float mask=sm(.847f,.972f,r-.044f*d);
 float tan=sm(-.32f,.5f,Y)*.17f+sm(.17f,.009f,X)*.17f;
 V c=mix(cl(0xfff6df),cl(0xbba283),tan+.22f*seed+.18f*d);
 V brown=mix(cl(0xb2855c),cl(0x603d2b),sm(.56f,.039f,X));
 c=mix(c,brown,sm(.09f,.55f,w+.085f*d));
 c=mix(c,cl(0x291e1c),sm(.43f,.85f,w));
 float cheek=bell((X-.222f+.193f*Y)/.048f)*sm(.05f,-.15f,Y)*sm(-.63f,-.134f,Y);
 c=mix(c,cl(0x86604a),.21f*cheek*seed);
 c=mix(c,mix(cl(0xad7242),cl(0x573927),seed),mask);
 c=mix(c,cl(0x382416),sm(.972f,1.f,r+.013f*d)*.87f);
 c=mul(c,.823f+.261f*seed+.079f*noise(63*p.x,28*p.y));
 return c;
}
static V noctScalp(V p,float r,float seed,float h){
 float d=noise(p.x*13+34,p.y*15+3*p.z);
 float freck=noise(19*p.y+70,33*p.x-4*p.z);
 V c=mix(cl(0x744328),cl(0xe5ae6f),sm(.19f,.82f,d*.58f+.41f*seed+.16f*r));
 c=mix(c,cl(0x736354),sm(.45f,.78f,freck+.21f*seed)*.87f);
 c=mix(c,cl(0xfff6dd),sm(.72f,.88f,freck+.051f*h));
 c=mix(c,cl(0xeee2c3),sm(-.25f,-.50f,p.y)*.86f);
 return mul(c,.84f+.28f*seed);
}
static V frontN(V p){
 float x=fabsf(p.x),y=p.y;
 float s=bell((x-.254f)/.176f)*bell((y-.066f)/.147f);
 float ridge=bell(p.x/.117f)*bell(y/.31f);
 return unit(v(.76f*p.x-3.3f*copysignf(1,p.x)*(x-.25f)*s+7.f*p.x*ridge,.77f*y-3.4f*(y-.07f)*s,1));
}
static void noctHead(Basis b){
 Pt pts[2][265];
 for(int j=0;j<=122;j++){
  float r=j/80.f;
  Pt *row=pts[j&1];
  for(int i=0;i<=264;i++){
   float a=i*TAU/264;
   V p=j<=80?noctLocal(a,r):noctCrown(a,(j-80)/42.f);
   V n=j<=80?frontN(p):unit(p);
   V c=j<=80?noctPlume(p,r,.63f,.68f):noctScalp(p,r,.37f,.36f);
   row[i]=vertex(place(b,p),dir(b,n),mul(c,.87f),.018f,.07f);
  }
  if(j)mesh(pts[1-(j&1)],row,264);
 }
 rep(i,51455){
  float a=i*2.39996323f,r=sqrtf((i+.3f)/51455.f);
  float seed=ran(i,9),jitter=sran(i,3);
  V p=noctLocal(a,r);
  V normal=dir(b,frontN(p));
  float x=p.x,y=p.y;
  float side=x<0?-1:1;
  float f=.031f+.046f*seed;
  V radial=unit(v(x-.241f*side+.046f*side*sin(3*y),y-.068f+.024f*jitter,0));
  radial=unit(plus(radial,v(x,.5f*y,0),.54f));
  V direction=unit(sub(dir(b,radial),mul(normal,dot(dir(b,radial),normal))));
  float fleck=noise(x*41+22,y*31+.62f);
  V c=noctPlume(p,r,seed,fleck);
  V shadeC=shade(c,normal,.016f,.062f);
  float lum=sm(.09f,.21f,len(fabsf(x)-.25f,y-.072f));
  float reach=f*(.47f+.58f*lum);
  V root=plus(place(b,p),normal,.001f);
  V mid=plus(plus(root,direction,reach*.64f),normal,.015f);
  V tip=plus(plus(root,direction,reach),normal,.0046f+.004f*seed);
  hair(root,mid,tip,.00274f,.00027f,mul(shadeC,.779f),mul(shadeC,1.065f),.93f,2);
  if(i%3==0)thread(mid,tip,.00101f,.00016f,tint(shadeC,.18f),shadeC,.65f);
 }
 rep(i,30228){
  float a=i*2.39996323f,t=ran(i,10)*.87f;
  V p=noctCrown(a,t),root=place(b,p);
  V n=unit(dir(b,p));
  if(n.z<-.26f)continue;
  V q=noctCrown(a+.012f*sran(i,3),min(.999f,t+.032f+.029f*ran(i,8)));
  V c=shade(noctScalp(p,t,ran(i,6),ran(i,2)),n,.025f,.08f);
  V tip=plus(place(b,q),n,rr(i,7,.005f,.029f));
  if(p.y<-.25f){
    tip.y-=sm(-.25f,-.52f,p.y)*rr(i,3,.035f,.092f);
    c=mix(c,cl(0xbf9d82),.29f);
  }
  V mid=plus(mix(root,tip,.49f),n,.013f);
  hair(root,mid,tip,.0043f,.00053f,mul(c,.64f),tint(c,.12f),.92f,3);
  thread(plus(mid,b.x,.002f),tip,.00081f,.00021f,mul(c,.56f),c,.72f);
 }
}
static void noctEye(Basis b,int side,float shut){
 float sx=.256f*side;
 Basis m=shift(b,sx,.071f,.421f);
 Pt strip[2][97];
 for(int i=0;i<=44;i++){
  float t=PI*.576f*i/44.f;
  Pt *row=strip[i&1];
  for(int j=0;j<=96;j++){
   float a=TAU*j/96;
   V N=v(sinf(t)*cosf(a),sinf(t)*sinf(a),cosf(t));
   float x=N.x,y=N.y;
   V n=dir(m,N);
   float u=.935f-1.156f*shut-.355f*x*x+.093f*side*x;
   float lower=-1.016f+.795f*shut+.22f*x*x;
   float lid=max(sm(.0f,.047f,y-u),sm(-.039f,.009f,lower-y));
   V p=pos(m,.099f*x,.113f*y,.082f*N.z-.0175f*lid);
   V c=mix(cl(0x06050a),cl(0x392215),sm(.71f,.96f,sinf(t))*(.87f-.55f*y));
   float sky=sm(-.02f,.77f,n.y)*sm(.79f,.39f,fabsf(n.x+.12f));
   c=plus(c,cl(0x90b8e6),sky*.61f);
   float gl=sm(.23f,.068f,len(n.x+.32f,n.y-.319f));
   c=plus(c,cl(0xfff4dc),gl*.89f);
   c=plus(c,cl(0xddfaff),.76f*sm(.081f,.021f,len(n.x+.05f,n.y-.299f)));
   V skin=shade(mix(cl(0x614837),cl(0x99725a),sm(-.49f,.75f,y)),unit(mix(n,m.z,.54f)),.015f,.12f);
   skin=mul(skin,.83f+.29f*noise(33*x,18*y));
   c=mix(c,skin,lid);
   float seam=lerp(u,-.22f+.16f*x*x,sm(.73f,.98f,shut));
   c=mul(c,1-.83f*bell((y-seam)/.061f));
   row[j]=screen(p,c);
  }
  if(i)mesh(strip[1-(i&1)],row,96);
 }
 rep(j,413){
  float a=TAU*j/413;
  V p=pos(m,.093f*cosf(a),.104f*sinf(a),.051f);
  V q=pos(m,.122f*cosf(a),.131f*sinf(a),.021f);
  V c=mul(cl(0x5b4237),rr(j,21,.64f,1.14f));
  hair(p,plus(mix(p,q,.5f),m.z,.015f),q,.0026f,.00042f,mul(c,.39f),c,.97f,3);
 }
}
static void noctBill(Basis b){
 Pt strips[2][49];
 for(int i=0;i<=37;i++){
  float t=i/37.f;
  float x=.061f*(1-.93f*t)*sm(-.036f,.146f,t),y=.031f-.329f*t;
  float z=.506f+.148f*sinf(t*2.61f);
  Pt *row=strips[i&1];
  for(int j=0;j<=48;j++){
   float a=TAU*j/48;
   V p=pos(b,cosf(a)*x,y,z+sinf(a)*x*.92f);
   V n=unit(dir(b,v(cosf(a),.10f+cosf(t*2.61f)*.44f,sinf(a))));
   V c=mix(cl(0xc78755),cl(0xffe2af),sm(.08f,.66f,t));
   c=mix(c,cl(0x744628),sm(.75f,1,t)*.67f);
   row[j]=vertex(p,n,c,.36f,.13f);
  }
  if(i)mesh(strips[1-(i&1)],row,48);
 }
 for(int s=-1;s<=1;s+=2){
  rep(i,1230){
   float k=ran(i,1),d=ran(i,5);
   V root=pos(b,s*(.032f*k+.024f*d),.275f-.419f*d,.459f-.049f*sq(d));
   V mid=pos(b,s*(.013f+.046f*k+.018f*d),.123f-.347f*d,.582f+.023f*sran(i,11));
   V end=pos(b,s*(.013f+.079f*k+.037f*d),.068f-.274f*d+.028f*sran(i,7),.641f-.044f*k+.026f*sran(i,20));
   V c=mul(cl(0xe1ceb3),rr(i,3,.62f,1.11f));
   hair(root,mid,end,.00188f,.00026f,mul(c,.81f),c,.88f,5);
  }
 }
}
static V noctBreast(V p,float f,float grain){
 float d=noise(p.x*8+.74f,p.y*9);
 float side=sm(.32f,.637f,fabsf(p.x)+.12f*d);
 float patch=sm(.13f,.84f,d);
 V c=mix(cl(0xe7d5ba),cl(0xfff1dd),patch);
 V wing=mix(cl(0xb57440),cl(0x714930),sm(.12f,.81f,d*.57f+grain*.43f));
 c=mix(c,wing,side);
 if(f>.941f)c=mix(c,cl(0x382922),.84f);
 return c;
}
static void noctChest(Basis b,float breath){
 Hull base=hull(shift(b,0,-.883f,-.356f),.688f+.013f*breath,.908f,.529f);
 solid(base,cl(0xbda78e),.036f,.09f,44);
 rep(i,11600){
  float theta=i*2.39996323f,phi=asinf(sran(i,88));
  Surface q=pearl(base,phi,theta);
  if(q.n.z<-.23f||q.p.y< -1.12f)continue;
  V root=plus(q.p,q.n,.002f);
  V up=unit(sub(Yaxis,mul(q.n,q.n.y)));
  float len=rr(i,6,.076f,.138f);
  V tip=plus(plus(root,q.n,.018f+.005f*sinf(T*8+i)),up,-len);
  tip=plus(tip,b.x,.018f*sran(i,3)+q.n.x*.043f);
  V mid=plus(mix(root,tip,.56f),q.n,.029f);
  V color=shade(noctBreast(sub(q.p,base.frame.o),ran(i,46),ran(i,8)),q.n,.017f,.11f);
  color=mul(color,.96f-.417f*sm(-.73f,-.267f,q.p.y));
  V tangent=unit(cross(up,q.n));
  float size=rr(i,32,.005f,.026f);
  rep(j,8){
   float offset=(j/7.f-.5f)*size*2;
   V start=plus(root,tangent,offset*.46f),spine=plus(mid,tangent,offset),end=plus(tip,tangent,offset*.39f);
   end=plus(end,up,rr(j,i,-.009f,.011f));
   hair(start,spine,end,.0032f,.00043f,mul(color,rr(i,j,.664f,.805f)),tint(color,rr(i,j,.025f,.18f)),.92f,3);
  }
 }
}
static void snowFall(int seed,int n,float travel,float wind,float amount,float size){
 rep(i,n){
  int j=i+seed;
  float z=rr(j,11,-2.77f,2.47f),f=rr(j,12,.73f,1.72f);
  float y=2.35f-4.7f*fract(ran(j,21)+travel*T*f*.2128f);
  float x=2.7f*sran(j,32)+wind*T*f+.051f*sinf(7*T+j*.63f);
  float r=size*rr(j,51,.09f,1);
  V p=v(x,y,z);
  float def=.0043f*sq(z-lens.focus);
  float opacity=rr(j,2,.28f,.93f)*amount/(1+def/(r+.001f));
  disk(p,r+def,.0017f+.036f*r+.76f*def,cl(0xd8f4ff),opacity,false,false);
 }
}
void nocturne_shot(void){
 float t=T;
 float turn0=sm(.118f,.269f,t),tilt=sm(.318f,.439f,t)-sm(.72f,.859f,t);
 float gaze=.898f-.942f*turn0-.055f*sinf(14*t)+.092f*tilt-.518f*sm(.805f,.923f,t);
 float roll=.108f-.154f*turn0-.351f*tilt+.024f*cosf(11*t);
 float pitch=.046f+.057f*sin(7*t-.6f)+.13f*(sm(.60f,.675f,t)-sm(.71f,.788f,t));
 float blink=sm(.568f,.605f,t)-sm(.625f,.684f,t);
 initCamera(5.29f,.963f+.168f*sm(.02f,.962f,t),.506f,3.18f);
 lens.view=v(-.049f+.17f*t,.013f+.023f*sinf(9*t),0);
 lens.vignette=.27f;lens.ao=.36f;
 setLight(v(-.74f,.61f,.49f),v(1.02f,.87f,.64f),v(.31f,.38f,.497f),v(.82f,.42f,-.28f),v(.64f,.82f,1.22f));
 sky(cl(0x17283b),cl(0x153854),cl(0x183a4b),v(.21f,.32f,.43f),1.34f,.65f);
 bokeh(1492,127,cl(0x2c5679),cl(0x9dd9ff),.19f,.163f,.31f,.17f);
 rep(i,32){
  float x=sran(i,632)*3.7f;
  float w=rr(i,431,.026f,.256f);
  V c=mix(cl(0x0b1929),cl(0x285373),ran(i,855));
  tube(v(x,-2.31f,-3.91f),v(x+.186f*sran(i,251),.05f,-3.8f),v(x+.36f*sran(i,333),2.42f,-3.99f),w,w*.66f,c,c,.015f,8,6);
  V p=v(x,-.93f+sran(i,19),-3.8f);
  tube(p,add(p,v(.77f,.39f,.04f)),add(p,v(1.31f,1.01f,-.03f)),w*.37f,.003f,c,c,.021f,8,6);
 }
 veil(3,.060f,-1000);
 bokeh(104,71,cl(0x7ce2fe),cl(0xb4e4ff),.047f,.24f,.64f,.34f);
 Basis body=turn(at(v(-.121f,.114f,0)),0,-.095f,-.056f);
 noctChest(body,cosf(t*15));
 Basis head=turn(at(v(-.027f+.082f*sinf(t*6.2f),.155f+.021f*cosf(13*t),.091f)),roll,gaze,pitch);
 noctHead(head);
 noctEye(head,1,blink);noctEye(head,-1,blink);
 noctBill(head);
 snowFall(351,523,2.98f,-.54f,1,.0073f);
 snowFall(89,94,3.78f,-.82f,.81f,.016f);
 expose();
}
