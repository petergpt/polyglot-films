#include "field.h"
#include "lens.h"
#include "forms.h"

/* A red-eyed tree frog singing in rain. Axis X follows the dorsal line
 * toward the snout. The vocal sac stretches forward from the throat. */
static void frogDrop(V p,float radius,float alpha){
 Pt row[2][27];
 for(int j=0;j<=11;j++){
  Pt *strip=row[j&1];float t=PI*j/11.f;
  for(int k=0;k<=26;k++){
   float a=TAU*k/26;
   V n=v(sinf(t)*cosf(a),cosf(t),sinf(t)*sinf(a));
   V pt=plus(p,n,radius);
   Pt q=screen(pt,black);V sample=filmAt(q.x-3*n.x,q.y+3*n.y);
   float gleam=sm(.17f,.82f,n.y)*.52f+.3f*pow4(1-sat(n.z));
   V c=plus(mul(sample,.61f+.29f*sm(.18f,-.68f,n.y)),cl(0x8edbef),gleam*alpha);
   c=plus(c,cl(0xfffce4),sm(.42f,.087f,len(n.x+.42f,n.y-.575f))*alpha);
   strip[k]=screen(pt,c);
  }
  if(j)mesh(row[1-(j&1)],strip,26);
 }
 shine(plus(p,unit(v(-.43f,.62f,.688f)),1.02f*radius),radius*.95f,cl(0xe4fff4),alpha);
}
static V frogLeaf(float x,float z,float t){
 float bend=.052f*sinf(7.5f*t)*(.55f+x*.21f);
 float y=-.503f+.058f*cosf(1.21f*x)-.138f*x-.17f*z-.24f*z*z+.031f*bell(z/.081f)+bend;
 y+=.012f*sinf(19*x+13*fabsf(z))+.005f*cosf(43*x+22*z);
 return v(x,y,z);
}
static void frogLeafDraw(float t){
 Pt row[2][117];
 for(int i=0;i<=231;i++){
  Pt *strip=row[i&1];float x=-2.12f+4.24f*i/231;
  float w=.843f*sm(2.1f,.41f,x);
  for(int j=0;j<=116;j++){
   float z=w*(j/58.f-1)*(.939f+.061f*sin(18*x));
   V p=frogLeaf(x,z,t),vx=sub(frogLeaf(x+.003f,z,t),p),vz=sub(frogLeaf(x,z+.003f,t),p);
   V n=unit(cross(vz,vx));
   float mid=bell(z/.04f),rib=pow8(wav(19*x+13*fabsf(z)+.5f));
   float spec=.11f+.123f*noise(x*17,z*19);
   V c=mix(cl(0x064838),cl(0x7dba31),sat(.52f*mid+.41f*noise(x*2.4f,6*z)+.36f*rib+.14f*ran(i,j)));
   c=mul(c,1-.52f*bell((x+.21f)/.891f)*bell(z/.43f));
   strip[j]=vertex(p,n,c,spec,.15f);
  }
  if(i)mesh(row[1-(i&1)],strip,116);
 }
 rep(i,146){
  float x=rr(i,433,-1.89f,1.89f),z=rr(i,316,-.48f,.642f)*sm(2.02f,.593f,x);
  if(fabsf(x+.267f)<.948f&&z<.458f) continue;
  float r=rr(i,18,.005f,.026f)+.035f*pow8(ran(i,66));
  V p=plus(frogLeaf(x,z,t),Yaxis,.35f*r);
  frogDrop(p,r,.92f);
 }
}
/* The eye and its green orbital skin share the entire last latitude of
 * the cornea. A small rolled ridge is modelled in the continuous skin. */
