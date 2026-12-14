/* Vector, camera and raster tools from my C film studio. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <math.h>
#include <stdbool.h>
#include <float.h>

#define PI 3.14159265359f
#define TAU 6.28318530718f
#define rep(i,n) for(int i=0; i<(n); i++)
#define min(a,b) fminf((a),(b))
#define max(a,b) fmaxf((a),(b))
#define lerp(a,b,t) ((a)+((b)-(a))*(t))
#define sq(a) ((a)*(a))
typedef struct {float x,y,z;} V;
#define v(a,b,c) ((V){a,b,c})
#define black v(0,0,0)
#define white v(1,1,1)
#define cl(i) v(((i>>16)&255)*(1.f/255),((i>>8)&255)*(1.f/255),(i&255)*(1.f/255))
static inline V add(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);}
static inline V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);}
static inline V mul(V a,float s){return v(a.x*s,a.y*s,a.z*s);}
static inline V dotc(V a,V b){return v(a.x*b.x,a.y*b.y,a.z*b.z);}
static inline float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
static inline float norm2(V a){return dot(a,a);}
static inline float norm(V a){return sqrtf(norm2(a));}
static inline V unit(V a){return mul(a,1.f/sqrtf(1e-18f+norm2(a)));}
static inline V cross(V a,V b){return v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
static inline V plus(V a,V b,float w){return add(a,mul(b,w));}
static inline V mix(V a,V b,float w){return plus(a,sub(b,a),w);}
static inline float sat(float a){return min(1,max(0,a));}
static inline float fit(float a,float b,float t){return sat((t-a)/(b-a));}
static inline float s3(float t){return t*t*(3-2*t);}
static inline float sm(float a,float b,float t){return s3(fit(a,b,t));}
static inline float bell(float t){return expf(-t*t);}
static inline float fract(float t){return t-floorf(t);}
static inline float len(float x,float y){return sqrtf(x*x+y*y);}
static inline float mn(float x,float y,float z){return min(x,min(y,z));}
static inline float mx(float x,float y,float z){return max(x,max(y,z));}
static inline float wav(float x){return .5f+.5f*sinf(x);}
static inline float pow4(float x){x*=x;return x*x;}
static inline float pow8(float x){x*=x;x*=x;return x*x;}
static inline uint32_t hash(uint32_t i){i^=i>>16;i*=0x7feb352d;i^=i>>15;i*=0x846ca68b;return i^(i>>16);}
static inline float hashf(uint32_t i){return (hash(i)>>8)*(1.f/16777216);}
static inline uint32_t pair(int x,int y){return x*0x8da6b343u+y*0xd8163841u;}
static inline float rand2(int x,int y){return hashf(pair(x,y));}
static inline float noise(float x,float y){
 int i=(int)floorf(x),j=(int)floorf(y);
 float a=s3(x-i),b=s3(y-j);
 return lerp(lerp(rand2(i,j),rand2(i+1,j),a),lerp(rand2(i,j+1),rand2(i+1,j+1),a),b);
}
static inline float fbm(float x,float y){
 return noise(x,y)*.52f+noise(2.13f*y+12.3f,-2.13f*x+21.2f)*.28f
    +noise(4.31f*x-2.3f,4.31f*y+4.1f)*.14f+noise(-8.72f*y+3.5f,8.72f*x+27.4f)*.06f;
}
static inline V rx(V a,float t){float c=cosf(t),s=sinf(t);return v(a.x,c*a.y-s*a.z,s*a.y+c*a.z);}
static inline V ry(V a,float t){float c=cosf(t),s=sinf(t);return v(c*a.x+s*a.z,a.y,-s*a.x+c*a.z);}
static inline V rz(V a,float t){float c=cosf(t),s=sinf(t);return v(c*a.x-s*a.y,s*a.x+c*a.y,a.z);}
static inline V bez(V a,V b,V c,float t){return mix(mix(a,b,t),mix(b,c,t),t);}
static inline V cubic(V a,V b,V c,V d,float t){return mix(bez(a,b,c,t),bez(b,c,d,t),t);}
typedef struct {V col;float z;} Pixel;
static int W,H,frame;
static float T,px;
static Pixel *film;
static unsigned char *rgb;
static inline unsigned char byte(float f){return (unsigned char)(255*sat(f)+.5f);}
static inline float roll(float a){return a<.8f?a:.8f+.2f*(1-1.f/(1+(a-.8f)*5));}
/* A small software camera. Units are half the image height at the focus
 * plane. In world space Y is up and Z points toward the viewer. */
