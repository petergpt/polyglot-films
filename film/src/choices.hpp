#pragma once
#include "riders.hpp"
void nameOn(Str k, double a=1, double sz=60){
 if(a<=.0001)return;
 scrim(1080,275,.72*a);
 floatTitle(k,77,994,sz,a);
}
void water(double t,int f){
 bg(black);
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
