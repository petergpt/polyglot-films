#pragma once
#include "riders.hpp"
void nameOn(Str k, double a=1, double sz=60){
 if(a<=.0001)return;
 scrim(1080,275,.72*a);
 floatTitle(k,77,994,sz,a);
}
void borrowed(double t,int f){
 // The warm assembly bird leads into the cooler port. These are two independently modelled riders.
 if(t<4.125){
  crop("arm64",f,canvas,1+.76*(1.-E(t,-.22,3.85)),.455,.31);
  nameOn("ARM64 assembly",F(t,.05,.39,3.68,4.12));
  return;
 }
 if(t<10.00){
  bg(por);
  double a=E(t,4.125,5.14);
  Box left=tween(canvas,{0,0,1006,1080},a);
  crop("arm64",ride(t,4.125,0),left,1.89-.85*a,.491,.594);
  Save z;clip(left.right(),0,1920,1080);cairo_translate(c,left.right()-1006,0);
  word("Assembly",1071,131,68,ink);
  word("3,087 lines",1846,127,43,ink,1,1);
  double b=S(t,4.43,6.09);
  sheet("arm64",{1074,192,785,433},11,ink,orange,b);
  rect(1006,661,914,125,saffron);
  word("C++ drawing helper",1071,742,49,ink);
  word("329",1846,745,56,ink,1,1);
  word("3,425 lines in all",1068,941,76,ink,S(t,6.83,7.25));
  subtle("Includes 9 lines to build and launch it",1071,1002,34,ash,S(t,7.11,7.56));
  return;
 }
 if(t<14.54){
  take("rust",ride(t,10.00,13));
  nameOn("Rust",S(t,10.02,10.47));
  return;
 }
 // Diagram a single actual error from the alternate Rust driver, then make exactly the edit rustc accepted.
 double b=E(t,14.54,15.32);
 bool detail=t>=21.53;
 int n=detail?ride(t,21.53,15):ride(t,14.54,0);
 const double fix=E(t,21.68,22.93);
 Box full=tween(canvas,widescreen(0,0,1920),b);
 crop("rust",n,full,1.13+.42*E(t,14.54,18.1)-.53*E(t,21.58,23.61),.49,.32);
 double q=E(t,25.07,26.04);
 double y=1080-445*b*(1-q);
 if(y<1079.99){
    Save s;clip(0,y,1920,1080);
    cairo_translate(c,0,y);
    rect(0,0,W,445,por);
    word("Rust",72,101,61,ink);
    word("One picture in memory",290,96,47,ink,1,0,serif);
    // A mutable borrow begins when it is made and ends on its last use.
    auto band=[&](double p,double r,double cy,Str desc,U colour,double v){
     if(v<=0)return;
     word(desc,76,cy+17,45,ink,v);
     rect(406,cy-23,1410,46,ash,.12);
     rect(406+p*1410,cy-23,1410*(r-p)*v,46,colour);
    };
    double a=S(t,14.81,15.75),d=S(t,16.44,17.6);
    band(0,.495,218,"Draw",deep,a);
    double m=blend(.283,.522,fix);
    band(m,.999,317,"Preview",fix>.59?0x007449:orange,d);
    double x=406+1410*.283,w=1410*(.495-.283),amber=F(t,17.34,17.89,21.62,22.02);
    if(amber>0){
     rect(x,166,w,195,orange,amber*.12);
     frame(x,166,w,195,deep,3,amber);
     word("Conflicting edits",x+w/2,410,34,deep,amber,.5);
    }
    double fail=F(t,19.16,19.62,21.83,22.15);
    stamp("Compiler error   E0499",1831,47,41,por,deep,fail,1);
    if(fix>.999){
     word("One edit at a time",1095,410,35,ink,1,.5);
     stamp("Compiled",1831,47,41,por,0x006547,S(t,24.79,25.11),1);
    }
 }
}
void web(double t,int f){
 bg(black);
 if(t<3.42){
  // A different subject opens this chapter. The same JavaScript environments follow us to the beach.
  take("three-01",f);
  nameOn("JavaScript",F(t,.22,.63,2.97,3.4));
  return;
 }
 if(t<6.26){
  for(int i=0;i<2;i++){
    double x=i*963.;
    Box b{x,0,957,1080};
    crop(i?"three":"javascript",ride(t,3.42,i?36:0),b,1.012,.51,.463);
    Save z;b.open();scrim(1080,306,.83);
    floatTitle("JavaScript",x+50,997,55);
    if(i)floatTitle("+ Three.js",x+383,997,51,S(t,5.57,6.09),0,strong,lemon);
  }
  return;
 }
 if(t<15.52){
  // Push the left version up to full width. The second starts its run while it is off screen.
  // Each expansion holds the same point on the bird. Neither side restarts in view.
  const double first=E(t,6.26,7.14),second=E(t,10.52,11.59);
  const double sep=blend(960.,1923.,first)-1926.*second;
  for(int i=0;i<2;i++){
    Box b=i?Box{sep+3,0,1920-sep-3,1080}:Box{0,0,sep-3,1080};
    if(!b.inside()) continue;
    bool returning=i&&t>8;
    const int n=i?(returning?clamp(86+tick(t,15.5),0,86):ride(t,3.42,36)):ride(t,3.42);
    Str k=i?"three":"javascript";
    double center=i?blend(.51,.525,second):blend(.51,.54,first);
    double zoom=i?0.:E(t,8.13,10.70);
    crop(k,n,b,1+.012*(1-first)+.58*zoom,center-.072*zoom,.463+.036*zoom);
    Save cut;b.open();
    double g=1.-S(t,13.62,14.29);
    scrim(1080,305,.83*g);
    if(b.w>324){
      floatTitle("JavaScript",b.x+52,997,55,g*S(b.w,324,430));
      if(i)floatTitle("+ Three.js",b.x+385,997,51,g*S(b.w,627,810),0,strong,lemon);
    }
    double show=i?F(t,11.6,12.,13.38,13.98):F(t,7.11,7.55,10.09,10.54);
    if(show>0)stamp(i?"Three.js handles visibility":"The coder handles visibility",b.x+54,55,39,ink,lemon,show);
  }
  return;
 }
 // A genuine 3D camera move inside the original scene with the world clock fixed.
 crop("arc",ride(t,16.49),canvas,1+.046*E(t,20.23,23.55),.569,.439);
 double a=F(t,15.45,15.77,19.96,20.32);
 if(a>0){
  scrim(1080,248,.83*a);
  floatTitle("Three.js",73,997,54,a);
  floatTitle("Time held at 3.583 s",1848,994,42,a,1,med);
 }
}