#define Xaxis v(1,0,0)
#define Yaxis v(0,1,0)
#define Zaxis v(0,0,1)
typedef struct {V o,x,y,z;} Basis;
static inline Basis at(V point){return (Basis){point,Xaxis,Yaxis,Zaxis};}
static inline V dir(Basis b,V t){return plus(plus(mul(b.x,t.x),b.y,t.y),b.z,t.z);}
static inline V place(Basis b,V t){return add(b.o,dir(b,t));}
static inline V pos(Basis b,float x,float y,float z){return place(b,v(x,y,z));}
static inline Basis axes(V origin,V x,V y,V z){return (Basis){origin,x,y,z};}
static inline Basis nested(Basis b,V origin,V x,V y,V z){return axes(place(b,origin),dir(b,x),dir(b,y),dir(b,z));}
static inline Basis along(V start,V end,V up){
 V a=unit(sub(end,start)),c=unit(cross(a,up)),b=cross(c,a);
 return axes(start,a,b,c);
}
static inline Basis turn(Basis b,float z,float y,float x){
 return nested(b,black,rz(ry(rx(Xaxis,x),y),z),rz(ry(rx(Yaxis,x),y),z),rz(ry(rx(Zaxis,x),y),z));
}
static inline Basis shift(Basis b,float x,float y,float z){b.o=pos(b,x,y,z);return b;}
typedef struct {
 V key,halfway,rim,keycol,ambient,rimcol;
 float keypower,wrap,focal,zoom,focus,dof,ao,grain,fade,contrast,vignette;
 V view;
} Camera;
static Camera lens;
typedef struct {float x,y,z; V c;} Pt;
static inline float projection(float z){return lens.zoom*lens.focal/max(.1f,lens.focal+lens.view.z-z);}
static inline Pt screen(V p,V c){
 float f=projection(p.z)*(.5f*H);
 return (Pt){W*.5f+(p.x-lens.view.x)*f,H*.5f-(p.y-lens.view.y)*f,p.z,c};
}
static inline Pt flatpoint(float x,float y,float z,V c){return (Pt){(W+x*H)*.5f,H*.5f*(1-y),z,c};}
static inline V world(Pt p){
 float q=px/projection(p.z);
 return v((p.x-W*.5f)*q+lens.view.x,(H*.5f-p.y)*q+lens.view.y,p.z);
}
static inline void setLight(V key,V power,V ambient,V rim,V tint){
 lens.key=unit(key);lens.rim=unit(rim);
 lens.halfway=unit(add(lens.key,Zaxis));
 lens.keycol=power;lens.ambient=ambient;lens.rimcol=tint;
}
static inline void initCamera(float focal,float zoom,float focus,float dof){
 lens=(Camera){.keypower=1,.wrap=.24f,.focal=focal,.zoom=zoom,.focus=focus,.dof=dof,.ao=.24f,.grain=.019f,.vignette=.19f,.contrast=1.035f};
 setLight(v(-.62f,.79f,.66f),v(.83f,.77f,.63f),v(.26f,.32f,.38f),v(.65f,.45f,-.51f),v(.74f,.77f,.56f));
}
static inline V tint(V a,float z){return mix(a,white,z);}
static inline V shade(V c,V n,float shine,float trans){
 float k=dot(n,lens.key);
 float lam=sat((k+lens.wrap)/(1+lens.wrap));
 V light=plus(lens.ambient,lens.keycol,lam+trans*sat(-k));
 float edge=sat(dot(n,lens.rim));
 V lit=dotc(c,light);
 lit=plus(lit,dotc(tint(c,.32f),lens.rimcol),edge*edge*(1+trans));
 if (shine>0){
  float h=sat(dot(n,lens.halfway));
  float spec=pow8(h);spec*=spec;
  lit=plus(lit,lens.keycol,shine*spec*(.29f+1.16f*pow4(spec)));
  lit=plus(lit,lens.rimcol,shine*.68f*pow4(edge));
 }
 return lit;
}
static inline Pt vertex(V p,V n,V colour,float shine,float trans){return screen(p,shade(colour,n,shine,trans));}
static inline void wash(int k,float z,V c,float a){
 if(z>=film[k].z){
  film[k].col=mix(film[k].col,c,a);
  if(a>.33f)film[k].z=z;
 }
}
/* A stamp supplies highlights, glitter, drifting spores, defocused points,
 * and soft-edged shadows. Radius and feather are measured in pixels. */
