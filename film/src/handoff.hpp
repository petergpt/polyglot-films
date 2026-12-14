#pragma once
#include "routes.hpp"
struct Pile{
 Pix pages;
 bool ready=false;Str role;Pile(Str key):role(key){}
 // Directly decode the 144 handoffs. One thumbnail per actual delivered frame.
 void open(){
  if(ready)return;
  pages.init(16*240,9*135);
  auto* top=c;c=cairo_create(pages.p);
  Player p(movieName(role));
  for(int i=0;i<144;i++){
   auto& frame=p.get(i);
   cairo_pattern_t* pat=cairo_pattern_create_for_surface(frame.p);
   cairo_pattern_set_filter(pat,CAIRO_FILTER_BILINEAR);
   int u=i%16*240,v=i/16*135;
   Save hold;clip(u,v,240,135);
   cairo_translate(c,u,v);cairo_scale(c,240./frame.w,135./frame.h);
   cairo_set_source(c,pat);cairo_paint(c);cairo_pattern_destroy(pat);
  }
  cairo_destroy(c);c=top;pages.changed();ready=true;
 }
 void print(int i,Box b,double a=1){
  open();if(i<0||i>=144)return;paste(pages,{240.*(i%16),135.*(i/16),240,135},b,a);
 }
};
Pile strip("swap"),study("sql");
void nextSecond(double t){
 bg(ink);
 double u=t-17.42;
 // Keep all 24 pictures of the current second beside their uninterrupted playback.
 int shown=ride(t,18.12);
 int k0=24*(shown/24);
 double opening=E(u,-.1,.84);
 int n=shown%24;
 double phase=n/24.;
 word("24 pictures",63,172,68,por,opening);
 word("1 second of film",1850,174,68,por,opening,1);
 double move=E(u,4.21,5.53);
 for(int i=0;i<24;i++){
   double k=E(u,i*.028,i*.028+.53);
   Box q=widescreen(61.+134.*(i%6),339.+94.*(i/6)+77*(1-k),122);
   if(i==n&&u>.7)q.edge(lemon,8,k);
   study.print(k0+i,q,k);
 }
 double g=S(u,.55,1.08);
 word("FFmpeg",968,821,54,lemon,g,.5);
 word("video encoder",968,876,37,por,g,.5,med);
 arrow({875,518},{1063,518},lemon,6,g,22);
 if(g>0)disc(blend(886,1036,phase),518,8,lemon,g);
 Box target=tween(widescreen(1096,308,766),canvas,move);
 take("sql",k0+n,target,S(u,.79,1.18));
 if(move<.01)target.edge(0xCCBCA2,2,g);
}
void switched(int n){
 bg(coal);
 int h=n/48;
 const Str ids[]={"cpp","java","arm64"};
 
 Save limit;
 {
   Save cut;clip(0,112,1920,968);
   take("swap",n,centerbox(960,592,1776));
 }
 for(int i=0;i<3;i++){
  double x=57.+524*i;
  rect(x,91,498,7,por,.38);
  rect(x,91,498*sat((n-i*48+1)/48.),7,lemon);
  word(fact(ids[i]).name,x,69,i==h?52:38,i==h?lemon:por,i==h?1:.82);
 }
 serial(n+1,144,1652,65,1,por,33);
}
void pack(double t){
 bg(coal);double k=E(t,22.19,23.99),phase=E(t,24.45,26.92),close=E(t,27.64,30.25);
 double open=pow(16,1.-k);
 double edge=blend(1,.83,k);
 // Pull away from the last of 144 real exposures to the entire contact sheet.
 if(t<24.45){
   double dx=blend(960.,1860.,k);
   double dy=blend(540.,1000.,k);
   double w=120*open*edge;
   double x0=blend(0.,(1920-16*w)*.5,k);
   x0=blend(960.,960+7.5*99.6,k)-15.5*w;
   double y0=blend(540.,39+8.5*99.6*.5625,k)-8.5*w*.5625;
   for(int i=0;i<144;i++){
    Box b=widescreen(x0+(i%16)*w,y0+(i/16)*w*.5625,w).size(1-.033*k);
    if(!b.inside())continue;
    if(i==143&&k<.79){Save h;b.open();b.fill(coal);take("swap",143,b.size(1-.075*(1-k)).move(0,52*(1-k)));}else strip.print(i,b);
   }
   (void)dx;(void)dy;
   word("144 pictures",960,1027,62,por,S(t,23.14,23.78),.5);
   return;
 }
 if(t>=24.45){
   double z=phase;
   
   for(int i=0;i<144;i++){
    double w=99.6;
    Box b=widescreen((1920-16*w)*.5+(i%16)*w,39+(i/16)*w*.5625,w).size(.967);
    double g=E(z,.002+.49*i/144.,.48+.49*i/144.);
    auto q=tween(b,centerbox(962,453,75),g);
    if(g<.995)strip.print(i,q,1-g*g);
   }
   double a=S(t,24.76,25.53);
   double w=blend(520,1253,E(t,25.16,27.38));
   int n=ride(t,24.58);
   Box q=tween(centerbox(960,447,w),canvas,close);
   rect(q.x-8,q.y-8,q.w+16,q.h+16,saffron,a*(1-close));
   take("swap",n,q,a);
   if(1-close>.001){
    double cap=F(t,24.42,24.85,27.77,28.38);
    word("144 pictures",401,938,56,por,cap,.5);
    arrow({592,917},{718,917},saffron,5,cap,23);
    word("FFmpeg",960,938,57,saffron,cap,.5);
    subtle("video encoder",960,995,33,por,cap,.5);
    arrow({1200,917},{1326,917},saffron,5,cap,23);
    word("One movie",1519,938,56,por,cap,.5);
   }
 }
}
void handover(double t,int f){
 int n=tick(t)-switching;
 if(t<12.74)modelPass(t,f);
 else if(t<18.42)mergePaths(t-1.);
 else if(n<0)nextSecond(t-1.);
 else if(n<144)switched(n);
 else pack(22.203+(n-144)/24.*1.69);
}
