#include "field.h"
#include "lens.h"
#include "forms.h"

/* Four folded membranes and trailing ribbons of a moon moth. */
static V seleneWing(float s,float t,bool hind){
 V upper=hind?cubic(v(.049f,.129f,0),v(.264f,.111f,0),v(.531f,.146f,0),v(.767f,-.067f,0),s)
             :cubic(v(.036f,.281f,0),v(.349f,.448f,0),v(.946f,.643f,0),v(1.174f,.492f,0),s);
 V lower=hind?cubic(v(.04f,-.061f,0),v(.11f,-.417f,0),v(.225f,-.535f,0),v(.433f,-.499f,0),s)
             :cubic(v(.061f,.048f,0),v(.255f,-.106f,0),v(.497f,-.248f,0),v(.794f,-.143f,0),s);
 V p=mix(upper,lower,t);
 float g=sinf(PI*t);
 float scallop=(.016f+.013f*cosf(15*PI*t+.56f))*pow8(s);
 p.x+=g*(hind?.136f:.091f)*s*s-scallop;
 p.y-=g*(hind?.061f:.092f)*s*s-.57f*scallop;
 p.z=.053f*sinf(PI*s)+.049f*sinf(PI*t)*s+.0135f*s*s*cosf(15*PI*t+.57f);
 if(hind)p.z-=.095f;
 return p;
}
static inline V seleneColor(V p,float u,float w,bool hind,float f,float micro){
 float x=p.x,y=p.y;
 float vein=cosf(PI*(15*w-.81f*sinf(u*4.6f)*(.37f+w)+.21f*sinf(w*14+u*5)));
 float edge=sm(.891f,1.008f,u-.021f*vein);
 float cord=sm(.964f,.997f,vein);
 float bot=sm(.98f,1.f,w);
 float broad=sm(.029f,.001f,fabsf(u-.735f+.203f*sq(w-.39f)-.024f*sinf(16*w)));
 float glow=sm(.04f,.85f,x+.11f*sin(y*13)+.13f*micro);
 V c=mix(cl(0xe1e18d),cl(0x4dba8a),sat(.91f*glow+.16f*w));
 c=mix(c,cl(0x86f2ca),sm(.45f,.96f,w)*.72f);
 c=mix(c,cl(0x376b56),.72f*cord);
 c=mix(c,cl(0x2d5448),.37f*broad);
 c=mix(c,cl(0xecf9b5),.37f*edge);
 c=mix(c,cl(0xffda91),sm(.982f,1.f,u)*.91f);
 c=mix(c,cl(0xa97c61),bot*.79f);
 float x0=hind?.406f:.559f,y0=hind?-.243f:.262f;
 float dx=x-x0,dy=y-y0;
 float r=len((dx+.34f*dy)*1.183f,dy);
 float angle=atan2f(dy,dx);
 float rr=hind?.092f:.081f;
 float line=bell((dx+.142f*dy)/.009f)*sm(.048f,.089f,dy);
 if(!hind)c=mix(c,cl(0x642c46),line*.86f);
 if(!hind)c=mix(c,cl(0x6e2543),sm(.089f,.047f,w+.017f*cosf(16*u)));
 float far=sm(.78f,.95f,u);
 float speck=sm(.85f,.982f,f*.68f+micro*.42f);
 c=mix(c,cl(0x89445d),.58f*speck*far);
 c=mul(c,1-.31f*sm(.22f,.03f,u)-.121f*far);
 if(!hind)c=mix(c,cl(0xf1a776),sm(.039f,.005f,w));
 if(r<rr+.012f){
  float q=r/rr;
  V mark=mix(cl(0x491f41),cl(0x214553),sm(-.42f,.63f,-sinf(angle)));
  mark=mix(mark,cl(0xffaf52),sm(.83f,.79f,q));
  mark=mix(mark,cl(0xffe88e),sm(.76f,.71f,q));
  mark=mix(mark,cl(0x232336),sm(.61f,.54f,q));
  mark=mix(mark,cl(0x81c2ac),sm(.42f,.39f,q));
  mark=mix(mark,cl(0xfffaf0),sm(.39f,.13f,q));
  mark=plus(mark,cl(0xffe198),sm(.11f,.031f,fabsf(q-.54f))*sat(cosf(angle)+.1f));
  c=mix(c,mark,sm(1.06f,.97f,q));
 }
 return mul(c,.784f+.189f*f+.218f*micro);
}
static inline V selenePose(Basis b,V p,int side,float fold,bool hind,float t){
 float lag=fold-(.121f+.043f*sinf(t*14+1.7f))*(hind?1:0);
 float curl=.048f*sinf(t*8+p.y*3)*sq(p.x);
 float x=.056f+(p.x-.056f)*cosf(lag);
 float z=p.z+(p.x-.056f)*sinf(lag)+curl;
 return pos(b,side*x,p.y,z);
}
static void seleneMembrane(Basis b,int side,bool hind,float fold,float t){
 int count=257,cols=238;
 Pt strip[2][239];
 V n=unit(dir(b,v(-side*sinf(fold),.245f,cosf(fold))));
 for(int i=0;i<=count;i++){
  float u=i/(float)count;
  Pt *row=strip[i&1];
  for(int j=0;j<=cols;j++){
   float w=j/(float)cols;
   V p=seleneWing(u,w,hind);
   float f=rand2(i,j),micro=noise(129*p.x,146*p.y);
   V c=seleneColor(p,u,w,hind,f,micro);
   V q=selenePose(b,p,side,fold,hind,t);
   V normal=unit(plus(plus(n,b.x,side*(u-.4f)*.157f),b.y,.073f*sinf(15*PI*w)*u));
   V rad=shade(c,normal,.038f,.61f);
   rad=plus(rad,c,.061f+(hind?.062f:.107f)*sm(.11f,.61f,p.x));
   if(hind)rad=mul(rad,.51f+.49f*sm(-.037f,-.273f,p.y));
   row[j]=screen(q,rad);
  }
  if(i)mesh(strip[1-(i&1)],row,cols);
 }
 /* Fringes are attached to the flexed leading and trailing edges. */
 rep(i,1179){
  float f=i/1179.f;
  V p=seleneWing(.998f,f,hind),q=seleneWing(.982f,f,hind);
  V a=selenePose(b,p,side,fold,hind,t),d=selenePose(b,q,side,fold,hind,t);
  V end=plus(a,unit(sub(a,d)),rr(i,63,.004f,.018f));
  thread(a,end,.00116f,.00013f,cl(0xe9d599),cl(0xcae9a9),.71f);
 }
 rep(i,834){
  float f=i/834.f;
  V p=seleneWing(f,.998f,hind),a=selenePose(b,p,side,fold,hind,t);
  V q=plus(plus(a,b.y,-rr(i,24,.006f,.014f)),b.z,.001f);
  thread(a,q,.00097f,.00019f,cl(0xe5bc83),cl(0xffdb96),.86f);
 }
}
static void seleneTail(Basis b,int side,float fold,float t){
 Pt strip[2][37];
 V a=v(.246f,-.411f,-.107f),d=v(.361f+.068f*sinf(t*8+side),-.874f+.031f*cosf(t*5),-.151f);
 V x=v(.189f,-.558f,-.044f),y=v(.555f+.047f*sinf(t*9),-.759f,-.082f);
 for(int i=0;i<=55;i++){
  float u=i/55.f;
  V center=cubic(a,x,y,d,u);
  V tangent=unit(sub(bez(x,y,d,u),bez(a,x,y,u)));
  V left=cross(Zaxis,tangent);
  float width=.016f+.081f*pow4(1-u)+.036f*bell((u-.91f)/.122f);
  width*=sm(1.031f,.94f,u);
  Pt *row=strip[i&1];
  for(int j=0;j<=36;j++){
   float w=j/18.f-1;
   V p=plus(center,left,w*width);
   p.z+=.041f*sinf(8*u+t*11)*u+.021f*w*w;
   V q=selenePose(b,p,side,fold,true,t);
   V c=mix(cl(0x97e7a9),cl(0x3a8b6a),.18f*pow4(wav(17*w))+.36f*fabsf(w));
   c=mix(c,cl(0xffdda2),sm(.81f,1,fabsf(w)));
   row[j]=screen(q,mul(c,.89f+.14f*sinf(t*12+u*8)+.08f*ran(i,j)));
  }
  if(i)mesh(strip[1-(i&1)],row,36);
 }
}
static void seleneHair(Hull h,V tint,int n,int seed){
 solid(h,tint,.061f,.27f,20);
 rep(i,n){
  Surface q=pearl(h,asinf(sran(i,seed)),i*2.39996323f);
  if(q.n.z<-.19f)continue;
  V root=q.p;
  float r=rr(i,109,.012f,.033f);
  V mid=plus(root,q.n,r);
  V tip=plus(plus(mid,h.frame.x,-r*.87f),h.frame.y,.004f*sran(i,6));
  V c=mul(shade(tint,q.n,.023f,.32f),rr(i,7,.82f,1.07f));
  hair(root,mid,tip,.0017f,.00031f,mul(c,.69f),c,.91f,2);
 }
}
static void seleneBody(Basis b,float t){
 Basis body=turn(b,PI*.5f,0,0);
 seleneHair(hull(shift(body,-.089f,.0f,.019f),.262f,.070f,.068f),cl(0xfff0cb),4028,36);
 seleneHair(hull(shift(body,.172f,.0f,.057f),.144f,.096f,.097f),cl(0xfff0c9),6812,85);
 seleneHair(hull(shift(body,.313f,.0f,.073f),.055f,.063f,.067f),cl(0xe7c998),2252,54);
 for(int s=-1;s<=1;s+=2){
  V eye=pos(b,.063f*s,.332f,.099f);
  corneal(eye,.032f,cl(0x161632),cl(0x543231),.24f*s,.01f,1.04f,.79f);
  V A=pos(b,.029f*s,.339f,.112f),B=pos(b,.109f*s,.539f,.204f+.027f*sin(14*t)),C=pos(b,s*(.263f+.023f*cosf(12*t+s)),.512f+.04f*cosf(8*t+s),.113f);
  tube(A,B,C,.0073f,.0016f,cl(0xaa6531),cl(0xe8ad5d),.13f,21,6);
  rep(i,78){
   float k=.09f+i/87.f;
   V p=bez(A,B,C,k),axis=unit(sub(mix(B,C,k),mix(A,B,k)));
   V n=unit(cross(axis,b.z));
   float l=.041f*sin(k*PI);
   rep(z,2){
    V tip=plus(plus(p,n,l*(z?-1:1)),axis,l*.49f);
    hair(p,plus(mix(p,tip,.52f),axis,-.0021f),tip,.00193f,.00041f,cl(0xe7ad6f),cl(0xfdd48a),.956f,2);
   }
  }
  rep(j,3){
   V a=pos(b,s*.051f,.222f-j*.11f,.017f);
   V knee=pos(b,s*(.183f+.013f*j),.38f-j*.193f,.016f);
   float anchor=.623f-.054f*j;
   V pt=bez(v(-1.13f,-1.48f,-.43f),v(-.212f,.026f,-.099f),v(.762f,1.52f,-.48f),anchor);
   pt.x+=.056f*s;pt.z+=.067f;
   tube(a,knee,pt,.0082f,.002f,cl(0x773647),cl(0xffd7a1),.19f,10,7);
  }
 }
}
static void seleneSpark(float t){
 rep(i,73){
  float x=sran(i,922)*2.41f+.141f*sinf(t*5+i*.83f);
  float y=sran(i,331)*1.23f+.31f*t+.118f*sinf(6*t+i);
  float z=rr(i,81,-1.38f,1.53f),phase=rr(i,23,.42f,.96f)*sq(wav(rr(i,96,5,12)*t+i));
  float r=rr(i,921,.012f,.046f);
  V p=v(x,y,z);
  disk(p,r*2.68f,r*2.69f,cl(0x9dff65),.24f*phase,true,false);
  disk(p,r,r*.71f,cl(0xd5ff72),.77f*phase,true,false);
  disk(p,r*.23f,.0011f,cl(0xf5ffca),1.73f*phase,true,false);
 }
}
void selene_shot(void){
 float t=T;
 initCamera(6.72f,.935f+.056f*sinf(2.5f*t),.154f,5.37f);
 lens.view=v(.063f*sinf(t*4.1f),-.024f+.022f*cosf(t*4),0);
 lens.vignette=.34f;
 setLight(v(-.45f,.64f,.71f),v(.63f,.91f,.76f),v(.24f,.34f,.41f),v(.75f,.35f,-.41f),v(.33f,.69f,.81f));
 sky(cl(0x04091a),cl(0x11142d),cl(0x130823),v(.05f,.23f,.37f),-.91f,1.39f);
 bokeh(661,138,cl(0x0a3347),cl(0x08334e),.211f,.33f,.61f,.28f);
 bokeh(105,89,cl(0x422965),cl(0x37837e),.121f,.37f,.3f,.71f);
 rep(i,54){
  float x=sran(i,423)*2.41f,y=sran(i,211)*1.76f;
  V p=v(x,y,-2.65f);
  V c=add(p,v(.33f*sran(i,71),.41f,.183f));
  V q=add(c,v(.41f*sran(i,41)+.051f*sinf(5*t+i),.33f,.081f));
  blade(p,c,q,v(.184f,.041f,.13f),cl(0x0a1734),cl(0x162a38),-.28f,.32f,16);
 }
 veil(2,.069f,-1000);
 V p=v(-1.13f,-1.48f,-.43f),b=v(-.212f,.026f,-.099f),q=v(.762f,1.52f,-.48f);
 tube(p,b,q,.136f,.042f,cl(0x28172b),cl(0x271324),.094f,26,15);
 rep(i,4020){
  float u=ran(i,13);V root=bez(p,b,q,u);
  float theta=rr(i,6,-1.51f,1.51f);
  V n=v(.83f*sinf(theta),-.52f*sinf(theta),cosf(theta));
  root=plus(root,n,.13f-.077f*u);
  V dir=plus(n,Yaxis,.17f*sran(i,36));
  V end=plus(root,dir,rr(i,92,.006f,.055f));
  V c=mix(cl(0x0f282c),cl(0x538439),ran(i,7));
  thread(root,end,.0034f,.00079f,mul(c,.52f),mul(c,.76f),.86f);
 }
 rep(i,13){
  float f=i*.082f;
  V stem=bez(p,b,q,f);
  int s=i&1?1:-1;
  V tip=add(stem,v((.52f+.71f*ran(i,44))*s,.51f+.64f*sran(i,55),-.42f));
  blade(stem,plus(mix(stem,tip,.52f),Yaxis,.27f),tip,v(.073f,.098f,.031f),cl(0x0a1934),cl(0x1b4b56),.36f,.35f,24);
 }
 veil(2,.009f,-1000);
 bokeh(345,103,cl(0x2a8a85),cl(0x6b93b9),.055f,.184f,-.26f,.54f);
 float roll=.173f+.033f*sinf(7*t)+.039f*sm(.44f,.72f,t);
 Basis m=turn(at(v(-.12f,.059f+.022f*sin(6*t),.031f)),roll,.193f-.476f*t,-.083f+.061f*sinf(7*t));
 float opening=sm(.03f,.339f,t)-.51f*sm(.478f,.622f,t)+.49f*sm(.613f,.822f,t);
 float fold=1.014f-.918f*opening+.053f*sinf(t*28+.29f);
 for(int s=-1;s<=1;s+=2){
  float close=fold+s*.027f*sinf(t*13.7f);
  seleneTail(m,s,close,t);
  seleneMembrane(m,s,true,close,t);
  seleneMembrane(m,s,false,close,t);
 }
 seleneBody(m,t);
 seleneSpark(t);
 pollen(3626,127,cl(0xb9fff1),-.18f,.19f,.53f,.0036f);
 expose();
}
