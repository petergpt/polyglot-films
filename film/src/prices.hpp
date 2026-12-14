#pragma once
#include "choices.hpp"
void insetTag(Str line1,Str line2,Str value,double t){
 double a=S(t,-.09,.33),b=S(t,1.31,1.82);
 scrim(H,356,.86*a);
 floatTitle(line1,74,974,97,a,0,heavy);
 if(b>.001){
  double w=tw(value,113,heavy);
  label(line2,1848,862,28,por,1,b);
  floatTitle(value,1847,984+11*(1-b),113,b,1,heavy,lemon);
  rect(1845-w,1014,w*b,6,lemon,b);
 }
}
void price(double t,int f){
 const Fact &j=fact("java"),&s=fact("swift");
 if(t<3.98){
   take("java",ride(t,-.208,24));
   insetTag("Java","LOWEST AI COST",money(j.usd),t);
   return;
 }
 if(t<8.02){
   take("swift",ride(t,3.98,24));
   insetTag("Swift","HIGHEST AI COST",money(s.usd),t-3.98);
   return;
 }
 bg(por);
 // One uninterrupted six-second view of each master, including its own frame of impact.
 if(t<13.98){
   double a=E(t,8.02,8.78);
   word("Pelican Express",69,109,72,ink);
   word("Estimated AI cost",1854,105,54,ink,1,1,serif);
   for(int i=0;i<2;i++){
    Str k=i?"swift":"java";auto &row=fact(k);
    double x=72.+924*i;
    Box q=widescreen(x,169,852);
    take(k,ride(t,8.02),q);
    word(row.name,x,754,68,ink);
    word(money(row.usd),q.right(),754,71,ink,1,1);
    rect(x,789,852,19,toast);
    rect(x,789,852*a*row.usd/s.usd,19,i?orange:ink);
    double b=S(t,9.52+i*.18,10.04+i*.18);
    subtle("AI work",x,887,35,ash,b);
    word(duration(row.author),q.right(),887,45,ink,b,1);
    subtle("Render time",x,959,35,ash,b);
    word(duration(row.render),q.right(),959,45,ink,b,1);
   }
   return;
 }
 if(t<18.81){
   double p=E(t,16.05,16.54);
   double a=S(t,13.97,14.45);
   word("Java",68,112,68,ink);
   word("Swift",1852,112,68,ink,1,1);
   for(int i=0;i<2;i++){
    Str k=i?"swift":"java";auto &row=fact(k);
    double x=72.+924*i;
    Box q=widescreen(x,169,852);
    crop(k,ride(t,13.98,22),q,1.64+.17*E(t,14.,18.8),.555,.295);
    double y=795;
    double X=i?q.right():x;
    word(comma(row.lines),X,y,80,ink,a,i);
    if(p>0)word(num(row.requests),X,y+144,81,deep,p,i);
    auto bar=[&](double y,double len,U c,double b){
     double w=610*len*b;rect(i?q.right()-w:x,y,w,12,c);
    };
    bar(y+23,row.lines/(double)s.lines,ink,a);
    bar(y+166,row.requests/(double)s.requests,orange,p);
   }
   word("Lines of code",960,789,56,ink,a,.5,serif);
   word("AI requests",960,933,56,deep,p,.5,serif);
   return;
 }
 // The extra reading component is the difference of the two logged cached-input costs.
 double a=E(t,18.81,19.46),y=S(t,19.67,20.71);
 double delta=s.usd-j.usd,read=s.readUSD-j.readUSD,share=read/delta;
 crop("swift",ride(t,18.81,16),{0.,0.,918.,1080.},1.015,.517,.49);
 word("Swift’s extra cost",986,176,77,ink,a);
 word(money(delta),980,376,172,ink,a,0,heavy);
 rect(988,493,841*a,71,toast);
 rect(988,493,841*share*y,71,orange);
 if(y>0){
  word(money(read),984,717,99,deep,y);
  word("rereading earlier work",991,813,60,ink,y,0,serif);
  subtle("From the two runs’ AI usage logs",991,989,35,ash,y);
 }
}
