// A pedal rhythm, acoustic bass, damped strings and struck brass. Each phrase follows a cut.
#include "instruments.hpp"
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
 for(int k=0;k<11;k++)bead(t+.32+k*.075+noise()*.012,80+11*noise(),db-20-4*k/11,pan+.42*noise(),.42,.3,.14);
}
void shut(double t,double db,double pan=0){
 impact(t-.04,db-.8,pan+.04,227);
 impact(t+.002,db,pan-.03,139);
 brush(t-.124,.18,db-2,pan-.16,pan+.13,2174);
}
void glaze(double start,double len,int key,double gain,double pan);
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
// Following the nine frontier points makes a short ascending phrase.
 brush(p-.14,1.18,-33,.57,-.17,971);
 stride(p,43,3,-31,6.28,2);surf(p,4.27,-38,.51);
 drops(p+4.3,4.56,-47);waveHit(p+10.94,-34,.42);
 wash(p+6.13,7.88,-36,42,1);bass(p+9.0,38,-32,2.);
 for(int j=0;j<9;j++){
   double hit=vector<double>{13.17,13.55,14.10,14.68,15.23,15.76,16.32,16.86,17.41}[j];
   bead(p+hit,vector<int>{50,54,57,59,62,64,66,69,74}[j],-34.,-.44+.095*j,1.38,.014,.29);
 }
 stride(p+17.44,50,0,-31,6.6,3);waveHit(p+20.18,-33);
 double r=at(Scene::render);
 auto slide=[](double t){
  brush(t,1.48,-31.,-.56,.39,839);brush(t+.26,1.77,-33,.31,-.42,1897);
  stringTone(t+.45,62,-32.,1.87,.35,.991);stringTone(t+.79,69,-34.,1.87,-.31,.993);
 };
 slide(r+2.16);
 horsePass(r+5.55,3.72,38,127,-36.);
 stride(r+5.34,45,2,-31.7,4.5,3);
 phrase(r+10.06,43,0,-34,5.7);horsePass(r+10.11,4.45,17,124,-34.);
 glaze(r+14.37,6.,62,-36,-.15);
 phrase(r+19.,47,1,-32.,5.8);bead(r+21.83,74,-33.,-.27,1.43,.02);
 double w=at(Scene::work),l=at(Scene::scale);
 slide(w);wash(w,7.1,-36.5,42,1);
 bead(w+4.87,73,-33.,.19,1.7,-.102);bead(w+6.01,76,-33.,-.24,1.05,-.062);
 stride(w+6.84,43,3,-32.,5.94,3);glaze(w+10.79,3.54,71,-37.,-.13);
 slide(l-.12);surf(l,6.65,-34,-.21);waveHit(l+2.85,-35);
 stride(l+.48,38,0,-31,6.4,0);
 shut(l+6.84,-34,.32);bass(l+6.85,38,-35,1.2);
 wash(l+8.12,5.88,-37.,43,3);bead(l+11.92,74,-34.,-.46);
 phrase(l+12.21,45,2,-33,5.65);
 slide(l+18.17);shut(l+20,-36,-.28);shut(l+21.12,-36,.31);
 waveHit(l+21.14,-33);
 // From chip to pixel. The two notes for the depth test move in contrary directions.
 double g=at(Scene::chips),d=at(Scene::depth);
 chain(g,4.66,-43,.082);stride(g+.18,50,0,-30.,6.16,0);
 surf(g+.36,6.06,-36,-.37);brush(g+5.99,1.67,-33,-.62,.47);
 stride(g+6.65,47,1,-32.,5.5,3);
 for(int i=0;i<5;i++)bead(g+12.21+.155*i,vector<int>{54,57,64,69,78}[i],-39,.23*i-.47,1.12,.03);
 wash(g+11.7,5.28,-35,43,3);stride(g+16.28,45,2,-31.25,6.78,2);
 waveHit(g+19.27,-33,.27);
 chain(d+.21,5.82,-44,.061);wash(d+.65,6.62,-36.,50,0);
 for(int i=0;i<2;++i){
   double u=d+(i?16.28:8.07);
   brush(u-.34,.76,-29,i?.52:-.51,i?-.35:.29,1112);
   bead(u+.26,i?59:71,-32,-.19,.72);
   bead(u+.46,i?71:59,-34,.29,1.3);shut(u+.31,-32);
 }
 glaze(d+9.33,5.88,66,-36.,-.27);
 double o=at(Scene::own),c=at(Scene::assembly),h=at(Scene::help);
 stride(o-.07,43,3,-31.1,5.6,1);waveHit(o+2.33,-34);
 wash(o+5.2,4.4,-36.,45,2);
 surf(o+7.9,1.86,-34,-.12);
 shut(o+9.77,-30);
 bead(o+11.58,76,-30.,-.48,1.0);
 for(int j=0;j<17;j++)impact(o+13.43+.1794*j,-40.+2*cos(j*1.57),-.52+.06*j,355+12*j);
 bead(o+16.48,64,-31.,.51,.78);
 glaze(o+18.56,2.31,71,-37.,-.11);
 phrase(o+20.46,50,0,-34.,4.28);surf(o+20.51,3.67,-36,-.12);
 stride(c,47,1,-32.,5.44,2);
 for(int i=0;i<17;i++)impact(c+3.24+.097*i,-47+7*sin(i*.15),-.43+.052*i,329-8*i);
 surf(c+6.41,5.75,-36.,.17);
 brush(c+6.74,4.8,-31.,-.52,.53,865);
 bead(c+11.86,74,-32.,.04,1.37);stride(c+12.44,43,3,-30.8,6.7,3);
 chain(c+12.47,3.9,-41,.061);shut(c+19.67,-34,.26);
 phrase(h,45,2,-33.5,5.85);surf(h+.42,5.,-33.,-.17);
 stride(h+5.45,50,0,-30.28,6.94,1);
 brush(h+14.29,1.52,-31.,-.51,.54);brush(h+18.22,1.51,-32.,.51,-.36);
 for(int k=0;k<5;k++)bead(h+14.69+.09*k,54+3*k,-40.,k*.19-.46,.84);
 glaze(h+14.62,5.91,66,-36.,-.51);
 double j=at(Scene::library);
 waveHit(j+2.82,-34,.41);stride(j+3.01,43,3,-32.,6.2,2);
 chain(j+5.83,5.38,-44.,.04);surf(j+7.21,4.65,-33.,-.37);
 shut(j+11.73,-32,.04);brush(j+12.95,4.54,-28,-.61,.52,1666);
 for(int i=0;i<3;i++)stringTone(j+13.5+.82*i,vector<int>{50,57,66}[i],-32,.95,-.29+.32*i,.995);
 double sql=at(Scene::sql),v=at(Scene::routes),lamp=at(Scene::light),meet=at(Scene::meet);
 stride(sql+.19,47,1,-31.4,6.15,2);chain(sql,2.56,-42,.057);
 wash(sql+6.21,4.11,-35.,45,2);
 for(int k=0;k<5;k++)impact(sql+10.98+k*1.02,-39.,.23,353+45*k);
 chain(sql+11.06,5.17,-44,.12);
 brush(sql+16,2.01,-31.,-.54,.51,1273);brush(sql+18.41,1.57,-32.,.59,-.59,1473);
 stride(sql+19.8,43,3,-31.,5.52,0);
 bead(sql+22.86,62,-34.,-.26);bead(sql+25.83,69,-33.,-.16);
 brush(v+.07,1.54,-34.,.29,-.42,896);stride(v+1.4,38,0,-31.,6.8,0);
 for(int k=0;k<3;k++)bead(v+7.31+k*.21,vector<int>{62,66,69}[k],-36.,.48*k-.48);
 glaze(v+7.17,4.59,74,-39.,-.35);
 wash(lamp,7.34,-35,47,1);bead(lamp+3.73,78,-34.,-.51,1.6,.138);
 phrase(lamp+6.7,45,2,-33.,5.98);
 brush(lamp+11.93,1.44,-30,.58,-.53,1044);brush(lamp+14.57,1.31,-32.,-.52,.38,1820);
 bead(lamp+15.79,78,-33.,.06,1.44,.1);
 stride(meet+.06,50,0,-32.,6.53,3);glaze(meet+3.02,4.44,69,-37.,.37);
 // Six scene winners. Match the sound to the native contact, splash and turn.
 double end=at(Scene::finish),last=frames/24.;
 surf(end,5.16,-35,.1);chain(end,4.32,-42,.052);
 stride(end+.22,43,3,-32.,4.,2);
 horsePass(end+5.00,2.98,31,102,-27.);
 drops(end+8.02,2.92,-40);waveHit(end+10.06,-29.);
 bead(end+12.42,76,-28.,.08,1.4,-.148,.31);
 waveHit(end+15.71,-30.);
 brush(end+16.48,2.17,-27.,.45,-.46,1534);
 for(int i=0;i<5;i++)stringTone(end+16.54+.32*i,vector<int>{50,57,66,69,74}[i],-31.,3.67,-.43+.18*i,.994);
 chain(end+19.13,4.53,-41,.049);surf(end+19.51,4.31,-34,.27);
 phrase(end+20.4,45,2,-32.,5.02);
 brush(end+25.7,1.29,-33.,.55,-.5,880);
 for(int i=0;i<5;i++)stringTone(last-5.32+.23*i,vector<int>{50,57,62,66,69}[i],-28+i*.2,3.47,-.42+.17*i,.994);
 surf(last-3.92,2.91,-36,-.13);bell(last-1.53,-28,.13);
}
#include "master.hpp"
