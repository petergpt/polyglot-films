#pragma once
// The picture holds on frame 79 of the study master. The times and raw-pixel
// equality come from independent one-frame launches, checked in facts.py.
namespace Runtime{
void comparison(double t){
 const bool freeze=t>=9.77;
 double pan=E(t,9.77,20.46);
 double zoom=1+.49*pan;
 int n=clamp(jvmFrame+tick(t,9.77),0,jvmFrame);
 crop("java",n,canvas,zoom,.5-.031*pan,.5-.204*pan);
 double a=F(t,7.81,8.32,20.1,20.45);
 grad(0,0,0,255,black,.67*a,black,0);
 floatTitle("Java",61,109,67,a);
 floatTitle("One 4K frame",1858,107,59,a,1,serif);
 if(!freeze)return;
 double intro=E(t,9.77,10.35),out=E(t,18.53,18.92),vis=intro*(1-out);
 scrim(1080,638,.97*intro,black);
 rect(0,823,1920,257,black,.30*vis);
 grad(0,823,0,625,black,.30*vis,black,0);
 if(vis>.001){
   double l=630,r=1496;
   for(int j=0;j<2;++j){
     double start=j?13.43:10.47,dur=j?3.05:jvmFast;
     double active=vis*(j?S(t,13.02,13.49):1.);
     if(active<=.001)continue;
     double y=800+j*116;
     double lt=lin(t,start,start+dur);
     double seconds=(j?jvmSlow:jvmFast)*lt;
     double x=l+(r-l)*seconds/jvmSlow;
     U col=j?lemon:pistachio;
     floatTitle(j?"Runtime compiler off":"Runtime compiler on",62,y+21,51,active);
     line(l,y,r,y,por,3,active*.37);
     for(int i=0;i<=5;++i){
       double tick=l+10*i*(r-l)/jvmSlow;
       line(tick,y-12,tick,y+12,por,3,active*.37);
     }
     line(l,y,x,y,col,16,active);
     disc(x,y,12,col,active);
     floatTitle(::ratio(seconds)+" s",1853,y+23,71,active,1,strong,col);
   }
   floatTitle("Median of three runs per setting, including startup",61,1021,39,vis,0,med);
 }
 // One frame, unchanged. The moving scale above represents elapsed time,
 // independent of scene complexity or the order in which pixels were drawn.
 if(out>0){
   floatTitle(comma(jvmPixels)+" identical pixels",960,975,86,out,.5,serif,lemon);
 }
}
void ahead(double t){
 bg(black);
 const Str group[]={"c","cpp","go","fortran","rust","swift"};
 double open=E(t,22.65,23.66);
 for(int j:{0,2,3,4,5,1}){
   bool lead=j==1;
   Box q=Box{(j%3)*641.,(j/3)*501.,638,496};
   double y=82;
   q.y+=y;
   if(lead)q=tween(q,canvas,open);
   int n=ir(12+18.*(t-20.45));
   crop(group[j],n,q,1,.493,.48);
   Save save;q.open();
   grad(0,q.y,0,q.y+164,black,.64*(1-open),black,0);
   floatTitle(title(group[j]),q.x+28,q.y+64,47,1-open);
 }
 floatTitle("Compiled before the program runs",960,59,57,1-open,.5,serif,lemon);
}
} // namespace Runtime
