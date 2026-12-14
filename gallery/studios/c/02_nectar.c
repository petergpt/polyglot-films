#include "field.h"
#include "lens.h"
#include "forms.h"

/* Hummingbird. A high-speed camera holds the wingbeat almost still.
 * The throat changes colour with the angle to a canopy opening. */
static V jewelPigment(Surface q,Hull h,float u,float f,bool head){
 float d=dot(q.n,h.frame.y),s=dot(q.n,h.frame.x),o=q.n.z;
 float k=sm(-.4f,.72f,q.n.y*.3f+o*.8f+.42f*u);
 float flash=pow4(sat(dot(q.n,unit(v(.09f,.18f,.98f)))));
 V green=mix(cl(0x064232),cl(0x26d6b1),sat(.28f+.29f*d+.28f*k+.33f*flash));
 green=mix(green,cl(0xabd04a),sat(.55f*d+.23f*k+.2f*(u-.5f)));
 V navy=mix(cl(0x131925),cl(0x055865),k);
 V body=mix(navy,green,sm(-.36f,.43f,d+.26f*s));
 float bib=head?sm(.08f,-.36f,d-.081f*f):sm(.07f,.47f,s-.40f*d)*sm(.1f,-.29f,d);
 float glint=sm(-.39f,.49f,o-.54f-.32f*q.n.x+.12f*f);
 V throat=mix(cl(0x490c39),cl(0xf51854),glint);
 throat=mix(throat,cl(0xff954c),sm(.58f,.98f,glint)*(.56f+.35f*f));
 throat=mix(throat,cl(0x923dd2),sm(.12f,.57f,-d-.23f*s)*.52f);
 if(!head){
  float belly=sm(-.17f,-.81f,d)*sm(.39f,-.25f,s+.09f*f);
  body=mix(body,mix(cl(0x658382),cl(0xe0e9c4),k),belly);
 }else{
  float ear=sm(.43f,.16f,len((s+.47f)*.66f,d+.038f));
  body=mix(body,cl(0x101626),ear*.71f);
  float mark=sm(.135f,.068f,len((s+.54f),d-.17f));
  body=mix(body,cl(0xe8ffe4),mark);
 }
 return mix(body,throat,bib);
}
static void jewelBody(Hull h,bool head,int seed){
 int n=56;
 Pt strips[2][113];
 for(int i=0;i<=n;i++){
  float a=PI*(i/(float)n-.5f);
  Pt *row=strips[i&1];
  for(int j=0;j<=112;j++){
   Surface q=pearl(h,a,TAU*j/112);
   V c=jewelPigment(q,h,.31f,.27f,head);
   row[j]=vertex(q.p,q.n,mul(c,.66f),.04f,.03f);
  }
  if(i)mesh(strips[1-(i&1)],row,112);
 }
 /* Small, overlapping feather vanes each have a shaded rim and a shaft. */
 int bands=head?42:48;
 for(int i=1;i<bands;i++){
  float a=PI*(i/(float)bands-.5f);
  int num=ceilf(cosf(a)*(head?85:93)+6);
  rep(j,num){
   int si=seed+331*i+j;
   float t=(j+.5f*(i&1)+.22f*sran(si,7))*TAU/num;
   Surface q=pearl(h,a+.019f*sran(si,3),t);
   if(q.n.z<-.26f)continue;
   float f=ran(si,1);
   V base=jewelPigment(q,h,ran(si,2),f,head);
   float hgt=head?.020f:.042f,wid=(head?.0082f:.0108f)*rr(si,4,.93f,1.32f);
   hgt*=rr(si,5,.75f,1.24f);
   V tail=plus(plus(q.p,q.t,-hgt),q.n,head?-.0002f:.0014f);
   V axis=plus(q.t,q.b,sran(si,10)*.21f);
   tail=plus(tail,q.b,.19f*hgt*sran(si,8));
   V top=plus(q.p,q.n,.002f),ridge=plus(mix(top,tail,.56f),q.n,.0051f);
   V L=plus(ridge,q.b,wid),R=plus(ridge,q.b,-wid);
   V mid=mix(ridge,tail,.74f);
   V dark=mul(shade(base,q.n,.02f,.03f),.56f+.16f*f);
   V bright=mul(shade(base,unit(plus(q.n,axis,-.148f)),.33f,.075f),.87f+.34f*f);
   Pt A=screen(top,dark),D=screen(tail,bright),B=screen(L,mul(bright,.73f)),C=screen(R,mul(bright,.87f));
   Pt E=screen(plus(mid,q.b,wid*.77f),bright),F=screen(plus(mid,q.b,-wid*.77f),mul(bright,.89f));
   tri(A,B,C);quad(B,C,E,F);tri(E,F,D);
   V flair=plus(plus(tail,q.b,.003f*sran(si,6)),q.n,.001f);
   thread(ridge,flair,.00071f,.00023f,bright,tint(bright,.11f),.78f);
   rep(k,3){
    V tuft=plus(plus(ridge,q.b,wid*.44f*(k-1)),q.n,.0014f);
    V end=plus(plus(flair,q.b,.29f*wid*(k-1)),axis,-.009f*ran(k+37,si));
    hair(tuft,plus(mix(tuft,end,.57f),q.n,.0023f),end,.00073f,.00019f,bright,mul(bright,1.05f),.76f,2);
   }
  }
 }
}
static void nectarWing(V shoulder,float flap,float beat,int s){
 float near=s>0?1:.65f;
 float phase=flap+(.056f*s);
 float c=cosf(phase),p=sinf(phase);
 V main=unit(v(-.83f+.23f*p+.202f*s, .30f+.88f*c+.14f*s, s*(.47f+.42f*p)));
 V span=unit(v(-main.y*.74f,main.x,.15f*s+.13f*c));
 span=unit(plus(span,main,-dot(span,main)));
 V face=unit(cross(main,span)); if(face.z<0)face=mul(face,-1);
 V wrist=plus(plus(shoulder,main,.28f),span,-.087f);
 V elbow=plus(plus(shoulder,main,.14f),span,.026f);
 V edge=plus(wrist,main,.66f);
 tube(shoulder,elbow,wrist,.038f,.022f,cl(0x176346),cl(0x28515a),.13f,10,8);
 for(int i=15;i>=0;i--){
  float u=i/15.f;
  V root=mix(wrist,shoulder,powf(u,1.91f));
  V tip=plus(plus(shoulder,main,.927f-.707f*powf(u,1.76f)),span,-.115f+.365f*powf(u,.87f)-.018f*pow4(1-u));
  tip=plus(tip,face,-.081f*u+.12f*p*(1-u));
  V center=plus(mix(root,tip,.42f),span,.043f-.091f*u);
  center=plus(center,face,.025f*(1-u));
  V ca=mix(cl(0x0b2030),cl(0x43907c),u*.74f);
  V cb=mix(cl(0x203449),cl(0xb8b4a0),.53f-.19f*p);
  if(s<0){ca=mul(ca,.61f);cb=mul(cb,.72f);}
  vane(root,center,tip,span,face,.038f+.025f*u,.06f,ca,cb,.009f,cl(0x967e6c),61,near);
 }
 for(int i=9;i>=0;i--){
  float u=i/9.f;
  V p0=plus(mix(wrist,shoulder,u),face,.009f);
  V fin=plus(plus(p0,main,.165f-.05f*u),span,.117f+.053f*u);
  V mid=plus(mix(p0,fin,.53f),face,.018f);
  V c=mix(cl(0x316555),cl(0x1fe2ad),.26f*beat+.34f*ran(i,75));
  vane(p0,mid,fin,span,face,.039f,.081f,cl(0x0f4f45),c,.025f,c,14,near);
 }
 rep(i,360){
  float u=ran(i,451),h=ran(i,452);
  V mid=mix(wrist,shoulder,u);
  V origin=plus(plus(mid,span,.082f*h-.017f),face,.024f*(1-.52f*h));
  V tip=plus(plus(origin,span,.049f+.021f*h),main,.053f-.068f*u);
  V base=mix(cl(0x075242),cl(0x11bca1),ran(i,88)*(.8f-.6f*h));
  hair(origin,plus(mix(origin,tip,.5f),face,.007f),tip,.0041f,.0008f,mul(base,near*.81f),mul(base,near*.49f),.58f,3);
 }
}
static void nectarBird(V center,float flap,float slope,V target,float angle){
 Basis b=turn(at(center),slope,angle,.08f);
 float fan=.11f+.19f*wav(T*17);
 V rump=pos(b,-.28f,.016f,0);
 for(int i=-5;i<=5;i++){
  float u=i*.2f;
  V root=pos(b,-.21f,.014f,u*.044f);
  V tip=pos(b,-.829f+.099f*sq(u)-.008f*cosf(i),.075f+.38f*u*fan,-u*(.106f+.25f*fan));
  V mid=plus(mix(root,tip,.49f),b.y,.014f);
  V face=unit(plus(b.z,b.y,.56f));
  V span=unit(sub(b.y,b.z));
  vane(root,mid,tip,span,face,.038f,.03f,cl(0x1c3141),i%2?cl(0x1c6668):cl(0x234059),i<-2||i>2?.14f:.01f,cl(0xf8e8ce),24,1);
 }
 V headpos=pos(b,.32f,.036f,0);
 V aim=unit(sub(target,headpos));
 float turnAngle=atan2f(aim.y,aim.x);
 Basis hb=turn(at(headpos),turnAngle,angle*.38f,.045f);
 V end=pos(hb,.796f,-.019f,0);
 V base=pos(hb,.113f,-.026f,0);
 V upper=pos(hb,.48f,-.008f,0);
 V lower=pos(hb,.48f,-.023f,0);
 for(int s=-1;s<=1;s+=2){
  V root=pos(b,-.15f,-.128f,s*.074f),joint=pos(b,-.225f,-.165f,s*.11f);
  link2(root,joint,.016f,.012f,cl(0x3a2627));
  rep(j,3){
   V end=pos(b,-.31f,-.13f+.018f*j,s*(.113f+.007f*j));
   tube(joint,pos(b,-.274f,-.197f,s*.12f),end,.006f,.00085f,cl(0x4b3f40),cl(0x100f1b),.11f,7,5);
  }
 }
 nectarWing(pos(b,.131f,.070f,-.129f),flap,.4f,-1);
 jewelBody(hull(b,.385f,.203f,.186f),false,121);
 jewelBody(hull(hb,.189f,.177f,.179f),true,423);
 tube(base,upper,end,.033f,.00125f,cl(0x140f18),cl(0x24242e),.55f,18,14);
 tube(plus(base,hb.y,-.024f),lower,plus(end,hb.y,-.003f),.022f,.00051f,cl(0x47303a),cl(0x1c1720),.22f,15,12);
 V eye=pos(hb,.064f,.032f,.168f);
 orb(eye,.049f,cl(0xe2d999),.026f,20);
 corneal(plus(eye,hb.z,.009f),.047f,cl(0x181316),cl(0x96492b),.18f,0,.87f,1);
 nectarWing(pos(b,.128f,.074f,.136f),flap,.5f+.5f*sinf(flap),1);
}
/* Trumpet petals are individually folded and veined. */
static void nectarFlower(V center,float tilt,float scale,int seed){
 Basis m=turn(at(center),tilt,.37f,.1f);
 m=scale3(m,scale,scale,scale);
 V stem=pos(m,.49f,0,0);
 tube(pos(m,.31f,0,0),pos(m,.72f,-.07f,-.12f),pos(m,1.09f,-.9f,-.2f),.031f*scale,.056f*scale,cl(0xb34827),cl(0x26481d),.19f,18,12);
 rep(j,7){
  float ang=TAU*j/7-.73f;
  V out=plus(mul(m.y,cosf(ang)),m.z,sinf(ang));
  V right=plus(mul(m.z,cosf(ang)),m.y,-sinf(ang));
  blade(stem,plus(pos(m,.39f,0,0),out,.072f),plus(pos(m,.27f,0,0),out,.113f),mul(right,.049f),cl(0x345e18),cl(0xfca71f),.36f,.22f,20);
 }
 rep(j,6){
  float a=TAU*j/6+.108f*sran(j,67)+.11f*seed;
  V axis=plus(mul(m.y,cosf(a)),m.z,sinf(a)),w=plus(mul(m.z,cosf(a)),m.y,-sinf(a));
  float length=rr(seed,j,.89f,1.08f);
  Pt strip[2][51];
  for(int i=0;i<=40;i++){
   float t=i/40.f;
   Pt *row=strip[i&1];
   float extension=pow4(t),u=sm(.48f,1.f,t);
   V core=pos(m,.445f-.622f*t+.131f*extension,0,0);
   float r=length*(.030f+.057f*t+.199f*extension+.096f*u);
   core=plus(core,axis,r);
   for(int k=0;k<=50;k++){
    float e=k/25.f-1;
    float wave=.011f*sinf(8*e+j+.8f)*pow4(t);
    float half=r*(.75f+.04f*cosf(6*t))*sqrtf(max(0,1-pow8(t)));
    V p=plus(core,w,e*half);
    p=plus(p,axis,-.21f*e*e*r+wave-.019f*e*t);
    p=plus(p,m.x,.052f*e*e*u+.041f*u*sinf(e*4+j)+wave);
    V nn=unit(plus(plus(mul(axis,1-.83f*u),m.x,-u*.87f),w,.39f*e+.16f*u*cosf(e*4+j)));
    float vein=pow4(wav(36*e+1.12f*sinf(3*t+6*e)+.47f*j));
    float jac=ran(k,j);
    V c=mix(cl(0x950728),cl(0xff252e),sm(.12f,.91f,t));
    c=mix(c,cl(0xffad49),sm(.26f,.983f,t)*(.23f+.37f*vein+.26f*jac));
    c=mix(c,cl(0xffc971),sm(.73f,.99f,t)*.49f+sm(.92f,.998f,fabsf(e))*.31f);
    float inner=sat(dot(nn,Zaxis)*-.95f);
    if(nn.z<0)nn=mul(nn,-1);
    c=mul(c,(.98f-.33f*inner)*(.9f+.1f*jac));
    row[k]=vertex(p,nn,c,.13f,.60f);
   }
   if(i)mesh(strip[1-(i&1)],row,50);
  }
 }
 rep(i,13){
  V p=pos(m,.22f,.009f,0),tip=pos(m,rr(seed,i+90,-.201f,-.088f),rr(i,3,.022f,.082f)*((i&1)?1:-1),sran(i,6)*.058f);
  V mid=pos(m,-.051f,.012f,sran(i,9)*.038f);
  tube(p,mid,tip,.0031f*scale,.002f*scale,cl(0xf78918),cl(0xffffa1),.16f,8,6);
  ellipsoid(at(tip),.016f*scale,.008f*scale,.009f*scale,cl(0xffc728),.14f,6);
 }
}
void nectar_shot(void){
 float t=T;
 float wind=.043f*sinf(8*t);
 initCamera(6.1f,.968f+.079f*sm(0,.7f,t),.12f,5.8f);
 lens.view=v(.04f*sinf(t*4),.021f*sinf(8*t),0);
 lens.vignette=.22f;
 setLight(v(-.54f,.81f,.76f),v(.96f,.91f,.78f),v(.25f,.293f,.38f),v(.85f,.47f,-.41f),v(1.22f,1.14f,.74f));
 sky(cl(0x061f24),cl(0x143f3e),cl(0x39542a),v(.47f,.53f,.25f),-.61f+.17f*t,1.27f);
 bokeh(2105,95,cl(0x568543),cl(0x42a58b),.29f,.215f,-.52f,.26f);
 bokeh(2878,48,cl(0xffeba4),cl(0xf8ffc1),.141f,.27f,.39f,.38f);
 bokeh(381,74,cl(0xe2f2af),cl(0xd3ffe8),.023f,.31f,.8f,.46f);
 rep(i,17){
  float x=rr(i,4,1.37f,2.65f),y=sran(i,87)*1.6f;
  V p=v(x,y,-2.75f-.14f*i);
  blade(p,add(p,v(-.35f,.26f,.21f)),add(p,v(-.74f+wind,.39f+.55f*sran(i,6),.38f)),v(-.142f,-.261f,.086f),cl(0x0c392a),cl(0x7fa530),.29f,.31f,18);
 }
 veil(2,.038f,-1000);
 V flower=v(.855f+wind*.56f,.142f+wind,.028f+.014f*cosf(4*t));
 V petal=add(flower,v(.65f,.74f,-1.62f));
 nectarFlower(petal,.61f+wind,1.18f,11);
 veil(2,.017f,-1000);
 nectarFlower(add(flower,v(.67f,-.78f,-.36f)),.27f+wind,.93f,3);
 V root=add(flower,v(.75f,-.29f,-.118f));
 blade(root,add(root,v(-.34f,.16f,.03f)),add(root,v(-.71f,-.28f+wind*1.4f,-.067f)),v(.06f,.222f,.113f),cl(0x114425),cl(0x91b637),-.38f,.53f,30);
 nectarFlower(flower,-.11f+wind,1,19);
 float f=sm(.057f,.302f,t)-sm(.539f,.65f,t)+.94f*(sm(.674f,.78f,t)-sm(.823f,.994f,t));
 float flap=TAU*(9.26f*t+.076f*sinf(TAU*t))+.28f;
 V c=v(-.618f+.534f*f+.037f*sinf(t*18),-.129f+.095f*(1-f)*cosf(9*t+.3f)+.041f*sinf(t*21)+.009f*sinf(flap),.026f+.037f*cosf(8*t));
 float slope=.76f-.16f*f+.064f*cosf(13*t);
 V dest=add(flower,v(.06f,(1-f)*(.09f+.21f*sm(.823f,1,t)),0));
 nectarBird(c,flap,slope,dest,.053f*sinf(8*t));
 rep(take,2){
  float release=t-(take?.839f:.551f);
  if(release>0){
   rep(i,92){
    float q=release*rr(i,2,4,9);
    float x=-.168f-q*rr(i,5,.04f,.38f),y=sran(i,180)*(.037f+.179f*q)-.060f*q*q;
    V p=add(flower,v(x,y,sran(i,187)*.062f+.064f*q));
    disk(p,rr(i,72,.0006f,.0031f),.00065f,cl(0xffde47),sm(1.77f,.25f,q)*sm(0,.12f,q),true,false);
   }
  }
 }
 pollen(7194,165,cl(0xffe7a6),-.34f,-.09f,.93f,.0036f);
 expose();
}