static inline void stamp(Pt p,float radius,float feather,float opacity,bool glow,bool writeZ){
 float reach=radius+feather+.5f;
 int lx=max(0,floorf(p.x-reach)),rx=min(W-1,p.x+reach),ly=max(0,floorf(p.y-reach)),ry=min(H-1,p.y+reach);
 float r=max(.22f,feather),outer=sq(radius+r),inner=sq(max(0,radius-r));
 float q=1/(outer-inner);
 for(int y=ly;y<=ry;y++)for(int x=lx;x<=rx;x++){
  int k=y*W+x;
  if(p.z<film[k].z)continue;
  float d=sq(x+.5f-p.x)+sq(y+.5f-p.y);
  if(d>=outer) continue;
  float a=opacity*s3(sat((outer-d)*q));
  film[k].col=glow?plus(film[k].col,p.c,a):mix(film[k].col,p.c,a);
  if(writeZ&&a>.42f)film[k].z=p.z;
 }
}
static inline void disk(V p,float r,float feather,V c,float a,bool glow,bool writeZ){
 float f=projection(p.z)*.5f*H;
 stamp(screen(p,c),r*f,max(.55f,feather*f),a,glow,writeZ);
}
static inline void soft(float x,float y,float r,float feather,V c,float alpha,bool add){
 stamp(flatpoint(x,y,100,c),.5f*H*r,max(.5f,.5f*H*feather),alpha,add,false);
}
static inline void shine(V p,float radius,V c,float intensity){
 disk(p,radius*.14f,.001f,c,intensity,true,false);
 disk(p,radius*.37f,radius*.38f,c,intensity*.38f,true,false);
 disk(p,radius,radius,c,intensity*.088f,true,false);
}
static inline float ran(int seed,int index){return hashf(pair(seed,index));}
static inline float rr(int seed,int index,float a,float b){return lerp(a,b,ran(seed,index));}
static inline float sran(int seed,int i){return rr(seed,i,-1,1);}
/* Triangles are clipped in scanlines. Subpixel mesh vertices interpolate
 * their own pigment, illumination and depth in camera space. */
