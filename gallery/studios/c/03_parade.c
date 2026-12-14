#include "field.h"
#include "lens.h"
#include "forms.h"

/* Peacock spider courtship on a curled leaf. */
static float paradeLeaf(float x,float z){
 return -.557f-.149f*z-.127f*z*z-.047f*x*x+.041f*sinf(3*x-1.4f*z)+.014f*noise(9*x,12*z);
}
static void paradeFloor(float off){
 Pt strips[2][381];
 for(int j=0;j<=142;j++){
  float z=-1.58f+j*.028f;
  Pt *row=strips[j&1];
  rep(i,381){
   float x=(i-190)*.014f;
   float d=-1.31f-.12f*x-.21f*cosf(2.9f*x)-.084f*sinf(7*x);
   float zz=max(z,d);
   float y=paradeLeaf(x,zz);
   float vein=bell((zz+.77f-.29f*x)/.096f);
   float fl=noise(x*18,zz*22),lq=noise(x*72,zz*53);
   float ridge=sq(sq(pow4(wav(16*x-8*zz+.89f*fl))));
   V c=mix(cl(0x193c2c),cl(0x8db15d),sat(.24f+.21f*vein+.38f*fl+.16f*ridge+.26f*lq));
   V n=unit(v((y-paradeLeaf(x+.008f,zz))/.008f,1,(y-paradeLeaf(x,zz+.008f))/.008f));
   float shade=.62f*bell((x-off+.032f)/.64f)*bell(zz/.54f);
   c=mul(c,(1-shade)*(.85f+.18f*ridge+.18f*(fl-.5f)));
   row[i]=vertex(v(x,y,zz),n,c,.15f,.21f);
  }
  if(j)mesh(strips[1-(j&1)],row,380);
 }
 rep(i,1786){
  float x=sran(i,12)*2.15f,z=rr(i,95,-.72f,1.23f),y=paradeLeaf(x,z);
  float h=rr(i,13,.003f,.036f);
  V c=mul(mix(cl(0x294632),cl(0xa6b951),ran(i,62)),.67f+.4f*sm(.03f,.58f,fabsf(x)));
  thread(v(x,y-.003f,z),v(x+.32f*h,y+h,z+.011f),.0011f,.00036f,c,tint(c,.25f),.67f);
 }
 rep(i,89){
  float z=rr(i,69,-.66f,1.14f),x=sran(i,11)*1.79f;
  if(fabsf(x)<.96f&&z<.54f)continue;
  float r=rr(i,16,.012f,.032f)+.058f*pow8(ran(i,136));
  V p=v(x,paradeLeaf(x,z)+.237f*r,z);
  V env=mul(cl(0x97b546),.68f+.21f*ran(i,347));
  Pt rings[2][31];
  for(int j=0;j<=16;j++){
   float a=PI*j/16;
   Pt *row=rings[j&1];
   for(int k=0;k<=30;k++){
    float b=TAU*k/30;
    V n=v(sinf(a)*cosf(b),cosf(a),sinf(a)*sinf(b));
    V c=mix(env,cl(0x103326),sm(-.79f,.62f,n.y));
    float edge=pow4(1-sat(dot(n,eyeDir(p))));
    c=plus(c,cl(0xffda83),.36f*edge+.32f*sm(-.18f,-.69f,n.y));
    c=mix(c,cl(0x85bd27),.28f*noise(3*n.x+2,4*n.y+7));
    c=plus(c,cl(0xffbfd6),.47f*sm(.14f,.86f,n.y));
    c=plus(c,cl(0xfffff8),.44f*sm(.44f,.11f,len(n.x+.32f,n.y-.48f))+.11f*sm(.5f,.13f,len(n.x-.61f,n.y+.28f)));
    row[k]=screen(plus(p,n,r),c);
   }
   if(j)mesh(rings[1-(j&1)],row,30);
  }
  shine(plus(p,unit(v(-.36f,.61f,.87f)),1.07f*r),r*1.2f,cl(0xfff5dc),1.32f);
 }
}
static V paradeMark(float x,float y,float lum,float angle){
 float r=len(x,y),a=atan2f(y,x);
 float t=sm(-.38f,.55f,x+.31f*y+.31f*sinf(angle*2.4f));
 V base=mix(cl(0x065bcf),cl(0x34e6e9),sat(.13f+.96f*t));
 V red=mix(cl(0xec2420),cl(0xffb02a),sm(.18f,1,r));
 float edge=.79f+.026f*cosf(10*a);
 float arch=fabsf(y-.46f+.86f*x*x+.025f*cosf(x*15));
 float outer=sm(.063f,.035f,fabsf(r-edge));
 float upper=sm(.183f,.145f,arch)*sm(.84f,.63f,fabsf(x));
 float low=sm(.062f,.033f,fabsf(y+.53f-.61f*x*x))*sm(.46f,.41f,fabsf(x));
 float center=sm(.112f,.096f,fabsf(x))*(sm(.31f,.23f,y)*sm(-.84f,-.61f,y));
 float line=max(max(outer,upper),max(low,center));
 V c=mix(base,red,line);
 float disk=len((fabsf(x)-.525f)*1.89f,(y+.137f+.77f*(fabsf(x)-.505f))*.86f);
 c=mix(c,cl(0x121524),sm(.22f,.17f,disk));
 c=mix(c,cl(0x52eae6),sm(.114f,.086f,disk));
 float braid=sm(.084f,.059f,fabsf(y-.252f+1.68f*(fabsf(x)-.21f)*(fabsf(x)-.21f)))*sm(.57f,.49f,fabsf(x));
 c=mix(c,cl(0xffcb69),braid*.72f);
 float stripes=sm(.075f,.057f,fabsf(fabsf(x)-.152f+.22f*y));
 c=mix(c,cl(0xe03515),stripes*sm(.69f,.53f,r));
 c=mix(c,cl(0x022b53),sm(.13f,.087f,fabsf(x))*sm(.51f,.38f,r));
 c=mix(c,cl(0x50fbf2),sm(.054f,.023f,fabsf(x))*sm(.411f,.24f,r));
 c=mix(c,cl(0x0a1330),sm(.89f,.95f,r));
 c=mix(c,cl(0xfbdbb8),sm(.934f,.981f,r));
 c=mix(c,cl(0x071027),sm(.044f,.029f,fabsf(x-.024f*sinf(9*y)))*sm(-.21f,-.48f,y));
 return mul(c,.62f+.58f*lum);
}
static V paradeShell(Basis fan,float x,float y,float arch,float open){
 float bend=.23f*(1-x*x-y*y)-.18f*x*x*(1-open);
 return pos(fan,x*(.327f+.176f*open)*(1+.121f*y),.428f*(y+1),bend*.63f+arch);
}
static void paradeBanner(Basis fan,float open,float offset){
 Pt rings[2][181];
 for(int j=0;j<=49;j++){
  float r=j/49.f;
  Pt *row=rings[j&1];
  for(int i=0;i<=180;i++){
   float a=TAU*i/180,x=r*cosf(a),y=r*sinf(a);
   V p=paradeShell(fan,x,y,0,open);
   V n=unit(dir(fan,v(x*.55f,y*.68f,1)));
   V c=paradeMark(x,y,.33f,offset);
   row[i]=vertex(p,n,c,.015f,.1f);
  }
  if(j)mesh(rings[1-(j&1)],row,180);
 }
 rep(i,20100){
  float a=i*2.39996323f,r=sqrtf((i+.29f)/20100.f);
  float x=r*cosf(a),y=r*sinf(a),k=ran(i,881);
  V p=paradeShell(fan,x,y,.0013f,open);
  V n=unit(dir(fan,v(x*.56f,y*.59f,1)));
  V c=paradeMark(x,y,k,offset);
  c=shade(c,n,.07f,.11f);
  V end=plus(paradeShell(fan,x+.024f*(x+.28f*sran(i,82)),y+.027f*(y+.22f*sran(i,4)),.0038f,open),fan.z,.001f);
  thread(p,end,.00261f,.00122f,mul(c,.82f),tint(c,k*.19f),.94f);
 }
 rep(i,1200){
  float a=TAU*i/1200;
  V root=paradeShell(fan,.976f*cosf(a),.976f*sinf(a),.002f,open);
  float x=cosf(a),y=sinf(a),r=rr(i,41,1.015f,1.092f);
  V tip=paradeShell(fan,x*r,y*r,.021f,open);
  V mid=plus(mix(root,tip,.5f),fan.z,.007f);
  hair(root,mid,tip,.00171f,.00021f,cl(0xa45c38),cl(0xffe8c4),.94f,3);
 }
}
static void paradeHead(Basis body){
 V upper=pos(body,0,.03f,.155f);
 Hull h=hull(shift(body,0,.015f,.139f),.301f,.224f,.238f);
 solid(h,cl(0x27192b),.18f,.08f,39);
 rep(i,22400){
  float t=asinf(2.f*(i+.53f)/22400.f-1);
  Surface q=pearl(h,t,i*2.39996323f);
  if(q.n.z<-.27f)continue;
  float stripe=sm(.13f,.062f,fabsf(q.n.y-.743f+.26f*fabsf(q.n.x)));
  float side=sm(.71f,.951f,fabsf(q.n.x));
  V c=mix(cl(0x251629),cl(0xb25128),sm(.19f,.83f,q.n.y));
  c=mix(c,cl(0x1ad3de),sm(.131f,.059f,fabsf(q.n.y-.48f))*sm(.65f,.39f,fabsf(q.n.x)));
  c=mix(c,cl(0xfff1de),max(stripe,side*.91f));
  c=mix(c,cl(0x060f19),sm(-.12f,-.62f,q.n.y));
  float r=rr(i,1,.009f,.031f);
  V a=plus(q.p,q.n,-.001f),b=plus(q.p,q.n,r*.82f),d=plus(b,body.y,r*(q.n.y>.0f?.64f:-.73f));
  d=plus(d,body.x,r*(q.n.x+.28f*sran(i,5)));
  V light=shade(mul(c,rr(i,23,.73f,1.12f)),q.n,.1f,.23f);
  hair(a,b,d,.0019f,.00029f,mul(light,.62f),tint(light,.13f*ran(i,7)),.91f,2);
 }
 for(int s=-1;s<=1;s+=2){
  rep(i,4){
   V p=i==0?pos(body,s*.098f,.063f,.347f):i==1?pos(body,s*.231f,.076f,.283f):i==2?pos(body,s*.275f,.107f,.166f):pos(body,s*.241f,.139f,.053f);
   float r=i==0?.1001f:i==1?.062f:i==2?.031f:.036f;
   orb(p,r*1.087f,cl(0x915226),.12f,15);
   V e=plus(p,body.z,.24f*r);
   corneal(e,r,cl(0x130d14),cl(0x364b55),s*.043f,.043f,1.05f,.93f);
   rep(j,175){
    float a=TAU*j/175;
    V dir0=plus(mul(body.x,cosf(a)),body.y,sinf(a));
    V p0=plus(p,dir0,r*1.02f),tip=plus(plus(p,dir0,r*rr(i*128+j,1,1.10f,1.29f)),body.z,.3f*r);
    V c=sin(a)<0?cl(0xf7eaab):cl(0xf6ac32);
    thread(p0,tip,.0013f,.00037f,mul(c,.51f),c,.92f);
   }
  }
  V f=pos(body,s*.052f,-.125f,.306f);
  Basis fang=turn(at(f),s*.31f,.11f,-.114f);
  ellipsoid(fang,.052f,.097f,.076f,cl(0x13504d),.71f,14);
  float t=T*53+s*.61f;
  V p=pos(body,s*(.127f+.024f*sinf(t)),-.119f+.019f*sinf(1.17f*t),.394f);
  Hull tuft=hull(turn(at(p),-.51f*s,.13f,0),.045f,.073f,.054f);
  solid(tuft,cl(0xb99977),.07f,.13f,10);
  rep(i,1402){
    Surface q=pearl(tuft,asinf(sran(i,11)),i*2.39996323f);
    V c=mul(cl(0xffefd6),rr(i,31,.66f,1.26f));
    V end=plus(plus(q.p,q.n,rr(i,4,.008f,.027f)),body.y,-.019f);
    hair(q.p,plus(q.p,q.n,.013f),end,.00192f,.00042f,mul(c,.53f),c,.91f,2);
  }
 }
}
static void paradeBone(V a,V b,float ra,float rb,int key,float band,bool display){
 V dark=cl(0x201327),bright=display?cl(0xf9edda):cl(0xf5c178);
 link3(a,b,ra,rb,dark,dark,.23f,13);
 Basis ax=segment(a,b);
 int count=display?1440:440;
 rep(j,count){
  int k=j+key;
  float f=ran(k,11),az=TAU*ran(k,7);
  V n=plus(mul(ax.y,cosf(az)),ax.z,sinf(az));
  if(n.z<-.33f)continue;
  float r=lerp(ra,rb,f);
  float tinting=sm(.194f,.101f,fabsf(f-band));
  if(display)tinting=max(tinting,sm(.97f,.992f,f));
  V c=mix(dark,bright,tinting);
  c=mul(c,rr(k,4,.71f,1.18f));
  float len=rr(k,9,.008f,.022f)*(display?1.46f:.74f)*(1+.63f*tinting);
  V p=plus(mix(a,b,f),n,.969f*r),m=plus(p,n,len*.91f),tip=plus(plus(m,ax.x,len*.97f),n,-len*.18f);
  hair(p,m,tip,.00152f,.00031f,mul(c,.73f),tint(c,ran(k,14)*.14f),.96f,2);
 }
}
static void paradeLegs(Basis b,int s,float lift,float wiggle){
 for(int i=0;i<4;i++){
  float dirX=.71f+.133f*i;
  V A=pos(b,s*.187f,-.048f,.169f-.081f*i);
  V U=pos(b,s*(.351f+.053f*i),-.062f,.22f-.106f*i);
  V B=pos(b,s*(.527f+.057f*i),.045f+.049f*i,.287f-.177f*i);
  V C,D,E;bool show=i==2;
  if(show){
   float a=(.037f+s*.09f*wiggle)*(1-lift)+(.931f+.31f*sinf(T*47+s*.74f)+s*.185f*wiggle)*lift;
   V base=pos(b,s*.31f,.015f,-.072f);
   U=base;
   B=plus(U,dir(b,v(s*cosf(.81f*a+.36f),sinf(.81f*a+.36f),-.16f)),.429f);
   C=plus(B,dir(b,v(s*cosf(1.43f*a-.22f),sinf(1.43f*a-.22f),.094f)),.379f);
   D=plus(C,dir(b,v(s*cosf(1.51f*a-.37f),sinf(1.51f*a-.37f),.046f)),.223f);
   E=plus(D,dir(b,v(s*cosf(1.48f*a-.64f),sinf(1.48f*a-.64f),.078f)),.105f);
  }else{
   float x=s*(i==0?.58f:i==1?.832f:.996f),z=i==0?.482f:i==1?.076f:-.451f;
   E=v(x,paradeLeaf(x,z)+.006f,z);
   D=add(E,v(-.074f*s,.063f,-.021f));
   C=mix(B,D,.58f);C.x+=s*.083f;
   disk(plus(E,Yaxis,.002f),.059f,.033f,black,.64f,false,false);
  }
  paradeBone(A,U,.042f,.031f,i*80,.5f,false);
  paradeBone(U,B,.033f,.029f,i*41,.84f,false);
  paradeBone(B,C,.034f,.021f,i*58,.59f,show);
  paradeBone(C,D,.026f,.017f,i*161,.28f,show);
  paradeBone(D,E,.016f,.006f,i*51,show?.64f:.13f,show);
  orb(B,.036f,cl(0x37252c),.14f,9);
  orb(C,.027f,cl(0x2b1720),.17f,9);
  if(show)rep(k,167){
   float angle=k*2.4f;V offset=v(cosf(angle)*.014f,sinf(angle)*.014f,sran(k,6)*.009f);
   V tip=plus(add(E,offset),sub(E,D),rr(k,21,-.31f,.26f));
   thread(mix(D,E,rr(k,1,.34f,.89f)),tip,.0021f,.00057f,cl(0x974e3c),cl(0xfff5cc),.97f);
  }
 }
}
void parade_shot(void){
 float t=T;
 float open=(sm(.049f,.242f,t)-sm(.78f,.89f,t))+.81f*sm(.9f,.98f,t);
 float rise=sm(.012f,.147f,t)-.8f*(sm(.782f,.848f,t)-sm(.856f,.971f,t));
 float swivel=sinf(33*t)*sm(.05f,.32f,t)+.34f*sinf(67*t);
 float step=.083f*swivel+.045f*sinf(12*t);
 initCamera(5.21f,.963f+.083f*sm(.05f,.86f,t),.27f,3.25f);
 lens.view=v(.069f*sinf(t*4.2f),.054f+.023f*cosf(t*6),0);
 setLight(v(-.41f,.63f,.69f),v(.97f,.91f,.81f),v(.29f,.34f,.46f),v(.78f,.4f,-.61f),v(1.23f,.72f,.46f));
 sky(cl(0x14261d),cl(0x76381c),cl(0x4f153d),v(.62f,.37f,.27f),1.08f,.79f);
 bokeh(984,76,cl(0xfc8852),cl(0x654657),.54f,.28f,.28f,.28f);
 bokeh(1260,49,cl(0xffcd87),cl(0x83ac69),.142f,.49f,.56f,.22f);
 bokeh(4621,81,cl(0xff935a),cl(0xc5b17f),.043f,.49f,.72f,.52f);
 rep(i,15){
  float x=sran(i,571)*2.47f+.031f*sinf(t*7+i);
  blade(v(x,-1.2f,-1.9f),v(x+.29f,-.42f,-1.99f),v(x+.7f+.047f*sinf(6*t+i),rr(i,9,-.3f,1.73f),-2),v(.18f,.04f,.03f),cl(0x16282b),cl(0x526134),.2f,.25f,14);
 }
 veil(2,.062f,-1000);
 bokeh(264,132,cl(0xefa174),cl(0x7c805a),.118f,.149f,.72f,.44f);
 paradeFloor(step);
 Basis body=turn(at(v(step,-.276f+.065f*rise+.026f*cosf(40*t),.05f+.029f*sinf(t*14))),-.093f*swivel,.22f*sin(t*17)*open,-.021f+.033f*sinf(t*38));
 Basis fan=turn(shift(body,0,.012f,-.076f),-.184f*swivel*open,.093f*sinf(t*51),-1.258f+1.118f*open+.033f*cosf(t*81));
 paradeBanner(fan,open,2*swivel);
 paradeLegs(body,-1,rise,swivel);paradeLegs(body,1,rise,swivel);
 paradeHead(body);
 pollen(801,92,cl(0xffeaad),.22f,-.33f,.67f,.0037f);
 expose();
}
