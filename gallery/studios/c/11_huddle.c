#include "field.h"
#include "lens.h"
#include "forms.h"

/* Emperor penguins. The chick's approach drives the adult's bow.
 * The two bill tips share a point at the instant of contact. */
static void polarLand(float t){
 rep(j,H){
  float y=1-(j+.5f)*px;
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float f=fbm(1.8f*x+.31f*t,12*y+.349f);
   V c=mix(cl(0xffba95),cl(0x3b5992),sm(.009f,1.19f,y+.168f*f));
   c=plus(c,cl(0xffceb4),.338f*bell((x+1.17f)/.72f)*bell((y-.29f)/.51f)+.103f*f);
   c=plus(c,cl(0xfffff2),1.33f*sm(.097f,.089f,len(x+1.17f-.064f*t,y-.351f)));
   film[j*W+i]=(Pixel){c,-1000};
  }
 }
 rep(layer,3){
  rep(i,W){
   float x=(i+.5f-W*.5f)*px+.076f*t;
   float g=fbm(x*(1.74f+.14f*layer)+31*layer,4*layer+.2f);
   float y0=-.164f-.061f*layer;
   float z=y0+(.45f-.103f*layer)*g+.14f*fabsf(sinf(5*x+layer))+.29f*pow4(x*.57f);
   z+=.27f*bell((x-1.07f)/.31f);
   z-=.19f*bell((x+1.17f)/.36f);
   float n=noise(33*x,3.46f*layer);
   for(int j=max(0,(1-z)*H*.5f);j<H;j++){
    float y=1-(j+.5f)*px;
    if(y<-.387f)break;
    float a=noise(16*x+7*y+layer*8,5*y+7);
    float f=noise(46*x+9.97f*y,8*y+8);
    V c=mix(cl(0x436196),cl(0xd9d4e7),sat(.17f+.34f*g+.27f*n+.18f*f));
    c=mix(c,cl(0xfbc2b1),sm(.51f,.85f,a+.22f*f)*.76f);
    c=mix(c,cl(0xf6faff),sm(.12f,.022f,z-y)*.76f);
    c=mix(c,cl(0x7895c6),sm(.149f,.61f,z-y)*.69f);
    film[j*W+i].col=mix(film[j*W+i].col,c,.67f+.11f*layer);
   }
  }
 }
 rep(j,H){
  float y=1-(j+.5f)*px;
  if(y>-.306f)continue;
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float d=(-y-.25f);
   float a=fbm(x*3+.41f*t,y*24);
   float f=noise(x*12+t*.2f,y*71);
   V c=mix(cl(0x829fca),cl(0xe1f3ff),.37f+.26f*a+.27f*f+.13f*sm(-.88f,-.34f,y));
   c=plus(c,cl(0xffae88),.231f*bell((x+1.04f)/.54f));
   film[j*W+i].col=mix(film[j*W+i].col,c,sm(-.301f,-.382f,y));
  }
 }
}
static void iceShadow(float x,float y,float z,float scale){
 Pt p=screen(v(x,y,z),black);
 int X=p.x,Y=p.y;
 float s=scale*.5f*H*projection(z);
 for(int j=max(0,Y-.11f*s);j<min(H,Y+.13f*s);j++){
  for(int i=max(0,X-.47f*s);i<min(W,X+.63f*s);i++){
   int k=j*W+i;
   float dx=(i-X)/s,dy=(j-Y)/s;
   float a=.75f*bell(dx/.238f)*bell(dy/.033f)+.51f*bell((dx-.199f)/.36f)*bell((dy-.021f)/.081f);
   film[k].col=mix(film[k].col,cl(0x365079),sat(a)*sm(.105f,.061f,fabsf(dy))*sm(.43f,.32f,fabsf(dx-.08f)));
  }
 }
}
static void distantBird(int k,float t){
 float x=rr(k,803,-3.92f,3.92f),z=rr(k,74,-4.62f,-1.83f);
 float walk=ran(k,7)>.77f?1:0;
 float step=TAU*t*rr(k,61,2,5)+k;
 x+=walk*t*rr(k,15,-.384f,.35f);
 float size=rr(k,11,.168f,.411f);
 float y=(-.382f-.067f*ran(k,12))/projection(z)+lens.view.y;
 float turnAngle=rr(k,1,-3.14f,3.14f)+.32f*sin(5*t+k);
 Basis b=turn(at(v(x,y,z)),.078f*cosf(step)*walk,turnAngle,0);
 V c=mix(cl(0x101b35),cl(0x4c5278),ran(k,19));
 iceShadow(x,y,z,size*.71f);
 b=scale3(b,size,size,size);
 V chest=pos(b,0,.49f,0);
 ellipsoid(at(chest),size*.211f,size*.49f,size*.193f,c,.21f,8);
 ellipsoid(at(pos(b,0,.46f,.082f)),size*.165f,size*.404f,size*.137f,cl(0xd7e1f0),.013f,7);
 orb(pos(b,0,.948f,.022f),.151f*size,c,.03f,7);
 link3(pos(b,.018f,.941f,.089f),pos(b,.036f,.903f,.33f),.053f*size,.002f*size,c,cl(0xc87943),.042f,6);
 for(int side=-1;side<=1;side+=2){
  V arm=pos(b,side*.159f,.682f,0),tip=pos(b,side*(.248f+.072f*sinf(k+8*t)),.231f,.043f);
  tube(arm,pos(b,.245f*side,.51f,-.08f),tip,.052f*size,.007f*size,c,c,.03f,6,4);
 }
}
static void penguinWing(Basis b,float side,float open,float scale,bool baby){
 V start=pos(b,side*.161f,.124f,.041f);
 V mid=pos(b,side*(.287f+.074f*open),-.068f+.038f*open,.094f);
 V tip=pos(b,side*(.253f+.312f*open),-.346f+.309f*open,-.112f+.108f*open);
 Pt strip[2][23];
 V dark=baby?cl(0x6d7b8f):cl(0x122344);
 for(int i=0;i<=42;i++){
  float t=i/42.f;
  V p=bez(start,mid,tip,t);
  V axis=unit(sub(mix(mid,tip,t),mix(start,mid,t)));
  V left=unit(cross(axis,Zaxis)),fwd=cross(left,axis);
  V w=unit(plus(fwd,left,-.84f*side));
  V n=cross(axis,w);
  Pt *row=strip[i&1];
  for(int j=0;j<=22;j++){
   float a=TAU*j/22;
   float radius=scale*(1.08f-.47f*t)*sqrtf(sm(1.f,.55f,t))*(.96f+.09f*sinf(2*t));
   V pos=plus(plus(p,w,.091f*radius*cosf(a)),n,.033f*radius*sinf(a));
   V normal=unit(plus(mul(w,.61f*cosf(a)),n,sinf(a)));
   V c=mix(dark,cl(0xe2edf1),sm(-.72f,-.95f,dot(w,normal))*.88f);
   row[j]=vertex(pos,normal,c,.22f,.014f);
  }
  if(i)mesh(strip[1-(i&1)],row,22);
 }
}
static void emperorBody(Basis b,V head,float lean){
 Pt ring[2][121];
 for(int i=0;i<=103;i++){
  float g=i/103.f;
  float h=-.557f+.92f*g;
  float neck=sm(.531f,1.f,g);
  V root=v(-.379f,-.721f,.084f);
  V belly=v(-.43f+.043f*lean,-.345f,.092f);
  V throat=v(-.371f+.177f*lean,.199f-.009f*lean,.126f);
  V spine=cubic(root,belly,throat,head,g);
  float r=.27f*powf(max(.001f,sinf(PI*g)),.41f)*(1-.328f*sm(.412f,.81f,g));
  r+=.018f*neck;
  r=lerp(r,.068f,sm(.81f,.993f,g));
  r+=.083f*sm(.169f,.0f,g);
  Pt *row=ring[i&1];
  for(int j=0;j<=120;j++){
   float a=TAU*j/120;
   V n=unit(v(sinf(a+1.169f),.49f*(g-.48f),cosf(a+1.169f)));
   V p=add(spine,v(sinf(a+1.169f)*r,.004f*noise(a*22,g*16)-lean*.33f*sm(.59f,.91f,g)*sinf(a+1.169f)*r,cosf(a+1.169f)*r*(.94f+.061f*sin(g*PI))));
   float whitePart=sm(-.081f,.107f,cosf(a)-.07f*sinf(PI*g));
   V c=mix(cl(0x11213c),cl(0xf2f5ef),whitePart);
   float bib=sm(.428f,.609f,g)*sm(1.18f,.524f,fabsf(sinf(a)))*whitePart;
   c=mix(c,cl(0xffb33f),bib);
   c=mix(c,cl(0x11203b),sm(.732f,.801f,g+.119f*lean)*.97f);
   c=mul(c,.91f+.116f*ran(i,j));
   V lit=shade(c,n,.13f,.024f);
   lit=mul(lit,.75f+.25f*sm(.0f,.327f,g)-.23f*lean*sm(.529f,.941f,g));
   row[j]=screen(p,lit);
  }
  if(i)mesh(ring[1-(i&1)],row,120);
 }
}
static V penguinFace(Basis head,float size,bool baby,float lid){
 float r=baby?.145f:.156f;
 Hull skull=hull(head,r,r*(baby?.917f:1.08f),r*.996f);
 Pt strip[2][113];
 for(int i=0;i<=67;i++){
  float u=i/67.f;
  Pt *row=strip[i&1];
  for(int j=0;j<=112;j++){
   float a=TAU*j/112;
   Surface q=pearl(skull,(u-.5f)*PI,a);
   float f=dot(q.n,head.z),x=fabsf(dot(q.n,head.x)),y=dot(q.n,head.y);
   V c=cl(0x10192c);
   if(baby){
    float cheek=sm(.75f,.39f,len((x-.631f)*1.36f,(y+.127f)*1.28f))*sm(-.22f,.19f,f);
    float patch=max(cheek,sm(.61f,.32f,len(x*1.54f,y+.331f))*sm(.14f,.62f,f));
    c=mix(c,cl(0xeaf2f3),patch);
    c=mix(c,cl(0x0c1726),sm(.22f,.13f,len(x-.594f,y-.117f))*sm(.14f,.41f,f));
   }else{
    float spot=sm(.694f,.312f,len((f+.251f)*1.43f,y+.261f))*sm(.42f,.784f,x);
    c=mix(c,mix(cl(0xff7b22),cl(0xffc62e),sm(-.81f,.01f,y)),spot);
   }
   c=mul(c,.937f+.102f*ran(j,i));
   row[j]=vertex(q.p,q.n,c,.116f,.03f);
  }
  if(i)mesh(strip[1-(i&1)],row,112);
 }
 for(int s=-1;s<=1;s+=2){
  V p=pos(head,s*r*(baby?.563f:.67f),.024f,r*(baby?.788f:.721f));
  float R=baby?.018f:.015f;
  if(lid<.9f){
   ellipsoid(at(p),R,R*(1-lid),R,cl(0x050914),.34f,10);
   shine(plus(p,unit(v(-.34f,.34f,.87f)),R*1.061f),R*.91f,cl(0xfefae4),.9f*(1-lid));
  }
  if(lid>.54f){
   hair(pos(head,r*s*.49f,.018f,r*.876f),plus(p,Zaxis,R*.72f),pos(head,r*s*.75f,.018f,r*.651f),.0038f,.0026f,cl(0x080d18),cl(0x152038),.94f,5);
  }
 }
 V start=pos(head,0,-.012f,r*.79f),mid=pos(head,0,-.023f,r*(baby?1.24f:1.58f)),tip=pos(head,0,-.053f,r*(baby?1.43f:2.36f));
 tube(start,mid,tip,baby?.024f:.031f,.003f,cl(0x162036),cl(0x181321),.23f,15,12);
 if(!baby){
  tube(plus(start,head.y,-.022f),plus(mid,head.y,-.027f),plus(tip,head.y,-.004f),.018f,.002f,cl(0xce5b2d),cl(0xf29342),.19f,14,12);
 }
 return tip;
}
static void penguinFeet(V base,float scale,float phase,float walk,bool baby){
 for(int s=-1;s<=1;s+=2){
  float f=fract(phase+(s>0?.5f:0)),lift=walk*sm(.51f,.72f,f)*sm(1.f,.81f,f);
  float x=base.x+s*.068f*scale+(baby?1:-1)*walk*(f-sm(.53f,1.f,f)-.265f)*.204f;
  V p=v(x,base.y+.015f+.045f*lift,base.z+.069f*scale+.024f*s*scale);
  V c=cl(0x1e2942);
  ellipsoid(turn(at(p),.053f*lift,(baby?-.77f:.83f),0),.051f*scale,.031f*scale,.101f*scale,c,.116f,9);
  rep(j,3){
   V a=add(p,mul(v(.024f*(j-1),.004f,.064f),scale)),b=add(p,mul(v(.051f*(j-1),-.009f,.111f),scale));
   link2(a,b,.013f*scale,.002f*scale,c);
  }
 }
}
static V chick(float t,float x,float ground,float approach,float bow){
 float phase=approach*3.13f;
 float walk=sm(.0f,.096f,t)*sm(.543f,.416f,t);
 float lift=walk*.021f*sq(sinf(2*PI*phase));
 float rock=.151f*sin(2*PI*phase)*walk+.04f*sinf(11*t);
 V feet=v(x,ground,.251f);
 iceShadow(x,ground,.251f,.813f);
 penguinFeet(feet,.74f,phase,walk,true);
 Basis b=turn(at(v(x,ground+.306f+lift,.251f)),rock,-.44f-.31f*approach,0);
 Hull h=hull(b,.194f,.237f,.183f);
 solid(h,cl(0x828b9e),.068f,.079f,29);
 rep(i,13600){
  float a=asinf(sran(i,723)),r=i*2.39996323f;
  Surface q=pearl(h,a,r);
  if(q.n.z<-.32f)continue;
  V c=mix(cl(0x526681),cl(0xe5e9e8),sm(.06f,.981f,dot(q.n,b.z)));
  c=mul(c,rr(i,54,.72f,1.12f));
  V bright=shade(c,q.n,.009f,.064f);
  V mid=plus(q.p,q.n,rr(i,43,.026f,.039f));
  V tip=plus(plus(mid,b.y,-.026f),b.x,.016f*sran(i,4));
  hair(q.p,mid,tip,.00233f,.00022f,mul(bright,.86f),bright,.95f,3);
 }
 for(int s=-1;s<=1;s+=2){
  Basis wing=scale3(b,.83f,.56f,.74f);
  float flap=.34f+.27f*sinf(25*t+s)+.41f*bow;
  penguinWing(wing,s,flap,.67f,true);
 }
 V hp=pos(b,-.016f,.217f+.038f*bow,.023f);
 Basis face=turn(at(hp),rock*.51f,-.867f-.271f*bow,-.074f-.462f*bow);
 return penguinFace(face,1,true,sm(.662f,.69f,t)-sm(.717f,.768f,t));
}
void huddle_shot(void){
 float t=T;
 initCamera(5.61f,1.127f+.086f*sm(.16f,.81f,t),.203f,2.9f);
 lens.view=v(.178f-.218f*sm(.02f,.664f,t),-.097f-.082f*sm(.35f,.72f,t),0);
 lens.vignette=.211f;
 setLight(v(-.651f,.748f,.539f),v(.901f,.76f,.61f),v(.361f,.431f,.603f),v(.712f,.24f,-.37f),v(.532f,.754f,1.03f));
 polarLand(t);
 rep(i,82)distantBird(i,t);
 veil(2,.011f,-1000);
 rep(i,378){
  float x=rr(i,7,-2.59f,2.28f),y=rr(i,11,-1.111f,-.467f),r=rr(i,8,.001f,.0062f);
  soft(x-.077f*t,y,r,.001f,cl(0xfffffa),.42f*ran(i,283),true);
 }
 float move=sm(.003f,.541f,t),bow=sm(.373f,.643f,t)-sm(.749f,.951f,t);
 float ground=-.742f;
 V parentBase=v(-.382f,ground,.074f);
 iceShadow(parentBase.x,ground,.074f,1.33f);
 V tip=chick(t,1.103f-.786f*move,ground-.04f,move,bow);
 Basis body=turn(at(v(-.423f+.113f*bow,ground+.562f,.097f)),-.043f-.12f*bow,1.147f,.025f);
 float tilt=-.043f+.031f*sinf(6*t);
 float heading=1.199f-.096f*cosf(5*t);
 Basis skull=turn(at(v(-.314f,.392f+.023f*sinf(7*t),.153f)),tilt,heading,.132f+.862f*bow);
 V q=pos(skull,0,-.053f,.156f*2.36f);
 skull.o=plus(skull.o,sub(tip,q),bow);
 penguinFeet(parentBase,1.18f,0,0,false);
 emperorBody(body,skull.o,bow);
 for(int s=-1;s<=1;s+=2)penguinWing(body,s,.283f+.128f*bow+.046f*sinf(8*t+s),1,false);
 penguinFace(skull,1,false,sm(.281f,.303f,t)-sm(.331f,.366f,t));
 rep(i,429){
  int k=2284+i;
  float y=1.49f-2.98f*fract(ran(k,1)+t*rr(k,2,.41f,.84f));
  float x=sran(k,7)*2.3f-.491f*t+.068f*sinf(9*t+k);
  float z=rr(k,5,-2.81f,1.68f),r=rr(k,6,.0011f,.0071f);
  disk(v(x,y,z),r,.001f+.003f*z*z,cl(0xedf8ff),rr(k,4,.28f,.86f),false,false);
 }
 expose();
}
