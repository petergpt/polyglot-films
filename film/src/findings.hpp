#pragma once
#include "panel.hpp"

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
