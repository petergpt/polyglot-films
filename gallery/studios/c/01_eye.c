#include "field.h"

/* A reptile's eye. Nonuniform scales occupy a deformed hexagonal
 * Voronoi net. The cornea and the iris use separate moving frames. */
typedef struct {float x,y,bound,gx,gy,seed,diam; int key;} Cell;
static inline Cell tessellate(float x,float y,int period){
 int iy=(int)floorf(y+.5f);
 float f=9,g=10,fx=0,fy=0,gx=0,gy=0;uint32_t seed=0;
 for(int j=iy-1;j<=iy+1;j++){
  float u=x-.5f*(j&1);int ix=(int)floorf(u+.5f);
  for(int i=ix-1;i<=ix+1;i++){
   uint32_t k=pair(period?(i+period)%period:i,j),a=hash(k);
   float dx=u-i-(int)((a&255)-128)*.00110f;
   float dy=y-j-(int)(((a>>8)&255)-128)*.00118f;
   float d=dx*dx+dy*dy;
   if(d<f){g=f;gx=fx;gy=fy;f=d;fx=dx;fy=dy;seed=k;}
   else if(d<g){g=d;gx=dx;gy=dy;}
  }
 }
 float sx=fx-gx,sy=fy-gy,s=1.f/len(sx,sy);
 return (Cell){fx,fy,(g-f)*.5f*s,sx*s,sy*s,hashf(seed^2317),sqrtf(f),(int)seed};
}
typedef struct {
 float scale,X,Y,tilt,lookx,looky,dilation,wipe,sun,light,wind;
 V key,rim;
} EyeScene;

static V lizard(float x,float y,float r,float a,float rim,EyeScene *s,float *blur){
 float p=noise(x*3.1f+98,y*3.1f+.51f),q=noise(y*12,x*12);
 float fine=noise(352*x,352*y)-.5f,mid=noise(120*x,120*y);
 float ripple=.011f*(p-.5f)+.0035f*(q-.5f)+.0011f*(mid-.5f);
 float d=r-.714f+ripple;
 float rare=fbm(x*1.4f+32.52f,y*1.5f);
 float tl=noise(x*2+6,y*5+8);
 float u,vv,cs=1,sn=0;
 float orbitEdge=d-.188f-.19f*(p-.5f)-.052f*(q-.5f)-.039f*sinf(8*a+.1f)-.011f*sinf(35*a);
 bool orbit=orbitEdge<0;
 if(orbit){
  float phi=(a/TAU+.5f);
  u=phi*62+.17f*sinf(6*a-4*r)+.1f*q+.09f*sinf(23*a);
  vv=(sqrtf(.09f+max(d,0)*3)-.3f)*7.4f+.2f*sinf(7*a)+.06f*q;
  cs=-y/r;sn=x/r;
 }else{
  float stretch=1+.13f/r+.08f*rare;
  u=(x+.26f*y+.035f*(q-.5f)+.124f*p)*7.9f*stretch;
  vv=(y-.12f*x+.012f*(q-.5f)+.096f*tl)*9.6f*stretch;
 }
 Cell c=tessellate(u,vv,orbit?62:0);
 float inc=c.seed;
 float edge=c.bound+.011f*fine+.018f*(mid-.5f);
 float lip=sm(.004f,.089f,edge);
 
 float gmul=1.05f*(1-sm(.018f,.124f,edge));
 float hx=c.x*.77f+gmul*c.gx+(mid-.5f)*.35f+.19f*fine,
       hy=c.y*.86f+gmul*c.gy+(q-.5f)*.16f+fine*.34f;
 float ridge=expf(-sq((d-.083f)/.104f));
 float angle=.29f-.57f*ridge+.58f*bell((d-.15f)/.074f)-.47f*bell((d-.33f)/.118f);
 float nx=hx*cs+hy*sn+angle*x/r+.21f*x;
 float ny=hx*sn+hy*(orbit?-cs:cs)+angle*y/r+.2f*y;
 V n=unit(v(nx,ny,1));
 float lam=sat(dot(n,s->key)*.7f+.31f);
 float shift=rare*1.37f+.42f*(inc-.5f)+.18f*tl;
 float band=sm(.64f,.79f,shift+.15f*sinf(y*4+2*x+3*rare));
 float stripe=sm(.56f,.66f,tl*.55f+.32f*rare+.16f*inc+.16f*wav(x*5+y*13+5*rare));
 V base=mix(cl(0x123c4c),cl(0x32a493),sm(.28f,.79f,shift));
 base=mix(base,mix(cl(0x969540),cl(0xe8b54a),p),band);
 base=mix(base,cl(0x1a3036),.73f*stripe);
 if(orbit){
  V near=mix(cl(0x8e5528),cl(0xf9da7e),.85f*inc+.13f*mid);
  base=mix(base,near,.55f+.45f*sm(.19f,.02f,d));
 }
 float spot=sm(.85f,.97f,hashf((uint32_t)c.key^1223893u));
 base=mix(base,cl(0xf3ecd5),spot*.85f*sm(.45f,.05f,c.diam));
 float depth=1-.53f*bell(orbitEdge/.024f)-.23f*bell((orbitEdge-.037f)/.082f);
 float occl=(.38f+.62f*lip)*sm(-.022f,.049f,d)*depth;
 float colour=(.48f+.7f*lam+.09f*(q-.5f)+.12f*fine+.15f*(mid-.5f)+.17f*(inc-.5f))*occl;
 V lit=mul(base,colour);
 float refl=pow8(sat(dot(n,unit(add(s->key,v(0,0,1))))));
 float sp=pow4(refl)*(.05f+.27f*mid)+.45f*pow4(pow4(refl))*sm(.37f,.75f,inc+.3f*fine);
 lit=plus(lit,cl(0xfff2c3),sp*occl);
 lit=plus(lit,cl(0x8fe7e9),(.24f*sat(dot(n,s->rim))+.033f)*(.6f+.4f*lip));
 float wet=bell((d-.0098f)/.0058f)*(.38f+.62f*sm(.35f,.61f,q));
 lit=plus(lit,cl(0xffdb92),wet*.51f);
 lit=mul(lit,.82f+.18f*sm(-.3f,.59f,y)-.17f*sm(.85f,1.94f,r));
 *blur=(.11f+sm(.92f,2.25f,r)*11+sm(1.23f,1.89f,fabsf(x))*8)*(1.f+.11f*p);
 return lit;
}
/* Reflected rainforest. A canopy covers part of the opening, with
 * defocused highlights, swaying branches, and a clear patch of sun. */
