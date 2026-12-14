#include "main.hpp"
namespace {
// A periodic lattice sampled in material coordinates. The derivative is
// used directly for the normal of the smaller waves in the foreground.
struct OceanNoise{
 float field[256*256];
 OceanNoise(){for(int k=0;k<65536;++k)field[k]=rand1(k+9127);}
 float get(int x,int y)const{return field[((y&255)<<8)+(x&255)];}
 float operator()(float x,float y)const{
  int i=floor(x),j=floor(y);
  float u=smooth(x-i),v=smooth(y-j);
  return mix(mix(get(i,j),get(i+1,j),u),mix(get(i,j+1),get(i+1,j+1),u),v);
 }
 V slope(float x,float y)const{
  int i=floor(x),j=floor(y);
  float u=x-i,v=y-j;
  float a=get(i,j),b=get(i+1,j),c=get(i,j+1),d=get(i+1,j+1);
  return {6*u*(1-u)*mix(b-a,d-c,smooth(v)),6*v*(1-v)*mix(c-a,d-b,smooth(u))};
 }
 float fractal(float x,float y)const{
  float g=(*this)(x,y);
  for(float weight:{.5f,.25f,.125f,.0625f}){
   float t=x;x=1.78f*t-.992f*y;y=.992f*t+1.78f*y;
   g+=weight*(*this)(x,y);
  }
  return g*.51613f;
 }
} N;
float bell(float x){return exp(-x*x);}
constexpr C solar{1.14,.824,.434},blue{.032,.218,.294},frost{.815,.955,.986};
struct Sea{
 float t,bob,roll,lead,rise;
 V sun;
 Sea(float time):t(time),bob(17*sin(2.83f*t)+8*sin(3.94f*t)),roll(.011f*sin(1.8f*t)),
   lead(701+199*t),rise(ss(-.36,1.87,t)),sun{1620+14*sin(.71f*t),468+bob+roll*660}{}
 float horizon(float x)const{return 613+bob+(x-960)*roll;}
 C sky(V p)const{
  V d=p-sun;
  float k=len(d);
  float u=p.x*.0019f+t*.014f,v=p.y*.0071f;
  float cloud=N.fractal(u+3*N(u,v*.26f),v);
  float tint=ss(0,620,p.y);
  C c=mix(C{.09,.249,.431},C{.975,.724,.516},tint);
  C cloudTint=mix(C{.48,.59,.72},C{1.11,.863,.678},tint);
  c=mix(c,cloudTint,.84f*ss(.34f,.71f,cloud));
  c+=solar*(.33f*bell(k/370.f)+.48f*bell(k/148.f));
  c+=C{.92,.95,.866}*(ss(59,54,k)*1.7f);
  return c;
 }
 C ocean(V a)const{
  float x=a.x,y=a.y,depth=y-horizon(x);
  float inv=1.f/(depth+89);
  float u=(x-1019)*inv*1.68f,v=5140*inv;
  float swell=.66f*sin(2.1f*v+1.24f*u+2.7f*t)+.55f*sin(2.51f*v-.72f*u+2.97f*t)+.43f*sin(v*1.74f+1.72f*u-1.3f*t);
  float f=N.fractal(u*.76f+t*.24f,v*.64f+t*.86f);
  v+=swell*.4f+.45f*f;
  V n=N.slope(u*1.8f+t*.47f,v*1.7f+t*1.26f);
  n+=N.slope(u*4.1f-1.33f*t,v*3.3f+t*1.97f)*.66f;
  n+=N.slope(u*7.63f+2.24f*t,v*6.f+2.15f*t)*.4f;
  n+=N.slope(u*18.f+t*3.2f,v*15.7f+t*3.88f)*.24f;
  n.y+=.68f*swell;
  float l=ss(1.1f,-.8f,n.y),z=ss(33,528,depth);
  float glint=bell((x-sun.x+124*n.x)/(117+110*z))*ss(5.51f,3.94f,t),distance=ss(490,50,depth);
  C skyLight=mix(C{.294,.551,.649},C{1.02,.716,.48},ss(1032,1780,x)*(.28f+.72f*ss(5.28f,3.94f,t)));
  C c=mix(C{.015,.071,.123},C{.028,.264,.311},sat(.45f+.41f*swell+f*.44f));
  c=mix(c,skyLight,(.17f+.62f*sq(l))*(.36f+.55f*distance));
  c*=.81f+.33f*f;
  c+=solar*(glint*(.2f+.45f*l+2.1f*ss(.4f,.08f,abs(n.y+.18f))));
  c+=C{.413,.76,.801}*(.92f*ss(1.91f,2.79f,n.y)*ss(620,210,depth));
  c+=frost*(ss(.82f,.98f,f)*ss(.34f,-.71f,n.y)*.77f);
  return c;
 }
 struct Wall{
  float top,bottom,lip,age,advance,curl,form,fade;
 };
 Wall wall(float x)const{
  float age=t-.00124f*x+.112f;
  float advance=ss(lead-496,lead+467,x);
  float k=ss(.26f,1.99f,t-.00074f*x);
  float collapse=ss(3.69f,4.96f,age);
  float wav=sin(.0061f*x-1.15f*t)*22+9*sin(.023f*x-.93f*t);
  float phase=x-88*t;
  float y=horizon(x)-(1-advance)*(286+206*rise+wav);
  y+=collapse*(horizon(x)+170-y)*.71f;
  float form=y;
  y+=(N.fractal(phase*.016f,14.9f+t*.31f)-.5f)*44;
  float low=883+bob-223*advance+18*sin(.0087f*x+1.98f*t);
  float drop=sq(sat((age-2.36f)/1.39f));
  float core=1-ss(-120,lead*.75f,x);
  float stage=(.054f+.156f*k+.238f*k*core+.566f*drop);
  stage*=1-.57f*advance;
  float fringe=N.fractal(.025f*(x-148*t),age*.54f);
  float lip=y+(low-y)*stage+(fringe-.5f)*(23+69*k);
  return {y,low,lip,age,advance,k,form,ss(.98f,.73f,advance)};
 }
 C face(V p,Wall w)const{
  float h=max(1.f,w.bottom-w.form),v=sat((p.y-w.form)/h);
  float depth=(p.y-w.lip)/h;
  // The stream lines turn through the hollow below the crest.
  float flowX=p.x+.37f*h*sin(PI*sq(v))-.46f*p.y-102*t;
  float flowY=p.y+251*t;
  float warp=N.fractal(flowX*.0035f,flowY*.0027f);
  float u=flowX+138*warp;
  float flutes=N.fractal(.025f*u,.00295f*flowY);
  float ice=N.fractal(.052f*u,.0057f*flowY);
  float sheen=ss(.52f,.83f,flutes);
  float bottom=ss(.58f,1.f,v);
  float jade=sat(.23f+.81f*w.advance+.32f*warp+.32f*(flutes-.5f));
  float hollow=bell((p.x-(lead-324))/455)*bell((v-.47f)/.33f)*w.curl;
  float transmission=(.49f+.77f*jade)*ss(1.06f,.046f,v)*(.52f+flutes*.54f+.43f*ice);
  transmission*=1-.78f*hollow;
  float shade=1-w.curl*.8f*ss(.285f,-.05f,depth);
  C c1=mix(C{.024,.404,.362},C{.198,.929,.562},jade);
  C c=mix(C{.011,.063,.104},c1,transmission*shade);
  c+=C{.028,.133,.188}*(.4f+1.6f*bottom);
  c+=C{.188,.451,.48}*(sheen*(.23f+.33f*bottom));
  float ripples=N.fractal(.071f*flowX+2.71f*ice,.016f*flowY+.21f*ice);
  float caustics=ss(.57f,.81f,ripples)*(.35f+.8f*bottom)*(.35f+.65f*sheen);
  c+=C{.177,.493,.569}*caustics;
  float shafts=N.fractal((p.x+.48f*p.y)*.017f-t*.29f,p.y*.00048f);
  c+=C{.29,.56,.32}*(sq(shafts)*transmission*.61f);
  c*=1-.41f*ss(.76f,.98f,v);
  float mist=N.fractal(flowX*.009f+2.7f*warp,flowY*.0065f+1.4f*ice);
  float foam=ss(.58f,.84f,mist)*ss(.57f,1.f,v);
  c+=frost*(foam*(.34f+.19f*ice));
  float foamlet=N.fractal(.108f*flowX+3*ice,.031f*flowY+6*mist);
  c+=frost*(ss(.705f,.845f,foamlet)*ss(.41f,.88f,mist)*ss(.59f,.93f,v));
  c+=C{.72,.94,.648}*(bell((p.x-1550)/354)*(.1f+.72f*sq(w.advance))*ss(.88f,0,v));
  return c;
 }
 C curtain(V p,Wall w)const{
  float d=w.lip-w.top;
  float v=sat((p.y-w.top)/max(1.f,d));
  float X=p.x-225.f*t-222*v*(1.4f-v)*w.curl,Y=p.y-167*t;
  float deformation=N.fractal(X*.0043f,Y*.004f);
  float phase=X+67*deformation+35*sin(X*.004f+1.7f*t);
  float rib=N.fractal(phase*.047f,Y*.0063f);
  float specular=N.fractal(phase*.092f,Y*.0163f);
  float mist=N.fractal(.022f*phase+2*deformation,.012f*Y-.7f*t+2*specular);
  float light=ss(.14f,.888f,.65f*deformation+.44f*rib-.24f*v)+.24f*w.advance;
  C c=mix(C{.018,.267,.301},C{.337,.926,.645},light);
  c+=C{.18,.35,.39}*(rib*.41f+.29f*specular);
  float foam=ss(.47f,.75f,mist-v*.19f+.17f*specular)*(.33f+.67f*ss(.12f,.98f,v));
  foam+=ss(58,1,p.y-w.top+35*(deformation-.5f))*(.57f+.43f*mist);
  foam+=ss(21,1,w.lip-p.y)*(specular+.26f)*ss(.64f,.14f,deformation);
  c=mix(c,frost,sat(foam));
  c*=1-.38f*ss(.68f,1.f,v)*w.curl;
  float streak=N.fractal(.19f*phase+4.31f*mist,Y*.061f+1.74f*rib);
  float bubble=N.fractal(.115f*p.x+8*deformation,.139f*Y+1.7f*specular);
  c+=frost*(ss(.63f,.85f,streak)*(.11f+.62f*mist));
  c+=frost*(ss(.59f,.83f,bubble)*ss(.77f,1,v)*.55f);
  c*=.91f+.16f*bubble;
  c+=solar*(.25f*w.advance+.38f*ss(.152f,0,v));
  return c;
 }
 // Project a displaced ocean strip in each vertical camera plane, drawing
 // distant facets first. A nearer swell can hide the surface behind it.
 void seaStrip(Image& im,int i)const{
  float x=(i+.5f)*im.dx,h=horizon(x);
  C previous{};
  float yp=0;
  for(float y=h;y<1181+im.dy;y+=im.dy){
   float z=y-h;
   float f=1/(z+89);
   float u=(x-1019)*f*1.68f,v=5140*f;
   float bump=.39f*sin(v*2.1f+u*1.24f+2.7f*t)+.26f*sin(2.51f*v-.72f*u+2.97f*t)+.19f*sin(v*1.74f+1.72f*u-1.3f*t);
   float swell=N.fractal(u*1.4f-.57f*t,v*1.62f+.75f*t);
   float py=y-bump*(4+.114f*z)-(swell-.5f)*(2+.15f*z);
   C now=ocean({x,y});
   now*=.87f+.29f*swell+.14f*bump;
   now+=frost*(ss(.54f,.8f,swell)*ss(.25f,.71f,bump)*.79f);
   if(y==h){previous=now;yp=py;}
   if(py>=yp){
    int lo=max(0,int(ceil(yp*im.scale-.5f))),hi=min(im.h-1,int(py*im.scale-.5f));
    for(int j=lo;j<=hi;++j)im(i,j)=mix(previous,now,sat(((j+.5f)*im.dy-yp)/(py-yp+.0001f)));
   }
   yp=py;previous=now;
  }
 }
 C draw(V p,Wall w,C sea)const{
  float y=p.y,x=p.x;
  float bottom=w.bottom+54*(N(.017f*x,.003f*y+t)-.5f)+12*sin(.03f*x-t*2.2f);
  float alpha=ss(w.top-1,w.top+1,y)*ss(bottom+32,bottom-87,y)*w.fade;
  C c;
  if(alpha<1)c=sea.b>0?sea:sky(p);
  if(alpha>0){
   C wave=y>w.lip?face(p,w):curtain(p,w);
   float shine=bell((x-sun.x)/244)*bell((y-sun.y)/178)*ss(5.68f,4.22f,t);
   wave+=C{.49,.469,.155}*(shine*(.43f+.46f*ss(315,0,y-w.top)));
   if(alpha>=1)c=wave;else c=mix(c,wave,alpha);
  }
  if(w.age>3.42f){
   float q=w.age-3.72f;
   float front=ss(-.21f,.17f,q);
   float center=840+60*sin(.007f*x-2*t);
   float lobe=165+369*ss(-.06f,1.31f,q)+48*sin(.0093f*x-2.01f*t);
   float a=(x-352*t)*.0067f,b=(y+55*t)*.0067f;
   float turbulent=N.fractal(a+1.41f*N(a,b),b-1.55f*N(a-.61f*t,b+t*.39f));
   float size=N.fractal(2*a+4*turbulent,2*b+.81f*t);
   float grain=N.fractal(13*a+2.2f*size,13*b+3.8f*turbulent);
   float pores=N.fractal(32*a+3*grain,34*b+3.3f*size);
   float foam=ss(1.04f,.798f,abs(y-center)/(lobe*front+.001f)+.86f*(.493f-turbulent)+.41f*(.54f-size)+.26f*(.5f-grain));
   float gleam=.47f*turbulent+.27f*size+.21f*grain+.12f*pores+.146f*ss(center+23,center-lobe,y);
   C cap=mix(C{.084,.254,.346},C{1.11,1.11,1.08},ss(.21f,.86f,gleam));
   cap+=C{.36,.41,.415}*(ss(.57f,.76f,pores)*ss(.36f,.61f,grain));
   c=mix(c,cap,foam*front);
  }
  float fogDepth=w.top-y;
  if(fogDepth>-45 && fogDepth<224 && w.fade>0){
   float wx=(x+t*244+fogDepth*1.68f)*.014f;
   float mist=N.fractal(wx,.0084f*(y+188*t));
   float droplets=N.fractal(wx*3.1f+mist,.031f*(y+193*t));
   float amount=ss(178,-.5f,fogDepth)*ss(-44,6,fogDepth)*w.fade*rise*(.18f+.45f*mist+.21f*droplets);
   c=mix(c,C{.941,.952,1},amount);
  }
  return c;
 }
 void spray(Image& im)const{
  Dice dice{799239};
  for(int i=0;i<14000;++i){
   float x=dice(-90,2080),cycle=dice(.52f,1.1f),a=fract(t/cycle+dice())*cycle;
   float vx=dice(112,427),vy=dice(51,273),r=dice(.41f,1.85f);
   float pulse=dice(.21f,.83f);
   Wall w=wall(x);
   V p{x-vx*a,w.top-vy*a+180*sq(a)+21*sin(x*.18f)};
   float power=w.fade*pulse*ss(cycle,cycle*.08f,a)*ss(0,.084f,a)*(.35f+.65f*rise);
   im.line(p,p+V{vx*.018f,vy*.008f},r,frost,power);
  }
  for(int i=0;i<6900;++i){
   float x=dice(-109,1974),a=fract(dice()+t*1.91f)*.52f;
   float r=dice(.36f,2.4f),vx=dice(-38,190),vy=dice(16,273);
   float pulse=dice(.26f,.85f);
   Wall w=wall(x);
   V p{x+vx*a,w.lip+vy*a+526*sq(a)+8*sin(.15f*x)};
   float alpha=pulse*ss(.44f,.08f,a)*ss(0,.04f,a)*w.fade*w.curl*ss(4.17f,3.27f,w.age);
   im.line(p,p+V{vx*.008f,vy*.014f},r,frost,alpha);
  }
  if(t<3.44f)return;
  for(int j=0;j<35000;++j){
   float x=dice(-259,2092),a=t-(3.568f+.00124f*x+dice(-.03f,1.36f));
   float vx=dice(-412,611),vy=dice(180,1389),r=dice(.55f,3.1f);
   float pulse=dice(.39f,1.f),y=dice(757,927);
   if(a<0||a>1.69f)continue;
   V p{x+vx*a,y-vy*a+679*sq(a)};
   C c=mix(C{.49,.76,.812},C{1,.996,.91},pulse);
   im.line(p,p+V{vx*.006f,(1360*a-vy)*.006f},r,c,pulse*ss(1.66f,.19f,a));
  }
 }
};
}
void scene(Image &im,float t){
 Sea s(t);
 for(int i=0;i<im.w;++i){
  Sea::Wall w=s.wall((i+.5f)*im.dx);
  s.seaStrip(im,i);
  for(int j=0;j<im.h;++j)im(i,j)=s.draw(im.pt(i,j),w,im(i,j));
 }
 s.spray(im);
 Image glow((im.w+3)/4,(im.h+3)/4);
 for(int j=0;j<glow.h;++j)for(int i=0;i<glow.w;++i){
  C c=im.at(glow.pt(i,j));
  glow(i,j)=c*ss(.647f,1.13f,lum(c));
 }
 glow.blur(max(1,int(6*im.scale)),2);
 for(int j=0;j<im.h;++j)for(int i=0;i<im.w;++i){
  V p=im.pt(i,j);
  C c=im(i,j)+glow.at(p)*.17f;
  auto film=[](float a){return a>.711f?.711f+.289f*(1-exp(-(a-.711f)/.32f)):a;};
  c={film(c.r),film(c.g),film(c.b)};
  im(i,j)=c*(1-.081f*sq((p.x-960)*.001f)-.09f*sq((p.y-540)/540));
 }
}
