#pragma once
#include "results.hpp"
// A row is one implementation. Y stays constant as the four measured quantities change.
namespace Charts {
using FP::base;using FP::pen;using FP::terra;using FP::sub;using FP::slate;
constexpr double L=100,T=247,R=1069,B=887;
constexpr U orangeInk=0xC83916;
struct Scale {
 Str title,axis,legend;
 double lo,hi;
 vector<double> ticks;
 bool doubling=false;
};
const Scale scales[]={
 {"Quality vs. AI cost","Mean AI cost per generation","Pareto frontier",1.54,4.77,{2,2.5,3,3.5,4,4.5}},
 {"Quality vs. render time","Mean render time per film","Pareto frontier",12.5,1150,{15,30,60,120,240,480,960},true},
 {"Quality vs. authoring time","Mean AI work time per film","Pareto frontier",6.5,30.,{8,12,16,20,24,28}},
 {"Quality vs. lines of code","Mean lines per film","Pareto frontier",462.,1300.,{500,650,800,950,1100,1250}}
};
double readX(int i,Str k){
 auto& r=fullSet.at(k);return (i==0?r.usd:i==1?r.render:i==2?r.author/60.:r.lines)/6.;
}
double project(int i,double x){
 auto& a=scales[i];
 return L+(R-L)*(a.doubling?log(x/a.lo)/log(a.hi/a.lo):lin(x,a.lo,a.hi));
}
double level(Str k){return B-(fullSet.at(k).quality-74.3)*(B-T)/14.;}
Str tickText(int i,double x){
 if(i==0)return money(x);
 if(i==1)return x<60?num(ir(x))+"s":num(ir(x/60))+"m";
 if(i==2)return num(ir(x))+"m";
 return comma(ir(x));
}
Str number(int i, Str k){
 double q=readX(i,k);
 if(i==0)return money(q);
 if(i==1&&q<100){char x[20];snprintf(x,sizeof(x),"%.1f s",q);return x;}
 if(i==1||i==2)return duration(i==2?q*60:q);
 char x[24];snprintf(x,sizeof(x),"%.1f",q);return x;
}
struct Letter {double x,y,tx,ty;int lead;};
using Positions=map<Str,Letter>;
#include "chart-typeset.h"
struct Plot {
 vector<Str> order,front;
 map<Str,V> p;
 int metric;
 Plot(int i):metric(i){
   for(auto& [k,a]:fullSet){
    order.push_back(k);
    p[k]={project(i,readX(i,k)),level(k)};
   }
   sort(order.begin(),order.end(),[&](Str a,Str b){return p.at(a).x<p.at(b).x;});
   for(auto k:order){
     if(front.empty()||p.at(k).y<p.at(front.back()).y)front.push_back(k);
   }
   require(front.size()==vector<size_t>{9,6,8,8}[i],"frontier has changed");
 }
 bool contains(Str k)const{return find(front.begin(),front.end(),k)!=front.end();}
 int fontSize(Str k)const{return contains(k)?26:23;}
 int face(Str k)const{return contains(k)?strong:med;}
};
const Plot& use(int i){static Plot all[]={0,1,2,3};return all[i];}
void measurements(){
 for(int i=0;i<4;i++){
  auto& set=use(i);
  for(auto k:set.order){
    auto p=set.p.at(k);auto s=FP::shortName(k);
    printf("%d %s %.4f %.4f %d %.3f %d\n",i,k.c_str(),p.x,p.y,set.fontSize(k),tw(s,set.fontSize(k),set.face(k)),int(set.contains(k)));
  }
 }
}
void grid(int idx,double alpha){
 if(alpha<=0)return;
 auto& a=scales[idx];
 word(a.title,56,124,74,pen,alpha,0,serif);
 double n=tw(a.legend,26,med);
 line(R-79-n,199,R-20-n,199,orangeInk,3.4,alpha);
 disc(R-49-n,199,8,base,alpha);
 disc(R-49-n,199,6.5,orangeInk,alpha);
 word(a.legend,R,208,26,terra,alpha,1,med);
 for(double v:a.ticks){
   double x=project(idx,v);
   line(x,T,x,B,FP::soft,1.1,alpha*.82);
   word(tickText(idx,v),x,B+39,24,sub,alpha,.5,med);
 }
 word(a.axis,(L+R)*.5,989,32,pen,alpha,.5);
 if(idx==1)word("Each tick doubles the time", (L+R)*.5,1029,24,sub,alpha,.5,med);
}
void drawFront(int idx,double a,double stage){
 if(a<.001)return;
 auto& z=use(idx);
 vector<V> lineA;
 for(int j=0;j<(int)z.front.size();++j){
   V p=z.p.at(z.front[j]);
   if(j>stage&&j>0){lineA.push_back(mix(lineA.back(),p,stage-j+1));break;}
   lineA.push_back(p);
 }
 Save save;cairo_set_line_join(c,CAIRO_LINE_JOIN_ROUND);cairo_set_line_cap(c,CAIRO_LINE_CAP_ROUND);
 path(lineA,orangeInk,4.1,a);
}
void spark(V p,double t,double a,U colorInk=orangeInk,double r=15){
 if(a<.001)return;
 disc(p.x,p.y,r+1,base,.96*a);ring(p.x,p.y,r+.75*cos(t*2.45),pen,3.5,a);
 disc(p.x,p.y,r*.59,colorInk,a);
}
void graph(int before,int after,double phase,double now,double opacity,double journey,
  Str active,Str other="",double legend=1){
 bg(base);
 int which=phase>=.5?after:before;
 auto& p=use(before);auto& q=use(after);auto& z=use(which);
 double left=1-S(phase,.03,.48),right=S(phase,.51,.98);
 grid(before,left);grid(after,right);
 word("Mean blind score",58,209,31,pen);
 word("/ 100",70+tw("Mean blind score",31,strong),209,25,sub,1,0,med);
 for(int i=76;i<=88;i+=2){
  double y=B-(i-74.3)*(B-T)/14.;
  line(L,y,R,y,FP::soft,1.4);
  word(num(i),L-16,y+8,24,sub,1,1,med);
 }
 line(L,T,L,B,FP::rule,1.4);line(L,B,R,B,FP::rule,1.4);
 if(journey<8.)drawFront(before,.19*left*opacity,9.);
 drawFront(before,legend*left*opacity,journey);
 drawFront(after,legend*right*opacity,journey);
 double textOpacity=opacity*(left+right);
 auto pos=[&](Str k){return mix(p.p.at(k),q.p.at(k),phase);};
 for(int pass=0;pass<2;pass++)for(auto& k:z.order){
   if(textOpacity<.001)continue;
   const auto a=typeset[which].at(k);
   const bool isFront=z.contains(k);
   U hue=isFront?terra:pen;
   auto v=pos(k);
   if(pass==0){
     if(a.lead)line(v.x,v.y,a.tx,a.ty,isFront?terra:slate,1.6,textOpacity*.82);
     continue;
   }
   int size=z.fontSize(k);
   Save hold;
   font(z.face(k),size);cairo_set_line_join(c,CAIRO_LINE_JOIN_ROUND);
   cairo_move_to(c,a.x,a.y);cairo_text_path(c,FP::shortName(k).c_str());
   color(base,.94*textOpacity);cairo_set_line_width(c,5);cairo_stroke_preserve(c);color(hue,textOpacity);cairo_fill(c);
 }
 for(int j=0;j<2;j++)for(auto& k:z.order)if(z.contains(k)==(j==1)){
   V v=pos(k);double r=j?7.6:5.6;
   disc(v.x,v.y,r+1.7,base,opacity);
   disc(v.x,v.y,r,change(p.contains(k)?orangeInk:slate,q.contains(k)?orangeInk:slate,phase),opacity);
 }
 if(active!=""){
  auto a=pos(active);
  if(other!=""&&(pos(other)-a).length()>22)spark(pos(other),now,opacity,slate,12.2);
  spark(a,now,opacity);
 }
}
} // namespace Charts
namespace Charts {
struct Reels {double t; Str id; int scene;int in=25;};
const vector<Reels> budget={
 {-.17,"javascript",6,1},{4.40,"blender",2,27},{8.88,"javascript",4,26},
 {13.55,"ruby",6,61},{14.10,"typescript",6,61},{14.68,"cpp",6,61},{15.23,"glsl",6,61},
 {15.76,"objc",6,61},{16.32,"three",6,61},{16.86,"torch",6,61},{17.41,"rust",6,14}};
const vector<Reels> seconds={
 {-.1,"rust",2,0},{5.43,"metal",1,38},{7.16,"opencl",1,43},{10.12,"three",1,17},
 {14.71,"rust",1,16},{19.08,"sql",1,2}};
const vector<Reels> making={
 {-.1,"sql",5,1},{3.14,"fortran",3,26},{6.88,"javascript",3,12},{10.90,"rust",3,39}};
const vector<Reels> counts={
 {0,"rust",4,15},{3.51,"go",4,27},{6.63,"cpp",4,23}};
Str clipKey(const Reels& a){return a.id+"-"+two(a.scene);}
const Str labels[]={"","Copper horse","Rainy street","Butterfly","Breaking wave","Dancer","Pelican Express"};
void stripe(Box q,double phase,auto fn){
 if(phase<.001)return;
 if(phase>=.999){fn();return;}
 Save s;
 q.open();double x=q.x-55+(q.w+110)*phase;
 cairo_move_to(c,q.x,q.y);cairo_line_to(c,x+54,q.y);
 cairo_line_to(c,x-54,q.bottom());cairo_line_to(c,q.x,q.bottom());
 cairo_close_path(c);cairo_clip(c);fn();line(x+54,q.y,x-54,q.bottom(),base,6);
}
void metricText(int met,Str k,double x,double right,double y,double a=1){
 Str values[]={"Est. AI cost","Render time","AI work time","Lines of code"};
 word(values[met],x,y,30,sub,a,0,med);
 word(number(met,k),x,y+91,73,pen,a);
 word("Blind score",right,y,30,sub,a,1,med);
 word(fmtdecimal(fullSet.at(k).quality),right,y+91,73,pen,a,1);
}
const Box movieBox=widescreen(1136,279,728);
void single(int met,int old,double phase,double t,const vector<Reels>& reels,double appear=1.){
 int i=0;
 while(i+1<int(reels.size())&&t>=reels[i+1].t-.175)++i;
 double motion=i?E(t,reels[i].t-.175,reels[i].t+.175):1;
 int selected=motion>=.5?i:i-1;
 auto& a=reels[selected];
 const Str k=a.id;
 double left=movieBox.x,right=movieBox.right();
 word(FP::shortName(k),left-2,208,76,pen,appear,0,serif);
 word(labels[a.scene],left,118,33,sub,appear,0,med);
 auto fill=[&](int j){
    auto &item=reels[j];
    int n=ride(t,item.t,item.in);
    take(clipKey(item),n,movieBox);
 };
 if(motion<1)fill(i-1);
 stripe(movieBox,motion,[&](){fill(i);});
 word("Six-film average",left,767,35,pen,appear);
 line(left,793,right,793,FP::rule,1.6,appear);
 metricText(old,k,left,right,846,appear*(1-S(phase,.1,.45)));
 metricText(met,k,left,right,846,appear*S(phase,.51,.98));
}
void both(double t,double shift){
 // Stack two films at the same scale and keep scores in place when the clock returns.

 Save q;
 double x=1130;
 word(shift<.5?"Mean lines per film":"Mean render time",x,100,37,pen,1-bump(shift,0,1),0,serif);
 word("Score",1861,100,30,sub,1,1,med);
 for(int j=0;j<2;j++){
  Str k=j?"glsl":"cpp";
  double y=135+j*448.;
  double by=y+47;
  word(FP::shortName(k),x,by,40,pen);
  double u=S(shift,.27,.78);
  word(number(3,k),x+305,by,43,terra,1-u);
  word(number(1,k),x+305,by,43,terra,u);
  word(fmtdecimal(fullSet.at(k).quality),1861,by,43,pen,1,1);
  Box b{x,by+24,731,335};
  line(x,by-64,1861,by-64,FP::rule,1.3);
  auto scene=[&](int n,int frame){crop(k+"-"+two(n),frame,b,1.,.5,n==6?.48:.485);};
  if(t<12.4)scene(4,ride(t,6.62,4));
  if(t>=11.8&&t<18.0)stripe(b,E(t,11.8,12.4),[&](){scene(3,ride(t,11.8,0));});
  if(t>=17.51)stripe(b,E(t,17.51,17.99),[&](){scene(6,ride(t,17.51,0));});
 }

}
void motion(int part,double t){
 int old=part==0?0:part-1;
 const auto& reels=part==0?budget:part==1?seconds:part==2?making:counts;
 double morph=part==0?1:part==1?E(t,2.18,4.08):E(t,-.12,1.69);
 double back=part==3?E(t,18.18,19.96):0.;
 int i=0;
 while(i+1<int(reels.size())&&t>=reels[i+1].t)++i;
 Str active=reels[i].id;
 Str other="";
 if(part==1&&t>=5.43&&t<10.1)other=active=="metal"?"opencl":"metal";
 if(part==3&&t>=6.63){active=t<8.37||(t>=19.76&&t<21.05)?"cpp":"glsl";other=active=="cpp"?"glsl":"cpp";}
 double fade=part==0?S(t,-.02,.97):1.;
 double journey=100.;
 if(part==0){journey=0.;for(int j=3;j<11;++j)journey+=E(t,reels[j].t-.29,reels[j].t+.26);}
 if(back>0)graph(3,1,back,t,fade,journey,active,other);
 else graph(old,part,morph,t,fade,journey,active,other);
 if(part==3&&t>6.47)both(t,back);
 if(part!=3||t<7.24){
    Save save;if(part==3&&t>6.47)clip(1114,1080*E(t,6.47,7.24),801,1080);
    if(part==3&&t>6.47)rect(1114,0,806,1080,base);
    single(part,old,morph,t,reels,fade);
 }
 if(part==0&&t<.96){
  Box view=tween(canvas,movieBox,E(t,-.15,.96));
  take("javascript-06",ride(t,-.17,1),view);
 }
}
} // namespace Charts
