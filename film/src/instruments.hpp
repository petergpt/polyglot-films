// A small acoustic score. No recordings apart from the new narration.
#include <cmath>
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <array>
#include <vector>
#include <fstream>
#include <string>
#include <iostream>
#include <stdexcept>
#include <numeric>
#include "timeline.h"
using namespace std;
constexpr int rate=48000, duration=frames*2000;
constexpr double tau=2*M_PI;
using Voice=vector<float>;
using LR=array<float,2>;
vector<LR> fx(duration),score(duration);
Voice voice(duration);
double at(int i,double sec=0){return speech[i]/24.+sec;}
double ease(double a,double b,double t){double z=clamp((t-a)/(b-a),0.,1.);return z*z*(3-2*z);}
double freq(double n){return 440*exp2((n-69)/12.);}
double amp(double db){return pow(10.,db/20.);}
uint32_t state=37027;
double noise(){state^=state<<13;state^=state>>17;state^=state<<5;return double(state)/2147483648.-1.;}
void put(vector<LR>& s,int n,double v,double pan){
 if(n<0||n>=duration)return;
 s[n][0]+=v*sqrt(1-pan);s[n][1]+=v*sqrt(1+pan);
}
void bead(double time,double note,double gain,double pan=0.,double len=1.,double bend=0.,double bell=.21){
 auto f=freq(note);int begin=lround(time*rate);double prior=0.;
 for(int j=0;j<rate*len*2.2;j++){
  double t=j/(double)rate,u=t/len,p=tau*f*(t+bend*.025*exp(-t/.025));
  double tone=sin(p)*exp(-5.4*u)+bell*sin(p*2.014)*exp(-10.1*u)+.083*sin(p*3.88+.38)*exp(-21.9*u)+.064*sin(p*5.38+.21)*exp(-45*u);
  double r=noise(),tap=(r-prior)*.13*exp(-t*320);
  prior=r;
  put(fx,begin+j,amp(gain)*(tone+tap)*ease(0,.003,t),pan);
 }
}
void brush(double time,double len,double gain,double pan1,double pan2,double cut=900){
 int begin=lround(time*rate);double h=0,b=0,k=0;
 for(int j=0;j<len*rate;j++){
  double q=j/(len*rate),env=sin(M_PI*q);env=env*env;
  double hz=cut*(.68+q+.18*sin(tau*q)),s=1.-exp(-tau*hz/rate);
  h+=s*(noise()-h);b+=s*(h-b);k+=.018*(b-k);
  put(fx,begin+j,amp(gain)*(b-k)*env,pan1+q*(pan2-pan1));
 }
}
void wash(double t,double seconds,double vol,int root,int color){
 // Slowly crossing pairs of harmonics, articulated by a damped felt attack.
 const int chord[4][5]={{0,7,14,16,24},{0,7,12,15,22},{0,7,14,17,19},{0,7,11,14,19}};
 double weight[]={.68,.41,.32,.24,.10};
 for(int j=0;j<5;j++){
  double f=freq(root+chord[color][j]),p=j*.872,pan=.55*sin(3.4*j+.4),v=amp(vol)*weight[j];

  for(int k=0;k<int(rate*seconds);k++){
   double x=k/(double)rate,e=ease(0,.22+.09*j,x)*ease(seconds,seconds*.5,x),a=x/seconds;
   double value=(sin(tau*f*x+p+.025*sin(x*3.4))+.43*sin(tau*f*1.002*x+p*.7))*.7;
   value+=.12*sin(2*tau*f*x+p)*exp(-x*1.7);
   put(score,lround(t*rate)+j*1551+k,value*e*v*(1-.48*a),pan);
  }
 }
}
void stringTone(double start,int note,double gain,double length,double pan,double damping=.983){
  // A lossy travelling wave in a short string with a second weak bridge mode.
  double hz=freq(note);
  int N=round(rate/hz-.5),j0=int(lround(start*rate));
  vector<double> a(N,0);double s=0.;
  for(int j=0;j<N;j++){s=.64*s+.36*noise();a[j]=.55*s+.34*sin(tau*j/N)+.17*sin(2*tau*j/N);}
  double last=0,body=0;
  for(int i=0;i<int(length*rate);i++){
    int p=i%N;double v=a[p],t=i/(double)rate;
    a[p]=damping*(v+a[(p+1)%N])*.5;
    body+=.038*(v-body);
    double x=(v-last)*.18+body*.64+v*.52;
    last=v;
    put(score,j0+i,amp(gain)*x*ease(0,.0015,t)*ease(length,length*.61,t),pan);
  }
}
void phrase(double t,int root,int qual,double v,double len){
  int chord[][5]={{0,7,12,16,26},{0,7,12,15,22},{0,7,14,17,19},{0,7,11,14,19}};
  wash(t,len,v-7,root,qual);
  int order[]={0,1,3,2,4};
  double offs[]={0,.21,.74,1.43,2.68};
  for(int i=0;i<5;i++){
    double a=t+offs[i]*len/6.;
    stringTone(a,root+chord[qual][order[i]],v+1.5*cos(i),2.6,.32*sin(i*1.67),i==0?.989:.992);
  }
}
void impact(double t,double gain,double pan,double pitch){
 double a=0,b=0;
 for(int i=0;i<rate*.29;i++){
  double x=i/double(rate),p=tau*pitch*(x-.021*exp(-x*63));
  double k=noise();a+=.36*(k-a);b+=.11*(a-b);
  double thump=.55*sin(p)*exp(-33*x)+.24*sin(1.69*p+.44)*exp(-39*x)+.12*sin(p*5.53)*exp(-97*x);
  double tok=(a-b)*1.8*exp(-129*x)+b*.66*exp(-47*x);
  put(fx,i+lround(rate*t),amp(gain)*ease(0,.0006,x)*(thump+tok),pan);
 }
}
void horsePass(double t,double len,double first,double last,double gain){
 gain-=4.25;
 double prior=-1;
 for(int k=0;k<=int(len*1000);k++){
  double q=k/(len*1000),u=(first+(last-first)*q)/24.,d=clamp((u-2.57)/.86,0.,1.);
  double cycle=1.56*u+.28*(d*d*d*.86*(1-.5*d)+max(0.,u-3.43))+.33;
  for(double foot:{0.,.135,.332,.483}){
    if(prior>=0&&int(floor(cycle-foot))>int(floor(prior-foot))){
       double x=t+.001*k;
       double weight=1.65*cos(foot*10)+1.1*sin(tau*.66*x);
       impact(x,gain-4.8+weight,-.25+.74*foot,92+foot*40+6*noise());
       brush(x-.048,.286+.052*foot,gain+weight-1.3,-.17,.23,796);
       brush(x+.015,.177,gain-6.+weight,.22,.28,2430);
    }
  }
  prior=cycle;
 }
}
void chain(double t,double len,double vol,double pace){
 for(double x=.018;x<len;x+=pace*(1+.018*noise())){
    double r=(.7+.3*sin(x*4.3)),level=amp(vol)*r*ease(0,.18,x)*ease(len,len-.25,x);
    for(int j=0;j<760;j++){
       double u=j/(double)rate,a=sin(tau*2271*u)+.38*sin(tau*5871*u);
       put(fx,lround((t+x)*rate)+j,level*(a*.26+noise())*exp(-567*u),.16*sin(x*1.3));
    }
 }
}
void surf(double t,double len,double vol,double pan){
 double r[4]={0,0,0,0};
 for(int n=0;n<int(len*rate);n++){
    double x=n/(double)rate,u=x/len;
    double env=ease(0,.26,u)*ease(1,.34,u)*(.83+.10*sin(tau*1.8*x)+.06*sin(tau*.78*x));
    for(int i=0;i<2;i++){
       double s=noise();
       r[i]+=(.3-.18*u)*(s-r[i]);r[i+2]+=.018*(s-r[i+2]);
       put(fx,lround(t*rate)+n,amp(vol)*env*(r[i+2]*2.65+r[i]*.39),clamp(pan+(i?.68:-.68),-.95,.95));
    }
 }
}
