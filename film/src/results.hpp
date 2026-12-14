#pragma once
#include "choices.hpp"
#include "../frontier/plot.hpp"
namespace Trial{
using FP::base;using FP::pen;using FP::terra;using FP::sub;
double otherFive(Str k){
 double score=0;
 for(int i=1;i<6;i++)score+=points.at(k+"-"+two(i));
 return score/5;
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