static inline void tri(Pt a,Pt b,Pt c){
 if(a.y>b.y){Pt t=a;a=b;b=t;}
 if(c.y<b.y){Pt t=b;b=c;c=t;}
 if(a.y>b.y){Pt t=a;a=b;b=t;}
 if(a.y>=H||c.y<=0||mn(a.x,b.x,c.x)>=W||mx(a.x,b.x,c.x)<0)return;
 float x1=b.x-a.x,y1=b.y-a.y,x2=c.x-a.x,y2=c.y-a.y;
 float det=x1*y2-y1*x2;
 if(fabsf(det)<.0001f)return;
 float inv=1/det,dyU=-x2*inv,dyV=x1*inv,dxU=y2*inv,dxV=-y1*inv;
 V ab=sub(b.c,a.c),ac=sub(c.c,a.c);
 float dz1=b.z-a.z,dz2=c.z-a.z;
 float slac=x2/y2,slab=x1/max(y1,.00001f),slbc=(c.x-b.x)/max(c.y-b.y,.00001f);
 int low=max(0,ceilf(a.y-.5f)),high=min(H,ceilf(c.y-.5f));
 for(int j=low;j<high;j++){
  float y=j+.5f,yy=y-a.y;
  float A=a.x+slac*yy,B=y<b.y?a.x+slab*yy:b.x+slbc*(y-b.y);
  int lx=max(0,ceilf(min(A,B)-.5f)),rx=min(W,ceilf(max(A,B)-.5f));
  float u0=dyU*yy,v0=dyV*yy;
  for(int i=lx;i<rx;i++){
    float x=i+.5f-a.x;
    float u=u0+x*dxU,w=v0+x*dxV;
    float z=a.z+dz1*u+dz2*w;
    int index=j*W+i;
    if(z>film[index].z){film[index].z=z;film[index].col=plus(plus(a.c,ab,u),ac,w);}
  }
 }
}
static inline void quad(Pt a,Pt b,Pt c,Pt d){tri(a,b,c);tri(b,d,c);}
static inline void mesh(Pt *prev,Pt *cur,int n){rep(i,n)quad(prev[i],prev[i+1],cur[i],cur[i+1]);}
/* Thin fibres and filaments are tapered in 3D, then integrated across a
 * camera pixel. Stroke width is a radius in world units. */
static inline void fibre(Pt a,Pt b,float ra,float rb,float opacity){
 float dx=b.x-a.x,dy=b.y-a.y,d2=dx*dx+dy*dy;
 float limit=max(ra,rb)+1;
 if(max(a.x,b.x)+limit<0||min(a.x,b.x)-limit>=W||max(a.y,b.y)+limit<0||min(a.y,b.y)-limit>=H)return;
 if(d2<.36f){stamp(a,max(.25f,ra),.47f,opacity,false,true);return;}
 float q=1/d2;
 int jmin=max(0,floorf(min(a.y,b.y)-limit)),jmax=min(H-1,max(a.y,b.y)+limit);
 float slope=dx/(dy+(dy<0?-.00001f:.00001f));
 for(int j=jmin;j<=jmax;j++){
  float y=j+.5f-a.y;
  float ex=a.x+slope*y;
  float spread=limit*(fabsf(slope)+1);
  int imin=max(0,floorf(max(min(a.x,b.x)-limit,ex-spread))),imax=min(W-1,min(max(a.x,b.x)+limit,ex+spread));
  for(int i=imin;i<=imax;i++){
   float x=i+.5f-a.x;
   float t=sat((x*dx+y*dy)*q);
   float z=lerp(a.z,b.z,t);
   int k=j*W+i;
   if(z<film[k].z)continue;
   float d=(x-t*dx)*(x-t*dx)+(y-t*dy)*(y-t*dy);
   float r=lerp(ra,rb,t);
   if(d>sq(r+.59f))continue;
   float w=sat((r+.59f-sqrtf(d))*.96f)*min(1,2.45f*r+.07f);
   wash(k,z,mix(a.c,b.c,t),w*opacity);
  }
 }
}
static inline void thread(V a,V b,float ra,float rb,V ca,V cb,float op){
 fibre(screen(a,ca),screen(b,cb),ra*projection(a.z)*.5f*H,rb*projection(b.z)*.5f*H,op);
}
static inline void hair(V a,V b,V c,float ra,float rc,V ca,V cc,float op,int steps){
 Pt last=screen(a,ca);float r=ra*projection(a.z)*.5f*H;
 for(int j=1;j<=steps;j++){
  float t=(float)j/steps;
  V p=bez(a,b,c,t);
  Pt next=screen(p,mix(ca,cc,t));float r2=lerp(ra,rc,t)*projection(p.z)*.5f*H;
  fibre(last,next,r,r2,op);last=next;r=r2;
 }
}
static const float sampleXY[16][2]={{.12f,.31f},{-.65f,-.38f},{-.12f,.7f},{.23f,-.68f},{-.43f,.36f},{.68f,.14f},{-.24f,-.19f},{.61f,-.48f},{.43f,.66f},{-.83f,.15f},{-.43f,-.85f},{.36f,-.25f},{-.01f,-.94f},{.95f,-.16f},{-.63f,.71f},{.11f,.98f}};
static inline float lumin(V c){return c.x*.28f+c.y*.57f+c.z*.15f;}
static inline V optical(int i,int j){
 int idx=j*W+i;
 float z=film[idx].z;
 V c=film[idx].col;
 bool fg=z>-99;
 float radius=fg?min(28.f,lens.dof*sq(z-lens.focus))*H/1080.f:0;
 if(z< -6)radius=(3.82f+11.0f*sm(73,38,frame))*H/1080.f;
 if(fg&&radius>.49f){
  V sum=black;float weight=0;
  rep(k,16){
   int dx=roundf(radius*sampleXY[k][0]),dy=roundf(radius*sampleXY[k][1]);
   int x=max(0,min(W-1,i+dx)),y=max(0,min(H-1,j+dy));
   Pixel tap=film[y*W+x];
   float w=tap.z-z>.24f?0.f:1.f;
   sum=plus(sum,tap.col,w);weight+=w;
  }
  c=mix(c,mul(sum,1/max(1,weight)),.96f*sm(.49f,1.2f,radius)*min(1,weight));
 }
 if(i>0&&j>0&&i<W-1&&j<H-1){
  V e=film[idx+1].col,w=film[idx-1].col,n=film[idx-W].col,s=film[idx+W].col;
  V diff=mul(add(add(n,s),add(e,w)),.25f);
  float a=fabsf(lumin(sub(diff,c)));
  float f=sm(.04f,.23f,a);
  float b=fabsf(lumin(sub(e,w))),d=fabsf(lumin(sub(n,s)));
  V correction=mix(mul(add(e,w),.5f),mul(add(n,s),.5f),sm(-.17f,.17f,b-d));
  c=mix(c,mix(diff,correction,.55f),.51f*f*sm(1.4f,.6f,radius));
 }
 if (fg&&lens.ao>0&&radius<2.9f){
  float occ=0;
  int spacing=max(1,H*.00454f);
  rep(k,8){
   int x=max(0,min(W-1,i+(int)(sampleXY[k][0]*spacing*(k<4?2:4))));
   int y=max(0,min(H-1,j+(int)(sampleXY[k][1]*spacing*(k<4?2:4))));
   float dz=film[y*W+x].z-z;
   occ+=sm(.006f,.035f,dz)*sm(.41f,.064f,dz);
  }
  c=mul(c,1-lens.ao*occ*.124f);
 }
 return c;
}
/* Reusable solids. Parameter conventions for bodies use the local X
 * direction from tail to nose. Theta wraps from back through +Z. */
