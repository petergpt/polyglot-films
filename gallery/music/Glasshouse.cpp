// GLASSHOUSE. An eighty-second original score, forty bars of 4/4 at 120 bpm.
// Build with clang++ -std=c++17 -O3 Glasshouse.cpp -o glasshouse
// Prints 48 kHz stereo floating-point audio. No samples, MIDI files or plugins.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
using namespace std;
constexpr int SR=48000, seconds=80, samples=SR*seconds;
constexpr float PI=3.141592654f,T=2*PI;
struct Pair{
 float l=0,r=0;
 Pair operator*(float s)const{return {l*s,r*s};}
 Pair operator+(Pair a)const{return {l+a.l,r+a.r};}
 Pair& operator+=(Pair a){l+=a.l;r+=a.r;return *this;}
};
vector<Pair> air(samples),body(samples),closeUp(samples),hall(samples),dub(samples);
vector<float> side(samples);
float limit(float x){return max(0.f,min(1.f,x));}
float soft(float x){x=limit(x);return x*x*(3-2*x);}
float glide(float a,float b,float x){return soft((x-a)/(b-a));}
float db(float q){return powf(10.f,.05f*q);}
float pitch(float m){return 440*exp2f((m-69.f)/12);}
uint32_t seed=0x06236u;
float white(){seed^=seed<<13;seed^=seed>>17;seed^=seed<<5;return double(int32_t(seed))/2147483648.;}
float unit(){return .5f*(1+white());}
constexpr int tableSize=32768;
float table[tableSize+1];
float wave(float phase){
 phase-=floorf(phase);
 float t=phase*tableSize;
 int i=min(tableSize-1,int(t));
 return table[i]+(table[i+1]-table[i])*(t-i);
}
Pair place(float pan){
 pan=clamp(pan,-1.f,1.f);
 return {sqrtf(.5f-.5f*pan),sqrtf(.5f+.5f*pan)};
}
struct Send{
 int origin;
 vector<Pair>* stream;
 Pair pos;
 float rev,echo;
 Send(float sec,vector<Pair>& track,float amp,float pan,float wet=0,float send=0):
   origin(lroundf(SR*sec)),stream(&track),pos(place(pan)*amp),rev(wet),echo(send){}
 inline void add(int j,float x){
   int i=origin+j;if(i<0||i>=samples)return;
   Pair sig=pos*x;
   (*stream)[i]+=sig;
   if(rev>0)hall[i]+=sig*rev;
   if(echo>0)dub[i]+=sig*echo;
 }
};
struct Low{
 float value=0;
 float run(float x,float k){return value+=k*(x-value);}
};
float lp(float hz){return 1-expf(-T*hz/SR);}
struct Bell{
 float a=0,b=0;
 float run(float x,float f,float damp){
  float k=2*wave(.5f*f/SR);
  b+=k*(x-a-damp*b);a+=k*b;return b;
 }
};
// Struck keys under felt. Two banks of progressively stretched, beating modes.
// An extra node at 2.71 times the fundamental gives the top notes a glass edge.
void keys(float sec,float note,float velocity,float pan,float length=2.5f,float glass=.0f,float echo=.12f){
 const float f=pitch(note),cents=.0011f+.0004f*white();
 const float ratios[]={1,2.0006,3.0021,4.006,5.012,6.021,7.035,8.054,2.711,4.14};
 const float gain[]={1,.43,.25,.11,.072,.052,.04,.03,.43,.12};
 float amp=velocity*powf(210/f,.21f)*.133f;
 float wet=.48f+glass*.19f;
 for(int k=0;k<10;k++){
  float freq=f*ratios[k];if(freq>15500)continue;
  float strength=gain[k]*(k<8?1-glass*.28f:glass);
  if(k>=1&&k<8)strength*=.33+.62*velocity;
  float hold=length/(1+.35f*k);if(k>=8)hold=length*.22f;
  if(k==1||k==3)hold*=1.25f;
  if(strength<.001)continue;
  int count=int((hold+.06f)*SR);
  float drop=expf(-5.5f/count),m=1;
  float p=.007f*k+.015f*white(),df=freq/SR,dg=df*cents*float(.9+.1*white());
  Send ch(sec,air,amp*strength,pan+.08f*white(),wet,echo);
  float slope=1.f/(SR*(.0025f+.003f*(1-glass)));
  for(int i=0;i<count;i++){
   float y=(.52f*wave(p)+.48f*wave(p+dg*i))*m;
   ch.add(i,y*soft(i*slope)*limit((count-i)/480.f));
   p+=df;p-=p>=1.f;m*=drop;
  }
 }
 Low l,h;
 Send hit(sec,closeUp,amp*.55f,pan,.22f);
 float am=lp(1700+f),bm=lp(550);
 for(int i=0;i<SR*.057;i++){
  float t=i/float(SR);float n=l.run(white(),am);
  hit.add(i,((n-h.run(n,bm))*.85f+.16f*wave(179*t))*soft(t/.0009f)*expf(-120*t));
 }
}
// A section of bow-like tones with independent vibrato, start phase and stereo placement.
void bowed(float t,float note,float length,float amp,float pan,float attack=.35f,float colour=.6f){
 float base=pitch(note);
 int num=5;
 for(int j=0;j<num;j++){
  float f=base*(1+.0026f*(j-2)+white()*.0007f);
  float vSpeed=4.1f+unit()*1.8f,r=unit(),q=unit(),ph=unit();
  float delta=f/SR,drift=.00085f+.0019f*unit();
  float span=length+.2f*unit(),rise=attack*(1+.16f*white());
  int count=roundf(span*SR);
  float end=min(.8f,.33f*length);
  Send out(t+.059f*unit(),body,.045f*amp,pan+.24f*(j-2),.43f);
  Low breath;
  for(int i=0;i<count;i++){
   float s=i/float(SR);
   float env=soft(s/rise)*soft((span-s)/end)*(.86f+.11f*wave(.79f*s+q)+.04f*wave(s*2.12f+r));
   float bow=wave(ph)+.38f*wave(2*ph)+(.15f+colour*.13f)*wave(3*ph+.12f);
   float light=env*(.5+.24f*wave(.29f*s+r)+.26f*colour);
   bow+=light*(.21f*wave(4*ph+.1f)+.136f*wave(5*ph+.5f)+.12f*wave(6*ph)+.075f*wave(7*ph)+.056f*wave(9*ph));
   bow+=.021f*breath.run(white(),.32f);
   out.add(i,bow*env);
   ph+=delta*(1+drift*wave(s*vSpeed+r)+.0008f*wave(.81f*s+q)-.0035f*expf(-s*15));ph-=ph>=1.f;
  }
 }
}
// Twin detuned reeds, sweeping from soft sine to a resonant brass spectrum.
void horn(float sec,float m,float dur,float volume,float pan,float timeToPeak=.38){
 float f=pitch(m);
 for(int j=-1;j<=1;j++){
  Send out(sec+.025f*(j+1),body,.084f*volume,pan+.22f*j,.48f,.03f);
  float ph=unit(),vib=unit(),d=f*(1+j*.0034f)/SR;
  for(int i=0;i<int(SR*dur);i++){
   float t=i/float(SR),exp=soft(t/timeToPeak)*soft((dur-t)/min(.48f,dur*.38f));
   float evolve=exp*(.8f+.16f*wave(.4f*t+vib));
   float o=wave(ph)+.5f*wave(2*ph+.12f)+evolve*(.42f*wave(3*ph+.3f)+.36f*wave(4*ph)+.32f*wave(5*ph+.3f)+.16f*wave(6*ph+.1f)+.09f*wave(7*ph));
   out.add(i,o*exp);
   ph+=d*(1-.018f*expf(-t*30)+.0018f*wave(4.3f*t+vib));ph-=ph>=1;
  }
 }
}
void pulse(float sec,float m,float dur,float volume,float pan=0){
 Send out(sec,body,.125f*volume,pan,.2f,.115f);
 float f=pitch(m),p=0;
 for(int i=0;i<int(dur*SR);i++){
  float t=i/float(SR),e=soft(t/.0025f)*soft((dur-t)/(.42f*dur))*expf(-2.8f*t/dur);
  float q=wave(p+.129f*e*wave(2*p));
  q+=.39f*wave(2*p+.02f)+.13f*e*wave(3*p+.34f);
  out.add(i,e*q);
  p+=f/SR*(1+.014f*expf(-t*70));p-=p>=1;
 }
}
void low(float sec,float m,float dur,float volume,bool accent=false){
 float f=pitch(m);if(f<32)f*=2;
 float p=0;
 Send out(sec,body,volume*.265f,0,.035f);
 for(int i=0;i<int(dur*SR);i++){
  float t=i/float(SR),q=expf(-t*6);
  float gate=soft(t/(accent?.012f:.067f))*soft((dur-t)/min(.18f,dur*.37f));
  float y=wave(p)+(.22f+.22f*q)*wave(2*p)+.155f*wave(3*p+.86f)+.081f*wave(4.003f*p);
  out.add(i,y*gate*(.81f+.19f*q));
  p+=f/SR*(1+.04f*expf(-t*20));p-=p>=1;
 }
}
// Drums are damped membranes and filtered bursts, with a pitch drop just after contact.
void kick(float sec,float amp=1,float bass=46.f){
 Send out(sec,closeUp,.665f*amp,0,.062f);
 Low l;int start=out.origin;
 for(int i=0;i<SR*.7f;i++){
  float s=i/float(SR);
  float p=bass*s+2.91f*(1-expf(-s*43))+.4f*(1-expf(-s*226));
  float x=wave(p)+.235f*wave(1.986f*p)*expf(-16*s);
  float tap=(.72f*l.run(white(),.5f)+.25f*wave(1050*s))*expf(-490*s);
  out.add(i,soft(s*2250)*(.84f*tanhf(1.63f*x)*expf(-s*8.6f)+tap)*soft((.7f-s)*30));
  if(i+start>=0&&i+start<samples)side[i+start]=max(side[i+start],min(1.f,amp)*soft(s*220)*expf(-s*8));
 }
}
void drum(float sec,float n,float amp,float pan){
 Send out(sec,closeUp,.263f*amp,pan,.48f,.06f);
 float base=pitch(n),att=white();
 Low l,h;
 for(int i=0;i<SR*1.25f;i++){
  float t=i/float(SR);
  float p=base*(t+.0088f*(1-expf(-37*t)));
  float x=wave(p)+.48f*wave(p*1.55f-.18f)*expf(-4*t)+.28f*wave(2.32f*p)*expf(-7*t)+.16f*wave(3.37f*p+att)*expf(-9*t);
  float r=l.run(white(),.22),slap=(r-h.run(r,.048f))*2.7f*expf(-t*36);
  out.add(i,(x*expf(-t*5.7f)+slap)*soft(t/.0017f));
 }
}
void brush(float sec,float v,float pos,float len,float hz=6700){
 Send out(sec,closeUp,v*.163f,pos,.35f,.1f);
 Low l,h;float a=lp(hz),b=lp(hz*.55);Bell shell;
 for(int i=0;i<SR*len;i++){
  float t=i/float(SR),n=white(),w=l.run(n,a);
  float o=w-h.run(w,b)+.085f*shell.run(n,hz*.74f,.18f);
  out.add(i,o*expf(-5.5f*t/len)*soft(t/.0017f)*soft((len-t)/.005f));
 }
}
void rim(float sec,float v,float pan){
 drum(sec,54,.49f*v,pan);
 Send out(sec,closeUp,.22f*v,pan,.37f,.14f);
 Low l,h;
 for(int i=0;i<SR*.5;i++){
  float t=i/float(SR),n=l.run(white(),.68f),f=n-h.run(n,.072f);
  float r=wave(188*t+.15f*(1-expf(-t*60)))+.31f*wave(321*t);
  float taps=expf(-17*t)+.45f*expf(-52*abs(.011f-t))+.4f*expf(-68*abs(.023f-t));
  out.add(i,soft(t/.0011f)*(f*taps*1.31f+r*expf(-26*t)*.56f));
 }
}
void wind(float begin,float peak,float fade,float volume,float lowHz,float highHz,float pos=0){
 for(int ch=-1;ch<=1;ch+=2){
  Send out(begin,air,volume*.43f,clamp(pos+.58f*ch,-1.f,1.f),.43f,.05f);
  Low l,h,extra;Bell body;
  float k=unit();
  for(int i=0;i<SR*(fade-begin);i++){
   float t=begin+i/float(SR),d=glide(begin,peak,t)*glide(fade,peak,t);
   float w=d*d*(.93f+.08f*wave(2.4f*t+k));
   float freq=lowHz+(highHz-lowHz)*w;
   float n=white(),a=l.run(n,lp(freq)),q=extra.run(a-h.run(a,lp(freq*.36f)),lp(1.3f*freq));
   float x=body.run(n,freq*.58f,.29f);
   out.add(i,(q+.104f*x)*w*sqrtf(1100/freq));
  }
 }
}
// Harmonic map. Left hand is MIDI numbers in the first two octaves. The top voice
// moves through extensions of the chord independently of the bass.
struct Chord { int bass;int voice[6]; };
const Chord changes[]={
 {38,{50,57,62,65,69,76}}, // D minor add 9
 {34,{46,53,62,65,69,72}}, // B flat 6/9
 {29,{48,53,60,64,69,72}}, // F major 7
 {36,{48,55,62,64,67,74}}, // C add 9
 {31,{43,50,58,62,65,69}}, // G minor 9
 {33,{45,52,57,62,64,69}}, // Asus
 {33,{45,52,57,61,64,70}}, // A7 b9
 {38,{50,57,62,67,69,76}}, // open D
 {40,{52,55,60,64,67,74}}, // C over E
 {29,{53,57,62,65,69,74}}, // D minor over F
 {34,{46,53,57,62,65,76}}, // Lydian
 {33,{45,52,60,64,67,72}}, // A minor
 {38,{50,57,62,66,69,76}}  // D major
};
const int map40[40]={
  7,0,10,3,   0,0,1,10,   2,8,4,5,
  0,1,2,3,    4,9,1,6,    7,10,4,5,
  0,1,2,3,    0,3,1,5,    4,0,1,3,
  4,5,12,12
};
struct KeyNote{float t,n,v,l;};
void line(initializer_list<KeyNote> notes,float glass=.25f,float pan=.1f){
 for(auto [t,n,v,l]:notes)keys(t,n,v,pan+.18f*white(),l,glass,.19f);
}
// A struck glass bar. Unequal decay rates expose the stable pitch after a
// colourful attack. The two nearly coinciding low modes beat in opposite ears.
void pane(float at,float note,float velocity,float pan,float duration=2.3,float brightness=1) {
 float f=pitch(note);
 const float ratio[]={.9991f,1.0009f,1.994f,2.703f,3.483f,4.902f,6.45f,8.91f};
 const float level[]={.59f,.56f,.32f,.22f,.19f,.098f,.072f,.05f};
 const float decay[]={1,.85f,.64f,.334f,.202f,.174f,.102f,.059f};
 for(int j=0;j<8;j++){
  float harmonic=f*ratio[j];
  if(harmonic>16000)continue;
  float span=duration*decay[j];
  float step=harmonic/SR;
  float gain=.138f*velocity*level[j]*(j>1?brightness:1)*powf(657/f,.39f);
  Send send(at,air,gain,pan+(j&1?.22f:-.22f),.74f,j<3?.14f:.045f);
  int count=int(span*SR);
  float drop=expf(-6.f/count),vol=1;
  float p=.054f*j;
  for(int i=0;i<count;i++){
   float env=soft(i/(SR*.00315f))*soft((count-i)/(SR*.014f));
   send.add(i,env*vol*wave(p));
   p+=step*(1+.004f*expf(-i/(SR*.009f)));p-=p>=1;vol*=drop;
  }
 }
 Send tap(at,closeUp,.045f*velocity,pan,.33f);
 Low mid,lowcut;
 for(int i=0;i<3600;i++){
  float t=i/float(SR);
  float dust=mid.run(white(),.43f);dust-=lowcut.run(dust,.09f);
  tap.add(i,(dust+.35f*wave(.16f+f*.51f*t))*expf(-129*t)*glide(0,.0008f,t));
 }
}
void sung(initializer_list<KeyNote> notes,float pos,float light) {
 int i=0;
 for(auto [at,note,velocity,hold]:notes){
  pane(at,note,velocity,pos+(i%2==0?.08f:-.08f),hold,light);
  ++i;
 }
}
// A very soft breathing unison of two high bowed tones. It swells up from
// a bell harmonic and slides into pitch as the players meet on the note.
void threadTone(float sec,float note,float dur,float v,float pan) {
 float f=pitch(note);
 for(int j=-1;j<=1;j+=2){
  float p=unit(),q=unit();
  float df=f/SR*(1+j*.00068f);
  float bow=unit();
  Send out(sec,body,v*.055f,pan+.26f*j,.67f,.063f);
  Low edge,lag;
  for(int i=0;i<int(SR*dur);i++){
   float s=i/float(SR),e=glide(0,.32f*dur,s)*glide(dur,.56f*dur,s);
   float breath=edge.run(white(),.57f);
   float flut=breath-lag.run(breath,.23f);
   float sing=wave(p)+e*.135f*wave(2*p)+.205f*wave(3*p+.27f)+.05f*wave(4*p+.06f);
   out.add(i,e*(.85f+.15f*wave(s*1.34f+bow))*(sing+.125f*flut));
   p+=df*(1-.011f*expf(-14*s)+.0032f*wave(4.83f*s+q)*e);p-=p>=1;
  }
 }
}
void lights(){
 // The answer arrives only after the held note at the ice break.
 pane(40.001f,86,.53f,.27f,4.6f,.85f);
 threadTone(40.12f,74,3.25f,.20f,.22f);
 pane(42.756f,81,.34f,-.33f,2.51f,.62f);
 threadTone(44.255f,76,2.86f,.21f,-.12f);
 // Rising answer, still largely in the register of the first notes
 sung({{57.495,74,.82,2.5},{58.244,76,.56,1.8},{58.51,77,.67,2.6},{59.25,81,.72,2.5},
       {61.01,77,.85,2.3},{61.74,81,.56,1.5},{62.006,79,.76,2.5},{63.04,76,.52,2.1}},.19f,.74f);
 threadTone(57.50f,74,1.29f,.37f,.15f);
 threadTone(59.25f,81,1.84f,.39f,-.18f);
 threadTone(61.f,77,1.72f,.35f,.08f);
 // Move to a higher register, reach the apex and settle over the final cadence.
 sung({{64.506,79,.74,2.4},{65.26,81,.61,2.2},{65.50,82,.83,1.8},{66.01,81,.60,2.4},
       {66.753,84,.78,2.5},{67.00,86,.82,2.1},{67.504,88,.72,2.6},{68.009,89,1.04,4.2},
       {69.508,88,.61,2.6},{69.765,84,.59,1.8},{70.023,86,.82,3.4},
       {70.77,84,.58,1.8},{71.01,79,.73,2.8},{72.016,82,.78,3.6},
       {73.004,81,.52,2.4},{74.011,76,.67,3.1},{74.760,79,.38,1.33},{75.018,81,.51,2.7}},-.21f,.86f);
 threadTone(64.49f,79,1.33f,.35f,.19f);
 threadTone(65.49f,82,1.3f,.33f,-.21f);
 threadTone(66.68f,84,.96f,.45f,.21f);
 threadTone(67.025f,86,1.14f,.46f,-.17f);
 threadTone(68.f,89,2.12f,.47f,.10f);
 threadTone(70.015f,86,1.66f,.52f,-.21f);
 threadTone(71.95f,82,1.49f,.36f,.16f);
 pane(77.758f,86,.19f,.42f,2.7f,.74f);
}

