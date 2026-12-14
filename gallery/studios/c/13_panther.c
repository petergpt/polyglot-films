#include "field.h"
#include "lens.h"
#include "forms.h"

/* Snow leopard. A sculpted face, with orbital hollows, muzzle pads and
 * an unbroken nose bridge, carries tapered hairs in a local flow field. */
static float eyeShut;
static float faceWidth(float y){return .656f*(1+.052f*bell((y+.16f)/.251f)-.219f*sm(-.167f,-.571f,y));}
static float faceZ(float x,float y){
 x=fabsf(x);
 float edge=1-sq(x/faceWidth(y))-sq(y/.601f);
 float z=.525f*sqrtf(max(.001f,edge));
 float socket=bell((x-.257f)/.13f)*bell((y-.047f)/.113f);
 float bridge=bell(x/.135f)*bell((y+.108f)/.247f);
 float muzzle=bell((x-.123f)/.145f)*bell((y+.295f)/.145f);
 float chin=bell(x/.287f)*bell((y+.448f)/.123f);
 float cheek=bell((x-.417f)/.139f)*bell((y+.077f)/.177f);
 float slope=bell((x-.244f)/.151f)*bell((y-.158f-.2f*(x-.241f))/.059f);
 z+=(.128f*bridge-.077f*socket+.173f*muzzle+.143f*chin+.045f*cheek+.048f*slope)*sm(0,.138f,edge);
 return z;
}
static V faceP(float x,float y){return v(x,y,faceZ(x,y));}
static V faceN(float x,float y){
 return unit(v(faceZ(x-.003f,y)-faceZ(x+.003f,y),faceZ(x,y-.003f)-faceZ(x,y+.003f),.006f));
}
static float rosette(float x,float y,float scale){
 float a=x*scale,b=y*scale;
 float f=.8f;
 int cx=floorf(a),cy=floorf(b);
 for(int j=cy-1;j<=cy+1;j++)for(int i=cx-1;i<=cx+1;i++){
  float d=a-i-rr(i,j,.14f,.86f),e=b-j-rr(j+387,i,.138f,.86f);
  f=min(f,len(d,e));
 }
 float k=noise(3*a,3*b);
 float brokenRing=sm(.364f,.253f,f+.165f*(k-.5f))*sm(.041f,.167f,f+.047f*k);
 float dot=sm(.286f,.134f,f+.15f*(k-.5f));
 return scale>9?dot:brokenRing;
}
static V snowMark(V q,float hairSeed){
 float x=fabsf(q.x),y=q.y;
 float snow=sm(.13f,-.27f,y)+.16f*sm(.311f,.042f,x);
 V c=mix(cl(0xbaac99),cl(0xf2ebe1),sat(snow));
 float a=noise(x*18.2f,y*22.7f);
 float brow=sm(.173f,.083f,len((x-.257f)*.775f,y-.073f-.184f*(x-.257f)));
 c=mix(c,cl(0xfaf7ed),brow*.9f);
 float mask=sm(.164f,.376f,x)+sm(.049f,.233f,y);
 float ro=rosette(x-.27f*y+.031f*a+.076f*q.x,y+.033f*a,6.61f);
 float dots=rosette(x+.039f*q.x+.018f*a, .82f*y+.022f*a-.13f*x,11.27f);
 float spots=lerp(dots,ro,sm(.267f,.368f,x));
 c=mix(c,cl(0x161717),sat(mask)*spots*(1-.91f*brow));
 float taper=bell((x-.225f+.012f*a+.068f*y)/.041f)*sm(.043f,-.009f,y)*sm(-.19f,-.025f,y);
 float lid=sm(.139f,.111f,len(x-.249f,(y-.048f-.134f*(x-.249f))*1.68f))*(1-.89f*eyeShut);
 c=mix(c,cl(0x171920),max(taper,.99f*lid));
 float flank=bell((x-.423f+.041f*sin(21*y))/.048f)*sm(.112f,-.061f,y)*sm(-.416f,-.167f,y);
 c=mix(c,cl(0x39302a),flank*.74f);
 float muzzle=bell((x-.11f)/.148f)*bell((y+.319f)/.12f);
 c=mix(c,cl(0xfffbf1),muzzle*.78f);
 c=mix(c,cl(0x927259),bell(x/.111f)*bell((y+.115f)/.118f)*.41f);
 float mouth=fabsf(y+.394f+.034f*sinf(x*13.3f));
 c=mix(c,cl(0x191718),sm(.019f,.006f,mouth)*sm(.265f,.228f,x));
 return mul(c,rr((int)(hairSeed*21362),109,.793f,1.102f)*(.879f+.19f*a));
}
static void leopardFace(Basis b){
 Pt strip[2][273];
 for(int i=0;i<=102;i++){
  float a=PI*i/102.f;
  float y=.601f*cosf(a);
  Pt *row=strip[i&1];
  for(int j=0;j<=272;j++){
   float t=TAU*j/272.f;
   float x=faceWidth(y)*sinf(a)*sinf(t);
   V q=faceP(x,y),n=faceN(x,y);
   if(cosf(t)<0){q.z*= -1;n.z*= -1;}
   row[j]=vertex(place(b,q),dir(b,n),mul(snowMark(q,.142f),.79f),.012f,.08f);
  }
  if(i)mesh(strip[1-(i&1)],row,272);
 }
 rep(i,84321){
  float a=i*2.39996323f;
  float r=sqrtf((i+.5f)/84321.f);
  float y=.601f*r*sinf(a),x=faceWidth(y)*r*cosf(a);
  float s=x<0?-1:1;
  float side=sm(.242f,.567f,fabsf(x));
  V q=faceP(x,y),n=dir(b,faceN(x,y)),p=place(b,q);
  if(n.z<-.271f)continue;
  V d=dir(b,unit(v(1.4f*x+.077f*sran(i,1),y*1.45f-.304f*side+.086f*sran(i,5),-.19f*r)));
  V tangent=unit(plus(d,n,-dot(n,d)));
  V c=shade(snowMark(q,ran(i,153)),n,.013f,.128f);
  float soft=sm(.076f,.209f,len(fabsf(x)-.248f,y-.043f));
  float reach=(.45f+.55f*soft)*(.036f+.049f*side+.04f*sm(-.31f,-.55f,y))*rr(i,7,.43f,1.22f);
  float lift=reach*rr(i,473,.29f,.685f);
  V mid=plus(plus(p,tangent,reach*.579f),n,lift);
  V tip=plus(plus(p,tangent,reach),n,lift*.62f);
  tip.x+=side*.009f*sin(21*T+i);
  hair(p,mid,tip,.00267f+.0009f*side,.00021f,mul(c,.69f),mul(c,1.047f),.967f,2);
  if(i%4==0)thread(mid,tip,.00089f,.00013f,tint(c,.13f),c,.839f);
 }
}
static V irisColor(float x,float y,float gaze){
 float dx=x-gaze,dy=y+.029f;
 float d=len(dx,dy*.931f);
 float a=atan2f(dy,dx);
 float filaments=noise(a*71,7*d)*.65f+.35f*noise(a*38,d*8);
 V c=mix(cl(0x35606b),cl(0xb5e3eb),filaments);
 c=mix(c,cl(0xe9ce8e),sm(.57f,.368f,d)*.41f);
 c=mul(c,1.08f-.803f*sm(-.36f,.486f,y));
 c=mix(c,cl(0x0a131a),sm(.63f,.782f,d));
 c=mix(c,cl(0x050a13),sm(.415f,.368f,len(dx,dy*.986f)));
 c=plus(c,cl(0x8dc9e3),sm(.022f,.435f,y)*sm(.687f,.43f,fabsf(x+.058f))*.54f);
 c=plus(c,cl(0xfff9ed),sm(.134f,.088f,len(x+.225f,y-.23f))*.89f);
 c=plus(c,cl(0xebfbff),sm(.061f,.025f,len(x-.044f,y-.273f))*.98f);
 return c;
}
static void leopardEye(Basis b,float side,float shut,float gaze){
 Pt rows[2][115];
 for(int i=0;i<=59;i++){
  float h=i/59.f;
  Pt *row=rows[i&1];
  for(int j=0;j<=114;j++){
   float u=j/57.f-1;
   float x=side*(.246f+.119f*u);
   float r=powf(max(.00001f,1-u*u),.715f);
   float lower=-.616f*r+.297f*shut*r;
   float upper=.592f*r-shut*.907f*r;
   float ey=lerp(lower,upper,h);
   float y=.051f+.017f*u+.114f*ey;
   float z=faceZ(x,y)+.017f+.067f*max(0,1-sq(u)-sq(ey));
   V c=irisColor(u*side,ey+.146f*u,gaze);
   float k=min(h,1-h)*r;
   c=mix(cl(0x0b0f14),c,sm(.037f,.154f,k)*(1-.77f*shut));
   row[j]=screen(pos(b,x,y,z),c);
  }
  if(i)mesh(rows[1-(i&1)],row,114);
 }
 for(int k=0;k<2;k++){
  V last=black;
  rep(i,80){
   float u=i/39.5f-1;
   float x=side*(.246f+.119f*u);
   float r=powf(max(.00001f,1-u*u),.715f);
   float ey=k?(-.616f+.297f*shut)*r:(.592f-.907f*shut)*r;
   float y=.051f+.017f*u+.114f*ey;
   float z=faceZ(x,y)+.02f+.067f*max(0,1-sq(u)-sq(ey));
   V p=pos(b,x,y,z);
   float radius=k?.006f:.009f;
   if(i)thread(last,p,radius,radius,cl(0x15161a),cl(0x15161a),.981f);
   last=p;
  }
 }
}
static void leopardNose(Basis b,float breath){
 Pt rows[2][73];
 for(int i=0;i<=53;i++){
  float u=i/53.f;
  Pt *row=rows[i&1];
  for(int j=0;j<=72;j++){
   float f=j/36.f-1;
   float x=.126f*f*(.132f+.84f*sm(-.061f,.686f,u))*sqrtf(sm(1.f,.816f,u));
   float y=-.311f+.119f*u+.029f*sq(f)*sm(.85f,.34f,u);
   float z=faceZ(x,y)+.013f+.09f*sqrtf(max(.001f,1-f*f))*sin(PI*u);
   V n=unit(dir(b,v(f,1.58f*(u-.619f),1)));
   float nose=len((fabsf(f)-.62f)*1.18f,(u-.541f-.283f*(fabsf(f)-.625f))*1.193f);
   V c=mix(cl(0x432323),cl(0xbe756a),sm(.021f,.921f,u)*sm(1.f,.51f,fabsf(f)));
   c=mix(c,cl(0x191112),sm(.32f+.019f*breath,.175f,nose));
   c=mul(c,.862f+.227f*ran(i,j));
   row[j]=vertex(pos(b,x,y,z),n,c,.227f,.036f);
  }
  if(i)mesh(rows[1-(i&1)],row,72);
 }
 V prev=black;
 rep(j,23){
  float y=-.29f-.105f*j/22.f;
  V p=pos(b,0,y,faceZ(0,y)+.024f);
  if(j)thread(prev,p,.006f,.006f,cl(0x1f181b),cl(0x161414),.98f);
  prev=p;
 }
 for(int s=-1;s<=1;s+=2){
  rep(i,32){
   float row=(i%4)/3.f,frac=(i/4)/7.f;
   float x=s*(.084f+.157f*frac+.012f*row+.004f*sran(i,934));
   float y=-.287f-.082f*row+.034f*frac+.006f*sran(i,701);
   V p=pos(b,x,y,faceZ(x,y)+.012f);
   V mid=pos(b,s*(.348f+.168f*frac),y+.114f-.19f*row,.784f-.129f*frac);
   V tip=pos(b,s*(.683f+.245f*ran(i,35)),y+.138f-.417f*row+.109f*sran(i,182),.496f-.31f*frac);
   tip.y+=.019f*sin(i+breath);
   disk(p,rr(i,792,.0037f,.0063f),.0036f,cl(0x3e3633),.859f,false,true);
   if(i%3)hair(p,mid,tip,.00136f,.00024f,cl(0xb7ac9d),cl(0xfefdf8),.84f,14);
  }
 }
}
static void roundEar(Basis b,float side,float twitch){
 Basis ear=turn(shift(b,.472f*side,.411f,-.034f),-side*(.671f+.41f*twitch),side*.273f,.183f);
 Hull h=hull(ear,.165f,.251f,.096f);
 solid(h,cl(0x564942),.061f,.127f,28);
 rep(i,6841){
  float a=asinf(sran(i,49)),r=i*2.39996323f;
  Surface q=pearl(h,a,r);
  if(q.n.z<-.22f)continue;
  float depth=dot(q.n,ear.z);
  V pigment=mix(cl(0xc7b39a),cl(0x2a2528),sm(.61f,.82f,depth));
  V c=shade(mul(pigment,rr(i,817,.66f,1.25f)),q.n,.023f,.12f);
  V tip=plus(plus(q.p,ear.y,rr(i,522,.032f,.099f)),q.n,.023f);
  tip=plus(tip,ear.x,.021f*sran(i,827));
  hair(q.p,plus(mix(q.p,tip,.547f),q.n,.013f),tip,.00286f,.00021f,mul(c,.67f),c,.941f,2);
 }
}
static void coat(float t){
 Basis b=turn(at(v(.339f*sin(4*t-.51f),-.673f+.068f*sin(13*t),-.375f)),.09f,-.14f,-.1f);
 Hull h=hull(b,.929f,.823f,.58f);
 solid(h,cl(0x766b62),.038f,.084f,39);
 rep(i,51983){
  Surface q=pearl(h,asinf(sran(i,843)),i*2.39996323f);
  if(q.n.z<-.321f)continue;
  V r=sub(q.p,b.o);
  float spot=rosette(r.x+.13f*r.y,r.y,5.47f);
  V c=mix(cl(0xada393),cl(0x1a1b1d),spot);
  c=mix(c,cl(0xece8e7),sm(.529f,.186f,fabsf(r.x)));
  c=shade(mul(c,rr(i,145,.57f,.97f)),q.n,.009f,.125f);
  V tip=plus(plus(q.p,q.n,.079f),b.y,-rr(i,11,.073f,.119f));
  tip.x+=.024f*sran(i,39);
  c=mul(c,.39f+.61f*sm(.19f,.67f,len(q.p.x+.04f,q.p.y+.241f)));
  hair(q.p,plus(mix(q.p,tip,.47f),q.n,.043f),tip,.0045f,.00033f,mul(c,.58f),c,.88f,2);
 }
}
/* Condensate travels with the crosswind after leaving the nostrils. */
static void frostBreath(Basis b,float t,float start){
 rep(i,154){
  float dt=t-start-.12f*ran(i,26);
  if(dt<0||dt>.31f)continue;
  float u=dt/.31f,amount=sm(.0f,.257f,u)*sm(1.f,.48f,u);
  float s=i%2?1:-1;
  V root=pos(b,.057f*s,-.249f,.69f);
  V p=add(root,v((.076f*s+.206f*sran(i,14))*u-.682f*u*u,-.267f*u+.322f*u*u+.141f*sran(i,3)*u,.569f*u+.044f*sran(i,42)));
  float r=rr(i,1,.028f,.139f)*(.21f+.828f*u);
  disk(p,r*.49f,r,cl(0xf6faff),amount*.027f,false,false);
 }
}
void panther_shot(void){
 float t=T,focus=sm(.163f,.637f,t),breath=sin(15*t);
 float scan=sm(.203f,.472f,t),turning=sm(.647f,.974f,t);
 initCamera(5.4f,1.042f+.161f*focus,.54f+.21f*t,1.86f);
 lens.view=v(-.223f+.38f*t,-.016f-.087f*t,0);
 setLight(v(-.811f,.637f,.461f),v(1.085f,.951f,.858f),v(.227f,.312f,.436f),v(.64f,.649f,-.48f),v(.681f,.901f,1.191f));
 sky(cl(0xcedeed),cl(0x132a49),cl(0x7d97b4),cl(0xfeebc8),-1.29f,.363f);
 rep(k,3){
  rep(i,W){
   float x=(i+.5f-W*.5f)*px+.166f*t;
   float v0=fbm(x*2+18.7f*k,3);
   float h=.214f+.644f*v0+.224f*sinf(4*x)-.271f*k;
   for(int j=max(0,(1-h)*H*.5f);j<H;j++){
    float y=1-(j+.5f)*px;
    float g=noise(19*x+8*y,7*y+2*k);
    V c=mix(cl(0x223c5f),cl(0xb7d8e9),sm(.25f,.88f,g+.178f*v0));
    c=mix(c,cl(0xecf7ff),sm(.227f,.02f,h-y));
    film[j*W+i].col=mix(film[j*W+i].col,c,.372f+.158f*k);
   }
  }
 }
 veil(2,.029f,-1000);
 coat(t);
 Basis b=turn(at(v(-.244f+.418f*t+.024f*sin(14*t),.021f+.046f*breath-.087f*focus,.31f*t)),.034f*sinf(10*t),-.49f+.46f*scan+.495f*turning,.031f+.063f*breath);
 float shut=sm(.435f,.473f,t)-sm(.486f,.565f,t);
 for(int s=-1;s<=1;s+=2)roundEar(b,s,bell((t-.66f-.04f*s)/.059f));
 eyeShut=shut;
 leopardFace(b);
 for(int s=-1;s<=1;s+=2)leopardEye(b,s,shut,.161f*sm(.102f,.156f,t)-.152f*scan+.21f*sm(.547f,.611f,t)-.168f*turning);
 leopardNose(b,breath);
 frostBreath(b,t,.062f);frostBreath(b,t,.568f);
 rep(i,698){
  float x=-2.37f+4.74f*fract(ran(i,207)-rr(i,4,.39f,.946f)*t);
  float y=1.41f-2.82f*fract(ran(i,13)+rr(i,21,.435f,1.32f)*t+.017f*sinf(11*t+i));
  float z=rr(i,8,-1.39f,2.68f);
  float r=rr(i,2,.0013f,.0069f);
  float w=1+.315f*sq(z-.571f);
  disk(v(x,y,z),r*w,r*w*.72f,cl(0xf6fcff),.57f/w,false,false);
 }
 expose();
}
