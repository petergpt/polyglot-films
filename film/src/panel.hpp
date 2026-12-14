#pragma once
#include "database.hpp"
// Real F3, screen three, in its recorded order. No invented shots or placeholder scores.
const array<Str,5> blindLine={"c","fortran","kotlin","typescript","java"};

// The first pair and the unlabelled five. The latter survives at screen scale for 144 frames.
void trial(double t,int f,double reveal){
 if(t<reveal){
   bg(black);
   for(int i:{0,1}){
     const Str k=i?"swift":"java"; auto& r=fact(k);
     Box q{963.*i,0,957,1080};
     double a=1.-E(t,reveal-1.68+.08*i,reveal-.85+.08*i);
     double b=1.-E(t,reveal-1.39+.06*i,reveal-.56+.06*i);
     crop(k,clamp(f+10,0,143),q,1.046+.10*E(t,-.2,reveal),.61,.405);
     Save here;q.open();
     scrim(1080,342,.78*b);
     floatTitle(r.name,q.x+55,993+101*(1-a),74,a);
     floatTitle(money(r.usd),q.right()-57,993+111*(1-b),75,b,1,strong,lemon);
   }
   return;
 }
 bg(black);
 double u=t-reveal;
 constexpr double x=34.,y=148.,w=(1920-2*x)/3.,h=w*9/16.;
 for(int i=0;i<5;i++){
   auto origin=Box{x+w*(i%3+.5*(i>=3)),y+(i/3)*h,w,h};
   take(blindLine[i],ride(u),origin);
 }
 word("The blind test",44,103,66,por);
 word("4 AI judges",1877,101,57,lemon,S(u,.06,.55),1);
 // Show the actual weights instead of a detached score out of context.
 const Str methods[]={"Motion","Image","Brief","Finish"};
 const int weight[]={35,30,20,15};double xx=49;
 for(int i=0;i<4;i++){
  double a=S(u,.27+.165*i,.79+.165*i);
  double xx2=xx+(1920-98)*weight[i]*.01;
  U col=i==0?lemon:por;
  double h4=i==0?S(u,3.99,4.40):0;
  rect(xx,900,xx2-xx-24,7,por,.15);
  rect(xx,900,(xx2-xx-24)*a,7+7*h4,col,a);
  word(methods[i]+"   "+num(weight[i])+"%",xx,989,44,col,a);
  xx=xx2;
 }
}

// Hold the pair still on the page for one full, synchronous run through the brief.
void compareVote(int frame,double t,Str left,Str right){
 bg(por);
 word("Pelican Express",70,111,69,ink);
 word("Mean blind score out of 100",1848,108,54,ink,1,1,serif);
 for(int i:{0,1}){
  Str k=i?right:left;auto &r=fact(k);
  double x=72.+924*i;Box q=widescreen(x,166,852);
  take(k,clamp(frame,0,143),q);
  double a=S(t,.05+.21*i,.64+.21*i);
  word(r.name,x,793,73,ink);
  word(fmtdecimal(r.score),q.right(),800,104,deep,a,1,heavy);
  rect(x,843,q.w,16,toast);
  rect(x,843,q.w*a*r.score/100.,16,vermilion);
  word(money(r.usd),x,963,61,ink);
  word(duration(r.author)+" of AI work",q.right(),957,40,ash,1,1,med);
 }
}

// A writing clock, then a rendering clock. Same baseline inside each contrast.
void printPace(double t){
 const auto& m=fact("metal");const auto& sql=fact("sql");
 if(t<2.42){
  for(int j:{0,1}){
   Str k=j?"sql":"metal";
   Box q{963.*j,0,957,1080};
   crop(k,ride(t,0,61),q,1.85-.41*E(t,.05,2.42),.51,.74);
   Save z;q.open();scrim(1080,248,.81);
   floatTitle(title(k),q.x+50,987,64);
  }
  return;
 }
 if(t<8.42){
  bg(por);
  double a=S(t,2.62,3.28);
  word("Writing and testing",68,112,72,ink);
  word("AI artist time",1850,103,50,ink,1,1,serif);
  for(int i:{0,1}){
   auto& r=i?sql:m; Str k=i?"sql":"metal";
   double x=72.+924*i;auto q=widescreen(x,152,852);
   take(k,ride(t,2.42),q);
   word(title(k),x,751,70,ink);
   word(duration(r.author),q.right(),750,75,i?deep:ink,a,1);
   rect(x,801,852,22,toast);
   rect(x,801,852*a*r.author/m.author,22,i?orange:ink);
   word(comma(r.lines)+" lines",x,925,48,ink,1,0,med);
   word(money(r.usd),q.right(),925,48,ink,1,1,med);
  }
  return;
 }
 bg(black);
 bool second=t>=13.80;
 double start=second?13.80:8.42;
 auto& item=second?sql:m;Str k=second?"sql":"metal";
 int n=ride(t,start,second?50:9);
 take(k,n);
 double a=S(t,start,start+.38);
 double b=S(t,second?14.14:10.92,second?14.63:11.5);
 scrim(1080,350,.83*a);
 floatTitle(title(k),75,993,102,a,0,heavy);
 floatTitle("Render time on the same Mac",1845,864,42,a,1,med);
 floatTitle(item.render>=60?duration(item.render):num(ir(item.render))+"s",1845,1000,114,b,1,heavy,lemon);
}