typedef struct {Basis frame;V radii;} Hull;
typedef struct {V p,n,t,b;} Surface;
static inline Hull hull(Basis basis,float length,float width,float height){return (Hull){basis,v(length,width,height)};}
static inline void solid(Hull h,V c,float shine,float transmission,int detail){
 int rows=max(4,min(90,detail)),cols=rows*2;
 Pt strip[2][184];
 float ss[184],cc[184];
 for(int j=0;j<=cols;j++){ss[j]=sinf(TAU*j/cols);cc[j]=cosf(TAU*j/cols);}
 for(int i=0;i<=rows;i++){
  Pt *row=strip[i&1];
  float a=PI*(i/(float)rows-.5f),x=sinf(a),r=max(0,cosf(a));
  for(int j=0;j<=cols;j++){
    V u=v(x,r*cc[j],r*ss[j]);V p=place(h.frame,dotc(h.radii,u));
    V n=unit(dir(h.frame,v(u.x/h.radii.x,u.y/h.radii.y,u.z/h.radii.z)));
    row[j]=vertex(p,n,c,shine,transmission);
  }
  if(i)mesh(strip[1-(i&1)],row,cols);
 }
}
static inline void ellipsoid(Basis basis,float length,float height,float depth,V c,float shine,int detail){
 solid(hull(basis,length,height,depth),c,shine,.019f,detail);
}
static inline void orb(V p,float r,V c,float shine,int detail){ellipsoid(at(p),r,r,r,c,shine,detail);}
static inline Basis segment(V a,V b){
 V u=unit(sub(b,a)),up=fabsf(u.y)>.8f?Zaxis:Yaxis;
 return along(a,b,up);
}
static inline void tube4(V a,V b,V c,V d,float r0,float r1,V c0,V c1,float shine,int rows,int cols){
 Pt strip[2][65];
 cols=min(64,max(4,cols));
 V z=segment(a,b).z;
 for(int j=0;j<=rows;j++){
  float u=(float)j/rows;
  V t=unit(sub(bez(b,c,d,u),bez(a,b,c,u)));
  V y=unit(cross(z,t));z=cross(t,y);
  V p=cubic(a,b,c,d,u),pigment=mix(c0,c1,u);
  float r=lerp(r0,r1,u);
  Pt *row=strip[j&1];
  for(int i=0;i<=cols;i++){
   float phase=TAU*i/cols;
   V n=plus(mul(y,cosf(phase)),z,sinf(phase));
   row[i]=vertex(plus(p,n,r),n,pigment,shine,.042f);
  }
  if(j)mesh(strip[1-(j&1)],row,cols);
 }
}
static inline void tube(V a,V b,V c,float r0,float r1,V c0,V c1,float shine,int rows,int cols){
 tube4(a,mix(a,b,.66666667f),mix(c,b,.66666667f),c,r0,r1,c0,c1,shine,rows,cols);
}
/* A folded feather. Centre ridge and curved barbs have independent
 * normals. Parameter tip can be positive for a contrasting end spot. */
