#pragma once
#include "database.hpp"
// Real F3, screen three, in its recorded order. No invented shots or placeholder scores.
const array<Str,5> blindLine={"c","fortran","kotlin","typescript","java"};

// Seat order is checked against the recorded anonymous board by facts.py.
void trial(double u){
 bg(black);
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
