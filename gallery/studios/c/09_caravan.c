#include "field.h"
#include "lens.h"
#include "forms.h"

/* A family crosses the dry season flats. Feet remain at a fixed patch
 * of earth through stance. Each release starts a cloud of warm dust. */
typedef struct {Basis b;float cycle,scale,heat,phase;int key;bool calf;} Tusker;
static V tailContact;
static inline V elephantLight(V n,float u,float w,float f,Tusker *e){
 float grain=noise(46*u,24*w),large=noise(6*u,4.62f*w);
 float line=sm(.79f,.99f,wav(132*u+5*noise(18*u,4*w)+.7f*sinf(9*w)));
 V c=mix(cl(0x534957),cl(0x736868),sat(.56f*large+.45f*grain));
 c=mul(c,.887f+.083f*grain+.152f*f-.092f*line);
 V lit=shade(c,n,.047f,.056f);
 return mix(lit,cl(0xffbd72),e->heat);
}
static void elephantBulk(Tusker *e,Basis b,V size,int detail,bool large){
 Hull hull0=hull(b,size.x,size.y,size.z);
 int rows=detail,cols=detail*2;
 Pt ring[2][219];
 for(int j=0;j<=rows;j++){
  float f=j/(float)rows,a=PI*(f-.5f);Pt *row=ring[j&1];
  for(int i=0;i<=cols;i++){
   float w=TAU*i/cols;
   Surface q=pearl(hull0,a,w);
   float n=noise(a*46,w*29);
   if(large){
    q.p=plus(q.p,b.y,(.042f*cosf(3.2f*a)+.031f*sin(5.8f*a-.49f))*sm(.02f,.95f,cosf(w)));
    q.p=plus(q.p,b.y,-.016f*sm(-.2f,-.76f,cosf(w))*sinf(a*5));
   }
   V normal=unit(plus(q.n,q.t,.091f*(n-.56f)));
   V c=elephantLight(normal,a,w,n,e);
   row[i]=screen(q.p,mul(c,.94f+.121f*sm(-.03f,.77f,q.n.y)));
  }
  if(j)mesh(ring[1-(j&1)],row,cols);
 }
}
static void elephantEar(Tusker *e,Basis b,int side,float pulse){
 Pt strips[2][55];
 int count=e->heat>.16f?28:69;
 float s=side,r=e->calf?.84f:1;
 float sweep=.51f+.32f*pulse;
 for(int j=0;j<=count;j++){
  float w=j/(float)count;Pt *row=strips[j&1];
  for(int i=0;i<=54;i++){
   float g=i/54.f;
   float wave=.014f*pow4(g)*sinf(22*w+.26f*sin(21*w));
   float top=.213f+.039f*sinf(g*PI)-.047f*pow4(g);
   float bottom=-.135f-.215f*sinf(g*PI*.77f)+.054f*pow4(g);
   float y=lerp(top,bottom,w);
   float x=.016f-(.326f+.077f*sinf(w*PI)-.138f*w*w)*g;
   x+=sweep*.087f*g+.012f*pow4(g)*sinf(w*8)+.64f*wave;
   float z=.171f+(.219f+.054f*pulse)*g+.017f*sinf(g*2*PI)+.096f*sinf(w*PI)*g+.086f*sm(.01f,.22f,g);
   z+=.013f*g*sinf(18*w+g*4);
   V p=pos(b,x*r,y*r,z*s*r);
   V n=unit(dir(b,v(.24f+.34f*cosf(g*TAU)+.361f*pulse,.21f-.58f*w+.16f*cosf(18*w+4*g),s*.89f)));
   V c=elephantLight(n,w*1.41f+g*.24f,g*2.93f,ran(i,j),e);
   float vein=sm(.918f,.986f,wav(31*w+3*g+2*noise(w*3,2*g)));
   c=mix(c,cl(0xfab075),sm(.91f,1,g)*.22f+.042f*vein);
   c=mix(c,cl(0x805344),.14f*sm(.16f,.4f,g));
   c=mul(c,.793f+.199f*sm(.11f,.66f,g)+.088f*noise(g*8,w*16));
   row[i]=screen(p,c);
  }
  if(j)mesh(strips[1-(j&1)],row,54);
 }
}
static inline V trunkPoint(Tusker *e,Basis head,float g,float sway){
 float reach=sm(.57f,.98f,g);
 float x=.114f+.201f*sin(PI*g*.74f)+(.087f*sway)*g;
 float y=.042f-.742f*g+.023f*reach;
 /* Only the foreground calf holds the lead adult. */
 if(e->key==11){
  V start=pos(head,.114f,-.021f,0);
  V m=pos(head,.293f,-.266f,.029f);
  V tip=add(tailContact,v(.023f,.008f,.013f));
  V bend=add(tip,v(-.036f,-.026f+.012f*sway,.056f));
  return cubic(start,m,bend,tip,g);
 }else{
  x+=.068f*reach*sway-.084f*reach;
  y+=.015f*sinf(5*g+sway*4)+.085f*pow8(g);
 }
 return pos(head,x,y,.043f*g*sway);
}
static void elephantTrunk(Tusker *e,Basis head,float sway){
 int count=e->heat>.16f?43:121;Pt strip[2][35];V axis=head.z;
 for(int j=0;j<=count;j++){
  float t=j/(float)count;
  V p=trunkPoint(e,head,t,sway);
  V direction=unit(sub(trunkPoint(e,head,t+.001f,sway),trunkPoint(e,head,t-.001f,sway)));
  V y=unit(cross(axis,direction));axis=unit(cross(direction,y));
  float r=e->scale*(.031f+.104f*powf(1-t,1.24f)+.004f*pow8(t));
  Pt *row=strip[j&1];
  for(int i=0;i<=34;i++){
   float w=TAU*i/34;
   float fold=wav(t*221+.64f*cosf(w*3));
   V n=plus(mul(axis,cosf(w)),y,sinf(w));
   V q=plus(p,n,r*(.958f+.051f*fold));
   V c=elephantLight(unit(plus(n,direction,.18f*(fold-.66f))),t*1.8f,w,ran(i,j),e);
   row[i]=screen(q,mul(c,.82f+.19f*fold));
  }
  if(j)mesh(strip[1-(j&1)],row,34);
 }
 V tip=trunkPoint(e,head,1,sway);
 orb(tip,.034f*e->scale,mix(cl(0x4a3b40),cl(0xfeb375),e->heat),.037f,8);
}
static float elephantStride(float time,float stance){
 float f=fract(time);
 return .5f*stance-f+sm(stance,1,f);
}
static float elephantH(float t){return powf(max(0,sinf(PI*sat((fract(t)-.64f)/.36f))),1.42f);}
static V elephantPath(V hip,V knee,V ankle,V foot,float u){
 V a=bez(hip,knee,ankle,min(1,u/.85f));
 V b=mix(ankle,foot,(u-.85f)/.15f);
 return mix(a,b,sm(.724f,.926f,u));
}
static void elephantLeg(Tusker *e,bool front,int side){
 float x=front?.317f:-.312f;
 float phase=e->cycle+(front?.24f:0)+(side>0?.5f:0);
 float t=fract(phase),lift=elephantH(phase);
 float stride=elephantStride(phase,.64f);
 float off=stride*.453f;
 V hip=v(x,.589f,.127f*side);
 V foot=v(x+off,.013f+.097f*lift,.149f*side);
 V ankle=add(foot,v(-.024f-.049f*lift,.098f,0));
 V knee=mix(hip,ankle,.49f);
 knee.x+=(front?-1:1)*(.044f+.168f*lift);
 Pt strip[2][37];
 int count=e->heat>.17f?21:47;
 for(int i=0;i<=count;i++){
  float u=i/(float)count;
  V p=elephantPath(hip,knee,ankle,foot,u);
  float r=.077f+.042f*sq(1-u)+.014f*bell((u-.493f)/.113f)+.011f*sm(.79f,.99f,u)-.003f*bell((u-.719f)/.123f);
  r*=.49f+.51f*sm(.006f,.271f,u);
  Pt *row=strip[i&1];
  for(int j=0;j<=36;j++){
   float a=TAU*j/36;
   float groove=pow4(wav(91*u+1.13f*cosf(3*a)));
   V n=v(cosf(a),.123f+.088f*groove,sinf(a));
   V q=plus(p,n,r*(.979f+.021f*groove));
   q.y-=.016f;
   V c=elephantLight(dir(e->b,n),u*1.24f,a,ran(i,j),e);
   float nail=sm(.92f,.971f,u)*sm(.11f,.82f,n.x)*sm(.19f,.83f,cosf(a*10));
   c=mix(c,cl(0xb49575),nail*.41f);
   c=mul(c,(side==1?.966f:.594f)*(.81f+.16f*sm(.42f,.8f,u)));
   if(e->heat>.16f)c=mix(c,cl(0xf4b472),e->heat*.48f);
   row[j]=screen(place(e->b,q),c);
  }
  if(i)mesh(strip[1-(i&1)],row,36);
 }
 Basis muscle=shift(e->b,x,.503f,.092f*side);
 elephantBulk(e,muscle,v(front?.13f:.154f,.245f,.123f),e->heat>.17f?16:37,false);
 V p=place(e->b,foot);
 ellipsoid(at(p),.097f*e->scale,.033f*e->scale,.093f*e->scale,mix(cl(0x493b44),cl(0xeab076),e->heat),.02f,11);
 V base=pos(e->b,foot.x,-.012f,foot.z-.025f);
 Pt parent=screen(base,cl(0x2c1722));
 for(int j=0;j<13;j++){
  Pt shadow=parent;shadow.x+=(j-6)*e->scale*H*.013f;
  stamp(shadow,H*e->scale*.0107f,H*e->scale*.0133f,.17f*(1-.48f*lift),false,false);
 }
}
static void elephant(int id,float x,float ground,float z,float scale,float cycle,float heat,bool calf){
 Tusker e={scale3(at(v(x,ground,z)),scale,scale,scale),cycle,scale,heat,cycle*TAU,id,calf};
 float pulse=sinf(e.phase+.55f*id),sway=cosf(e.phase-.21f),step=.016f*sin(2*e.phase);
 Basis torso=shift(e.b,0,.601f+step,0),head=turn(shift(e.b,.447f+.016f*sway,.711f+step*.73f,0),.047f*pulse,-.12f,.056f*sway);
 elephantLeg(&e,true,-1);elephantLeg(&e,false,-1);
 elephantEar(&e,head,-1,-pulse);
 elephantBulk(&e,torso,v(.528f,.311f,.238f),heat>.16f?28:98,true);
 elephantBulk(&e,shift(torso,-.271f,.011f,.028f),v(.244f,.269f,.174f),heat>.16f?22:45,false);
 elephantLeg(&e,true,1);elephantLeg(&e,false,1);
 V tail=pos(torso,-.461f,.079f,0);
 V tip=pos(torso,-.537f-.046f*sway,-.374f+.055f*pulse,.107f*sway);
 V elbow=pos(torso,-.612f,-.113f,.041f*sway);
 if(id==10)tailContact=bez(tail,elbow,tip,.843f);
 tube(tail,elbow,tip,.018f*scale,.008f*scale,cl(0x483535),cl(0x251c22),.061f,24,7);
 rep(i,108){
  V q=add(tip,mul(v(.028f*sran(i,1)-.027f*sway,-.069f*ran(i,3),.018f*sran(i,4)),scale));
  thread(tip,q,.0021f*scale,.00043f*scale,cl(0x3d282a),cl(0x281a1b),.83f);
 }
 elephantBulk(&e,head,v(.263f,.242f,.191f),heat>.17f?29:59,false);
 elephantTrunk(&e,head,.76f*sway+.24f*sin(e.phase*.5f));
 elephantEar(&e,head,1,pulse);
 for(int s=-1;s<=1;s+=2){
  V eye=pos(head,.121f,.033f,.161f*s);
  orb(eye,.022f*scale,cl(0x352731),.12f,10);
  for(int y=-1;y<=1;y+=2){
   V a=pos(head,.085f,.042f,.183f*s),b=pos(head,.135f,.034f+.053f*y,.171f*s),d=pos(head,.165f,.027f,.135f*s);
   tube(a,b,d,.012f*scale,.004f*scale,cl(0x544140),cl(0x92765e),.066f,14,7);
  }
  orb(plus(eye,Zaxis,.016f*s*scale),.0152f*scale,cl(0x110f1a),.21f,9);
  shine(add(eye,mul(v(.006f,.008f,.031f),scale)),.012f*scale,cl(0xffe5bc),1.12f);
  if(calf)continue;
  V root=pos(head,.152f,-.102f,.086f*s);
  V main=pos(head,.282f,-.229f,.156f*s),elbow=pos(head,.406f,-.207f,.182f*s),tip=pos(head,.478f,-.093f+.036f*s,.195f*s);
  tube4(root,main,elbow,tip,.036f*scale,.0011f*scale,cl(0xd9ae7b),cl(0xfff9cf),.21f,24,14);
 }
 /* Advect each puff from the actual planted foot. */
 rep(i,68){
  float tp=cycle+.5f*(i&1)+.24f*((i/2)&1);
  float delay=fract(tp-.594f);
  float hx=(i/2)&1?.317f:-.312f;
  V p=pos(e.b,hx-.133f-.431f*delay+.14f*sran(i,31),.011f+delay*rr(i,2,.04f,.29f),.24f+.14f*sran(i,6));
  float radius=scale*(.025f+.114f*delay)*rr(i,1,.69f,1.37f);
  float a=.133f*sm(.0f,.128f,delay)*sm(.89f,.19f,delay);
  disk(p,radius,radius*.88f,cl(0xfab469),a,false,false);
 }
}
static void acacia(float x,float y,float height,float z,V bark,V canopy,int seed){
 V root=v(x,y,z),fork=v(x-.063f*height,y+.54f*height,z),crown=v(x+.061f*height,y+.94f*height,z);
 tube(root,fork,crown,.046f*height,.017f*height,bark,bark,.014f,14,8);
 rep(i,25){
  float w=sran(i,seed),v1=ran(i,seed+1);
  V stem=bez(root,fork,crown,rr(i,seed+2,.42f,.69f));
  V tip=add(crown,v(w*.96f*height,(.14f*v1-.21f*w*w)*height,sran(i,seed+3)*.11f));
  V base=add(mix(stem,tip,.51f),v(.024f,-.142f*height,0));
  tube(stem,base,tip,.012f*height,.001f*height,bark,bark,.019f,10,5);
  rep(j,72){
   V p=add(tip,mul(v(.147f*sran(j,seed+i),.05f*sran(j,22),.01f*ran(j,1)),height));
   float r=rr(i,j,.007f,.033f)*height;
   disk(p,r,.003f,mul(canopy,rr(i,j,.76f,1.17f)),.91f,false,true);
  }
 }
}
static void dryAir(float t,float density,float y0){
 rep(j,H){
  float y=1-(j+.5f)*px;
  if(y>y0+.56f)continue;
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float f=noise(x*1.96f+.52f*t,8*y+.31f*t);
   float q=noise(x*4.2f+.91f*t,13*y-.24f*t);
   float a=density*(.37f+.50f*f+.26f*q)*sm(y0+.4f,y0-.18f,y+.17f*f);
   V c=mix(cl(0xbf663b),cl(0xffc16a),.43f+.27f*q+.31f*sm(-.14f,.97f,x));
   int k=j*W+i;
   film[k].col=mix(film[k].col,c,a);
  }
 }
}
void caravan_shot(void){
 float t=T;
 initCamera(6.04f,1.048f+.092f*T,.1f,3.14f);
 lens.view=v(-.074f+.771f*t,-.003f-.02f*cosf(5*t),0);
 lens.vignette=.24f;lens.contrast=1.094f;
 setLight(v(.76f,.61f,.12f),v(1.1f,.70f,.42f),v(.368f,.341f,.412f),v(.68f,.29f,-.51f),v(1.09f,.62f,.29f));
 float sunx=.711f-.191f*t;
 rep(j,H){
  float y=1-(j+.5f)*px;
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float k=fbm(1.47f*x+.32f*t,7.9f*y+1.48f);
   float d=len(x-sunx,y-.491f);
   V c=mix(cl(0xffcc72),cl(0xb63629),sm(-.18f,1.03f,y+.37f*(k-.5f)));
   c=plus(c,cl(0xffd174),.419f*bell(d/.57f));
   c=plus(c,cl(0xfff1b7),1.64f*sm(.209f,.197f,d));
   float terrain=-.038f+.071f*noise(x*3+.36f*t,13)+.081f*cosf(x*3.2f);
   if(y<terrain)c=mix(cl(0xae5737),cl(0xe68942),.21f+.33f*k+.25f*sin(y*9));
   if(y<-.262f)c=mix(cl(0x78382b),cl(0xee9651),.75f*sm(-1.133f,-.26f,y)+.23f*noise(x*6,49*y));
   film[j*W+i]=(Pixel){c,-1000};
  }
 }
 rep(i,11){
  float x=rr(i,7,-3.87f,3.78f);
  acacia(x,-.31f,-.36f*sinf(x)+.405f,-4.29f,cl(0x8b3932),cl(0x924335),13+i);
 }
 dryAir(t,.49f,.027f);
 veil(1,.003f,-1000);
 acacia(-1.444f,-.369f,1.12f,-2.65f,cl(0x482330),cl(0x54222b),284);
 acacia(1.953f,-.321f,.64f,-2.174f,cl(0x69302d),cl(0x6d302a),879);
 dryAir(t,.37f,-.137f);
 veil(1,.007f,-1000);
 rep(i,6){
  float c=2.22f*t+.174f*i;
  float s=i==3?.366f:.511f+.054f*ran(i,2);
  float x=-2.136f+i*.861f+.453f*s*c;
  elephant(i,x,-.356f-.069f*ran(i,3),-1.62f-.24f*ran(i,41),s,c,.26f,i==3);
 }
 dryAir(t,.58f,-.146f);
 veil(2,.009f,-1000);
 float step=2.476f*t,scale=1.023f;
 float mother=-.079f+step*.453f*scale;
 elephant(10,mother,-.555f,.014f,scale,step,.026f,false);
 elephant(11,mother-1.072f,-.588f,.238f,.533f,step*scale/.533f+.31f,.009f,true);
 dryAir(t,.399f,-.397f);
 rep(i,4716){
  float x=rr(i,365,-2.44f,3.19f),h=rr(i,4,.016f,.162f),z=rr(i,946,.163f,1.45f);
  V p=v(x,rr(i,125,-1.11f,-.678f),z);
  float wave=sin(t*6+x*2.11f+z)*.21f;
  V tip=add(p,v(h*(wave+.36f*sran(i,1)),h,.012f));
  V c=mix(cl(0x713128),cl(0xf7b340),ran(i,5));
  thread(p,tip,.0021f,.00027f,mul(c,.47f),c,.97f);
 }
 pollen(389,298,cl(0xffbf78),.26f,.138f,.45f,.0024f);
 expose();
}