static V orbitPoint(float u,float a){
 const float cap=1.37f;
 float q=1.073f+(PI-1.073f)*u;
 float h=sinf(a),w=cosf(a);
 float rim=bell((u-.034f)/.032f)*sm(.0f,.015f,u)*(.741f+.259f*h);
 float x=.162f*sinf(q)+.0041f*rim;
 float y=.155f*sinf(q)+.0046f*rim;
 float z=.145f*cosf(q)+.007f*rim;
 float f=sm(0,.197f,u);
 x+= (.143f*sinf(cap)-.162f*sinf(1.073f))*(1-f);
 y+= (.139f*sinf(cap)-.155f*sinf(1.073f))*(1-f);
 z+= (.048f+.124f*cosf(cap)-.145f*cosf(1.073f))*(1-f);
 return v(x*w,y*h,z);
}
static void frogOrbit(Basis eye){
 Pt grid[2][193];
 for(int i=0;i<=86;i++){
  float u=i/86.f;
  u*=.361f+.639f*u;
  Pt *ring=grid[i&1];
  for(int j=0;j<=192;j++){
   float a=TAU*j/192;
   V p=orbitPoint(u,a);
   V tangent=sub(orbitPoint(u+.001f,a),orbitPoint(u-.001f,a));
   V around=sub(orbitPoint(u,a+.002f),orbitPoint(u,a-.002f));
   V normal=u>.998f?mul(eye.z,-1):unit(dir(eye,cross(tangent,around)));
   float ridge=bell((u-.037f)/.044f);
   float fleck=noise(13*a,43*u);
   V green=mix(cl(0x57ae1c),cl(0x98d02b),ridge*(.621f+.28f*sinf(a)));
   green=mul(green,(.972f+.061f*fleck)*(.718f+.282f*sm(0,.026f,u)));
   V lit=shade(green,normal,.213f+.056f*fleck,.034f);
   ring[j]=screen(place(eye,p),lit);
  }
  if(i)mesh(grid[1-(i&1)],ring,192);
 }
}
static void frogEye(Basis hb,int s,float blink,float dart){
 V dome=pos(hb,.059f,.11f,.211f*s);
 Basis b=turn(at(dome),-.085f*s,.263f*s+.12f*dart,.041f);
 b.x=dir(hb,b.x);b.y=dir(hb,b.y);b.z=dir(hb,b.z);
 if(s<0){b.x=mul(b.x,-1);b.z=mul(b.z,-1);}
 frogOrbit(b);
 Pt row[2][193];
 for(int i=0;i<=89;i++){
  float t=i/89.f*1.37f;Pt *strip=row[i&1];
  for(int j=0;j<=192;j++){
   float a=TAU*j/192;
   V n=v(sinf(t)*cosf(a),sinf(t)*sinf(a),cosf(t));
   float xx=n.x-.108f*dart,yy=n.y;
   float angle=atan2f(yy,xx);
   float pupil=len(xx/.224f,yy/.868f);
   V worldNormal=dir(b,n);
   float shadeD=.36f+.39f*sat(dot(worldNormal,lens.key))+.42f*sm(.41f,-.78f,yy);
   float iris=.76f+.19f*noise(angle*28+8,t*4)+.21f*noise(angle*111,t*7);
   V c=mix(cl(0xf00f0d),cl(0xff8416),sm(1.029f,.36f,t)*.38f+.12f*iris);
   c=mul(c,shadeD*iris);
   c=mix(cl(0x0a0a14),c,sm(.96f,1.059f,pupil)*sm(1.255f,1.139f,t));
   float lid=(xx*.13f+yy)-(1.04f-2.094f*blink);
   float membrane=sm(.0f,.076f,lid);
   V veil=mul(cl(0xd3e29e),.67f+.16f*noise(n.x*15,n.y*22)+.16f*sm(.17f,.27f,wav(32*n.x+2*sinf(14*yy))));
   c=mix(c,veil,membrane*.761f);
   c=plus(c,cl(0x000b11),.36f*bell(lid/.038f));
   V N=worldNormal;
   float glint=sm(.38f,.049f,len(N.x+.28f,N.y-.41f));
   float sky=sm(.133f,.57f,N.y)*.22f*sm(.91f,.56f,fabsf(N.x));
   c=plus(c,cl(0xa4ebfa),sky);
   c=plus(c,cl(0xfff7c5),glint+.6f*sm(.102f,.056f,len(N.x-.027f,N.y-.288f)));
   c=plus(c,cl(0x9bf7ed),.16f*pow4(1-sat(N.z)));
   V p=pos(b,n.x*.143f,n.y*.139f,.048f+n.z*.124f+membrane*.003f*sm(1.37f,1.14f,t));
   strip[j]=screen(p,c);
  }
  if(i)mesh(row[1-(i&1)],strip,192);
 }
}
/* The snout tapers to one point. Both the curvature of the lip and
 * the muscle under each nostril depend on coordinates on this surface. */
