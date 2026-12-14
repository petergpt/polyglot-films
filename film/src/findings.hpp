#pragma once
#include "panel.hpp"
#include "marker.h"
// Read only the new unblinded trial. There are no carry-over marks.
vector<Str> leaders(int shot){
 vector<Str> order=layout;
 auto score=[shot](const Str& s){return points.at(s+"-"+two(shot));};
 stable_sort(order.begin(),order.end(),[&](const Str&a,const Str&b){return score(a)>score(b);});
 while(score(order.back())!=score(order.front()))order.pop_back();
 return order;
}
void laureate(int scene,int n,double elapsed){
 auto win=leaders(scene);
 Str key=win.front(),movieID=key+"-"+two(scene);
 double score=points.at(movieID);
 double alpha=S(elapsed,.03,.48);
 if(win.size()==1)take(movieID,n);
 else{
  bg(black);
  for(int j=0;j<(int)win.size();j++){
   double w=1920./win.size();Box b{w*j,0,w-3,1080};
   crop(win[j]+"-"+two(scene),n,b,1.0,.5,.5);
  }
 }
 // Leave the ground, the wheels and the hem unobscured.
 double length=tw(fmtdecimal(score),74,strong);
 grad(0,0,0,226,0x0D090C,.85*alpha,black,0);
 Str names=title(key);
 for(size_t i=1;i<win.size();i++)names+="  /  "+title(win[i]);
 floatTitle(names,61,113+14*(1-alpha),68,alpha);
 Str context=win.size()==1?"Top score":"Joint top score";
 floatTitle(context,1812-length,110,46,alpha,1,serif,por);
 floatTitle(fmtdecimal(score),1855,115,74,alpha,1,strong,lemon);
 if(scene==6){
  const double v=S(elapsed,2.83,3.34);
  floatTitle(money(fact(key).usd)+" in AI costs",258,111,45,v,0,med);
 }
}
void speed(double t,int f){
 const double onset=5.208333;
 if(t>=clockChange/24.){printPace(t-clockChange/24.);return;}
 if(t<onset+6 || points.size()!=150){
  trial(t,f,onset);return;
 }
 if(t<onset+12){
  compareVote(tick(t,onset+6),t-(onset+6),"java","swift");return;
 }
 double u=t-onset-12;
 laureate(6,ride(u),u);
}
void sixScenes(double t,int f){
 int scene=t<5.25?1:t<10.45?2:t<16.22?3:t<20.48?4:5;
 const double start[]={0,-5./24,5.25,10.45,16.22,20.48};
 const int first[]={0,10,18,5,27,0};
 int n=ride(t,start[scene],first[scene]);
 laureate(scene,n,t-start[scene]);
}
#include "results.hpp"