void water(double t,int f){
 bg(black);
 if(t<6.36){
  for(int j:{0,1}){
   double x=963.*j;
   Box b{x,0,957,1080};
   if(t>5.74){
    const double a=E(t,5.74,6.36);
    b=j?b.move(977*a,0):tween(b,canvas,a);
   }
   int n=clamp(ir(.892*f),0,143);
   crop(j?"torch-03":"blender-03",n,b,1.,.49,.5);
   Save it;b.open();
   scrim(1080,259,.8);
   floatTitle(j?"PyTorch":"Blender",x+56,995,65);
   floatTitle("Python",x+56,924,36,S(t,1.23,1.7),0,med,lemon);
  }
  return;
 }
 if(t<14.20){
  const double u=t-6.36;
  const int n=clamp(ir(u*18.2),0,143);
  crop("blender-03",n,canvas,1+.34*E(u,2.25,7.83),.546,.46);
  nameOn("Blender",F(t,6.42,6.91,13.76,14.22));
  return;
 }
 if(t<19.94){
  take("torch-03",ride(t,14.20));
  nameOn("PyTorch",F(t,14.22,14.83,19.27,19.87));
  return;
 }
 if(t<23.41){
  take("torch-04",ride(t,19.94,33));
  nameOn("PyTorch",F(t,19.94,20.35,22.91,23.4));
  return;
 }
 if(t<27.167){
  crop("torch-03",ride(t,23.583),canvas,1+.42*S(t,23.37,27.166),.535,.491);
  return;
 }
 int n=ride(t,27.167);double u=n/24.;
 crop("lens",n,canvas,1.42+.24*E(u,0,5.95),.535,.491);
 double a=F(u,.03,.54,5.49,5.97);
 double intensity=1.-E(u,1.42,2.45)+E(u,3.89,4.87);
 if(a>0){
  scrim(1080,254,.73*a);
  floatTitle("PyTorch",83,993,57,a);
  floatTitle("Light bending",1162,989,37,a,0,med);
  rect(1416,968,302,7,por,.55*a);
  rect(1416,968,302*intensity,7,lemon,a);
  disc(1416+302*intensity,971.5,14,lemon,a);
  if(intensity<.001)floatTitle("Off",1838,987,42,a,1,strong,lemon);
  if(intensity>.999)floatTitle("On",1838,987,42,a,1,strong,lemon);
 }
}
