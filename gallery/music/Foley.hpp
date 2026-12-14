#pragma once
#include <string>
// All cue times live on the same 24 Hz clock as the cut. Every foreground
// sound starts as pressure noise, a decaying mode or a phase trajectory.
namespace foley {
struct Shot {
 string key;
 int first,source,length;
 float t(int frame)const{return (first+frame-source)/24.f;}
 bool includes(int frame)const{return frame>=source && frame<source+length;}
 float at()const{return first/24.f;}
 float dur()const{return length/24.f;}
};
// Rapidly damped structural resonance. The pitch of the smallest materials
// changes as the struck surface stops bending.
void mode(float at,float frequency,float amplitude,float dur,float pan,float bend=0,float room=.22f){
 Send out(at,closeUp,amplitude,pan,room);
 float ph=0,df=frequency/SR;
 int n=int(dur*SR);float fall=expf(-6.f/n),a=1;
 float k=1,r=expf(-1/(.038f*SR));
 for(int i=0;i<n;i++){
  out.add(i,a*wave(ph)*soft(i/23.f)*soft((n-i)/99.f));
  ph+=df*(1+bend*k);ph-=floorf(ph);a*=fall;k*=r;
 }
}
// A very short stream of filtered air. Both width and centroid vary as
// the cavity sweeps past the ear.
void breath(float at,float dur,float peak,float amplitude,float lowHz,float highHz,float pan,float width,float room=.2f){
 if(dur<=0)return;
 int n=int(SR*dur);
 for(int j:{-1,1}){
  Low a,b,c;
  Send out(at,closeUp,.707f*amplitude,pan+width*j,room);
  for(int i=0;i<n;i++){
   float t=i/float(n);
   float u=glide(0,peak,t)*glide(1,peak,t);
   float hz=max(48.f,lowHz+(highHz-lowHz)*u),co=lp(hz);
   float h=a.run(white(),co);
   float x=c.run(h-b.run(h,lp(.34f*hz)),co);
   out.add(i,u*x*sqrtf(2500.f/hz));
  }
 }
}
void click(float at,float p,float v,float f){
 float k=f*(.96f+.08f*unit());
 mode(at,k,v,.056,p,.028,.44);
 mode(at+.0007f,k*1.773f,.41f*v,.034,p-.07f,-.014f,.37f);
 mode(at+.0012f,k*.311f,.42f*v,.049,p+.09f,.012,.18);
 breath(at-.0006f,.014f,.066f,v*1.42f,840,6400,p,.12f,.33f);
}
void iris(Shot s){
 // Bronze blades slide apart. Teeth take up the slack before the stop.
 int first=17;
 if(!s.includes(33))return;
 float t=s.t(first);
 breath(t-.114f,1.13f,.52f,.046f,510,1610,-.12f,.43f);
 for(int j=0;j<14;j++){
  float f=j/13.f;
  float offset=.81f*(f+.049f*wave(f+.08f));
  click(t+offset,-.51f+f,.0067f+.003f*white(),1220+140*f+235*white());
 }
 float last=t+.863f;
 click(last,.2f,.030f,1584);click(last+.030f,-.26f,.021f,1188);
 mode(last+.003f,212,.043f,.129f,-.11f,.079f);
 mode(last,2138,.009f,.157f,.31f,-.002f,.62f);
 for(int j=0;j<6;j++){
  float s=j/6.f;
  float d=t+.33f*s+.19f*s*s;
  mode(d,1934+118*white(),.0048f,.067f,s-.5f,.004f,.31f);
  mode(d+.002f,4144+220*white(),.0022f,.128f,.49f-s,-.002f,.24f);
 }
 mode(last,310,.016f,.55f,.12f,.003f,.45f);
 mode(last,437,.011f,1.14f,-.2f,0,.63f);
}
void wings(Shot s){
 // The slow wing drives the timbre and direction of a continuous high-speed
 // flutter. Each feather adds its own little pressure change on the downstroke.
 float phi=0,h=0,a=unit();
 Low airL,airR,l,r,jitter;
 float len=s.dur();
 for(int i=0;i<int(len*SR);i++){
  float x=i/float(SR),t=(s.source+x*24)/143.f;
  float phase=9.26f*t+.076f*wave(t)+.28f/T;
  float down=wave(phase-.09f),rise=.5f+.5f*down;
  float v=glide(0,.31f,x)*glide(len,len-.42f,x)*(.74f+.21f*wave(t*.93f+.2f));
  float freq=46+4.9f*down+1.8f*wave(5.81f*x)+7.3f*glide(.24f,.39f,t)+2.1f*wave(3.7f*x+.61f);
  float ae=rise*rise;
  float w=jitter.run(white(),.00093f);
  phi+=(freq+23.f*w)/SR;phi-=phi>=1;
  h+=(3.041f*freq+6.1f*wave(x*7.3f)+115.f*w)/SR;h-=h>=1;
  float y=wave(phi),rotor=.27f*y+.21f*wave(2*phi+.7f)+.16f*wave(h)+.082f*wave(4*phi+.37f)+.037f*wave(7*phi+a);
  float noise=(.17f+.69f*ae+.12f*wave(6.59f*x+a)+.13f*wave(2.49f*x))*(.69f+.29f*wave(2*phi+.9f)+.26f*wave(phi-.12f));
  float hh=lp(2150+2450*rise);
  float u=airL.run(white(),hh),z=airR.run(white(),hh);
  float f1=u-l.run(u,.131f),f2=z-r.run(z,.162f);
  rotor*=.24f+.19f*ae+.12f*wave(4.9f*x);
  float pan=-.48f+.40f*glide(.18f,.32f,t)+.13f*down;
  Pair body={rotor*(1.07f-pan)+noise*.88f*f1,rotor*(.98f+pan)+noise*.97f*f2};
  int j=roundf(s.at()*SR)+i;
  if(j<samples)closeUp[j]+=body*(v*.036f);
 }
 // The wing passes close to the lens once.
 float fast=s.t(38);
 if(s.includes(38)){
  breath(fast-.181f,.27f,.51f,.033f,721,3860,-.31f,.25f,.09f);
  for(int i=0;i<12;i++){
   float x=unit();
   breath(fast-.062f+x*.10f,.03f+.057f*unit(),.6f,.008f,3520,7700,-.21f+white()*.1f,.22f,.11f);
  }
 }
}
void train(Shot s){
 // A distant pair of wheels on jointed track, then traction motors and a
 // resonant body of air travelling past the listener from left to right.
 float start=s.at(),length=s.dur();
 bool close=s.key=="javascript-01";
 bool mid=s.key=="typescript-01";
 int n=int(SR*length);
 float level=close?.87f:mid?.53f:.29f;
 // Air against the embankment carries over the cuts.
 breath(start-.63f,length+1.63f,.54f,level*.146f,84,650,-.11f,.58f,.31f);
 float phase=0,traction=0;
 Low wind,chassis;
 for(int i=0;i<n;i++){
  float x=i/float(n),v=glide(0,.19f,x)*glide(1,.715f,x);
  float y=x*2-1,pan=.77f*y;
  float across=1/sqrtf(.76f+y*y*3.44f);
  float base=(close?74.f:58.f)*(1-.13f*y*across);
  float rough=chassis.run(white(),.014f);
  phase+=base/SR;phase-=floorf(phase);
  traction+=(base*(close?7.45f:4.7f)+3.4f*rough)/SR;traction-=floorf(traction);
  float rotor=wave(phase)+.38f*wave(2*phase+.23f)+.17f*wave(7*phase-.13f);
  float airRush=wind.run(white(),.11f+.13f*across);
  float body=rotor*.024f+.009f*wave(traction)+.38f*rough+.041f*airRush;
  Pair z=place(pan)*(body*level*v*across);
  int at=roundf(start*SR)+i;
  if(at<samples){closeUp[at]+=z;hall[at]+=z*.16f;}
 }
 float gap=close?.266f:mid?.376f:.515f;
 for(float x=0;x<length;x+=gap){
  float pos=2*x/length-1;
  float v=level*(.92f+.19f*white())*(1-.71f*pos*pos);
  for(int j=0;j<2;j++){
   float at=start+x+j*gap*.31f+.003f*white();
   mode(at,123-7*pos,.148f*v,.19f,.68f*pos,.067f);
   mode(at+.002f,186-14*pos,.089f*v,.13f,.51f*pos,.14f);
   mode(at+.002f,2167-172*pos,.012f*v,.211f,.66f*pos,.026f);
   mode(at+.001f,673-56*pos,.032f*v,.21f,.71f*pos,.011f);
   click(at,.68f*pos,.036f*v,1390-126*pos);
   breath(at,.057f,.1f,.093f*v,620,3900,.62f*pos,.19f);
  }
 }
 if(close){
  breath(start-.57f,length+1.13f,.453f,.067f,106,1250,.17f,.74f,.15f);
  breath(start+.29f,1.11f,.47f,.071f,280,2700,.54f,.34f,.2f);
 }
 if(!close){
  // Steam escaping past two valves, followed by a short two-pitch whistle.
  for(float x=0;x<length;x+=gap)breath(start+x,.52f,.24f,.089f*level,223,1770,-.58f+x/length,.37f);
  if(mid)for(int j=0;j<2;j++){
   float ph=0,f=j?521.f:391.f;
   Send wh(start+.072f,closeUp,j?.019f:.032f,-.14f,.89f);
   for(int n=0;n<int(SR*1.22f);n++){
    float y=n/float(SR);
    float env=glide(.02f,.18f,y)*glide(1.08f,.71f,y);
    wh.add(n,env*(.72f+.14f*wave(5.17f*y))*(wave(ph)+.22f*wave(2*ph)+.035f*wave(5*ph)));
    ph+=f/SR*(1-.031f*y-.072f*(1-env)+.005f*wave(5.34f*y));ph-=ph>=1;
   }
   breath(start,.98f,.41f,.041f,1220,3420,-.23,.42f,.77f);
  }
 }
}
void tinyBubble(float at,float f,float v,float pan,float dur){
 // A small air pocket oscillates faster as it closes.
 Send out(at,closeUp,v,pan,.33f);
 int n=int(SR*dur);
 float phi=0;
 for(int i=0;i<n;i++){
  float a=i/float(n);
  float amp=glide(0,.04f,a)*expf(-5.5f*a)*glide(1,.82f,a);
  out.add(i,amp*(wave(phi)+.15f*wave(2*phi+.18f)));
  phi+=f*(.936f+.145f*(1-expf(-a*6.3f)))/SR;phi-=floorf(phi);
 }
}
void splash(float t){
 breath(t-.014f,.55f,.18f,.194f,370,2020,.1,.4,.26);
 mode(t,96,.13,.19,.12,.94);
 for(int i=0;i<57;i++){
  float r=unit(),f=370+2570*unit();
  tinyBubble(t+.032f+r*r*.51f,f,(.009f+.019f*unit())*(1-r*.77f),white()*.63f,.009f+39.f/f);
 }
}
void hammer(float at){
 // A heavy steel attack with a high anvil ring and a short spray of grit.
 const float f[]={162,328,773,1392,2463,3655,5020,6991};
 const float a[]={.105,.085,.051,.042,.029,.022,.016,.01};
 const float dur[]={.19,.28,.37,.494,.41,.31,.29,.23};
 for(int j=0;j<8;j++)mode(at+.00025f*j,f[j],a[j],dur[j],-.11f+j*.05f,.003f,.4f);
 breath(at-.001f,.071f,.044f,.28f,810,5500,0,.32f);
 for(int j=0;j<24;j++){
  float x=unit();
  click(at+.019f+.29f*x,white()*.76f,.008f*(1-.62f*x),2813+1128*white());
 }
}
void ice(float at){
 // Brittle ice. A tight train of irregular, asymmetric stress failures runs
 // away from the contact. Each new crack is shorter than its parent. Damped
 // high modes arrive before the lower, slower waves in the sheet.
 for(int j=0;j<4;j++){
  float x=j/4.f,v=(j==0?1.f:.33f)*(1-.46f*x);
  float t=at+(j==0?0.f:.57f*x*x);
  float p=-.43f+x;
  mode(t,121.f+48.f*x,.093f*v,.152f,p,.22f,.24f);
  breath(t-.0025f,.039f+.013f*unit(),.084f,.281f*v,645,7580,p,.41f,.29f);
  for(int k=0;k<8;k++){
   float y=k/7.f;
   float f=(3610+500*x)*powf(.144f,y);
   mode(t+.027f*y*y,f,.018f*v,.064f+y*.165f,p+.21f*y,-.035f,.43f);
  }
 }
 for(int j=0;j<89;j++){
  float x=unit(),r=x*x;
  float t=at-.016f+r*.466f;
  float v=(1-x*.78f)*(.47f+.61f*unit());
  float p=clamp(.93f*white()*(.5f+x),-1.f,1.f);
  breath(t,.0022f+.0022f*unit(),.15f,.196f*v,600,5480+3200*unit(),p,.095f,.31f);
  mode(t,1960+3490*unit(),.018f*v,.025f+.042f*unit(),p,-.023f,.49f);
 }
 // Fine trapped air, kept below the decay of the bell.
 for(int j=0;j<22;j++){
  float x=unit();
  tinyBubble(at+.076f+1.3f*x*x,2010+2347*unit(),(.001f+.004f*unit())*(1-.86f*x),.68f*white(),.023f+.016f*unit());
 }
}
void porthole(float at,float len){
 // Sonar heard from within the little cabin. The first return is bright,
 // the second and third are diffuse and low-passed by distance.
 breath(at-.36f,len+.86f,.52f,.040f,88,261,.14f,.59f,.32f);
 float pts[]={.032f,.395f,.83f,1.29f};
 float vol[]={.047f,.017f,.007f,.003f};
 for(int j=0;j<4;j++){
  Send out(at+.32f+pts[j],closeUp,vol[j],-.45f+.32f*j,.77f);
  float p=0;
  for(int i=0;i<35000;i++){
   float x=i/float(SR),e=glide(0,.006f+.005f*j,x)*glide(.67f,.09f,x);
   out.add(i,e*expf(-6.3f*x)*(wave(p)+.18f/(j+1)*wave(p*2)));
   p+=(868.f+22.f*glide(0,.092f,x)-3*j)/SR;p-=p>=1;
  }
 }
}
void flypast(Shot s){
 float at=s.at(),len=s.dur()+.653f;
 for(int j=0;j<3;j++){
  float p=0,lag=.13f*j;
  float move=j==2?1.0f:.42f;
  float tmax=s.dur()*.55f+.11f*(j-1);
  Low rough;
  for(int i=0;i<int(SR*len);i++){
   float t=i/float(SR),s=(t-tmax-lag)*2.63f;
   float dis=1/sqrtf(1+s*s),pan=.92f*s*dis;
   float f=(97.f+3.1f*j)*(1-.22f*pan+.0071f*wave(t*6.75f));
   float r=rough.run(white(),.123f);
   float x=wave(p)+.53f*wave(2*p+.24f)+.26f*wave(4*p)+r*(1.67f+wave(p));
   int k=int(at*SR)+i;
   if(k>=0&&k<samples)closeUp[k]+=place(pan)*(x*.040f*move*dis*glide(0,.21f,t)*glide(len,len-1.14f,t));
   p+=f/SR;p-=p>=1;
  }
 }
}
void firework(float t,float pan,float amplitude){
 mode(t,62,.118f*amplitude,.58f,pan,1.49f,.72f);
 breath(t-.002f,.44f,.075f,.207f*amplitude,170,1230,pan,.37,.81);
 for(int i=0;i<94;i++){
  float r=.09f+.85f*unit(),v=(1.11f-r)*amplitude;
  float pos=pan+white()*.75f*r;
  breath(t+r,.021f+.068f*unit(),.083f,v*.059f,728,2340+1730*unit(),pos,.09f,.72f);
 }
}
void apply(Shot s){
 if(s.key=="c-01" && s.includes(60)){
  breath(s.t(46),.71f,.6f,.043f,264,1460,-.19,.26);
  breath(s.t(60),.28f,.4f,.030f,200,3180,.21,.25);
 }
 if(s.key=="glsl-14")iris(s);
 if(s.key=="glsl-01" && s.includes(64)){
  float t=s.t(64);
  mode(t,54,.069f,1.26f,.06,.74f,.68f);
  breath(t-.44f,1.52f,.325f,.099f,112,935,.02f,.67f,.44f);
 }
 if(s.key=="c-02")wings(s);
 if(s.key=="perl-01"&&s.includes(54)){
  breath(s.t(42),1.22f,.4f,.122f,169,1700,.21f,.43f,.29f);
  for(int i=0;i<18;i++)click(s.t(53)+unit()*.64f,.21f+.25f*white(),.014f*unit(),1342+834*white());
 }
 if(s.key=="postscript-01"||s.key=="typescript-01"||s.key=="javascript-01")train(s);
 if(s.key=="swift-01")for(int x:{36,72,90})if(s.includes(x))click(s.t(x),.21f*white(),.058f,1692);
 if(s.key=="opencl-06" && s.includes(54))splash(s.t(54));
 if(s.key=="opencl-10" && s.includes(60)){
  float t=s.t(60);
  mode(t,266,.183f,.13f,-.04f,1.01f,.22f);
  mode(t,817,.072f,.068f,.04f,.76f,.13f);
  breath(t,.065f,.12f,.22f,560,4790,-.06f,.21f);
 }
 if(s.key=="cpp-04")for(int strike:{46,103})if(s.includes(strike))hammer(s.t(strike));
 if(s.key=="metal-08"&&s.includes(76))mode(s.t(76),48,.13f,.95f,.1f,1.34f,.46f);
 if(s.key=="opencl-05" && s.includes(56))ice(s.t(56));
 if(s.key=="kotlin-01")porthole(s.at(),s.dur());
 if(s.key=="java-01")flypast(s);
 if(s.key=="javascript-02"&&s.includes(89))firework(s.t(89)+.064f,.28f,.59f);
 if(s.key=="cpp-01" && s.includes(81)){
  breath(s.t(58),1.92f,.58f,.033f,166,1080,-.15f,.43f);
  for(float frame:{70.f,72.5f,78.5f,86.f}){
   float at=s.t(int(frame))+.008f*white();
   for(int j=0;j<15;j++){
    float off=unit();
    float amp=.0021f+.020f*(1-off);
    breath(at+.15f*off*off,.004f+.021f*unit(),unit()*.44f+.11f,amp,1530,6510,.32f*white(),.14f);
   }
  }
 }
}
void perform(bool solo){
 uint32_t preserve=seed;
 seed=0xA1163581;
 if(solo){
  for(auto bus:{&air,&body,&closeUp,&hall,&dub}) fill(bus->begin(),bus->end(),Pair{});
  fill(side.begin(),side.end(),0.f);
 }
 Shot s;char key[96];int count=0;
 while(scanf("%95s %d %d %d",key,&s.first,&s.source,&s.length)==4){
  s.key=key;
  if(s.first!=count || s.source<0 || s.source+s.length>144 || s.length<1 || s.first+s.length>1920)exit(12);
  count+=s.length;
  apply(s);
 }
 if(count!=1920)exit(13);
 seed=preserve;
}
}
