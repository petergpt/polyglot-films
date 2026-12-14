#pragma once
#include "camera.hpp"
// The centre row follows the native-code approaches. Shared environments sit together.
const vector<Str> layout={
 "r","sql","typescript","javascript","three",
 "python","torch","blender","lua","postscript",
 "fortran","c","cpp","rust","arm64",
 "objc","swift","go","java","kotlin",
 "perl","ruby","glsl","metal","opencl"};
Str title(Str k){return titleMap.at(k);}
Box tilepos(int i){return widescreen(5.+383*(i%5),3.75+215.2*(i/5),378);}
void salon(int n,double s,double a,Str chosen="cpp",int focus=12){
 bg(black);
 Box centre=tilepos(focus);
 double scale=pow(1920./centre.w,1-s);
 V axis=mix({960,540},{centre.cx(),centre.cy()},s);
 for(int i=0;i<25;i++){
   auto k=layout[i];Box q=tilepos(i);
   q.x=axis.x+(q.x-centre.cx())*scale;q.y=axis.y+(q.y-centre.cy())*scale;q.w*=scale;q.h*=scale;
   if(!q.inside())continue;
   if(i==focus&&scale>1.61)take(k,n,q);
   else wallcrop(k,n,q);
   if(a<=0)continue;
   Save z;q.open();
   double edge=min(1.,scale),b=S(a,.029*(i%5+i/5),.76+.029*(i%5+i/5));
   grad(0,q.bottom(),0,q.bottom()-59*edge,black,.90*b,black,0);
   word(title(k),q.x+12*edge,q.bottom()-11*edge+7*(1-b),25*edge,k==chosen?lemon:por,b);
   if(k==chosen)q.edge(lemon,6*edge,b);
 }
}
void opening(double t,int f){
 // Open on the 60 Hz C++ print in slow motion, then match to frame 30 of the original 24 Hz master.
 if(t<7.29){
  double s=E(t,2.87,4.83);
  if(f<76)take("hero",f);
  else salon(f-46,s,S(t,3.94,4.98));
  double a=F(t,-.12,.22,2.61,3.18);
  if(a>.001){
   double x=73-30*(1-a);
   word("C++",x,178,115,ink,a,0,heavy);
   rect(x+4,194,144*a,8,orange,a);
  }
  return;
 }
 if(t<12.52){
  bg(black);
  if(t<8.09)salon(min(f-46,143),1,1);
  const Str movies[]={"three-01","blender-02","objc-03","torch-04","torch-05","rust"};
  for(int i=0;i<6;++i){
   Box q{641.*(i%3),541.5*(i/3),638,538.5};
   double in=E(t,7.26+i*.046,7.84+i*.046);
   crop(movies[i],ride(t,7.29,11),q,1.+.05*(1-in),i==5?.535:.5,.5,in);
   Save z;q.open();scrim(q.bottom(),174,.67);
   const char* scene[]={"Copper horse","Rainy street","Butterfly","Breaking wave","Dancer","Pelican"};
   floatTitle(scene[i],q.x+29,q.bottom()-34,42,in);
  }
  return;
 }
}
