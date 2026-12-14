// A pedal rhythm, acoustic bass, damped strings and struck brass. Each phrase follows a cut.
#include "instruments.hpp"
#include "marker.h"
#include "act.h"
#include "switch.h"
void bellStrike(double onset,double level,double pan,double tuning,double damping){
 // Pair of resonating modes with a beating dome and short suspension.
 double hz[]={826,1379,1382.3,2410.6,3091,4727,5520};
 double mix[]={.20,.57,.36,.23,.19,.105,.09};
 double decay[]={.07,.32,.31,.18,.146,.13,.07};
 for(int h=0;h<7;h++){
   double f=hz[h]*tuning;
   for(int i=0;i<rate*decay[h]*7;i++){
     double u=i/(double)rate;
     put(fx,round(onset*rate)+i,amp(level)*mix[h]*ease(0,.0007,u)*sin(tau*(f*u-.074*exp(-110*u)))*exp(-u/(decay[h]*damping)),pan);
   }
 }
 impact(onset-.016,level-4,pan,360);
}
void bell(double t,double db,double pan){
 bellStrike(t,db,pan,1,.91);bellStrike(t+.164,db-4,pan+.12,1.002,.82);
}
void bass(double t,int note,double dB,double duration,double pan=0){
 double f=freq(note);
 for(int i=0;i<rate*duration;i++){
   double u=i/(double)rate,p=tau*f*(u-.00079*exp(-67*u));
   double out=sin(p)+.39*sin(p*2-.185)*exp(-1.3*u)+.28*sin(3.009*p+.22)*exp(-5.8*u)+.09*sin(5.04*p)*exp(-11.5*u);
   put(score,i+round(rate*t),amp(dB)*out*exp(-3.25*u/duration)*ease(0,.009,u)*ease(duration,duration*.54,u),pan);
 }
}
// Cadence in groups of three. A downstroke gives way to two lighter replies.
void stride(double t,int root,int flavor,double vol,double span,int cadence){
 const int mode[4][6]={{0,7,14,16,21,24},{0,7,12,15,22,26},{0,5,10,14,19,24},{0,4,7,11,14,19}};
 auto m=mode[flavor];
 double unit=span/12.;
 if(cadence%2==0)wash(t-.116,span+.54,vol-9,root,flavor);
 bass(t,root-12,vol+.12,min(span*.31,1.56));
 int index[4][6]={{2,3,1,4,2,3},{3,2,1,3,5,4},{1,4,3,1,4,2},{4,3,2,4,5,1}};
 double off[4][6]={{.03,1.36,3.,4.75,7.74,10.8},{.0,2.0,4.,4.73,7.,8.6},{0.,.78,2.48,6.71,7.48,9.6},{.4,2.27,3.05,5.,7.82,11.16}};
 for(int i=0;i<6;i++){
  double onset=t+off[cadence%4][i]*unit;
  double amount=i<3?0:-3.1;
  stringTone(onset,root+m[index[cadence%4][i]],vol+amount+1.14*noise(),min(1.67,.39*span),sin(i*1.77+cadence)*.34,.9919);
 }
 if(cadence%3!=0)bass(t+unit*(cadence%2==0?6:7.69),root-5,vol-2,1.47,-.05);
}
void waveHit(double t,double db,double pan=.04){
 surf(t-.53,2.73,db,pan);
 brush(t-.196,.84,db+.3,pan-.33,pan+.32,970);
 brush(t+.191,1.29,db-2.,pan,pan+.19,2660);
 for(int k=0;k<11;k++)bead(t+.32+k*.075+noise()*.012,80+11*noise(),db-13-4*k/11,pan+.42*noise(),.42,.3,.14);
}
void shut(double t,double db,double pan=0){
 impact(t-.04,db-.8,pan+.04,227);
 impact(t+.002,db,pan-.03,139);
 brush(t-.124,.18,db-2,pan-.16,pan+.13,2174);
}
void glaze(double start,double len,int key,double gain,double pan);
void proof(double b,double c){
 // Hold the motif at the foot outline, then release with the real query.
 double sql=at(5);
 stride(sql+.02,43,3,-31,5.95,1);
 chain(sql+.02,2.28,-39,.047);surf(sql-.12,2.55,-35,.18);
 brush(sql+2.68,1.3,-33,-.05,.32,1070);
 for(int i=0;i<5;i++)stringTone(sql+4.79+.36*i,vector<int>{50,57,66,59,62}[i],-36,2.65,.19,.9921);
 glaze(sql+5.78,4.6,62,-36,.24);
 stride(sql+6.56,47,1,-32,3.61,3);
 brush(sql+8.64,1.31,-35,.45,-.4,1152);
 stride(sql+10.18,40,1,-31,5.08,2);
 chain(sql+10.37,8.86,-41,.143);
 bead(sql+11.29,71,-31,.21,1.92,.14,.26);
 stringTone(sql+13.76,71,-31,2.4,.31,.9971);
 stride(sql+15.41,45,2,-32,5.33,1);
 brush(sql+18.21,1.01,-32,.11,.67,1120);
 for(int i=0;i<9;i++){
   brush(sql+20.69+.048*i,.46,-40,-.43,.49,910+112*i);
   impact(sql+22.63+.082*i,-44+.56*i,.31-.071*i,410-31*i);
 }
 stride(sql+20.73,50,0,-31,4.39,3);
 surf(sql+22.54,2.42,-34,-.11);
 stride(sql+25.15,47,1,-31,5.11,1);
 for(int i=0;i<3;i++)bead(sql+Act::sourceText+vector<double>{1.,4.67,7.87}[i],vector<int>{62,66,69}[i],-35.,.52*(i-1),1.1,.026,.28);
 stride(sql+30.35,43,3,-32,6.24,0);
 waveHit(sql+34.54,-32);
 // Model and lit image are two passes of the same movement.
 stride(b+.11,50,0,-31,5.93,2);shut(b+.06,-35,-.19);
 brush(b+.06,.83,-35,.50,.21,1190);
 chain(b+2.57,5.6,-45,.088);
 wash(b+4.31,4.64,-38,47,1);
 brush(b+4.28,3.65,-29,-.6,.57,744);
 waveHit(b+6.69,-33,.18);
 stride(b+8.79,47,1,-31,3.91,1);
 for(int i=0;i<3;i++)bead(b+9.46+.12*i,vector<int>{62,66,69}[i],-36.,.60*(i-1),.98,.026,.44);
 brush(b+11.67,.81,-33,-.33,.43,1210);
 stride(b+12.76,50,0,-31,5.55,0);
 for(int i=0;i<3;i++)stringTone(b+15.75+.4*i,vector<int>{62,66,69}[i],-29,1.25,.35*(i-1),.996);
 stride(b+18.40,43,3,-31,5.33,2);
 for(int i=0;i<24;i++)impact(b+18.6+.05*i,-44+2*sin(i*.4),-.58+.016*i,455+9*i);
 brush(b+22.65,1.25,-31,.62,-.28,1040);
 double run=b+switching/24.;
 stride(run,45,2,-32,5.87,1);
 for(int i=0;i<3;i++){
   shut(run+2*i,-30,.26*(i-1));
   stringTone(run+2*i,vector<int>{59,66,71}[i],-29,2.1,.22*(i-1));
 }
 waveHit(run+3.07,-32);
 brush(run+6.,1.43,-33,.6,-.28,1110);
 stride(run+6.03,43,3,-31,4.56,3);
 brush(run+7.41,1.35,-30,-.43,.13,1428);
 // Built, translated, reassembled.
 chain(c,4.25,-34,.0415);
 stride(c+.13,45,2,-30,6.58,2);
 brush(c+3.72,2.28,-30,-.07,.41,720);
 brush(c+5.63,1.39,-30,.05,-.36,1320);
 stride(c+7.46,50,0,-30,9.76,1);
 shut(c+7.62,-32,.02);
 for(int i=0;i<18;i++)impact(c+12.33+.106*i,-46+7*sin(i*.15),-.4+.052*i,275-6*i);
 brush(c+11.95,3.2,-30,-.54,.38,1044);
 stride(c+17.01,43,3,-32,6.09,0);
 waveHit(c+20.02,-32);
 bellStrike(c+22.43,-36,.26,1.09,.81);
}
void glaze(double start,double len,int key,double gain,double pan){
 double f=freq(key);
 for(int i=0;i<len*rate;i++){
  double u=i/double(rate),t=u/len,eg=pow(sin(M_PI*t),.72),z=.0029*sin(6*M_PI*t)+u;
  double dry=sin(tau*f*z)*.67+.16*sin(tau*f*u*1.003)+.1*sin(tau*f*u*3.001)*eg+.08*sin(tau*f*u*4.011);
  put(score,i+round(start*rate),amp(gain)*eg*dry,pan+.07*cos(tau*t));
 }
}
void drops(double start,double len,double db){
 for(double t=0;t<len;t+=.019+.057*(1+noise())){
  double l=noise(),z=noise(),d=sin(M_PI*t/len);
  impact(t+start,db-9+7*z+6*d,l*.76,1120+562*noise());
  if(z>.48)bead(t+start+.02,79+8*noise(),db-15+9*d,l*.73,.095,.064,.47);
 }
}
void more(){
 double v=at(2);
 stride(v-.1,45,2,-31,5.18,0);
 waveHit(v+2.63,-33,-.04);
 for(int i:{0,1})brush(v+3.39+.26*i,.76,-32.5,i?-.11:.48,i?.38:-.11,940+220*i);
 shut(v+5.15,-34,.0);stride(v+5.19,47,1,-31,6.03,3);
 for(int i=0;i<4;i++)impact(v+5.63+i*.166,-34-.27*i,i*.29-.49,374-46*i);
 waveHit(v+8.27,-32,.18);
 bead(v+9.57,71,-31,-.212,1.5,.031,.26);
 double fast=v+clockChange/24.;
 if(fast>v+17.18){
   stride(v+11.22,50,0,-32,5.95,1);
   for(int i:{0,1})shut(v+11.43+.24*i,-36,i?.42:-.42);
   waveHit(v+14.31,-33,-.12);
   stride(v+17.23,43,3,-31,fast-v-17.23,2);
   bellStrike(v+17.58,-34,.23,1.025,.95);
   waveHit(v+20.33,-32,.14);
 }
 chain(fast,2.39,-34,.052);
 brush(fast+2.11,.96,-30,-.43,.56,830);
 stride(fast+2.46,45,2,-32,5.94,2);
 for(int i=0;i<8;i++)impact(fast+3.21+.412*i,-40.,-.28+.08*i,371+i%2*160);
 waveHit(fast+5.67,-34);
 stride(fast+8.38,50,0,-31,5.42,0);
 shut(fast+8.48,-30,.14);
 waveHit(fast+11.39,-31);
 stride(fast+13.80,47,1,-31,3.22,1);
 waveHit(fast+14.79,-30,-.11);

 double four=at(3);
 stride(four-.14,50,0,-30.5,5.43,3);
 horsePass(four-.16,5.32,11.1,138.78,-31.);
 brush(four+3.06,1.71,-35,-.48,.49,1080);
 stride(four+5.25,47,1,-31,5.11,1);
 drops(four+5.45,4.78,-43);
 brush(four+7.96,.84,-31,-.21,.12,640);
 waveHit(four+8.51,-26,.09);
 wash(four+10.19,6.65,-34,43,3);
 for(int i=0;i<4;i++)bead(four+11.07+i*.92,vector<int>{66,69,74,81}[i],-30+i*.4,.46-.26*i,1.74,-.092,.24);
 glaze(four+11.91,5.,62,-34,.19);
 stride(four+16.22,45,2,-32.,4.3,0);
 surf(four+16.15,4.46,-31,.08);
 brush(four+16.44,2.22,-31,-.54,.46,513);
 waveHit(four+18.86,-25,-.05);
 stride(four+20.48,50,0,-32,5.98,3);
 for(int i=0;i<3;i++)glaze(four+20.56+i*.53,5.37-.42*i,vector<int>{62,66,69}[i],-32.+.47*i,.37*i-.34);
 brush(four+22.83,1.53,-36,.48,-.39,880);
 brush(four+23.97,1.06,-34,-.34,.46,1350);

 double h=at(4);
 brush(h-.13,1.24,-32,-.4,.63,986);
 stride(h+.09,47,1,-31,5.15,1);
 stride(h+5.19,43,3,-33,5.98,2);
 for(int i=0;i<8;i++){
   double onset=vector<double>{4.55,5.32,6.02,6.68,7.38,8.45,9.55,10.45}[i];
   bead(h+onset,vector<int>{52,55,59,62,67,69,71,74}[i],-36,.13+.039*i,1.22,.04,.1);
 }
 double pair=h+Act::competition;
 stride(pair+.05,50,0,-31,5.15,3);chain(pair+.31,3.99,-43,.045);
 waveHit(pair+2.12,-32);
 stride(pair+5.11,45,2,-32,3.24,0);
 brush(pair+4.91,.8,-34,.04,.51,947);
 bead(pair+6.3,66,-31,.32,1.6,-.23,.36);
 stride(pair+8.21,47,1,-32,5.89,2);
 surf(pair+8.18,5.94,-34,.09);waveHit(pair+11.52,-29);
 stride(pair+14.14,43,3,-32,5.91,1);
 drops(pair+14.14,4.78,-41);waveHit(pair+18.11,-32);
 double arithmetic=h+Act::formula;
 stride(arithmetic+.02,40,1,-31,6.04,2);
 for(double x:{1.92,4.07}){shut(arithmetic+x,-37,.13);bead(arithmetic+x+1.05,59,-34,-.28,1.4);}
 stride(arithmetic+6.18,45,2,-32,4.27,0);
 horsePass(arithmetic+6.2,4.1,17,116,-36.);
 for(int j=0;j<5;j++)stringTone(arithmetic+6.85+.70*j,vector<int>{57,62,66,69,74}[j],-33.+.45*j,1.73,-.22,.995);
 stride(arithmetic+10.91,50,0,-31,4.16,3);
 double ts=h+Act::typescript;
 stride(ts+.01,43,3,-32,4.69,0);chain(ts+.35,3.04,-41,.053);
 brush(ts+3.47,.87,-31,-.65,.5,1920);waveHit(ts+6.32,-32);
 stride(ts+4.81,47,1,-31,5.13,1);
 brush(ts+7.64,1.33,-32,.57,-.56,831);
 stride(ts+9.96,45,2,-31,4.8,2);waveHit(ts+12.43,-32);
}
void finishScore(){
 if(!samples[11])return;
 double t=cuts[12]/24.,a=at(11),len=t-a;
 stride(a+.05,43,3,-30.,min(6.31,len),2);
 brush(a+5.51,2.17,-31,.70,-.54,827);
 glaze(a+5.35,2.48,69,-36,.38);
 stride(a+7.79,50,0,-30,4.41,1);
 chain(a+7.79,4.91,-41,.044);
 surf(a+7.81,5.74,-34,.21);
 for(int i=0;i<5;i++)stringTone(t-4.95+.22*i,vector<int>{50,57,62,66,69}[i],-28+i*.2,3.47,-.42+.17*i,.994);
 waveHit(t-3.78,-34,-.13);
 bell(t-1.43,-28,.13);
}
void cue(){
 double a=at(0),p=at(1);
 // Open on the actual 60 Hz rider. One bell, then five sympathetic strings.
 bell(.148,-28,-.17);
 chain(.09,3.92,-38,.077);
 stride(.07,50,0,-29.5,7.21,0);
 surf(.31,5.05,-34,-.11);
 brush(a+2.85,2.07,-25,.37,-.49,890);
 for(int i=0;i<5;i++)stringTone(a+3.339+.173*i,vector<int>{50,57,62,66,69}[i],-30+.58*i,1.79,-.48+.23*i,.992);
 waveHit(a+4.70,-31,-.074);
 stride(a+7.26,47,1,-30,5.8,3);
 waveHit(a+9.604,-33,.16);
 brush(a+11.50,1.11,-28,.76,-.66,1120);
 bass(a+12.51,38,-32,1.25);
 surf(a+12.04,2.97,-37,-.06);
 chain(a+12.72,2.49,-48,.063);
 // Two price tags, then the real request and time records.
 for(int i=0;i<2;i++){
  double s=p+3.986*i;
  shut(s-.03,-34,i?.19:-.22);
  stride(s+.075,i?45:43,i?2:3,-31,4.,(i+1)%4);
  waveHit(s+2.05,-34,i?.42:-.37);
  bead(s+1.79,i?74:71,-33,i?.38:-.35,1.34,.04);
 }
 stride(p+8.045,50,0,-30,5.94,0);surf(p+8.06,6.14,-35,.11);
 waveHit(p+11.12,-35);brush(p+13.60,.65,-31,-.5,.35,1107);
 stride(p+14.,47,1,-33,5.88,1);chain(p+14.,4.5,-42,.058);
 for(double t:{14.11,16.34})shut(p+t,-36,-.04);
 stride(p+18.92,43,3,-31,4.62,3);
 stringTone(p+20.61,71,-33,1.48,-.21);waveHit(p+21.14,-34,.055);
 more();proof(at(6),at(7)-.36);
 // Two kinds of assembly, then a real compiler diagnostic.
 double r=at(8);
 stride(r+.06,47,1,-31,5.29,1);waveHit(r+2.66,-31);
 chain(r+4.14,5.58,-36,.062);stride(r+4.2,40,1,-32,5.8,2);
 brush(r+4.09,.91,-31,-.29,.52,786);
 stride(r+10.00,43,3,-30,5.79,3);waveHit(r+12.16,-33);
 shut(r+14.71,-37,-.1);
 wash(r+14.73,7.2,-38,45,2);bass(r+17.16,33,-32,1.74);
 shut(r+19.56,-32,.12);
 brush(r+21.59,1.26,-31,-.51,.48,970);
 stride(r+21.72,50,0,-31,4.9,3);
 bellStrike(r+24.97,-34,.25,1.171,.47);
 double j=at(9);
 stride(j,43,3,-31,5.94,2);horsePass(j+.11,3.32,3.,82.,-37);
 brush(j+3.16,.44,-30,-.16,.14,990);
 waveHit(j+4.94,-34);stride(j+6.26,47,1,-31,4.97,3);
 brush(j+6.23,.81,-31,-.22,.62,841);
 brush(j+10.45,1.04,-29,.44,-.52,1055);
 stride(j+10.88,45,2,-31,4.52,1);
 surf(j+12.24,3.61,-34,-.14);brush(j+14.77,.83,-26,-.25,.15,1970);
 shut(j+15.49,-31,.1); // Suspend the sea sound with the spray. Only bowed overtones rotate through the frame.
 glaze(j+15.83,6.79,62,-38,.23);glaze(j+16.43,5.8,69,-39,-.3);
 brush(j+16.36,5.02,-34,.77,-.74,866);
 for(int i=0;i<4;i++)stringTone(j+17.1+.96*i,vector<int>{50,57,66,74}[i],-32+i*.7,2.19,.52-i*.37,.994);
 double w=at(10);
 for(double u:{2.06,3.73,8.99,10.98,16.21,17.73}){
  bead(w+u,78-8*noise(),-28,.37*noise(),.69,-.113,.45);
  brush(w+u-.065,.22,-37,.23,.13,1400);
 }
 stride(w+.03,50,0,-32,6.21,2);drops(w+1.5,4.2,-47);
 stride(w+6.46,47,1,-32,7.85,1);
 wash(w+14.16,5.97,-36,43,3);drops(w+14.09,5.73,-44);
 for(int i=0;i<3;i++)stringTone(w+14.24+1.94*i,vector<int>{55,62,71}[i],-33,2.7,-.21+.36*i,.991);
 stride(w+19.75,45,2,-30,4.,3);waveHit(w+22.02,-28);
 wash(w+23.32,9.88,-35,50,0);
 for(double z:{25.31,27.14})bead(w+z,74.,-32,.27,2.07,-.07,.24);
 brush(w+28.56,1.13,-32,.52,-.5,914);brush(w+30.97,1.17,-31,-.5,.37,1581);
 bead(w+32.,78,-30,.14,1.26,.113,.27);
 finishScore();
}
#include "master.hpp"