static V canopy(float X,float Y,float r,EyeScene *s){
 float z=sqrtf(max(.02f,1-X*X-Y*Y));
 float x=X*2*z+.13f*s->lookx+.015f*s->wind,y=Y*2*z+.1f*s->looky;
 float sky=sm(-.15f,.55f,y)*sm(.98f,.34f,fabsf(x+.08f));
 float leaves=fbm(6*x+1.2f*s->wind,5*y-.85f*s->wind);
 float val=sm(.38f,.58f,leaves+.20f*sky);
 float trunk=fabsf(x+.22f+.38f*y+.013f*sinf(17*y+s->wind));
 float bough=fabsf(y-.40f-.53f*x-.015f*sinf(12*x+1));
 float branch=sm(.011f,.056f,trunk)*sm(.002f,.026f,bough);
 V env=mul(mix(cl(0x68d9da),cl(0xe0f8ff),sky),sky*(.06f+val*.71f)*(.21f+branch*.79f));
 float dx=x+.46f+s->wind*.088f,dy=y-.56f+s->wind*.025f;
 float glint=len(dx,dy);
 env=plus(env,cl(0xfffce9),(.8f*sm(.125f,.082f,glint)+.52f*bell(glint/.19f)+.064f*bell(glint/.48f))*branch);
 env=plus(env,cl(0xffe7a8),.54f*sm(.048f,.033f,len(dx+.18f,dy+.09f))+.25f*sm(.022f,.013f,len(dx+.20f,dy+.006f)));
 float stimulus=0;
 if (T<.42f){
  float bx=x-(-1.09f+4.77f*T),by=y-.43f-.102f*sinf(21*T);
  float fl=.72f*sinf(T*117)+.22f;
  float wing=fabsf(by+fl*fabsf(bx)+1.3f*bx*bx-.017f);
  stimulus=sm(.025f,.006f,wing)*sm(.17f,.085f,fabsf(bx));
  stimulus=max(stimulus,sm(.035f,.003f,len(bx,.79f*by)));
  env=mul(env,1-.9f*stimulus);
 }
 float flash=bell((x-.79f)/.07f)*bell((y-.015f)/.22f);
 return plus(env,cl(0x96dfff),.22f*flash);
}
static inline float eye_fiber(float x,int period,float y){
 float u=fract(x)*period;
 if(u<period-1)return noise(u,y);
 int j=floorf(y); float fy=s3(y-j);
 float a=lerp(rand2(period-1,j),rand2(period-1,j+1),fy);
 float b=lerp(rand2(0,j),rand2(0,j+1),fy);
 return lerp(a,b,s3(u-(period-1)));
}
static V reptile_eye(float x,float y,float r,float a,EyeScene *s){
 float R=.714f,X=x/R,Y=y/R,rho=r/R;
 float k=1-.34f*rho*rho;
 float u=X-s->lookx*k-.073f*Y,vv=Y-s->looky*k+.073f*X;
 float rn=len(u,vv),ang=atan2f(vv,u);
 float d=atan2f(u,vv);
 float rough=noise(38*u,38*vv)-.5f, fine=noise(265*u,265*vv)-.5f;
 float q=fbm(6*u+33,6*vv+43);
 float w=s->dilation*(.935f+.054f*sinf(21*vv+.37f)+.018f*sinf(55*vv+.31f)+.045f*rough);
 float pupil=len(u/w,vv/.845f);
 float pp=(pupil-1)*min(.46f,max(.18f,w));
 float angle=ang+.064f*sinf(4*ang+5*rn)+.055f*q+.012f*sinf(16*rn+sin(12*ang));
 float sector=(angle+PI)/TAU;
 float f1=eye_fiber(sector,125,rn*4.5f),f2=eye_fiber(sector,440,rn*8.1f),f3=eye_fiber(sector,965,rn*12+13);
 float f4=eye_fiber(sector,28,rn*7.7f), h=fract((ang+PI)/TAU*66);
 float valley=sm(.20f,.78f,f1*.32f+f2*.27f+f3*.14f+f4*.27f+.14f*rough+.19f*fine+.19f*(q-.5f));
 float b=sm(.13f,.74f,rn-.21f*f4);
 V iris=mix(mix(cl(0x71260d),cl(0xe88d16),valley),mix(cl(0x84501b),cl(0xffeb84),valley),b);
 iris=mix(iris,cl(0xa6bf64),.53f*sm(.5f,.91f,rn)*q);
 iris=mul(iris,.66f+.54f*valley);
 float dark=sm(.41f,.78f,f4+.22f*f1+.09f*rough)*(.57f+.43f*q)*sm(.32f,.86f,rn);
 iris=mix(iris,cl(0x102520),dark*.93f);
 float fiss=sm(.74f,.89f,.38f*rough+.622f*f2+.37f*f3);
 iris=mul(iris,1-.63f*fiss);
 float ring=sm(.036f,0,fabsf(pp-.072f-.058f*f2-.031f*f1));
 iris=plus(iris,cl(0xffdf7c),(.13f+.28f*f1)*ring+.15f*sm(.67f,.96f,f3)*q);
 iris=mul(iris,1-.64f*sm(.71f,.97f,rn+.15f*(f1-.5f)));
 iris=plus(iris,cl(0xfff68c),sm(.033f,.003f,fabsf(pp-.018f))*.94f*(.3f+.7f*valley));
 V pupilCol=mix(cl(0x040407),cl(0x09212a),.88f*sm(.0f,.95f,Y+.13f));
 V col=mix(pupilCol,iris,sm(-.002f,.008f,pp));
 col=mix(col,cl(0x091218),sm(.85f,.98f,rho+.013f*rough));
 col=mul(col,.62f+.49f*sm(.72f,-.14f,Y-.23f*X)-.37f*sm(.81f,.98f,rho));
 float wing=(X+.21f*Y*Y+.08f*Y+s->wipe);
 float lid=sm(-.036f,.024f,wing);
 float vein=bell((wing-.093f+.026f*sinf(5*Y))/.0062f);
 float membrane=sm(.01f,.97f,wing);
 V film=mix(cl(0x98a08f),cl(0xaadccd),.53f*Y+.44f+.24f*rough);
 film=plus(film,cl(0xc52902),.15f*vein);
 col=mix(col,film,lid*(.35f+.43f*membrane));
 col=plus(col,cl(0xf6ffe2),.49f*bell(wing/.018f));
 float fres=.34f+.41f*pow4(rho);
 V sky=canopy(X*.77f,Y*.77f,rho,s);
 col=add(mul(col,1-.20f*sat(sky.z)),mul(sky,fres*1.43f));
 col=plus(col,cl(0x86d3e0),.145f*bell((rho-.919f)/.028f)*sm(-.1f,.72f,-Y));
 col=mul(col,1-.55f*sm(.963f,1,rho)-.20f*sm(.5f,.82f,Y));
 col=plus(col,cl(0xc7e4cb),bell((rho-.972f)/.008f)*(.68f+.29f*rough)*sm(.0f,.8f,-Y)*sm(.23f,.47f,q));
 return col;
}
void eye_shot(void){
 float t=T;
 EyeScene s;
 s.scale=1.06f-.17f*t;
 s.X=.117f+.034f*sinf(9*t)-.078f*t+.09f*(sm(.395f,.470f,t)-sm(.491f,.71f,t));
 s.Y=.025f+.016f*sinf(11*t-1.1f);
 s.tilt=-.116f+.064f*sinf(4*t+.28f);
 s.lookx=-.115f+.18f*sm(.121f,.154f,t)+.082f*sm(.23f,.265f,t)-.29f*sm(.412f,.46f,t)+.263f*sm(.714f,.748f,t)-.109f*sm(.876f,.914f,t)+.011f*sinf(12*t);
 s.looky=.067f-.126f*sm(.121f,.154f,t)-.031f*sm(.23f,.265f,t)+.094f*sm(.412f,.46f,t)-.105f*sm(.714f,.748f,t)+.068f*sm(.876f,.914f,t)+.006f*cosf(33*t);
 s.dilation=.285f-.139f*sm(.167f,.317f,t)+.178f*sm(.465f,.804f,t)-.083f*sm(.849f,1,t);
 s.wipe=-1.42f+2.82f*(sm(.366f,.425f,t)-sm(.431f,.506f,t));
 s.wind=.36f*sinf(5*t-.32f)+.228f*t;
 s.key=unit(v(-.62f+.28f*s.wind,.87f,1));
 s.rim=unit(v(.86f,-.3f,.12f));
 float C=cosf(s.tilt),S=sinf(s.tilt);
 rep(j,H){
  rep(i,W){
   float U=(i+.5f-W*.5f)*px,VV=(H*.5f-.5f-j)*px;
   float x=((U-s.X)*C+(VV-s.Y)*S)*s.scale,y=((VV-s.Y)*C-(U-s.X)*S)*s.scale;
   float ey=y*(1.074f+.061f*x-.044f*y)+.012f*sinf(4*x);
   float r=len(x,ey),a=atan2f(ey,x);
   float conv=.016f*sinf(a*7+.48f)+.027f*sinf(a*3+.15f)+.009f*sinf(a*14);
   float sh=.59f*conv*sm(.36f,.67f,r)+.019f*(noise(18*x,18*y)-.51f)*sm(.64f,.76f,r);
   r+=sh;
   float amt=0;
   V col=r<.714f?reptile_eye(x,ey,r,a,&s):lizard(x,y,r,a,0,&s,&amt);
   col=mul(col,.99f-.093f*U*U-.047f*VV*VV);
   film[j*W+i]=(Pixel){col,amt};
  }
 }
 rep(j,H)rep(i,W){
  int k=j*W+i;
  float sigma=film[k].z*H/1080.f;
  V c=film[k].col;
  if(sigma>.55f){
    static const float bl[16][2]={{.12f,.31f},{-.65f,-.38f},{-.12f,.7f},{.23f,-.68f},{-.43f,.36f},{.68f,.14f},{-.24f,-.19f},{.61f,-.48f},{.43f,.66f},{-.83f,.15f},{-.43f,-.85f},{.36f,-.25f},{-.01f,-.94f},{.95f,-.16f},{-.63f,.71f},{.11f,.98f}};
    V sum=black;
    rep(b,16){
      int x=min(W-1,max(0,roundf(i+sigma*bl[b][0]))),y=min(H-1,max(0,roundf(j+sigma*bl[b][1])));
      sum=add(sum,film[y*W+x].col);
    }
    c=mix(c,mul(sum,.0625f),.986f*sm(.55f,1.26f,sigma));
  }
  storepixel(k,c,(hashf(k+13451)-.5f)*.019f);
 }
}
