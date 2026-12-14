#pragma once
#include "camera.hpp"
void translated(double t){
 const double t1=E(t,7.46,8.5),go=E(t,11.71,14.61);
 bg(por);
 Box moviebox{0,0,1002,1080};
 crop("hero",clamp(tick(t,7.56)+8,0,359),moviebox,1,.49+.06*go,.5);
 if(t1<1){
  Save it;clip(moviebox.w*t1,0,W,H);
  take("parts",min(tick(t),199));
 }
 if(t1<=0)return;
 Save it;clip(1002,0,918,1080);
 cairo_translate(c,(1-t1)*918,0);
 rect(1002,0,918,1080,por);
 double x=1080;
 word("C++",x,131,77,ink);
 word("1,622 lines",1833,127,49,ink,1,1);
 Box src{x+3,191,781,303};
 sheet("cpp",src,10,ink,red,1,.84);
 double q=S(t,8.19,8.69);
 rect(1002,545,918,94,saffron,q);
 word("Clang",x,610,47,ink,q);
 word("compiler",1833,609,44,ink,q,1,serif);
 if(q>0)arrow({1446,565},{1446,619},ink,5,q,19);
 // The map underneath is the actual generated assembly file.
 if(go<.01){
  double st=F(t,8.87,9.37,11.43,11.95);
  word("Chooses the",x,789,73,ink,st);
  word("chip’s instructions",x,875,67,ink,st,0,serif);
 }else{
  rect(1002,639,918,441,lemon,go);
 }
 double pos=S(t,11.67,12.20);
 if(pos<=0)return;
 double l=E(t,11.9,13.93);
 if(l<1){
  Save w;clip(1002,639,918,441);sheet("listing",{1034,660-l*1370,960,7420},17,red,ink,.41,pos*.63);
 }
 rect(1002,639,918,441,lemon,l);
 word("Generated ARM assembly",x,759,47,ink,l);
 word("68,137",x-4,918,155,ink,l);
 word("lines in the compiler’s listing",x,1000,41,ink,l,0,med);
}
void verifyFrames(double t){
 double u=t-17.;int n=ride(t,17.);
 auto m=E(u,.02,.83);
 bg(coal);
 Box q=tween(canvas,centerbox(960,535,1488),m);
 take("cpp",n,q);
 double split=blend(.015,.985,E(u,.35,4.61));
 double x=q.x+q.w*split;
 double a=F(u,.1,.61,4.65,5.);
 if(a>0){
  line(x,q.y,x,q.bottom(),coal,6,a*.35);
  line(x,q.y,x,q.bottom(),lemon,3.35,a);
  disc(x,q.cy(),11,lemon,a);
 }
 word("Compiler-generated assembly",225,78,50,lemon,m);
 word("C++ original",1697,78,50,por,m,1);
 int match=n+1;
 for(int i=0;i<144;i++)rect(q.x+i*q.w/144,970,q.w/144-2,14,i<match?lemon:ash,m);
 double yes=S(u,5.89,6.19);
 if(yes<1){
  word("Comparing original 4K frames",227,1047,34,por,m*(1-yes),0,med);
  word(num(match)+" / 144",1692,1048,45,por,m*(1-yes),1);
 }
 if(yes>0)word("144 identical frames",960,1046,55,lemon,yes,.5);
}
void compiler(double t,int f){
 if(t<7.14){
  take("parts",f);
  double a=F(t,.19,.67,3.92,4.49);
  if(a>0)stamp("C++",80,69,58,ink,lemon,a);
 }else if(t<16.60)translated(t+.36);else verifyFrames(t+.40);
}
