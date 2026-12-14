#include "field.h"
#include "lens.h"
#include "forms.h"

/* Four connected cubic spans. Parallel transport carries each diagonal 
 * row of scales around the bend behind the neck. */
typedef struct {V p,t,n,s;float r,u;} Vertebra;
static Vertebra spine[389];
static V desertPoint(float x,float y,float z){return rx(v(x,y,z),.193f);}
static void basin(float t){
 sky(cl(0x5c3320),cl(0x71373b),cl(0x341d26),cl(0xffc675),-.82f,.66f);
 soft(-.96f+.07f*t,.685f,.17f,.005f,cl(0xfff3cb),1.32f,true);
 for(int k=0;k<3;k++){
  rep(i,W){
   float x=(i+.5f-W*.5f)*px+.061f*t;
   float u=noise(1.9f*x+8.21f*k,.24f);
   float h=.26f-.238f*k+.266f*sm(.38f,.52f,u)+.161f*u+.061f*noise(x*21+6*k,3.4f);
   V c=mix(cl(0xc46a3b),cl(0x431c24),k*.446f+.13f*noise(x*24,34*k));
   for(int j=max(0,(1-h)*H*.5f);j<H;j++)film[j*W+i].col=c;
  }
 }
 rep(i,48){
  int n=i+15;
  float x=rr(n,6,-3.4f,3.4f),z=rr(n,5,-3.21f,-1.06f);
  V o=v(x,-.59f,z);
  float h=rr(n,38,.211f,1.16f)*sm(.64f,1.86f,fabsf(x));
  V c=mix(cl(0x301821),cl(0x905832),ran(n,5));
  rep(j,9){
   float a=rr(i,j,-.96f,.96f)+.064f*sinf(t*9+i);
   float r=h*rr(i,j+10,.44f,1.05f);
   V q=add(o,v(sin(a)*r,cos(a)*r,-.31f*r));
   blade(o,plus(mix(o,q,.59f),Yaxis,.15f*r),q,Xaxis,c,cl(0xb2793f),.07f,.022f,7);
  }
 }
 veil(3,.021f,-1000);
 rep(j,H){
  float y=1-(j+.5f)*px;
  if(y>-.143f)continue;
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float dx=x/lens.zoom+lens.view.x,dy=y/lens.zoom+lens.view.y;
   float f=fbm(8*dx+.215f*t,dy*29);
   float n=noise((dx+.011f*f)*53,dy*166);
   float sand=ran(i,j);
   V c=mix(cl(0x973c1d),cl(0xffc07a),sat(.1f+.38f*f+.28f*n+.23f*sand));
   c=mul(c,.91f+.171f*sinf(24*dy+.7f*sinf(dx*3)+.36f*f));
   float shadow=bell((dx+.251f)/1.19f)*bell((dy+.581f)/.207f);
   c=mix(c,cl(0x40151a),.89f*shadow);
   film[j*W+i].col=mix(film[j*W+i].col,c,sm(-.146f,-.483f,y+.05f*f));
  }
 }
 rep(i,1926){
  float x=rr(i,8,-2.452f,2.452f),z=rr(i,1,-1.57f,1.712f);
  float r=rr(i,7,.002f,.004f)+.031f*pow8(ran(i,9));
  V p=desertPoint(x,-.555f-.051f*sinf(x*7+z*2),z);
  V c=mix(cl(0x7d3924),cl(0xeaa461),ran(i,42));
  if(fabsf(x+.2f)<1.05f&&z<.59f)c=mul(c,.41f);
  disk(add(p,v(.39f*r,-.447f*r,-.32f*r)),.53f*r,.52f*r,cl(0x502021),.72f,false,false);
  ellipsoid(turn(at(p),.42f*sran(i,4),.3f,0),r,r*.573f,r*.841f,c,.185f,4);
 }
}
static void tile(V p,V n,V u,V h,float a,float b,float relief,V c){
 V e=mul(u,a),w=mul(h,b);
 V col=shade(c,n,.135f,.013f);
 V tip=plus(p,n,relief*.61f),crest=plus(p,n,relief);
 Pt l=screen(sub(p,w),mul(col,.61f)),r=screen(add(p,w),mul(col,.71f));
 Pt f=screen(add(tip,e),mul(col,.72f)),d=screen(sub(p,e),mul(col,.81f));
 Pt k=vertex(plus(crest,u,a*.32f),unit(plus(n,h,-.21f)),tint(c,.066f),.21f,0);
 tri(d,l,k);tri(l,f,k);tri(k,r,f);tri(r,k,d);
}
static void coils(Basis head,float t,float rise){
 V x=desertPoint(-1.013f,-.33f,.074f);
 V a=desertPoint(.782f,-.382f,-.131f);
 V b=desertPoint(-.781f,-.346f,.233f);
 V c=desertPoint(-.378f,-.154f-.098f*(1-rise),-.301f);
 V approach=plus(head.o,head.z,-.106f);
 V tangentC=unit(v(.93f,.081f+.848f*rise,.246f));
 V pts[13]={x,desertPoint(-1.252f,-.374f,-1.071f),desertPoint(.731f,-.421f,-1.173f),a,
    desertPoint(.711f,-.368f,.811f),desertPoint(-.372f,-.351f,.613f),b,
    desertPoint(-1.069f,-.324f,-.078f),plus(c,tangentC,-.23f),c,
    plus(c,tangentC,.44f),plus(approach,head.z,-.421f),approach};
 V last=v(0,1,0);
 float total=0;
 for(int i=0;i<=384;i++){
  int m=min(3,i/96)*3;
  float g=i/96.f-(m/3);
  V p=cubic(pts[m],pts[m+1],pts[m+2],pts[m+3],g);
  V tangent=unit(sub(bez(pts[m+1],pts[m+2],pts[m+3],g),bez(pts[m],pts[m+1],pts[m+2],g)));
  if(i)total+=norm(sub(p,spine[i-1].p));
  V side=unit(cross(last,tangent));
  last=cross(tangent,side);
  float r=.082f+.093f*sm(0,107,i)-.061f*sm(237,360,i);
  r*=1+.027f*sinf(7*t-.031f*i);
  spine[i]=(Vertebra){p,tangent,last,side,r,total};
 }
 /* Project a soft contact footprint onto each grounded segment. */
 for(int i=0;i<284;i+=3){
  V p=spine[i].p;
  float r=spine[i].r;
  p.y-=.803f*r;
  p.z-=.048f;
  disk(p,.34f*r,.755f*r,cl(0x2b1417),.327f,false,false);
 }
 Pt strip[2][37];
 for(int i=0;i<=384;i++){
  Vertebra v0=spine[i];
  Pt *row=strip[i&1];
  for(int j=0;j<=36;j++){
   float a=j*TAU/36;
   V n=add(mul(v0.n,cosf(a)),mul(v0.s,sinf(a)));
   row[j]=vertex(plus(v0.p,n,v0.r*.988f),n,cl(0x653225),.01f,.01f);
  }
  if(i)mesh(strip[1-(i&1)],row,36);
 }
 rep(i,384){
  Vertebra bone=spine[i];
  float du=norm(sub(spine[i+1].p,bone.p));
  rep(j,30){
   float a=TAU*j/30;
   V n=add(mul(bone.n,cosf(a)),mul(bone.s,sinf(a)));
   if(n.z<-.47f)continue;
   V k=cross(bone.t,n);
   float scale=bone.r;
   V p=plus(plus(bone.p,n,scale),bone.t,du*.5f*(j%2));
   float diamond=fabsf(fract(i*.039f+.34f)-.5f)+fabsf(sinf(a*.5f))*.713f;
   float noise0=sran(i,j)*.061f;
   float pattern=sm(.368f,.267f,diamond+noise0);
   float edge=sm(.083f,.038f,fabsf(diamond-.399f)+noise0);
   V tint0=mix(cl(0xd99c51),cl(0x5d2b1c),pattern);
   tint0=mix(tint0,cl(0xffde95),edge);
   tint0=mix(tint0,cl(0xfad695),sm(-.53f,-.847f,cosf(a)));
   if(i<39)tint0=mix(cl(0x552a26),cl(0xeab062),sm(.28f,.69f,wav(i*.64f)));
   tint0=mul(tint0,(.816f+.29f*ran(j,i))*(.75f+.25f*sm(-.51f,-.164f,p.y)));
   tile(p,n,bone.t,k,du*1.16f,.212f*scale,.044f*scale,tint0);
  }
 }
 V anchor=spine[0].p;
 float shake=(sm(.259f,.457f,t)-sm(.766f,.944f,t))*.153f;
 V end=add(anchor,v(-.153f+shake*sinf(TAU*44*t),.487f+.075f*rise,.092f+shake*cosf(TAU*44*t)));
 V mid=add(anchor,v(-.281f,.174f,.285f));
 tube(anchor,mid,end,.079f,.011f,cl(0x683324),cl(0xfde1a0),.24f,26,13);
 rep(i,10){
  float u=i/10.f+.10f;
  V p=bez(anchor,mid,end,u);
  float r=.073f*(1.15f-.53f*u);
  ellipsoid(turn(at(p),-.46f*u,.17f,.23f),r,r*.882f,r*.963f,mix(cl(0xa77449),cl(0xffdda4),u),.32f,12);
 }
}
static float jawWidth(float u){return .212f*(.568f+.42f*bell((u-.299f)/.286f))*sqrtf(sm(1.f,.856f,u));}
static void diamondHead(Basis b,float t){
 Pt strip[2][143];
 for(int i=0;i<=115;i++){
  float u=i/115.f,z=-.163f+.526f*u;
  float r=jawWidth(u),h=.138f*(1-.27f*u)*sqrtf(sm(1.f,.861f,u));
  Pt *row=strip[i&1];
  for(int j=0;j<=142;j++){
   float a=TAU*j/142,c=cosf(a),s=sinf(a);
   float y=h*c*(c>0?1:.771f)-.016f*u-.037f*sm(.83f,1.f,u);
   V p=pos(b,s*r,y,z);
   V n=unit(dir(b,v(.697f*s,c,.637f*sm(.246f,.653f,u)+.84f*sm(.84f,1.f,u))));
   float stripe=bell((c-.27f-.607f*(u-.556f))/.201f)*sm(.789f,.543f,u);
   V col=mix(cl(0xe2ab66),cl(0x431c18),stripe);
   col=mix(col,cl(0xffde99),sm(-.016f,-.317f,c));
   if(c>.573f)col=mix(col,cl(0x8c442a),.581f*noise(6*u,7*s));
   float lip=y+.057f+.003f*sinf(6*u);
   col=mix(col,cl(0x36151b),sm(.008f,.002f,fabsf(lip))*sm(.195f,.647f,u));
   float m=fract(i*.161f+.273f*sinf(a*18.f));
   float f=.91f+.127f*ran(i,j)+.066f*sinf(TAU*m)-.163f*sm(.822f,1.f,m);
   row[j]=vertex(plus(p,n,.002f*f),n,mul(col,f),.18f,.013f);
  }
  if(i)mesh(strip[1-(i&1)],row,142);
 }
 for(int s=-1;s<=1;s+=2){
  V p=pos(b,.148f*s,.04f,.123f);
  V right=unit(dir(b,v(.451f,0,-s*.921f)));
  V n=unit(dir(b,v(s*.921f,.101f,.451f)));
  Basis eye=axes(p,right,b.y,n);
  orb(p,.0542f,cl(0x381809),.095f,22);
  ellipsoid(shift(eye,0,0,.019f),.051f,.050f,.046f,cl(0xffb844),.28f,25);
  ellipsoid(shift(eye,0,0,.057f),.009f,.037f,.012f,cl(0x170e0b),.232f,16);
  shine(pos(eye,-.016f,.017f,.068f),.021f,cl(0xfffbeb),1.81f);
  tube(pos(eye,-.061f,.017f,0),pos(eye,.012f,.078f,.03f),pos(eye,.066f,.019f,.01f),.023f,.012f,cl(0xbc6939),cl(0xeac070),.133f,12,11);
  V nose=pos(b,s*.104f,.017f,.276f);
  ellipsoid(axes(nose,right,b.y,n),.021f,.013f,.023f,cl(0x3d1410),.12f,12);
 }
 float e=sm(.127f,.202f,t)-sm(.251f,.302f,t)+sm(.523f,.622f,t)-sm(.781f,.849f,t);
 if(e>.004f){
  V root=pos(b,0,-.049f,.343f),tip=pos(b,.081f*e,-.074f-.063f*e*sinf(t*73),.339f+.324f*e);
  V c=cl(0x710729),d=cl(0xf44354);
  tube(root,pos(b,0,-.061f+.057f*e*sinf(t*73),.337f+.173f*e),tip,.013f,.008f,c,d,.28f,28,11);
  for(int s=-1;s<=1;s+=2){
   V a=plus(tip,b.z,.061f*e);
   V f=add(tip,dir(b,v(s*.064f*e,-.053f*e*sinf(73*t+.83f),.148f*e)));
   tube(tip,a,f,.0081f,.0008f,d,c,.278f,13,7);
  }
 }
}
void dune_shot(void){
 float t=T,rise=sm(.029f,.516f,t)-.74f*sm(.767f,1.082f,t);
 float a=sin(7*t);
 initCamera(5.29f,1.007f+.127f*rise,.341f,3.7f);
 lens.view=v(-.036f+.071f*t,-.141f+.146f*rise,0);
 setLight(v(-.411f,.797f,.621f),v(1.22f,.917f,.653f),v(.41f,.306f,.316f),v(.74f,.583f,-.42f),v(1.16f,.58f,.209f));
 basin(t);
 Basis b=turn(at(v(.329f+.128f*a+.178f*rise,.004f+.398f*rise+.047f*cosf(13*t),.311f+.187f*rise)),.034f*a,.96f-.447f*rise+.181f*sinf(9*t),-.029f+.137f*rise);
 coils(b,t,rise);
 diamondHead(b,t);
 rep(i,86){
  float x=-2.33f+4.66f*fract(ran(i,79)+t*rr(i,58,.46f,.71f));
  float y=-.72f+.414f*ran(i,24)+.017f*sinf(i+8*t);
  V p=v(x,y,.91f+ran(i,49)*.29f);
  thread(p,add(p,v(.017f,.002f,0)),.0013f,.0004f,cl(0xffc577),cl(0xf5853c),.33f);
 }
 pollen(821,314,cl(0xffc56a),.892f,.064f,.616f,.0033f);
 expose();
}