void score(){
 // The four-note call. The last interval comes back, inverted, in the coda.
 wind(-2.f,.24f,4.4f,.31f,90,860);
 line({{.06,74,1.04,4.7},{.81,76,.62,3},{1.03,69,.72,3.5},{2.01,65,.74,3.7},
       {3.52,69,.42,2.2},{4.01,62,.81,6},{4.76,65,.5,4},{5.015,69,.79,3},
       {5.765,76,.62,2.6},{6.49,79,.6,3},{7.03,76,.39,2},{7.78,72,.45,1.2}},.47f,-.17f);
 keys(.03,50,.76,-.12,5);keys(.047,57,.46,.32,3.7);
 low(.24,38,3.3,.38);low(4.08,34,1.9,.47);low(6.14,36,1.78,.46);
 drum(3.98,38,.36,-.25); wind(4.87,7.91,9.5,.57,190,3900);
 for(int i=0;i<6;i++)brush(5.75f+i*.375f,.105f+i*.037f,.72f*white(),.116,4650);
 // Harmonic bed, lifting piano hammers, clockwork eighths, then quick intertwined pulses.
 int order1[]={0,2,3,1,4,3,2,1};
 int order2[]={1,2,4,3,1,5,2,4};
 for(int b=0;b<40;b++){
  const Chord& c=changes[map40[b]];
  float at=b*2;
  float mass=b<2?.17f:b<4?.27f:b<8?.43f:b<12?.56f:b<19?.78f:b==19?.47f:b<22?.22f:b<24?.52f:b<30?.72f:b<36?.96f:b<38?.85f:.48f;
  int nv=(b<4||b==20||b==21)?4:5;
  for(int v=0;v<nv;v++){
   if(b==39)continue;
   float dur=b==19?1.67f:b==38?4.24f:2.80f;
   float attack=b==20?.82f:b==38?.32f:b>=24?.205f:.56f;
   float amp=mass*(v==0?.86f:v==1?.79f:v==2?.69f:v==3?.72f:.55f);
   bowed(at-.18f+v*.021f,c.voice[v],dur,amp,((v*3)%5-2)*.226f,attack,b>=24?.91f:.4f);
  }
  if(b>=4&&b<20||b>=24&&b<=37){
   float strength=b<8?.60f:b<12?.72f:b<20?.88f:b<28?.75f:b<37?.97f:.65f;
   low(at,c.bass,(b==19||b==37)?1.49f:1.97f,strength,true);
   for(int k=0;k<8;k++){
    float offset=k*.25f+(k%2?.009f:0)+.004f*white();
    if((b==19&&k>=4)||(b==37&&k>4)||(b==11&&k==7))continue;
    int v=b%3==1?order2[k]:order1[k];
    const float weights[]={.94f,.50f,.67f,.94f,.57f,.85f,.72f,.54f};
    float amp=strength*(weights[k]+.06f*white());
    if(b<12||b>=24) pulse(at+offset,c.voice[v]-(v>2?12:0),.38f,.79f*amp,(k%2?.31f:-.37f));
    if(b>=8&&(k==0||k==3||k==6)){
     float dur=k==0?.36f:.252f;
     horn(at+offset,c.voice[0]-12,dur,.46f*amp,-.29f,.028f);
     horn(at+offset+.004f,c.voice[1],dur,.34f*amp,.29f,.039f);
    }
    if(b>=12&&b<20||b>=26&&b<36){
     float vol=(b>=28?.45f:.46f)*amp;
     keys(at+offset,c.voice[v]+(v<3?12:0),vol,white()*.51f,.68f,.89f,.07f);
     if(((k+b)%3!=0||b>30)&&b!=19)
      pulse(at+offset+.124f,c.voice[order2[k]]+12,.21f,.52f*vol,(k%2?-.68f:.69f));
    }
   }
  }
  if(b>=4&&b<=18||b>=24&&b<=37){
   float a=b<8?.49f:b<12?.59f:b<20?.79f:b<28?.64f:b<36?.84f:.63f;
   kick(at,a,c.bass==34?43:48);
   if(b>=8&&b<12||b>=24&&b<28){
    kick(at+.755,.62f*a);
    if(b%2==0)kick(at+1.615,.47f*a);
    rim(at+1+.006f,a*.75f,.12f);
   }
   if(b>=12&&b<19||b>=28&&b<36){
    rim(at+.50f+.006f*white(),a*.62f,-.15f);
    rim(at+1.50f+.006f*white(),a*.78f,.13f);
    kick(at+(b%2==1?1.00f:.875f),a*.78f);
    if(b%4==3)kick(at+1.26f,a*.67f);
    else if(b%2==0)kick(at+1.75f,.47f*a);
   }
   if(b>=6)for(int k=0;k<8;k++){
    if(b<12&&k%2==0||b>=36)continue;
    float pan=k%2==1?.68f:-.54f;
    float v=a*(k%2?.58f:.28f);
    brush(at+k*.25f+.008f*white()+.009f,v,pan,(k==3&&b%2==1)?.32f:.109f,7400+1850*white());
    if(b>10&&k%3==1&&b<36)brush(at+k*.25f+.132f,v*.47f,-pan,.071f,5900);
   }
  }
  if(b>=12&&b<19||b>=28&&b<38){
   int melody[]={69,74,72,67,65,69,70,69,72,74};
   int n=b>=28?melody[b-28]:melody[b-12];
   if(b==33)n=67;
   if(b==36)n=70;
   float gain=b>=28?.53f:.37f;
   horn(at-.067f,n-12,2.45f,gain,.12f,.48f);
   bowed(at-.053f,n,2.46f,gain*.86f,-.25f,.37f);
   horn(at+.02f,c.voice[0],1.94f,gain*.68f,-.39f,.13f);
  }
 }
 line({{8.01,74,.96,3.7},{8.76,76,.58,3.4},{9.02,69,.82,3.1},{10.03,65,.75,2.7},
       {11.51,62,.47,1.9},{12,65,.91,3.2},{12.75,69,.68,2.1},{13.01,72,.79,2.8},{14.5,74,.69,2.1},{15.25,76,.61,2.2},
       {16.01,77,.89,3.8},{17.02,72,.72,3.3},{17.78,69,.55,3.1},{18.41,67,.7,3.3},
       {19.02,64,.53,2.9},{20.01,62,1,3.3},{20.75,65,.55,2.5},{21.5,69,.73,1.9},{22.01,64,.59,2.1},{23.01,69,.76,1.7}},.21f,.21f);
 for(int t:{8,16,24,32,48,56,64,72}){
  drum(t,38,t==8?.65f:.85f,-.22f);
  drum(t+.015,45,.52,.41);brush(t+.013,t==24||t==32||t==72?.19f:.43f,.55f,t==8||t==48?2.45f:.91f,4400);
  if(t==16)wind(15.3f,15.962f,16.5f,.22f,120,2380);
  if(t==48)wind(46.3f,47.965f,49.07f,.54f,115,4300);
  if(t==56)wind(54.58f,55.955f,56.69f,.22f,220,2850);
 }
 for(int t:{15,23,29,31,35,37,49,53,55,59,63,67,71}){
  float intensity=t<23?.51f:.77f;
  if(t%4==3){
   drum(t+.241,54,.56f*intensity,.49f);drum(t+.532,47,.87f*intensity,-.57f);
   drum(t+.753,43,.71f*intensity,.21f);
   if(t>=23)drum(t+.892,40,.64f*intensity,-.12f);
  }else{
   drum(t+.38,48,.49f,-.52f);drum(t+.63,50,.38f,.36f);
  }
 }
 // Half-bar of space, then an isolated, very close chime and low, slow lift.
 drum(38.01f,33,.97f,-.1f);kick(38,.84f);drum(38.76f,40,.63f,.32f);
 wind(37.3f,38.6f,39.58f,.58f,180,3900);
 keys(40.002,86,.53f,.33f,4.9f,.87f,.28f);
 low(40.08,38,3.7,.44);low(44,31,1.87,.53);low(46,33,1.82,.65);
 line({{40.02,62,1.06,6},{40.76,64,.73,4},{41.01,57,.84,3.8},{42,53,.75,4.5},
       {43.03,69,.69,2.8},{44.02,70,.88,3.3},{44.76,69,.55,2.4},{45.51,65,.74,2.1},
       {46.01,64,.84,2.1},{46.741,69,.66,1.9},{47.22,76,.55,1.4}},.31f,-.14f);
 wind(42.01,47.86,49.09,.56,80,2400);
 for(int i=0;i<12;i++){float x=i/12.f;drum(46.48f+i*.125f,44+4*(i%2),.08f+.3f*x,(i%2?.33f:-.34f));}
 for(int t:{24,56}){
  line({{t+.01f,81,.82,2.6},{t+.763f,77,.6,2.1},{t+1.02f,76,.72,3},{t+2.01f,74,.92,3.4},
        {t+3.5f,69,.71,3},{t+4.04f,72,.84,2.2},{t+5.52f,69,.69,2.5},{t+6.02f,67,.89,3}},.71f,-.28f);
 }
 line({{48.02,74,.91,3},{48.75,76,.67,2.8},{49.04,69,.76,3},{50.03,65,.69,2.8},
       {50.78,69,.63,3},{51.26,70,.75,2.9},{52.03,72,.84,2.4},{53,77,.67,2.4},{54,76,.71,2.8},
       {64.02,82,.91,3},{65,81,.67,2.7},{65.76,77,.62,2.8},{66.01,74,.83,2.8},
       {67.26,69,.69,2.7},{68,70,.85,3.3},{68.76,74,.6,2.8},{69,77,.81,2.6},{70.01,79,.93,3.2},
       {71.53,76,.67,2},{72,74,.97,3.3},{72.76,70,.62,1.8},{73,69,.74,2.8},{74.04,64,.86,2.8}},.41f,.13f);
 // Coda. D major is withheld until the final chord.
 wind(72.51f,74.03f,76.18f,.14f,220,2280);
 low(76,38,3.38,.67);drum(76,38,.57f,.1f);
 keys(76,50,.95,-.29f,4.4);keys(76.02,57,.68,.37f,3.9);
 line({{76.01,74,.88,3.6},{76.76,76,.63,2.7},{77.01,69,.72,3},{77.48,66,.59,2.3},{77.74,74,.42,2.1}},.4f,-.05f);
}
// Eight decorrelated recirculating delay lines. The scattering matrix is orthogonal.
struct Delay {
 vector<float> x;
 int w=0;float l=0,h=0,step,phase;
 void set(int size){x.resize(size);step=(.17f+.47f*unit())/SR;phase=unit();}
 float tick(){
  float u=w+9.5f+8*wave(phase);phase+=step;phase-=phase>=1;
  int n=int(u);float f=u-n;if(n>=x.size())n-=x.size();
  float v=(1-f)*x[n]+f*x[(n+1==x.size())?0:n+1];
  l+=.455f*(v-l);h+=.019f*(l-h);return l-.54f*h;
 }
 void store(float v){x[w]=v;if(++w==x.size())w=0;}
};
void mix(){
 Delay d[8];int dl[]={1867,2339,2591,2953,3209,3433,3911,4127};
 for(int j=0;j<8;j++)d[j].set(dl[j]);
 Low left,right,hpl,hpr,spaceL,spaceR;
 int L=roundf(.375f*SR),R=roundf(.5f*SR);
 float peak=0,rms=0;
 for(int i=0;i<samples;i++){
  float time=i/float(SR);
  Pair q={left.run(i>=L?dub[i-L].r:0,.32f),right.run(i>=R?dub[i-R].l:0,.32f)};
  dub[i]+=q*.32;hall[i]+=q*.55;
  Pair early={i>=1259?hall[i-1259].l:0,i>=1611?hall[i-1611].r:0};
  Pair later={i>=3721?hall[i-3721].r:0,i>=3451?hall[i-3451].l:0};
  Pair diffuse=early*.42f+later*.22f;
  float v[8];
  for(int j=0;j<8;j++)v[j]=d[j].tick();
  Pair wet={v[0]-v[1]+v[4]+v[6],v[1]+v[2]-v[3]+v[7]};
  for(int block=1;block<8;block*=2)for(int j=0;j<8;j+=2*block)for(int k=j;k<j+block;k++){
   auto x=v[k],y=v[k+block];v[k]=x+y;v[k+block]=x-y;
  }
  for(int j=0;j<8;j++)
   d[j].store(.353553f*(.867f-.01f*j)*v[j]+(j%2?diffuse.l:diffuse.r)*(j<4?.64f:-.64f));
  wet=wet*.31f+early*.19f+later*.12f;
  wet.l-=spaceL.run(wet.l,.025f);wet.r-=spaceR.run(wet.r,.025f);
  float hush=1-.84f*glide(39.12f,39.88f,time)*glide(40.60f,40.0f,time);
  float de=1-.45f*side[i];
  Pair x=air[i]*(1-.18f*side[i])+body[i]*de+closeUp[i]+q*.78f+wet*(hush*(1-.19f*side[i]));
  x.l-=hpl.run(x.l,.0027f);x.r-=hpr.run(x.r,.0027f);
  float master=1.17f*glide(0,.044f,time)*glide(79.98f,78.32f,time)*(1-.20f*glide(9,25,time)*glide(39,37,time))*(1-.24f*glide(44,59,time)*glide(76,73,time));
  x=x*master;
  x.l=tanhf(x.l*.91f)*.93f;x.r=tanhf(x.r*.91f)*.93f;
  peak=max(peak,max(abs(x.l),abs(x.r)));
  closeUp[i]=x;
  rms+=(x.l*x.l+x.r*x.r)*.5f;
 }
 fprintf(stderr,"Glasshouse | peak %.2f dBFS  RMS %.2f dBFS\n",20*log10(peak),10*log10(rms/samples));
}
#include "Foley.hpp"
int main(int argc,char**argv){
 for(int i=0;i<=tableSize;i++)table[i]=sinf(T*i/tableSize);
 score();lights();
 string mode=argc>1?argv[1]:"score";
 if(mode!="score")foley::perform(mode=="effects");
 mix();
 return fwrite(closeUp.data(),sizeof(Pair),samples,stdout)==samples?0:1;
}
