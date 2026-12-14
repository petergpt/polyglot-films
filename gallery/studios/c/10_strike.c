#include "field.h"
#include "lens.h"
#include "forms.h"

/* A panther chameleon sights a fly. The same point drives the turret,
 * the sticky club, the captured insect and the jaw timing. */
static float strikeBranch(float x){return -.399f+.135f*x+.073f*sinf(2.8f*x+.14f);}
static V stripePigment(float u,float angle,float shift,float f){
 float irregular=.47f*noise(9*u,3*angle)+.35f*sin(3.1f*angle+2*u);
 float band=wav(28*u-1.6f*angle+irregular*2.1f+.21f*f);
 float level=sm(.41f,.78f,band);
 float height=cosf(angle);
 float change=sm(.183f,.909f,shift+.21f*u-.091f);
 V blue=mix(cl(0x008d99),cl(0x173e86),sm(.32f,.94f,band));
 V jade=mix(cl(0x6bc326),cl(0x22cca2),sat(.72f*u+.31f*f));
 V yellow=mix(cl(0xd26a0f),cl(0xfeb126),sat(.61f*height+.36f*f+.21f));
 V red=mix(cl(0x821634),cl(0xf34212),sm(.16f,.96f,f));
 V c=mix(mix(jade,yellow,change),mix(blue,red,.68f*change),level);
 float stripe=sm(.139f,.052f,fabsf(height+.13f-.071f*sinf(16*u)-.069f*f));
 c=mix(c,cl(0xedf6a2),stripe*.91f);
 c=mix(c,cl(0xffc72d),sm(.91f,.956f,f)*.89f);
 return mul(c,.73f+.43f*f);
}
static V strikeGranule(float x,float y){
 int j=floorf(y+.5f);
 float best=9;V output=black;
 for(int k=j-1;k<=j+1;k++){
  float q=x+.5f*(k&1);
  int h=floorf(q+.5f);
  for(int m=h-1;m<=h+1;m++){
   uint32_t val=hash(pair(m,k));
   float dx=q-m-.26f*((val&255)/255.f-.5f);
   float dy=y-k-.28f*(((val>>8)&255)/255.f-.5f);
   float d=dx*dx+dy*dy;
   if(d<best){best=d;output=v(dx,dy,((val>>16)&255)/255.f);}
  }
 }
 return output;
}
static void strikeBody(Hull body,float heat){
 Pt row[2][385];
 for(int j=0;j<=343;j++){
  Pt *q=row[j&1];
  for(int i=0;i<=384;i++){
   float a=PI*(j/343.f-.5f),b=TAU*i/384;
   Surface p=pearl(body,a,b);
   V gran= strikeGranule(29*a+.26f*sinf(5*b),15*b+.13f*sinf(11*a));
   float f=gran.z;
   V c=stripePigment(.5f+.5f*sinf(a),b,heat,f);
   float u=2*gran.x,w=2*gran.y;
   V n=unit(plus(plus(p.n,p.t,.369f*u),p.b,.342f*w));
   V point=plus(p.p,p.n,.002f*f*(2-u*u-w*w));
   c=mul(c,.82f+.153f*(2-u*u-w*w));
   q[i]=vertex(point,n,c,.248f,.033f);
  }
  if(j)mesh(row[1-(j&1)],q,384);
 }
 for(int i=0;i<62;i++){
  float a=-1.19f+i*.034f;
  Surface p=pearl(body,a,0);
  V end=plus(plus(p.p,p.n,rr(i,20,.019f,.047f)),p.t,-.018f);
  link3(plus(p.p,p.n,-.006f),end,.012f,.00081f,cl(0x83a928),cl(0xffd851),.17f,7);
 }
}
static V tailCoil(float t,float wave){
 float a=1.321f+t*(TAU*1.531f+wave*.366f);
 float r=.353f*(1-.90f*t);
 return v(-1.06f+r*cosf(a),-.219f+r*sinf(a)+.053f*wave*t,.096f+.141f*t);
}
static void strikeTail(Hull h,float heat,float wave){
 Pt strip[2][71];
 for(int i=0;i<=298;i++){
  float u=i/298.f;
  V p=tailCoil(u,wave);
  V start=pos(h.frame,-.394f,.018f,0);
  float w=sm(0,.106f,u);
  V center=mix(mix(start,p,u/.107f),p,w);
  V n=unit(cross(Zaxis,sub(tailCoil(u+.003f,wave),tailCoil(u-.003f,wave))));
  float r=.079f*(1-u)+.0039f;
  Pt *row=strip[i&1];
  for(int j=0;j<=70;j++){
   float a=TAU*j/70;
   V v0=plus(mul(n,cosf(a)),Zaxis,sinf(a));
   V point=plus(center,v0,r);
   float f=.57f*noise(92*u,6*a)+.43f*ran(i,j);
   V c=stripePigment(0-u*2.44f,a,heat+.117f*u,f);
   c=mix(c,cl(0x13606c),sm(.41f,.98f,u)*.52f);
   row[j]=vertex(point,v0,c,.151f,.055f);
  }
  if(i)mesh(strip[1-(i&1)],row,70);
 }
}
static void strikeEye(Basis head,V target,float heat,float t){
 V origin=pos(head,.051f,.071f,.187f);
 V dir=unit(sub(target,origin));
 dir=unit(v(.51f*dir.x-.79f*(1-sm(.063f,.234f,t))-.79f*sm(.769f,.91f,t),.5f*dir.y+.22f*sin(t*14),.89f));
 V right=unit(cross(Yaxis,dir)),up=cross(dir,right);
 Basis turret=axes(origin,right,up,dir);
 Pt row[2][157];
 for(int j=0;j<=73;j++){
  float f=j/73.f,phi=f*1.993f;
  Pt *strip=row[j&1];
  for(int i=0;i<=156;i++){
   float a=TAU*i/156;
   V n=v(sinf(phi)*cosf(a),sinf(phi)*sinf(a),cosf(phi));
   V n0=unit(add(mul(turret.x,n.x),add(mul(turret.y,n.y),mul(turret.z,n.z))));
   float grain=.55f*noise(41*f,11*a)+.45f*ran(i,j);
   float ring=pow4(wav(phi*31+.42f*sinf(a*8)+.17f*grain));
   float skin=sm(.338f,.405f,phi);
   float r=.122f*(1+.021f*ring*skin+.023f*grain*skin);
   V point=plus(origin,n0,r);
   V c=mix(cl(0x387c6e),cl(0xef7e27),.2f+.57f*heat+.18f*ring);
   c=mix(c,cl(0xf8d446),(.43f+.51f*grain)*pow4(wav(a*8+.93f*sinf(6*phi))));
   c=mix(c,cl(0xab512a),sm(.65f,.31f,phi));
   c=mul(c,.66f+.36f*grain+.18f*ring);
   c=shade(c,n0,.22f,.035f);
   V cornea=mix(cl(0x070b15),cl(0xefbd55),sm(.23f,.34f,phi));
   cornea=plus(cornea,cl(0xace4eb),.38f*sm(.02f,.31f,n0.y));
   cornea=plus(cornea,white,sm(.111f,.067f,len(n.x+.112f,n.y-.172f)));
   strip[i]=screen(point,mix(cornea,c,skin));
  }
  if(j)mesh(row[1-(j&1)],strip,156);
 }
}
static V strikeJaw(Basis head,float u,float a,float gap,bool bottom,V *normal){
 float s=sin(PI*u);
 float y=-.051f+.028f*sinf(PI*u-.246f)+.046f*sm(.63f,1,u);
 float width=.191f*powf(max(0,s),.54f)+.013f;
 float cap=.317f*powf(max(0,s),.71f)*(1.16f-.832f*u)+.098f*bell((u-.217f)/.129f);
 float x=-.261f+.573f*u;
 if(bottom){
  y-=.089f*gap*sm(.18f,1,u);
  cap=-.069f*s-.026f;
  x-=.007f*u;
 }
 float plusY=cosf(a)*cap;
 x-=.087f*sm(.42f,.02f,u)*sm(.13f,.279f,plusY);
 V n=unit(v(1.06f*(u-.47f),cosf(a)*(bottom?-1:1),sinf(a)));
 *normal=dir(head,n);
 return pos(head,x,y+plusY,width*sinf(a));
}
static void strikeSkull(Basis b,float gap,float heat,V target,float t){
 for(int lower=0;lower<2;lower++){
  Pt strip[2][109];
  for(int i=0;i<=144;i++){
   float u=i/144.f;
   Pt *row=strip[i&1];
   for(int j=0;j<=108;j++){
    float a=(j/108.f-.5f)*PI;
    V n,p=strikeJaw(b,u,a,gap,lower,&n);
    float f=noise(52*u,17*a)*.71f+.29f*ran(i,j),w=cosf(a);
    V c=mix(cl(0x079378),cl(0xf4b534),sm(.272f,.75f,f*.39f+heat*.31f+.29f*u+.145f*wav(15*u+7*a)));
    c=mix(c,cl(0x9a341b),pow4(wav(31*u-.81f*a+.43f*f))*.44f);
    if(lower)c=mix(c,cl(0xeca641),.8f);
    c=mix(c,cl(0xfbe282),sm(.21f,.02f,w)*.91f);
    c=mix(c,cl(0x2b2a16),sm(.055f,.002f,w));
    c=mul(c,.73f+.37f*f+.081f*ran(i,j));
    V nn=unit(plus(plus(n,b.x,.154f*(i%3-1)),b.y,.18f*(j%3-1)));
    row[j]=vertex(p,nn,c,.27f,.076f);
   }
   if(i)mesh(strip[1-(i&1)],row,108);
   if(lower&&i>22&&i<143){
    V n;V p=strikeJaw(b,u,-1.56f,gap,false,&n),q=strikeJaw(b,u,-1.56f,gap,true,&n);
    V left=strikeJaw(b,u-.009f,-1.56f,gap,false,&n),right=strikeJaw(b,u-.009f,-1.56f,gap,true,&n);
    V mouth=mix(cl(0x310c21),cl(0x832737),sm(.61f,1,u));
    quad(screen(p,mouth),screen(q,mouth),screen(left,mouth),screen(right,mouth));
   }
  }
 }
 rep(i,38){
  float u=.042f+.021f*i;V n;
  V p=strikeJaw(b,u,.0f,gap,false,&n);
  link3(plus(p,b.y,-.008f),plus(plus(p,b.y,rr(i,38,.009f,.026f)),b.x,-.013f),.011f,.001f,cl(0x43844a),cl(0xffbe54),.18f,7);
 }
 V n;V pore=strikeJaw(b,.837f,.992f,gap,false,&n);
 orb(pore,.021f,cl(0x794719),.073f,10);orb(plus(pore,n,.012f),.014f,cl(0x382111),.037f,10);
 if(gap>.001f){
  V root=pos(b,-.129f,-.049f,0),tip=pos(b,.231f,-.018f-.031f*gap,.007f);
  tube(root,pos(b,.075f,-.064f,.011f),tip,.017f*gap,.024f*gap,cl(0x571a34),cl(0xc35552),.33f,12,9);
 }
 strikeEye(b,target,heat,t);
}
static void strikeArm(V a,V middle,V b,float start,float end,float heat,int key){
 Pt rows[2][39];
 V z=segment(a,middle).z;
 for(int i=0;i<=58;i++){
  float t=i/58.f;
  V p=bez(a,middle,b,t),ax=unit(sub(mix(middle,b,t),mix(a,middle,t)));
  V y=unit(cross(z,ax));z=cross(ax,y);
  float r=lerp(start,end,t)+.013f*sinf(t*PI);
  Pt *row=rows[i&1];
  for(int j=0;j<=38;j++){
   float w=TAU*j/38;
   V n=plus(mul(y,cosf(w)),z,sinf(w));
   V g=strikeGranule(w*3.4f,14*t);
   V c=stripePigment(.41f*t+.17f*key,w,heat,g.z);
   c=mix(c,cl(0x158557),.26f);
   V nn=unit(plus(n,ax,.64f*g.x));
   row[j]=vertex(plus(p,n,r+.0028f*g.z),nn,c,.21f,.053f);
  }
  if(i)mesh(rows[1-(i&1)],row,38);
 }
}
static void strikeLimbs(Hull h,float heat){
 for(int side=-1;side<=1;side+=2)for(int fore=0;fore<2;fore++){
  int d=fore?1:-1;
  V a=pos(h.frame,.283f*d,-.024f,.113f*side);
  V b=pos(h.frame,.112f*d,-.145f,.249f*side);
  float x=fore?.061f:-.784f;
  V q=v(x,strikeBranch(x)+.126f,side*.052f);
  V c=mix(cl(0x159775),cl(0xcca425),.91f*heat);
  strikeArm(a,plus(mix(a,b,.46f),Zaxis,side*.067f),b,.067f,.046f,heat,7);
  orb(b,.048f,c,.15f,13);
  strikeArm(b,plus(mix(b,q,.52f),Yaxis,.048f),q,.047f,.022f,heat,3);
  orb(q,.037f,c,.31f,11);
  rep(i,5){
   float shift=(i-2)*.022f;
   int s=(i<3?1:-1);
   V u=add(q,v(.022f+shift,-.015f,.142f*s)),p=add(q,v(.053f+shift*1.47f,-.172f-.016f*sran(i,42),.097f*s));
   tube(q,u,p,.016f,.006f,mul(c,.89f),cl(0xc49532),.21f,13,8);
   link2(p,add(p,v(.013f,-.022f,-s*.024f)),.006f,.00057f,cl(0x4c2e21));
  }
 }
}
static V freeFly(float t){
 float air=1-sm(.423f,.539f,t);
 return v(1.102f+.236f*sinf(18*t)*air,.337f+.283f*sinf(12*t+1.7f)*air+.179f*(1-t),.029f+.157f*cosf(17*t)*air);
}
static void strikeFly(V center,float t,float drag){
 Basis b=turn(at(center),.14f*sinf(t*51)+drag*1.26f,-.17f,.109f);
 ellipsoid(shift(b,.023f,0,0),.063f,.028f,.028f,cl(0x113743),.47f,9);
 orb(pos(b,-.032f,.006f,0),.032f,cl(0x141621),.17f,10);
 for(int s=-1;s<=1;s+=2){
  orb(pos(b,-.044f,.021f,.018f*s),.022f,cl(0x9a3029),.32f,10);
  rep(i,3){
   V a=pos(b,-.016f+.021f*i,-.017f,.017f*s);
   hair(a,add(a,v(.013f,-.019f,.023f*s)),add(a,v(-.016f+.016f*i,-.041f,.04f*s)),.003f,.001f,cl(0x172330),cl(0x061820),1,5);
  }
  float sweep=.64f+.86f*sin(t*127+s*.41f);
  V n=dir(b,v(.09f,.088f*cosf(sweep),s*.112f*sinf(sweep)));
  V base=pos(b,-.017f,.022f,.018f*s),tip=add(base,n);
  V mid=plus(mix(base,tip,.57f),Yaxis,.017f);
  blade(base,mid,tip,dir(b,v(.006f,.019f,-.019f*s)),cl(0x90aab4),cl(0xf9eee2),.11f,.11f,9);
 }
}
void strike_shot(void){
 float t=T;
 float lunge=sm(.45f,.54f,t)-sm(.609f,.82f,t);
 float heat=.039f+.663f*sm(.141f,.531f,t)+.26f*sm(.734f,.84f,t);
 float gap=sm(.413f,.491f,t)-sm(.675f,.738f,t);
 float whip=sm(.467f,.531f,t)-sm(.568f,.711f,t);
 initCamera(6.38f,.974f+.114f*sm(.09f,.71f,t)+.29f*sm(.685f,.987f,t),.147f,4.66f);
 lens.view=v(.04f*sinf(5*t)-.184f*sm(.67f,.979f,t),.039f+.033f*cosf(4*t),0);
 setLight(v(-.48f,.84f,.83f),v(.93f,.84f,.74f),v(.298f,.331f,.381f),v(.91f,.35f,-.38f),v(1.14f,.67f,.34f));
 sky(cl(0x151123),cl(0x633931),cl(0x37234b),v(.32f,.22f,.153f),.797f,.81f);
 bokeh(482,138,cl(0xff9c54),cl(0xc6434e),.261f,.29f,.23f,.37f);
 rep(i,15){
  V p=v(sran(i,4)*2.59f,sran(i,6)*2.14f,-1.61f);
  V tip=add(p,v(.97f+.079f*sinf(5*t+i),1.63f*sran(i,21),.1f));
  blade(p,plus(mix(p,tip,.5f),Yaxis,.31f),tip,v(.182f,.318f,.161f),cl(0x382732),cl(0x89533b),.33f,.3f,19);
 }
 veil(2,.061f,-1000);
 bokeh(731,117,cl(0xfbca7d),cl(0x864777),.096f,.29f,-.57f,.27f);
 rep(i,91){
  float x=-2.13f+.047f*i;
  V a=v(x,strikeBranch(x),0),d=v(x+.048f,strikeBranch(x+.048f),0);
  link3(a,d,.124f-.021f*x,.123f-.021f*x,cl(0x573128),cl(0x633629),.12f,19);
  rep(j,76){
   int k=i*577+j;
   float angle=rr(k,7,-.19f,2.64f),r=.12f-.021f*x;
   V root=add(mix(a,d,ran(k,1)),v(0,r*cosf(angle),r*sinf(angle)));
   V end=add(root,mul(v(.07f,cosf(angle),sinf(angle)),rr(k,12,.008f,.041f)));
   V c=mix(cl(0x462516),cl(0x9a9946),sm(.3f,.79f,noise(root.x*8,root.y*13)+.32f*sran(k,3)));
   thread(root,end,.0043f,.0008f,mul(c,.69f),c,.93f);
   if(j%12==0){
    V o=add(root,v(.002f,.011f,.003f));
    orb(o,rr(k,43,.006f,.017f),c,.061f,4);
   }
  }
 }
rep(j,7){
  float x=1.18f+.079f*j;
  V root=v(x,strikeBranch(x),-.12f);
  V tip=add(root,v(.64f+.068f*sinf(6*t+j),-.26f-.177f*j,-.27f));
  blade(root,add(root,v(.36f,.042f,-.138f)),tip,v(.022f,.109f,.06f),cl(0x30353a),cl(0x6b952b),-.29f,.33f,16);
 }
 Basis body=turn(at(v(-.459f+.062f*lunge,.016f+.023f*sinf(9*t)+.021f*lunge,.006f)),.162f+.063f*sm(.23f,.584f,t),-.056f,.072f);
 Hull h=hull(body,.54f,.311f,.184f);
 Basis head=turn(at(pos(body,.568f,.026f+.042f*lunge,0)),.063f+.164f*lunge+.047f*sin(8*t),-.104f,.046f);
 strikeTail(h,heat,.27f*sin(9*t)+.71f*sm(.61f,.86f,t));
 strikeBody(h,heat);
 strikeLimbs(h,heat);
 V target=freeFly(min(.531f,t));
 strikeSkull(head,gap,heat,target,t);
 V mouth=pos(head,.169f,-.031f-.017f*gap,.021f),tip=mix(mouth,target,whip);
 if(whip>.008f){
  V sag=add(mix(mouth,tip,.46f),v(.006f,-.136f*(1-whip)*whip,.015f));
  tube(mouth,sag,tip,.024f,.017f,cl(0xa0444e),cl(0xf78370),.47f,22,12);
  Basis club=along(tip,target.y>mouth.y?add(tip,sub(target,mouth)):add(tip,Xaxis),Yaxis);
  ellipsoid(club,.046f,.028f,.028f,cl(0xe57168),.47f,13);
 }
 if(t<.74f){
  V inside=pos(head,-.019f,-.047f,-.01f);
  V caught=mix(plus(tip,Zaxis,.018f),inside,sm(.676f,.733f,t));
  strikeFly(t<.531f?target:caught,t,1-sm(.557f,.529f,t));
 }
 pollen(641,126,cl(0xffd58d),.37f,.24f,.56f,.0028f);
 expose();
}
