#pragma once
#include "act.h"
#include "../frontier/plot.hpp"
namespace Trial{
using FP::base;using FP::pen;using FP::terra;using FP::sub;
void diagram(double t,int f){
 bg(base);
 double a=E(t,-.22,.7);
 word("Cost per film vs. blind quality",60,143+22*(1-a),65,pen,a,0,serif);
 double advance=0.;
 const double cuts[]={0.,4.55,5.32,6.02,6.68,7.38,8.45,9.55,10.45};
 for(int j=1;j<9;j++)advance+=E(t,cuts[j]-.25,cuts[j]+.29);
 FP::grid(t>7.22);
 FP::journey(advance,t,S(t,.05,2.07),S(t,3.9,4.4),t>2.17);
 const Box wide=widescreen(1085,279,774);
 const int selected=ir(advance);
 const auto& item=FP::ds().all.at(FP::ds().front.at(selected));
 const double zoom=E(t,-.24,1.17);
 Box aperture=tween(canvas,wide,zoom);
 if(t<1.17){
  take("javascript",f,aperture);
 }else{
  int j=int(advance);
  auto cell=[&](int i){
   int at=ride(t,cuts[i],i==0?8:i==8?21:58-5*(i%3));
   take(FP::ds().front[i],at,wide);
  };
  cell(j);
  if(j<8&&advance>j){
   Save wipe;wide.open();
   double x=wide.x-40+(wide.w+80)*(advance-j);
   cairo_move_to(c,wide.x,wide.y);cairo_line_to(c,x+40,wide.y);cairo_line_to(c,x-40,wide.bottom());cairo_line_to(c,wide.x,wide.bottom());cairo_close_path(c);cairo_clip(c);
   cell(j+1);line(x+40,wide.y,x-40,wide.bottom(),base,7.);
  }

 }
 double beta=S(t,.87,1.45);
 label("PELICAN EXPRESS",1087,126,22,sub,0,beta);
 word(FP::shortName(item.key),1084,245,79,pen,beta,0,serif);
 word("Mean AI cost per generation",1087,805,26,sub,beta,0,med);
 word("Score across six films",1499,805,26,sub,beta,0,med);
 word(money(item.cost),1083,909,79,pen,beta);
 word(fmtdecimal(item.score),1497,909,79,pen,beta);
}
double otherFive(Str k){
 double score=0;
 for(int i=1;i<6;i++)score+=points.at(k+"-"+two(i));
 return score/5;
}
void splitScores(double t){
 bg(base);
 double drop=E(t,5.06,5.81);
 word("Blind quality",62,127,79,pen,1,0,serif);
 word("All six films",1858,119-17*drop,42,sub,1-S(drop,0,.44),1,med);
 word("Without the pelican",1858,119+17*(1-drop),42,terra,S(drop,.46,1),1,med);
 int n=ride(t,-.82,21);
 for(int i:{0,1}){
  Str k=i?"torch":"rust";
  Box view=widescreen(60+i*932,207,868);
  if(drop<1)take(k,n,view);
  if(drop>0){
    Save b;clip(view.x,view.bottom()-view.h*drop,view.w,view.h*drop);
    take(k+"-03",ride(t,5.06,34),view);
    line(view.x,view.bottom()-view.h*drop,view.right(),view.bottom()-view.h*drop,base,6);
  }
  double x=view.x;
  const auto a=fullSet.at(k);
  const bool wins=(i==0&&drop<.5)||(i==1&&drop>=.5);
  double highlight=wins?S(t,1.34,2.21):0;
  word(title(k),x,843,70,pen);
  double value=drop<.5?a.quality:otherFive(k);
  word(fmtdecimal(value),view.right(),843,91,change(pen,terra,highlight),1,1);
  // Six marks represent the actual six scores. The last one withdraws at the line about omitting it.
  for(int j=0;j<6;j++){
   double w=135.,y=925;
   double a=j==5?1-drop:1;
   rect(x+j*146,y,w,4,0xE4E4DA);
   rect(x+j*146,y,w*a,4,(j==5?FP::red:pen));
   word(fmtdecimal(points.at(k+"-"+two(j+1))),x+69+j*146,y-17+37*(1-a),32,j==5?terra:sub,a,.5,med);
  }
 }
}

void times(double t){
 const double mark=E(t,17.94,18.75);
 bg(base);
 word("Rendering all six films",62,132-12*mark,75,pen,1-S(mark,0,.49),0,serif);
 word("AI cost for all six films",62,132+12*(1-mark),75,pen,S(mark,.44,1),0,serif);
 const double cut=14.12;
 for(int i:{0,1}){
  Str tag=i?"glsl":"rust";
  auto item=fullSet.at(tag);
  Box view=widescreen(60+i*932,207,868);
  bool on=t>=cut;
  take(tag+(on?"-02":"-04"),on?ride(t,cut):ride(t,8.21),view);
  word(title(tag),view.x,841,69,pen);
  double a=E(t,9.76,11.8);
  double secs=item.render;
  double total=secs/fullSet.at("rust").render;
  double b=blend(total,item.usd/fullSet.at("rust").usd,mark);
  rect(view.x,896,view.w,20,0xE2E1D6);
  rect(view.x,896,view.w*b*a,20,i?terra:pen);
  Str time=duration(secs);
  if(mark<.5)word(time,view.right(),841-14*mark,78,i?terra:pen,a*(1-S(mark,0.,.5)),1);
  else word(money(item.usd),view.right(),841+14*(1-mark),78,i?terra:pen,S(mark,.5,1),1);
 }
}
void adjusted(double t){
 const double g=t-Act::formula;
 const double f=t-Act::roundup;
 bg(base);
 const int scene=g<6.20?3:f<24.64?1:5;
 const int n=scene==3?ride(g,0.,0):scene==1?ride(f,20.07,17):ride(f,24.64,12);
 const double out=S(g,5.79,6.17);
 double w=1.-E(g,0,.72);
 Box b{947-947*w,0,973+947*w,1080};
 crop("glsl-"+two(scene),n,b,1.,scene==3?.667:.511,.476);
 {Save a;b.open();scrim(1080,302,.77);
  floatTitle("GLSL",b.x+55,956,61,1,0,strong,lemon);
  floatTitle(scene==3?"Butterfly":scene==1?"Gallop":"Rose Court",b.x+239,954,43,1,0,med);
 }
 Save left;clip(0,0,b.x,1080);
 if(out<1){
  const double a=S(g,.21,.86)*(1-out);
  word("All-round score",60,173,80,pen,a,0,serif);
  word("Start with blind quality",62,290,48,pen,a,0,med);
  auto debit=[&](double y,Str what,Str amount,double when){
   double e=S(g,when,when+.31)*(1-out);
   double final=E(g,when+1.02,when+1.43)*(1-out);
   word(what,62,y,47,pen,e);
   word(amount,847,y+2,66,terra,final,1);
   for(int j=0;j<2;j++){
    double factor=E(g,when+.28,when+1.07);
    rect(65,y+44+j*31,377*(j==1?1+factor:1),19,j==1?terra:pen,e*(j?.90:.52));
   }
  };
  debit(471,"Double the AI cost","−4",1.83);
  debit(735,"Double the render time","−2",4.01);
  subtle("Relative to the original 20 medians",63,955,33,sub,a);
 }
 if(g>=5.96){
  vector<Str> ranks;
  for(const auto& [key,item]:fullSet)ranks.push_back(key);
  sort(ranks.begin(),ranks.end(),[](const Str& a,const Str& b){return fullSet.at(a).index>fullSet.at(b).index;});
  require(ranks[0]=="glsl"&&ranks[1]=="three","all-round order");
  double a=E(g,5.96,6.54);
  word("All-round score",60,173,80,pen,a,0,serif);
  for(int j=0;j<5;j++){
   double z=E(f,20.36+(4-j)*.70,21.08+(4-j)*.70);
   double y=334.+126*j+28*(1-z);
   auto k=ranks[j];auto tone=j?pen:terra;
   if(!j)rect(0,y-85,900,119,0xF1E6D7,z);
   word(num(j+1),63,y,40,sub,z,0,med);
   word(title(k),137,y,j?52:63,tone,z);
   word(fmtdecimal(fullSet.at(k).index),855,y,j?53:64,tone,z,1);
   if(j)line(63,y+42,855,y+42,FP::soft,2,z);
  }
  subtle("25 approaches on one Mac",62,975,37,sub,S(f,25.61,26.13));
 }
}
void sharedRenderer(double t){
 if(t<9.95){
  if(t<3.35){
   take("typescript",ride(t,0.,10));
   nameOn("TypeScript",S(t,1.8,2.29));
   return;
  }
  // Repaint the real triangles with and without an edge diagnostic, on exactly the same tick.
  int n=ride(t,3.35,0);
  if(t>9.01)n=clamp(135+ir((t-9.01)*8.),0,143);
  const double edge=E(t,3.33,4.51)-E(t,7.57,8.93);
  Box b=canvas;
  if(edge<1)take("typescript",n,b);
  if(edge>0){
    Save reveal;double x=2060*edge-70;
    cairo_move_to(c,0,0);cairo_line_to(c,x+66,0);cairo_line_to(c,x-66,1080);cairo_line_to(c,0,1080);cairo_close_path(c);cairo_clip(c);
    take("tri",n,b);if(edge<1)line(x+66,0,x-66,1080,lemon,6);
  }
  double enter=S(t,5.4,5.93);
  grad(0,0,0,268,black,.87,black,0);
  floatTitle("TypeScript",63,113,63,1,0,strong);
  floatTitle("1,051 lines",420,111,43,1,0,med);
  floatTitle("C++ renderer",1219,113,61,enter,0,strong,lemon);
  floatTitle("191 lines",1853,111,42,enter,1,med);
  return;
 }
 const vector<Str> groups={"arm64","python","typescript","lua","perl","ruby","r","postscript"};
 bg(pen);
 word("Eight more pelicans drawn by C++",65,133,76,base,1,0,serif);
 int n=ride(t,9.95,10);
 for(int j=0;j<8;j++){
   double first=E(t,9.89+.046*j,10.47+.046*j);
   const int col=j%4,row=j/4;
   Box b=widescreen(60+453*col,218+386*row+57*(1-first),441);
   wallcrop(groups[j],n,b,first);
   word(FP::shortName(groups[j]),b.x,b.bottom()+63,40,base,first,0,med);
 }
}
}
void results(double t,int f){
 if(t<Act::competition){Trial::diagram(t,f);return;}
 if(t<Act::competition+8.21){Trial::splitScores(t-Act::competition);return;}
 if(t<Act::formula){Trial::times(t-Act::competition);return;}
 if(t<Act::typescript){Trial::adjusted(t);return;}
 Trial::sharedRenderer(t-Act::typescript);
}
void returnHome(double t,int f){
 constexpr double rustAt=7.79166666667;
 if(t<rustAt){
  if(t<3.25)take("three-02",ride(t,-.25,43));
  else if(t<5.53)take("three",clamp(86+tick(t,5.5),0,86));
  else take("arc",clamp(ir((t-5.54)*39.),0,143));
  double a=F(t,.85,1.24,5.61,5.99);
  if(a>0){
   grad(0,0,0,250,black,.79*a,black,0.);
   floatTitle("Three.js",63,122,78,a);
   floatTitle("3rd for quality",1272,115,43,a*S(t,3.27,3.6),1,med);
   floatTitle("2nd all round",1854,115,46,a*S(t,4.45,4.71),1,strong,lemon);
  }
 }else{
  int j=ride(t,rustAt);
  take("rust",j);
  const double a=F(t,9.23,9.66,12.14,12.67);
  grad(0,0,0,225,black,.68*a,black,0);
  floatTitle("Rust",62,121,80,a);
  floatTitle("89.00",1855,117,77,a,1,strong,lemon);
 }
}
