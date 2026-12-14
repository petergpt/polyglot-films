#include "field.h"
#include "lens.h"
#include "forms.h"

/* Dawn on the ridge. Layered firs and wind-blown mist are separated
 * from the buck by a long lens. The neck raises the antler roots with it. */
static float hartHill(float x){
 return -.819f+.061f*cosf(x*1.6f+.34f)-.047f*x+.018f*sinf(x*5.21f);
}
static inline void hartLayer(float x,float y,float scale,float lean,V c,int seed,float warmth){
 float sx=x+lean*scale,sy=y+scale;
 int n=38;
 Pt base=flatpoint(x,y,4,c),top=flatpoint(sx,sy,4,c);
 fibre(base,top,.0068f*scale*H,.00022f*scale*H,1);
 for(int j=0;j<n;j++){
  float u=(j+.056f*ran(j,seed))/n;
  float z=1-u;
  float rx=x+lean*scale*u+.001f*sran(j,seed);
  float ry=y+scale*u;
  for(int side=-1;side<=1;side+=2){
   int k=seed+side*j*5;
   float width=scale*(.013f+.144f*powf(z,.74f))*rr(k,1,.58f,1.2f);
   float drop=scale*(rr(k,2,.005f,.043f)+.052f*z);
   V a=mul(c,rr(k,4,.82f,1.02f));
   float sx=rx+side*width,sy=ry-drop;
   Pt l=flatpoint(rx,ry,4.04f,a);
   Pt r=flatpoint(sx,sy,4.1f,a);
   Pt b=flatpoint(rx,ry-.071f*scale,4.03f,a);
   tri(l,r,b);
   for(int m=0;m<9;m++){
    float t=(m+.25f)/9;
    float h=lerp(rx,sx,t),p=lerp(ry,sy,t)-.018f*scale;
    V tip=plus(a,cl(0xf5bd81),warmth*pow4(ran(k,m+8)));
    fibre(flatpoint(h,p,4.12f,a),flatpoint(h+side*width*.32f,p+scale*rr(k,21+m,-.048f,.054f),4.12f,tip),scale*.0036f*H,.17f,.88f);
   }
  }
 }
}
static void hartForest(float cam,float sunx,float suny){
 rep(j,H){
  float y=1-(j+.5f)*px;
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   float h=y-.047f*noise(x*2,y*3);
   float d=len(x-sunx,y-suny);
   V c=mix(cl(0xffcb7b),cl(0x845054),sm(.09f,1.10f,h));
   c=mix(c,cl(0x3d3d41),sm(-.01f,-.93f,h));
   float clouds=fbm(x+.74f+T*.081f,y*6.3f+2.4f);
   c=plus(c,cl(0xffd289),.815f*bell(d/.67f)+.106f*clouds);
   c=plus(c,cl(0xff9a53),.338f*bell(d/.219f));
   c=plus(c,cl(0xfff3c5),2.03f*sm(.133f,.123f,d));
   film[j*W+i]=(Pixel){c,-1000};
  }
 }
 rep(k,4){
  rep(i,W){
   float x=(i+.5f-W*.5f)*px+cam*(.17f+.33f*k);
   float y=.42f-.155f*k+.331f*(fbm(1.51f*x+22.6f*k,37+k)-.58f)+.11f*cosf(x*3+k)+.34f*pow4(.56f*x);
   float addgl=.23f*bell((x-sunx)/.62f);
   V c=plus(mix(cl(0xb97259),cl(0x453149),.25f*k),cl(0xffb852),addgl);
   for(int j=max(0,H*.5f*(1-y));j<H;j++){
    float yy=1-(j+.5f)*px;
    float haze=sm(y,y-.28f,yy);
    V e=plus(c,cl(0xf9bf78),.224f*haze);
    film[j*W+i]=(Pixel){mix(film[j*W+i].col,e,.32f+.125f*k),-1000};
   }
  }
 }
 rep(layer,3){
  int count=layer==0?99:layer==1?57:29;
  rep(i,count){
   int k=layer*233+i*7;
   float x=2.32f*sran(k,133)-cam*(.48f+.55f*layer);
   float s=rr(k,951,.22f,.78f)+.16f*layer+.29f*pow4(.57f*x);
   float y=-.364f-.169f*layer;
   float d=bell((x-sunx)/.61f);
   if(layer>0)s*=1-.55f*d;
   V c=mix(cl(0x352536),cl(0xa36951),.54f-.226f*layer+.49f*d);
   hartLayer(x,y,s,.054f*sran(k,228),c,4821+k,.063f);
  }
  veil(1,.006f-layer*.0015f,-1000);
  rep(j,H){
   float y=1-(j+.5f)*px;
   rep(i,W){
    int k=j*W+i;
    float x=(i+.5f-W*.5f)*px+T*(.12f+.033f*layer),d=x-sunx;
    float n=noise(2*x-3,8*y+layer*2);
    float mist=sm(.28f,-.27f,y+n*.17f)*sm(-1.1f,-.36f,y)*(.22f+.45f*n);
    V c=mix(cl(0xdf946e),cl(0xffd998),bell(d/.96f));
    film[k].col=mix(film[k].col,c,mist*(.88f-.11f*layer));
   }
  }
 }
 rep(j,H){
  float y=1-(j+.5f)*px;
  rep(i,W){
   int k=j*W+i;
   float x=(i+.5f-W*.5f)*px;
   float d=len(x-sunx,y-suny);
   float r=sunx-x-(suny-y)*.81f;
   float n=noise(r*12+T*.42f,43);
   float ray=pow4(n)*sm(.93f,.0f,fabsf(r))*.23f;
   float sun=sm(.129f,.118f,d)*1.64f+.27f*bell(d/.31f);
   film[k].col=plus(film[k].col,cl(0xffdda0),sun+ray);
  }
 }
 for(int i=0;i<8;i++){
  int s=i&1?1:-1;
  float x=s*(1.465f+rr(i,67,-.04f,.49f))-cam*1.75f;
  V c=mix(cl(0x362631),cl(0x6f4036),ran(i,61));
  hartLayer(x,-.93f,rr(i,11,1.53f,2.57f),.039f*sran(i,84),c,39281+i,.129f);
 }
 veil(1,.0061f,-1000);
}
static void hartAntler(Basis b,int s){
 float width=s>0?1.05f:.96f,tilt=s>0?.045f:-.049f;
 b=turn(b,tilt,0,0);
 V p[7]={pos(b,-.036f,.074f,.059f*s),pos(b,-.077f,.154f,.094f*s),pos(b,-.146f,.231f,.176f*s),pos(b,-.208f,.328f,.244f*s),pos(b,-.233f,.421f,.279f*s),pos(b,-.268f,.491f,.301f*s),pos(b,-.247f,.561f,.31f*s)};
 V bark=cl(0x261b1a),tip=cl(0xae7745);
 for(int i=0;i<6;i++){
  float a=i/6.f,f=(i+1)/6.f,r=lerp(.019f,.002f,powf(a,1.51f)),q=lerp(.019f,.002f,powf(f,1.51f));
  V mid=plus(mix(p[i],p[i+1],.5f),b.x,-.008f);
  tube(p[i],mid,p[i+1],r,q,bark,mix(bark,tip,a*a),.13f,5,11);
  orb(p[i],r,bark,.07f,7);
  rep(j,8){
   V dir=unit(v(sran(j,4),sran(j,8),sran(j,13)));
   V c=mul(bark,rr(i,j,.77f,1.23f));
   thread(plus(p[i],dir,r),plus(p[i+1],dir,q),.0009f,.00051f,c,c,.72f);
  }
 }
 rep(k,6){
  V start=p[k==0?1:k==1?2:k==2?3:k==3?4:5];
  V delta[6]={v(.171f,.013f,.022f),v(.114f,.127f,.013f),v(.099f,.146f,-.026f),v(.079f,.168f,-.079f),v(-.092f,.133f,-.026f),v(.112f,.063f,.058f)};
  V d=delta[k];d.x*=width;d.z*=s;d.y*=rr(k,s,.87f,1.13f);
  V end=add(start,dir(b,d)),mid=add(mix(start,end,.56f),dir(b,v(.018f*sran(k,33),-.031f,.008f*s)));
  tube(start,mid,end,k<3?.0131f:.010f,.00071f,bark,tip,.15f,14,9);
 }
 rep(j,9){
  float x=j/9.f;
  V origin=mix(p[0],p[1],x*.43f);
  orb(origin,.023f-.006f*x,cl(0x493125),.18f,8);
 }
}
static void hartPelt(Hull h,V base,V high,float size,int n,int seed){
 solid(h,base,.016f,.03f,24);
 rep(i,n){
  float a=asinf(2*(i+.5f)/n-1);
  Surface q=pearl(h,a,i*2.39996323f);
  if(q.n.z<-.244f)continue;
  float t=rr(seed,i,.58f,1.19f);
  V dir=unit(v(-.33f+.37f*sran(i,13),-.88f+.41f*sran(i,9),-.13f));
  V root=q.p;
  V end=plus(plus(root,q.n,size*t*.47f),dir,t*size);
  V c=mix(base,high,sat(dot(q.n,lens.rim)*.97f*t+.17f*ran(i,43)));
  V bright=shade(c,q.n,.051f,.11f);
  thread(root,end,.00169f,.00019f,mul(bright,.67f),bright,.93f);
 }
}
/* Every ring has a centre, a dorsoventral radius and a lateral radius.
 * Catmull-Rom interpolation of all three keeps the outlines and normals
 * continuous from the croup to the poll, even with the head down. */