static float frogBend(float x){return .063f*sm(.07f,.958f,x);}
static V frogSnout(float x,float y,float z){
 return v(.333f*x,.206f*y-frogBend(x)*(.75f+.45f*y),.293f*z);
}
static V frogNosePoint(float x,float z){
 float u=x/.333f,w=z/.293f;
 float y=sqrtf(max(0,1-u*u-w*w));
 return frogSnout(u,y,w);
}
static void frogNostril(Basis head,float s){
 Pt rows[2][49];
 for(int i=0;i<=14;i++){
  float r=i/14.f;
  Pt *row=rows[i&1];
  for(int j=0;j<=48;j++){
   float a=TAU*j/48;
   float x=.289f+.0103f*cosf(a)*r,z=s*(.082f+.0118f*sinf(a)*r);
   V deltaX=sub(frogNosePoint(x+.0004f,z),frogNosePoint(x-.0004f,z));
   V deltaZ=sub(frogNosePoint(x,z+.0004f),frogNosePoint(x,z-.0004f));
   V n=unit(dir(head,cross(deltaZ,deltaX)));
   V p=plus(place(head,frogNosePoint(x,z)),n,.00085f+.0024f*bell((r-.769f)/.174f));
   V c=mix(cl(0x1d3313),cl(0x83bc30),sm(.433f,.783f,r));
   row[j]=vertex(p,n,c,.112f,.047f);
  }
  if(i)mesh(rows[1-(i&1)],row,48);
 }
}
static void frogBody(Hull h,bool head,float breath){
 int rows=head?103:137,cols=134;
 int samples=head?rows+3*(rows-75):rows;
 Pt strip[2][135];
 for(int j=0;j<=samples;j++){
  float station=(head&&j>75)?75.f+(j-75)*.25f:j;
  float t=station/rows;
  float a=PI*(t-.5f);
  Pt *row=strip[j&1];
  for(int i=0;i<=cols;i++){
   float b=TAU*i/cols,side=fabsf(sinf(b)),height=cosf(b);
   Surface q=pearl(h,a,b);
   float grain=noise(49*b,t*148);
   float tex=noise(t*22,6*b);
   float g=sat(.14f+.47f*tex+.33f*grain+.18f*height);
   V c=mix(cl(0x107d32),cl(0xadd832),g);
   V n=unit(plus(plus(q.n,q.t,.214f*(grain-.5f)),q.b,.117f*(ran(i,(int)station)-.5f)));
   if(head){
    float u=sinf(a),rho=max(0,cosf(a));
    float y=rho*height,z=rho*sinf(b);
    q.p=place(h.frame,frogSnout(u,y,z));
    float scale=lerp(rho,.187f+.961f*(1-u),sm(.183f,.937f,u));
    float jaw=(y+(.369f+.126f*sinf(a+.21f))*scale)/max(.397f,rho);
    float bend=frogBend(u);
    float slope=(frogBend(u+.001f)-frogBend(u-.001f))/.002f;
    float ny=y/(.206f-.45f*bend);
    V normal=unit(dir(h.frame,v((u+slope*ny*(.75f+.45f*y))/.333f,ny,z/.293f)));
    n=unit(plus(normal,sub(n,q.n),1-sm(.944f,.998f,u)));
    c=mix(c,cl(0x79bc30),sm(.94f,.999f,u)*.74f);
    c=mix(cl(0xffedb8),c,sm(-.116f,.039f,jaw));
    c=mix(c,cl(0x1a471d),bell(jaw/.072f)*.94f);
    c=mix(c,cl(0xa2d14b),sm(.63f,.97f,u)*.49f);
   }else{
    float h1=height+.126f-.163f*sinf(t*9.1f);
    float stripes=wav(52*t+.33f*sinf(13*b)+.21f*tex);
    V sideC=mix(cl(0x143b8c),cl(0xffdd66),sm(.55f,.78f,stripes));
    c=mix(c,sideC,sm(.14f,-.061f,h1)*sm(-.746f,-.552f,height));
    c=mix(c,cl(0xe4e7c5),sm(-.531f,-.776f,height));
    c=mix(c,cl(0xe2ef9a),sm(.933f,.987f,noise(25*t,13*b)));
   }
   row[i]=vertex(q.p,n,c,.334f,.069f);
  }
  if(j)mesh(strip[1-(j&1)],row,cols);
 }
}
static void vocalSac(Basis hb,float inflate){
 V origin=pos(hb,-.037f,-.153f-.154f*inflate,.001f);
 Basis b=hb;b.o=origin;
 b.o=plus(b.o,hb.x,.049f*inflate);
 float l=.227f+.055f*inflate;
 Hull h=hull(b,l,.098f+.189f*inflate,.186f+.061f*inflate);
 Pt strip[2][141];
 for(int j=0;j<=72;j++){
  float a=PI*(j/72.f-.5f);
  Pt *row=strip[j&1];
  for(int i=0;i<=140;i++){
   float t=TAU*i/140;
   Surface q=pearl(h,a,t);
   float top=dot(q.n,hb.y);
   q.p=plus(q.p,b.x,inflate*(.063f-.11f*sm(-.94f,.91f,top)));
   float thin=sm(.19f,.966f,inflate);
   V c=mix(cl(0xa2bc6b),cl(0xe2e898),thin);
   float fleck=fbm(13*t,14*a);
   float lines=sm(.031f,.092f,fabsf(fleck-.57f));
   c=mix(c,cl(0xb69669),.113f*(1-lines));
   c=mul(c,.87f+fleck*.21f);
   V lit=shade(c,q.n,.264f,.36f);
   lit=plus(lit,cl(0xe2fcd4),.153f*thin*bell(q.n.y/.49f)*q.n.z*q.n.z);
   lit=mul(lit,.95f-.39f*sm(.04f,.83f,q.n.y));
   lit=plus(lit,cl(0xacd0ba),.19f*pow4(1-sat(q.n.z))*thin);
   /* Approximate the shadow under the jaw from the same deformed
    * surface that defines its profile. The throat can retract freely. */
   V off=sub(q.p,hb.o);
   float x=dot(off,hb.x)/.333f,z=dot(off,hb.z)/.293f;
   float bend=frogBend(x);
   float y=(dot(off,hb.y)+.75f*bend)/(.206f-.45f*bend);
   float distance=sqrtf(x*x+y*y+z*z)-1;
   float occlusion=sm(.321f,-.022f,distance);
   lit=mix(lit,cl(0x46536a),occlusion*(.591f+.213f*thin));
   lit=mul(lit,1-.179f*sm(.037f,-.01f,distance));
   row[i]=screen(q.p,lit);
  }
  if(j)mesh(strip[1-(j&1)],row,140);
 }
}
/* Taper both arm surfaces into the same elbow cap. */
static float elbowRadius(float r,float distance){
 float cap=sqrtf(max(.000001f,.058f*.058f-distance*distance));
 return lerp(r,cap,sm(.049f,.009f,distance));
}
static void frogLimb(V a,V m,V d,float ra,float rb,V start,V end,bool elbow){
 Pt rows[2][41];V side=segment(a,m).z;
 for(int i=0;i<=51;i++){
  float t=i/51.f;
  V p=bez(a,m,d,t),tangent=unit(sub(mix(m,d,t),mix(a,m,t)));
  V h=unit(cross(side,tangent));side=unit(cross(tangent,h));
  float r=lerp(ra,rb,t)+.011f*bell((t-.28f)/.27f);
  float near=elbow?sm(.054f,.007f,norm(sub(p,a))):0;
  if(elbow)r=elbowRadius(r,norm(sub(p,a)));
  Pt *row=rows[i&1];
  for(int j=0;j<=40;j++){
   float az=TAU*j/40;
   V n=plus(mul(h,cosf(az)),side,sinf(az));
   float g=noise(15*t,az*3),f=noise(43*t,az*12);
   V nn=unit(plus(n,tangent,.151f*(g-.42f)));
   V q=plus(p,n,r*(.991f+.021f*f));
   if(near>0)nn=unit(mix(nn,unit(sub(q,a)),near));
   V c=mix(start,end,t);
   c=mix(c,cl(0xefe375),.29f*sm(.43f,.96f,g)*sm(.32f,.89f,n.y));
   c=mul(c,.89f+.20f*f);
   row[j]=vertex(q,nn,c,.32f,.057f);
  }
  if(i)mesh(rows[1-(i&1)],row,40);
 }
}
static void frogFoot(V wrist,int s,bool rear,float t){
 V orange=cl(0xf16b12),toe=cl(0xff9639);
 float z=rear?.135f:.326f;
 for(int i=0;i<4;i++){
  float f=(i-1.5f)/1.5f;
  float x=wrist.x+(rear?-.054f:.11f)+.148f*f;
  float zz=s*(z+.161f-.082f*f*f);
  V touch=plus(frogLeaf(x,zz,t),Yaxis,.012f);
  disk(plus(touch,Zaxis,.016f),.032f,.019f,cl(0x06281d),.63f,false,false);
  V middle=plus(mix(wrist,touch,.49f),Yaxis,.036f+.016f*ran(i,11));
  tube(wrist,middle,touch,.017f,.0106f,orange,toe,.34f,11,9);
  ellipsoid(turn(at(touch),-.106f,.33f*f,0),.031f,.016f,.027f,cl(0xff7919),.43f,11);
 }
}
/* A rounded deltoid emerges from inside the rib cage. The first ring
 * sits well under the skin, so the arm cannot reveal an open end. */
