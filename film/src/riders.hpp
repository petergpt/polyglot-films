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
 // Follow the same gust through three close lenses. The larger film wipes in from the right.
 bg(black);
 const Str name[]={"rust","python","blender"};
 const double wh[]={.642,.656,.606};
 double wipe=E(t,11.55,12.55);
 if(wipe<1){
  for(int j=0;j<3;j++){
   double x=j*642.-1;
   Box q{x,0,636,1080};
   crop(name[j],ride(t,7.29,15),q,1.002,wh[j]+.006*S(t,8.,11.63),.46);
   Save it;q.open();
   scrim(1080,244,.84);
   floatTitle(title(name[j]),x+36,1002,54);
  }
 }
 if(wipe>0){
  Save z;
  double x=1980*(1.-wipe)-42*wipe;
  clip(x,0,2010,H);take("ruby",ride(t,11.55,18));
  rect(x,0,24,1080,lemon);
  double a=F(t,12.40,12.78,14.5,15.);
  scrim(1080,316,.7*a);
  floatTitle("Ruby",72,996,53,a);
 }
}