typedef struct {V o,r,w;} HartRing;
static V hartCurve(V a,V b,V c,V d,float f){
 V m=mul(sub(c,a),.5f),n=mul(sub(d,b),.5f);
 return plus(plus(mix(b,c,s3(f)),m,f*(1-f)*(1-f)),n,-f*f*(1-f));
}
static HartRing hartInterp(const HartRing *shape,int count,float g){
 int i=(int)min(count-2,floorf(g));
 float f=g-i;
 HartRing a=shape[i?i-1:i],b=shape[i],c=shape[i+1],d=shape[(int)min(count-1,i+2)];
 return (HartRing){hartCurve(a.o,b.o,c.o,d.o,f),hartCurve(a.r,b.r,c.r,d.r,f),hartCurve(a.w,b.w,c.w,d.w,f)};
}
static HartRing hartSection(V dorsal,V ventral,float breadth,float sweep){
 return (HartRing){mix(dorsal,ventral,.5f),mul(sub(dorsal,ventral),.5f),mul(unit(v(-sweep,0,1)),breadth)};
}
static HartRing hartLink(float x,float y,float z,float r,float w){
 return (HartRing){v(x,y,z),v(r,0,0),v(0,0,w)};
}
static V hartRingP(HartRing h,float a){
 return plus(plus(h.o,h.r,cosf(a)),h.w,sinf(a));
}
static void hartLoft(Basis b,HartRing *shape,int count,int type,int s,float wind){
 bool body=type==0,tail=type==3;
 int rows=body?172:tail?40:89,cols=body?82:tail?23:28;
 int tufts=body?142:tail?29:27;
 Pt rings[2][89];
 /* Complete the skin before covering it with translucent fibres. */
 for(int pass=0;pass<2;pass++)for(int i=0;i<=rows;i++){
  float t=(float)i/rows,g=t*(count-1);
  HartRing h=hartInterp(shape,count,g);
  HartRing l=hartInterp(shape,count,max(0,g-.016f)),r=hartInterp(shape,count,min(count-1,g+.016f));
  Pt *strip=rings[i&1];
  float mane=body?sm(.526f,.714f,t)*sm(.986f,.799f,t):0;
  float pulse=body?1:sm(.61f,.142f,t);
  for(int j=pass?cols+1:0;j<=(pass?cols+tufts:cols);j++){
   int k=i*673+j+type*12911;
   bool tuft=j>cols;
   float f=tuft?ran(k,94):(float)j/cols,a=TAU*f;
   V center=hartRingP(h,a);
   V flow=unit(sub(hartRingP(r,a),hartRingP(l,a)));
   V around=plus(mul(h.w,cosf(a)),h.r,-sinf(a));
   V n=unit(dir(b,cross(around,flow)));
   if(tuft&&n.z<-.21f)continue;
   V p=place(b,center);
   float outer=cosf(a);
   float grain=noise(63*t,19*f+.06f*sinf(37*t));
   float dapple=noise(15*t+1.69f,9*f);
   float ginger=(.376f+.191f*dapple+.119f*grain+.034f*outer)*pulse;
   V c=mix(cl(0x40221f),cl(0x7a442a),ginger);
   if(body){
    float heart=sm(.23f,.61f,t)*sm(.851f,.679f,t);
    float pale=sm(-.41f,-.969f,outer)*sm(.216f,.38f,t)*sm(.582f,.374f,t);
    c=mix(c,cl(0x9c6947),.31f*pale);
    c=mix(c,cl(0x482620),.48f*heart);
    c=mix(c,cl(0x321e1e),.627f*mane);
    c=mix(c,cl(0xb67d51),sm(.247f,.093f,t)*sm(.011f,-.64f,outer)*.48f);
   }else if(tail){
    c=mix(cl(0x52291d),cl(0xcd9564),sm(-.19f,.68f,outer)*.83f+.12f*t);
   }else{
    c=mix(c,cl(0x251920),sm(.209f,.877f,t));
    if(s<0)c=mul(c,.539f+.263f*sm(.386f,.08f,t));
   }
   float edge=sm(.447f,.982f,dot(n,lens.rim));
   c=mix(c,cl(0xbf834b),.649f*edge);
   V lit=shade(c,n,.028f,.073f);
   lit=mul(lit,.833f+.16f*grain+.112f*dapple);
   if(!tuft){strip[j]=screen(p,lit);continue;}
   float length=body?.013f+.027f*mane+.003f*sm(-.41f,-.94f,outer):tail?.021f:.0028f+.015f*pulse;
   length*=rr(k,236,.429f,1.147f);
   V axis=dir(b,flow);
   V grainDir=body?unit(plus(mul(axis,-.68f-.312f*outer),Yaxis,-.797f+.284f*outer)):axis;
   grainDir=plus(grainDir,Xaxis,.11f*sran(k,5)+.139f*wind*mane);
   V q=plus(plus(p,n,.394f*length),grainDir,.491f*length);
   V end=plus(plus(p,grainDir,length),n,length*rr(k,83,.051f,.32f));
   V col=mul(lit,rr(k,16,.654f,1.22f));
   col=plus(col,cl(0xffbc5f),.297f*edge*ran(k,14));
   hair(p,q,end,body?.00193f:.00169f,.00019f,mul(col,.79f),col,.934f,2);
  }
  if(i&&!pass)mesh(rings[1-(i&1)],strip,cols);
 }
}
static void hartLeg(Basis b,int s,bool hind,float lift,float breath,float wind){
 /* All hoof coordinates come from the static ridge. Upper joints travel
  * backward under the lifted rack and open a little with each breath. */
 float z=s*(hind?.102f:.084f);
 float target=hind?-.367f-.058f*s:.309f-.044f*s;
 V anchor=pos(b,target,0,z);
 float bottom=(hartHill(anchor.x)*(1-anchor.z/6.7f)-anchor.y-.013f)/b.y.y;
 float fetlock=bottom+.075f;
 float loadX=-.009f*lift+.004f*breath;
 float stifle=-.275f-.032f*s+loadX;
 float hock=target-.014f;
 float knee=target-.021f+.32f*loadX;
 HartRing rear[]={
  hartLink(-.321f+loadX,.113f,z*.202f,.032f,.019f),
  hartLink(-.331f+loadX,.036f,z*.483f,.099f,.062f),
  hartLink(-.335f+loadX,-.039f,z*.607f,.114f,.08f),
  hartLink(-.311f+loadX-.011f*s,-.111f,z*.713f,.096f,.073f),
  hartLink(stifle-.005f,-.157f,z*.885f,.075f,.055f),
  hartLink(stifle-.005f,-.197f+.008f*lift,z,.052f,.041f),
  hartLink(lerp(stifle,hock,.318f),-.241f,z,.042f,.034f),
  hartLink(lerp(stifle,hock,.803f),-.301f,z,.027f,.023f),
  hartLink(hock,-.347f,z,.022f,.021f),
  hartLink(hock-.008f,-.376f,z,.0159f,.016f),
  hartLink(target-.035f,fetlock+.029f,z,.0123f,.0123f),
  hartLink(target-.033f,fetlock,z,.0173f,.0157f),
  hartLink(target-.014f,bottom+.032f,z,.013f,.014f),
  hartLink(target-.005f,bottom+.022f,z,.0147f,.017f)
 };
 float sh=.272f+loadX;
 float elbow=.241f+loadX-.032f*s;
 HartRing front[]={
  hartLink(sh-.091f,.113f,z*.393f,.038f,.028f),
  hartLink(sh-.05f,.069f,z*.718f,.079f,.062f),
  hartLink(sh-.011f,-.012f,z*.782f,.096f,.072f),
  hartLink(sh+.007f,-.084f,z*.918f,.074f,.058f),
  hartLink(lerp(sh,elbow,.358f),-.141f,z,.071f,.053f),
  hartLink(elbow+.015f,-.194f+.009f*lift,z,.05f,.04f),
  hartLink(lerp(elbow,knee,.474f),-.251f,z,.032f,.028f),
  hartLink(lerp(elbow,knee,.863f),-.319f,z,.0185f,.018f),
  hartLink(knee,-.363f,z,.0217f,.019f),
  hartLink(knee-.001f,-.39f,z,.0155f,.016f),
  hartLink(target-.032f,fetlock+.022f,z,.0135f,.012f),
  hartLink(target-.031f,fetlock,z,.017f,.0157f),
  hartLink(target-.015f,bottom+.034f,z,.014f,.014f),
  hartLink(target-.007f,bottom+.022f,z,.013f,.015f)
 };
 hartLoft(b,hind?rear:front,14,hind?1:2,s,wind);
 for(int k=-1;k<=1;k+=2){
  Basis hoof=turn(shift(b,target+.003f,bottom+.015f,z+.011f*k),-.207f,-.089f*k,0);
  ellipsoid(hoof,.032f,.019f,.0119f,cl(0x18151b),.064f,10);
 }
}
static void hartTorso(Basis b,V skull,float rise,float call,float yaw,float inhale,float wind){
 V relative=sub(skull,b.o);
 V poll=v(dot(relative,b.x),dot(relative,b.y),dot(relative,b.z));
 float r=rise,p=call,loadX=-.009f*r+.004f*inhale;
 float up=.014f*r+.005f*p;
 float sw=.01f*inhale;
 V back=v(.146f+loadX,.184f+up,0);
 V breast=v(.342f+loadX,-.153f+.008f*r-.71f*sw,0);
 V axis=unit(v(.97f-.595f*r,.073f+.849f*r,.157f*yaw));
 V span=unit(v(-axis.y,axis.x,0));
 V nape=plus(poll,span,.082f),chin=plus(poll,span,-.081f);
 V d1=add(back,v(.157f-.081f*r,.017f+.012f*r,0));
 V d2=plus(nape,axis,-.222f+.067f*r);
 V v1=add(breast,v(.175f-.009f*r,.072f+.059f*r,0));
 V v2=plus(chin,axis,-.167f+.012f*p);
 HartRing rings[14]={
  hartSection(v(-.474f,.017f,0),v(-.474f,.015f,0),.001f,0),
  hartSection(v(-.461f,.079f,0),v(-.46f,-.053f,0),.074f,0),
  hartSection(v(-.409f,.136f,0),v(-.393f,-.109f,0),.129f,0),
  hartSection(v(-.302f+loadX,.163f,0),v(-.284f,-.132f,0),.159f,0),
  hartSection(v(-.201f+loadX,.151f,0),v(-.196f,-.107f,0),.139f,0),
  hartSection(v(-.103f+loadX,.139f,0),v(-.086f,-.124f-sw*.461f,0),.141f,0),
  hartSection(v(.033f+loadX,.163f+.621f*up,0),v(.059f+loadX,-.158f-sw,0),.16f+sw,0),
  hartSection(back,v(.187f+loadX,-.174f-.71f*sw+.006f*r,0),.173f+sw,0),
  hartSection(cubic(back,d1,d2,nape,.143f),breast,.161f+.741f*sw,.017f*yaw)
 };
 for(int i=9;i<14;i++){
  float g=(i-8)/5.f;
  V d=cubic(back,d1,d2,nape,.143f+.857f*g);
  V v0=cubic(breast,v1,v2,chin,g);
  float mane=.013f*bell((g-.264f)/.317f);
  rings[i]=hartSection(d,v0,.153f-.081f*g+mane,sm(.02f,.99f,g)*.358f*yaw);
 }
 hartLoft(b,rings,14,0,1,wind);
}
static void hartTail(Basis b,float wind){
 float flick=.63f*bell((T-.221f)/.057f)+bell((T-.791f)/.063f);
 float sweep=.021f*wind+.028f*flick;
 HartRing plume[]={
  hartLink(-.402f,.103f,0,.024f,.022f),
  hartLink(-.448f,.091f,.003f,.034f,.035f),
  hartLink(-.481f,.06f,.005f,.029f,.043f),
  hartLink(-.496f-.016f*flick,.009f+.026f*flick,.019f+sweep,.028f,.044f),
  hartLink(-.499f-.044f*flick,-.044f+.031f*flick,.041f+1.96f*sweep,.019f,.027f),
  hartLink(-.491f-.068f*flick,-.074f+.057f*flick,.048f+2.4f*sweep,.002f,.007f)
 };
 hartLoft(b,plume,6,3,1,wind);
}
static void hartEar(Basis skull,float s,float lift){
 float twitch=bell((T-.168f-.024f*s)/.059f)+bell((T-.853f+.014f*s)/.045f);
 float listen=.37f*sin(8*T+.77f*s)+twitch;
 V root=pos(skull,-.043f,.049f,.058f*s);
 float x=s>0?-.173f-.031f*twitch:.038f+.021f*listen;
 V tip=pos(skull,x,(s>0?.094f:.181f)-.051f*twitch+.007f*lift,s*(.176f+.038f*listen));
 V elbow=add(mix(root,tip,.547f),dir(skull,v(-.019f,.018f,.021f*s)));
 Pt ring[2][37];
 for(int pass=0;pass<2;pass++)for(int i=0;i<=37;i++){
  float u=i/37.f;
  V p=bez(root,elbow,tip,u);
  V tangent=unit(sub(mix(elbow,tip,u),mix(root,elbow,u)));
  V bowl=unit(dir(skull,v(.459f+.29f*twitch,.334f+s*.115f,-.068f*s+.719f)));
  V width=unit(cross(tangent,bowl));
  bowl=unit(cross(width,tangent));
  V normal=bowl;
  float r=.042f*powf(max(.00001f,sinf(PI*(.086f+.914f*u))),.74f)*(1-.206f*u);
  Pt *row=ring[i&1];
  for(int j=0;j<=36;j++){
   float a=TAU*j/36,f=cosf(a),w=sinf(a);
   V q=plus(plus(p,width,r*w),bowl,r*(.341f*f+.491f*w*w));
   V n=unit(plus(mul(normal,f),width,.317f*w-.853f*f*w));
   V c=mix(cl(0x5c3525),cl(0xb5744a),sm(.11f,.567f,f)*sm(.91f,.56f,fabsf(w)));
   c=mix(c,cl(0x312320),sm(.738f,.995f,u));
   row[j]=vertex(q,n,c,.032f,.131f);
   if(pass&&j%2==0){
    V end=plus(plus(q,tangent,.013f*ran(i,j)),n,.006f*ran(j,i));
    V col=shade(c,n,.012f,.063f);
    thread(q,end,.00097f,.00018f,col,tint(col,.063f),.88f);
   }
  }
  if(i&&!pass)mesh(ring[1-(i&1)],row,36);
 }
}
static void hartAnimal(float rise,float call,float yaw,float wind){
 V high=cl(0xc58746);
 Basis body=turn(at(v(-.398f,-.202f,.028f)),.019f,-.104f,0);
 V root=pos(body,.316f,.026f,0);
 float phi=.239f+1.078f*rise+.108f*call;
 V throat=add(root,v(.435f*cosf(phi),.433f*sinf(phi),.074f*yaw));
 float breath=.34f*sin(T*10.67f)+.74f*bell((T-.386f)/.14f)-.32f*call;
 float breeze=sin(11*T+wind*4);
 for(int s=-1;s<=1;s+=2){
  hartLeg(body,s,true,rise,breath,breeze);
  hartLeg(body,s,false,rise,breath,breeze);
 }
 hartTorso(body,throat,rise,call,yaw,breath,breeze);
 hartTail(body,breeze);
 float nod=-.589f+.292f*rise+.46f*call+.016f*sinf(T*14);
 Basis skull=turn(at(throat),nod,-yaw,0);
 hartPelt(hull(shift(skull,.043f,.001f,0),.134f,.099f,.084f),cl(0x462b21),high,.012f,1922,82);
 V jaw=pos(skull,.066f,-.027f,0),snout=pos(skull,.263f,-.061f,0);
 tube(jaw,pos(skull,.173f,-.028f,0),snout,.076f,.037f,cl(0x593528),cl(0x2a1e20),.138f,16,18);
 ellipsoid(shift(skull,.251f,-.061f,0),.047f,.039f,.039f,cl(0x38221e),.031f,14);
 V chin=pos(skull,.239f,-.101f-.023f*call,0);
 tube(pos(skull,.061f,-.06f,0),pos(skull,.142f,-.091f-.021f*call,0),chin,.039f,.013f,cl(0x462f2b),cl(0x795337),.069f,12,11);
  orb(chin,.014f,cl(0x543e30),.03f,8);
 ellipsoid(at(snout),.034f,.028f,.04f,cl(0x171622),.48f,14);
 for(int s=-1;s<=1;s+=2){
  V eye=pos(skull,.10f,.013f,.072f*s);
  orb(eye,.015f,cl(0x090d12),.46f,8);
  shine(plus(eye,v(.46f,.32f,.79f),.016f),.009f,cl(0xffb875),1.21f);
  hartEar(skull,s,rise);
  hartAntler(skull,s);
 }
 /* Small eddies of exhaled vapour emerge along the muzzle
  * and disperse upward under their own buoyancy. */
 rep(i,247){
  float age=T-rr(i,248,.414f,.673f);
  if(age<0)continue;
  float k=age*2.87f;
  V source=mix(snout,v(.185f,.212f,.169f),sm(.64f,.83f,T)*sm(.021f,.29f,k));
  V p=add(source,v(.023f+.53f*k+.195f*sran(i,2)*k,-.007f+.22f*k*k-.062f*k+.134f*sran(i,3)*k,.051f+.081f*k));
  float r=.023f+.077f*k*rr(i,12,.64f,1.12f);
  float a=.018f*sm(.009f,.16f,k)*sm(1.19f,.41f,k);
  disk(p,r,r*.85f,cl(0xfff8e6),a,true,false);
 }
}
static void hartGrass(float cam){
 rep(i,9642){
  int k=42+i;
  float x=2.21f*sran(k,8);
  float z=rr(k,277,-.31f,.63f);
  float y=hartHill(x)-.152f*z+rr(i,12,-.35f,.018f);
  V p=v(x,y,z);
  float h=rr(k,4,.079f,.282f)*(.66f+.33f*sm(.32f,1.17f,fabsf(x)));
  float wind=.214f*sinf(3*x+7.1f*T+z*2.2f);
  V q=add(p,v(h*(wind+.39f*sran(k,51)),h,.013f));
  V m=plus(mix(p,q,.59f),Xaxis,-h*.104f);
  float shine=.28f+.72f*sm(-.6f,.96f,x);
  V c=mul(mix(cl(0x442c2b),cl(0xedab4c),ran(k,13)),shine*(.74f+.48f*ran(k,548)));
  hair(p,m,q,.002f,.00043f,cl(0x171621),c,.89f,3);
  if(i%9==0)thread(mix(m,q,.55f),q,.0042f,.0017f,c,tint(c,.09f),.89f);
 }
}
void hart_shot(void){
 float t=T,cam=.115f*t-.021f;
 initCamera(6.7f,.940f+.087f*sm(0,1,t),0,8.1f);
 lens.view=v(cam-.074f,.056f*sm(.13f,.53f,t)-.029f,0);
 lens.vignette=.36f;lens.ao=.18f;
 setLight(v(.83f,.42f,-.89f),v(1.12f,.61f,.21f),v(.292f,.259f,.32f),v(.37f,.43f,-.45f),v(1.36f,.68f,.18f));
 hartForest(cam,.945f-.163f*cam,.317f+.063f*t);
 rep(i,13){
  float x=2.66f*t-.711f+rr(i,2,-.63f,.86f);
  float y=.48f+.19f*sinf(i*.57f)+.124f*t+.047f*cosf(i+T*8);
  float scale=rr(i,8,.014f,.032f);
  float beat=sinf(44*t+i);
  rep(j,2){
   int side=j?1:-1;
   V c=cl(0x733d36);
   fibre(flatpoint(x,y,1,c),flatpoint(x+.51f*side*scale,y+.54f*scale*beat,1,c),.0011f*H,.00091f*H,.74f);
   fibre(flatpoint(x+.51f*side*scale,y+.54f*scale*beat,1,c),flatpoint(x+side*scale,y+scale*(beat-.37f),1,c),.00099f*H,.00008f*H,.74f);
  }
 }
 rep(j,H)rep(i,W){
  float x=(i+.5f-W*.5f)*px/lens.zoom+lens.view.x;
  float y=(1-(j+.5f)*px)/lens.zoom+lens.view.y;
  if(y<hartHill(x)){film[j*W+i]=(Pixel){cl(0x1b141c),-1000};}
  else film[j*W+i].z=-1000;
 }
 float lift=sm(.063f,.367f,t);
 float call=sm(.336f,.451f,t)-sm(.649f,.784f,t);
 float turn=.358f+.27f*lift+.43f*sm(.675f,.935f,t)-.31f*call;
 hartAnimal(lift,call,turn,cam);
 hartGrass(cam);
 rep(i,159){
  int k=2081+i;
  float x=rr(k,11,-1.82f,1.82f),z=rr(k,21,.87f,1.87f);
  float y=hartHill(x)-rr(k,31,.10f,.47f);
  float h=rr(k,41,.13f,.47f)*(.49f+.5f*sm(.29f,1.38f,fabsf(x)));
  float sway=.12f*sinf(T*5+x*1.68f+z*2)+sran(i,49)*.084f;
  V base=v(x,y,z),top=v(x+sway,y+h,z);
  V c=mix(cl(0x140e16),cl(0xa25827),ran(i,113)*.74f);
  hair(base,v(x+.31f*sway,y+h*.65f,z),top,.0023f,.0011f,c,c,.91f,4);
  if(i%3==0)rep(j,19){
    V p=mix(base,top,.83f+.011f*j),q=add(p,v(sway*.15f+.012f*sran(j,4),.024f,.001f));
    thread(p,q,.0047f,.0012f,c,cl(0xb47944),.93f);
  }
 }
 pollen(1687,352,cl(0xffd268),.34f,.15f,.51f,.0032f);
 expose();
}