static inline V vaneP(V a,V b,V c,V span,V normal,float width,float bend,float t,float u){
 float w=width*sqrtf(sat(1-sq((t-.43f)*1.748f)))*sm(0,.12f,t);
 V p=bez(a,b,c,t);
 p=plus(p,span,w*u);
 p=plus(p,normal,w*(bend-.18f*fabsf(u)-.19f*u*u));
 return p;
}
static void vane(V a,V b,V c,V span,V n,float width,float bend,V root,V tip,float mark,V end,int detail,float level){
 span=unit(span);n=unit(n);
 Pt rows[2][9];
 int count=detail>24?22:15;
 for(int i=0;i<=count;i++){
  Pt *row=rows[i&1];float t=(float)i/count;
  for(int j=0;j<=8;j++){
   float u=j*.25f-1;
   V p=vaneP(a,b,c,span,n,width,bend,t,u);
   V dirN=unit(plus(n,span,.26f*u+.16f*(u>0?1:-1)));
   V color=mix(root,tip,sm(.06f,.84f,t));
   color=mix(color,end,sm(1-mark-.035f,1-mark,t+.008f*u));
   color=mul(color,(.81f+.18f*(1-fabsf(u)))*level);
   row[j]=vertex(p,dirN,color,.16f,.22f);
  }
  if(i)mesh(rows[1-(i&1)],row,8);
 }
 V spineColor=tint(mix(root,tip,.44f),.26f);
 hair(plus(a,n,.001f),plus(b,n,(bend+.04f)*width),plus(c,n,.001f),width*.042f,width*.008f,spineColor,tip,.82f,11);
 for(int i=0;i<detail;i++){
  float t=.08f+.90f*(i+.3f)/detail,jit=ran(27,i);
  for(int side=-1;side<=1;side+=2){
   float da=min(.99f-t,.28f*width/max(.005f,norm(sub(c,a)))+.048f);
   V start=vaneP(a,b,c,span,n,width,bend,t,.045f*side);
   V middle=vaneP(a,b,c,span,n,width,bend,t+.42f*da,.51f*side);
   V edge=vaneP(a,b,c,span,n,width,bend,t+da,side*(1.01f+.014f*jit));
   V col=mix(root,tip,t);
   if(t+da>1-mark)col=end;
   col=mul(col,level);
   col=jit>.43f?tint(col,.28f):mul(col,.42f);
   hair(plus(start,n,.0008f),plus(middle,n,.0024f),plus(edge,n,.0006f),.00057f,.0002f,col,col,.52f,2);
  }
 }
}