static float armRadius(float t){
 return .009f+.083f*sm(-.088f,.291f,t)-.042f*sm(.231f,1.f,t);
}
static void frogShoulder(Basis body,int s,V elbow,V green,V lime){
 V start=pos(body,.309f,.054f,.112f*s);
 V top=pos(body,.393f,.017f,.286f*s);
 V muscle=pos(body,.108f,-.139f,.356f*s);
 V side=unit(mul(body.z,s));
 Pt rings[2][61];
 for(int i=0;i<=85;i++){
  float t=i/85.f;
  V p=cubic(start,top,muscle,elbow,t);
  V velocity=mul(sub(bez(top,muscle,elbow,t),bez(start,top,muscle,t)),3);
  V tangent=unit(velocity);
  V h=unit(cross(side,tangent));side=unit(cross(tangent,h));
  float r=elbowRadius(armRadius(t),norm(sub(p,elbow)));
  float near=sm(.056f,.007f,norm(sub(p,elbow)));
  float dr=(armRadius(t+.001f)-armRadius(t-.001f))/.002f/max(.021f,norm(velocity));
  Pt *row=rings[i&1];
  for(int j=0;j<=60;j++){
   float a=TAU*j/60;
   V radial=plus(mul(h,cosf(a)),side,sinf(a));
   float g=noise(12*t,3*a),f=noise(44*t,12*a);
   g=lerp(g,noise(12*t,0),sm(5.837f,TAU,a));f=lerp(f,noise(44*t,0),sm(5.934f,TAU,a));
   V n=unit(plus(radial,tangent,-dr+.121f*(g-.5f)));
   V q=plus(p,radial,r*(.994f+.012f*f));
   if(near>0)n=unit(mix(n,unit(sub(q,elbow)),near));
   V c=mix(green,lime,sm(.192f,.97f,t));
   c=mix(c,cl(0x8cc533),.661f*sm(.516f,.151f,t));
   c=mix(c,cl(0xefe375),.284f*sm(.43f,.9f,g)*sm(.37f,.938f,n.y));
   c=mul(c,.916f+.161f*f);
   row[j]=vertex(q,n,c,.281f,.057f);
  }
  if(i)mesh(rings[1-(i&1)],row,60);
 }
}
static void frogLeg(Basis body,Basis head,int s,bool rear,float t){
 V C=cl(0x428928),D=cl(0x84b134);
 V shoulder=rear?pos(body,-.345f,-.047f,s*.17f):pos(body,.306f,.018f,s*.20f);
 V knee=rear?pos(body,-.65f,.123f,s*.303f):pos(body,.037f,-.203f,s*.307f);
 float x=rear?-.512f:.267f;
 V wrist=plus(frogLeaf(x,s*(rear?.144f:.296f),t),Yaxis,.053f);
 if(rear){
  V ankle=plus(frogLeaf(-.762f,s*.198f,t),Yaxis,.072f);
  V mid=plus(mix(knee,wrist,.53f),Yaxis,.019f);
  frogLimb(knee,mid,wrist,.107f,.052f,C,D,false);
  frogLimb(ankle,plus(ankle,Xaxis,.107f),wrist,.044f,.042f,C,cl(0x314c3c),false);
  orb(ankle,.044f,C,.17f,9);
  Basis femur=along(knee,shoulder,Yaxis);
  femur.o=mix(shoulder,knee,.53f);
  ellipsoid(femur,.277f,.127f,.107f,C,.324f,24);
  orb(knee,.107f,C,.29f,16);
 }else{
  frogShoulder(body,s,knee,C,D);
  orb(knee,.058f,D,.31f,24);
  frogLimb(knee,plus(mix(knee,wrist,.65f),Yaxis,.061f),wrist,.052f,.029f,D,C,true);
 }
 orb(wrist,rear?.052f:.039f,cl(0xd78622),.31f,11);
 frogFoot(wrist,s,rear,t);
}
void monsoon_shot(void){
 float t=T;
 float call=sm(.083f,.222f,t)-sm(.339f,.418f,t)+.93f*(sm(.48f,.594f,t)-sm(.676f,.75f,t));
 float blink=sm(.388f,.416f,t)-sm(.426f,.469f,t)+sm(.815f,.843f,t)-sm(.85f,.901f,t);
 float dart=.42f+.46f*sin(5*t)-.97f*sm(.493f,.554f,t);
 initCamera(5.28f,1.155f+.093f*sm(.026f,.782f,t),.37f,6.13f);
 lens.view=v(-.127f+.091f*t,.013f+.044f*sin(6*t),0);
 lens.vignette=.34f;
 setLight(v(-.48f,.76f,.59f),v(.95f,.89f,.68f),v(.29f,.36f,.527f),v(.75f,.37f,-.43f),v(.42f,.78f,1.04f));
 sky(cl(0x06182d),cl(0x22204f),cl(0x0d5257),v(.13f,.32f,.41f),1.07f,.77f);
 bokeh(174,147,cl(0x355d67),cl(0x00a8b4),.33f,.226f,.42f,.27f);
 rep(i,46){
  float x=sran(i,228)*2.57f,y=sran(i,32)*1.72f;
  V p=v(x,y,-2.1f),q=v(x+.421f,y+.64f,-2.04f),r=v(x+1.03f+.121f*cos(6*t+i),y+.84f,-2.32f);
  blade(p,q,r,v(-.162f,.266f,.03f),cl(0x183645),cl(0x086451),.41f,.63f,21);
 }
 veil(2,.078f,-1000);
 bokeh(119,98,cl(0x79c8be),cl(0x9197f5),.14f,.32f,.25f,.33f);
 frogLeafDraw(t);
 float y=.029f*sin(7.5f*t);
 Basis body=turn(at(v(-.181f,y-.044f+.046f*call,0)),.277f+.064f*call,-.25f,0);
 Basis head=turn(at(pos(body,.431f,.093f+.056f*call,0)),.013f+.123f*call,-.596f+.135f*dart,-.043f);
 for(int s=-1;s<=1;s+=2){
  frogLeg(body,head,s,false,t);
  frogLeg(body,head,s,true,t);
 }
 frogBody(hull(body,.585f,.287f,.289f),false,call);
 vocalSac(head,call);
 frogBody(hull(head,.333f,.206f,.293f),true,call);
 for(int s=-1;s<=1;s+=2){
  frogEye(head,s,blink,dart);
  frogNostril(head,s);
 }
 rep(i,54){
  float a=rr(i,53,-.49f,1.37f),b=rr(i,54,-.72f,.98f);
  Surface f=pearl(hull(body,.585f,.287f,.289f),-a,b);
  frogDrop(plus(f.p,f.n,.006f),rr(i,12,.003f,.013f),.93f);
 }
 rep(i,856){
  float tt=fract(t*rr(i,8,1.04f,1.66f)+ran(i,83));
  float z=rr(i,3,-2.988f,1.28f),x=2.45f*sran(i,841)-tt*.52f;
  V a=v(x,1.63f-tt*3.31f,z),d=add(a,v(.012f,.077f,.0001f));
  thread(a,d,.00148f,.00039f,cl(0xb8fcef),cl(0x6593bc),.21f+.17f*ran(i,6));
 }
 rep(i,38){
  float a=t-ran(i,34);
  if(a<0||a>.126f)continue;
  float x=sran(i,11)*1.67f,z=sran(i,76)*.411f;
  if((x<.594f&&x>-.875f)||x>1.6f)continue;
  V p=frogLeaf(x,z,t);
  rep(k,13){
   float f=a*7.94f;
   V q=add(p,v(.133f*f*sran(i,k),.73f*f*(1-f)*ran(k,3),.131f*f*sran(i,k+481)));
   disk(q,rr(i,k,.002f,.0068f),.00081f,cl(0xc0fff3),sm(1,.7f,f)*.67f,true,false);
  }
 }
 expose();
}
