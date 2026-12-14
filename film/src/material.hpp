#pragma once
#include "findings.hpp"
#include "graphs.hpp"
#include "compiler.hpp"
#include "routes.hpp"
#include "cover.hpp"
#include "runtime.hpp"
namespace Screen {
constexpr U base=FP::base, pen=FP::pen;
void credit(Str left,Str right,double alpha=1,double y=992){
 if(alpha<=0)return;
 scrim(1080,295,.81*alpha);
 floatTitle(left,67,y,66,alpha);
 floatTitle(right,1853,y-1,51,alpha,1,serif,lemon);
}
void processors(double t,int f){
 // A matched pair after the two clocks. Open up the C++ picture, then cross to GLSL.
 bg(black);
 if(t<6.43){
  double open=E(t,1.29,2.86);
  for(int i:{1,0}){
   Box q=i?Box{963+957*open,0,957,1080}:Box{0,0,957+963*open,1080};
   if(!q.inside())continue;
   crop(i?"glsl":"cpp",clamp(ir(f*.92),0,143),q,1.02,i?.481:.514,.48);
   Save cut;q.open();
   grad(0,0,0,213,black,.60,black,0);
   floatTitle(i?"GLSL":"C++",q.x+49,115,65,1);
  }
  floatTitle("Main processor   /   CPU",1856,114,53,S(t,2.66,3.26),1,serif,lemon);
  return;
 }
 if(t<11.78){
  take("glsl",ride(t,6.43,9));
  credit("C    +    GLSL","Graphics processor   /   GPU",F(t,6.43,6.84,11.13,11.73));
  return;
 }
 if(t<16.11){
   // Simultaneous crops of the same real exposure. No artificial pixel completion order.
   double u=t-11.78;int n=clamp(34+ir(u*24),0,143);
   double s=E(u,.01,.8)*(1-E(u,3.54,4.29));
   double x0[]={.402,.54,.611},y0[]={.37,.242,.706};
   for(int i=0;i<3;++i){
     Save keep;Box q{i*641.-1,0,639,1080};
     q.open();
     Box dst=tween(canvas,q,s);
     crop("glsl",n,dst,1+.67*s,.5+s*(x0[i]-.5),.5+s*(y0[i]-.5));
   }
   credit("GLSL","Three parts of one frame",F(u,.47,.9,3.47,4.04));
   return;
 }
 if(t<19.71){
   int tickN=ride(t,16.11,46);
   for(int j:{0,1}){
     Box q{963.*j,0,957,1080};
     crop(j?"opencl":"metal",tickN,q,1.002,j?.54:.52,.399);
     Save z;q.open();scrim(1080,294,.73);
     floatTitle(j?"OpenCL":"Metal",q.x+47,990,70);
     floatTitle("GPU",q.right()-51,987,52,1,1,serif,lemon);
   }
   return;
 }
 // These values are per pelican. The earlier chart compares six-film averages.
 const Str k[]={"cpp","glsl","metal","opencl"};
 for(int j=0;j<4;j++){
  double x=962*(j%2),y=542*(j/2);
  Box q=widescreen(x,y,958);
  take(k[j],ride(t,19.71,31),q);
  Save z;q.open();
  grad(0,q.bottom(),0,q.bottom()-164,black,.91,black,0);
  floatTitle(FP::shortName(k[j]),x+33,q.bottom()-32,49);
  const auto v=fact(k[j]).render;
  floatTitle("Pelican   "+num(ir(v))+" s",x+918,q.bottom()-33,39,1,1,med,lemon);
 }
}
void depth(double t,int f){
 // For the first 6 seconds expose the unmodified JavaScript scene. Then repeat the
 // critical exposure. Wipes compare both versions at identical frame numbers.
 if(t<5.83){
   take("javascript",min(f,143));
   credit("JavaScript","Custom renderer",F(t,.19,.55,2.45,2.96));
   double b=S(t,3.76,4.19);
   grad(0,0,0,214,black,.77*b,black,0);
   floatTitle("if (z <= zbuffer[idx]) continue;",62,108,50,b,0,mono);
   return;
 }
 int n;
 if(t<8.37)n=ride(t,5.83,1);
 else if(t<9.73)n=ride(t,8.37,62);
 else if(t<13.31)n=94;
 else n=clamp(44+ir((t-13.31)*18.),0,143);
 // Never freeze an explanation after the wipe. Resume the final flight on the corrected render.

 const double zoom=.18+.10*E(t,5.83,7.34)+E(t,8.94,10.31)*.61+.036*E(t,10.4,12.76)-.87*E(t,16.72,18.51);
 auto target=[&](Str k){crop(k,n,canvas,1.+zoom,.5-.106*S(zoom,.05,.83),.5-.099*S(zoom,.03,.89));};
 double off=E(t,7.78,8.75)*(1-E(t,15.83,16.73));
 if(off<1)target("javascript");
 if(off>0){
    Charts::stripe(canvas,off,[&](){target("visibility");});
 }
 // At the held exposure, highlight only subpixels whose frontmost writer
 // changes to the far wing with the visibility comparison disabled.
 double flash=F(t,10.01,10.48,12.89,13.26);
 if(flash>0&&n==94){
    static auto* mask=cairo_image_surface_create_from_png("evidence/hidden-feathers.png");
    require(cairo_surface_status(mask)==CAIRO_STATUS_SUCCESS,"wing sample mask");
    const double x=.5-.106*S(zoom,.05,.83),y=.5-.099*S(zoom,.03,.89);
    double w=1920*(1+zoom),h=1080*(1+zoom);
    drawSurface(mask,960-x*w,540-y*h,w,h,.82*flash);
    double px=960+(.492-x)*w,py=540+(.302-y)*h;
    grad(0,0,0,263,black,.70*flash,black,0);
    line(px,py,px-112,160,black,8,flash*.45);
    line(px,py,px-112,160,por,3.5,flash);
    disc(px,py,8,por,flash);
    floatTitle("Hidden feathers",px-111,131,53,flash,.5);
 }
 double b=F(t,5.83,6.24,18.14,18.93);
 if(t<7.82){
   grad(0,0,0,214,black,.77,black,0);
   floatTitle("if (z <= zbuffer[idx]) continue;",62,108,50,1,0,mono);
   floatTitle("JavaScript",1850,108,46,1,1);
 }
 scrim(1080,293,.87*b);
 floatTitle("Visibility test",65,988, 60,b);
 auto a=S(off,.39,.61);
 floatTitle("On",499,988,60,b*(1-a),0,strong,pistachio);
 floatTitle("Off",499,988,60,b*a,0,strong,lemon);
 floatTitle(t<13.31?"JavaScript experiment":"Last surface drawn wins",1857,985,49,b*(t<13.31?1.:a),1,serif,por);
 floatTitle("Nearest surface wins",1857,985,49,b*S(t,16.37,16.75),1,serif,por);
}
void native(double t,int f){
 const Str g[]={"c","cpp","go","fortran","rust","swift","objc","javascript","java","kotlin"};
 auto all=[&](double u,double fade,int n){
   bg(pen);
   word("Drawing the pelican in code",53,146,72,base,1,0,serif);
   word("10 versions",1853,143,46,lemon,1,1,med);
   for(int i=0;i<10;i++){
     double enter=E(u,-.26+.026*i,.34+.026*i);
     double extent=(i==8||i==9)?1:fade;
     auto b=widescreen(37.+370.*(i%5),265.+341*(i/5)+29*(1.-enter),363);
     wallcrop(g[i],n,b,enter*extent);
     word(i==6?"Objective-C / C":FP::shortName(g[i]),b.x+3,b.bottom()+57,37,base,enter*extent);
   }
 };
 if(t<2.46){all(t,1,clamp(f+5,0,143));return;}
 if(t<7.81){
   bg(black);
   double both=E(t,3.84,4.54);
   for(int j:{0,1}){
     Str k=j?"kotlin":"java";
     Box q{963.*j,0,957,1080};
     crop(k+"-05",ride(t,2.46,6),q,1.004,.5,.48);
     Save s;q.open();
     grad(0,0,0,207,black,.72,black,0);
     floatTitle(title(k),q.x+54,119,66);
   }
   scrim(1080,332,.79*both);
   floatTitle("Java virtual machine",960,982,74,both,.5,serif,lemon);
   return;
 }
 if(t<20.45){Runtime::comparison(t);return;}
 Runtime::ahead(t);
}
} // namespace Screen
namespace Screen{
void translation(double t){
 if(t<6.05){translated(7.46+t*1.38);return;}
 if(t<12.39){verifyFrames(t+17.-6.05);return;}
 if(t<16.71){
   crop("arm64",ride(t,12.39,0),canvas,1.+.53*(1.-E(t,12.39,16.65)),.454,.36);
   credit("ARM64 assembly","Scene code in assembly",F(t,12.45,12.76,16.03,16.61));
   return;
 }
 bg(base);
 double u=E(t,16.71,17.55);
 Box left=tween(canvas,{0,0,1016,1080},u);
 // Carry the same moment through the reveal. Settle on the final frame for the source count.
 crop("arm64",ride(t,12.39,0),left,1.+.36*E(t,16.71,20.33),.5-.016*u,.5-.085*u);
 Save save;clip(left.right(),0,1920,1080);cairo_translate(c,left.right()-1016,0);
 double x=1073.;
 word("Assembly",x,134,68,pen);word("3,087 lines",1850,131,43,pen,1,1,med);
 sheet("arm64",{x+2,193,777,426},11,pen,orange,S(t,16.71,17.86));
 double enter=S(t,17.85,18.57);
 rect(1016,658,904,133,saffron,enter);
 word("C++ renderer",x,745,52,pen,enter);
 word("329 lines",1850,745,44,pen,enter,1);
 word("Build and launch",x,899,42,pen,enter,0,med);
 word("9 lines",1850,899,42,pen,enter,1,med);
}
void helpers(double t){
 if(t<5.34){Trial::sharedRenderer(9.95+max(0.,t));return;}
 if(t<12.82){
  bool next=t>=9.55;
  bg(black);int count=next?2:4;
  const Str ids[]={"ruby","lua","r","python","perl","postscript"};
  for(int j=0;j<count;j++){
   auto k=ids[j+(next?4:0)];
   Box q{(1926./count)*j,0,1926./count-6,1080};
   crop(k,ride(t,next?9.55:5.34,next?36:22),q,1.005,.531,.458);
   Save save;q.open();scrim(1080,320,.86);
   floatTitle(title(k),q.cx(),927,56,1,.5);
   floatTitle("C++ renderer",q.cx(),1001,38,1,.5,serif,lemon);
  }
  return;
 }
 Trial::sharedRenderer(1.45+max(0.,t-12.82));
}
void library(double t,int f){
 if(t<2.90){take("three-01",clamp(f+37,0,143));nameOn("JavaScript",F(t,.05,.49,2.37,2.82));return;}
 if(t<8.04){
   bg(black);
   int n=ride(t,2.9,6);
   for(int j:{0,1}){
     Box q{963.*j,0,957,1080};
     crop(j?"three-02":"javascript-02",n,q,1.,j?.452:.476,.5);
     Save clip;q.open();scrim(1080,367,.86);
     floatTitle("JavaScript",q.x+50,947,62);
     if(j)floatTitle("+ Three.js",q.x+403,947,58,S(t,4.87,5.54),0,strong,lemon);
     floatTitle(j?"WebGL":"Canvas 2D",q.x+51,1015,43,S(t,5.10,5.82),0,serif,por);
   }
   return;
 }
 if(t<11.63){
   // Cut on the splash. No skipped or repeated exposures on the way to the orbit.
   take("three",clamp(tick(t,0)-193,0,86));
   credit("Three.js","WebGL on the GPU",F(t,8.04,8.37,10.83,11.48));
   return;
 }
 crop("arc",ride(t,12.89),canvas,1.+.028*E(t,16.5,18.72),.542,.465);
 double a=F(t,11.7,12.12,17.69,18.59);
 credit("Three.js",t<12.95?"Time frozen":"Same instant, moving camera",a);
}
void database(double t,int f){
 if(t<2.64){
   take("sql",clamp(f,0,64));
   nameOn("SQL",F(t,-.1,.32,2.19,2.57));return;
 }
 if(t<16.73){
  // Run the recorded query close-up through the exact SVG string emitted on each sample.
  double u=t<10.5?blend(2.54,10.23,lin(t,2.64,10.5)):blend(10.23,20.75,lin(t,10.5,16.73));
  if(u<10.23)Query::pose(u);
  if(u>=9.64)Query::compute(u);
  return;
 }
 if(t<19.77){depthPlanes(blend(9.91,24.38,lin(t,16.73,19.77)));return;}
 if(t<21.15){
   take("sql",ride(t,19.77,91));
   nameOn("resvg paints the drawing",F(t,19.61,19.93,20.77,21.2),56);
   return;
 }
 double u=blend(-.05,10.69,lin(t,21.15,28.33));
 Query::textShare(u);
}
void python(double t,int f){
 const double u=t<6.76?8.78*t/6.76:8.78+(t-6.76)*.875;
 modelPass(u,f);
}
void light(double t){
 if(t<6.39){
  int n=clamp(ir((t+.125)*22.0),0,143);
  crop("blender-03",n,canvas,1.+.25*E(t,.14,6.38),.546,.465);
  credit("Blender","Refraction material",F(t,1.95,2.36,5.96,6.33));
  return;
 }
 if(t<11.25){
  int n=clamp(26+ir((t-6.39)*24),0,143);
  crop("torch-03",n,canvas,1.+.42*E(t,8.0,11.25),.535,.491);
  credit("PyTorch","Refraction in code",F(t,6.39,6.78,10.37,11.17));
  return;
 }
 water(27.167+t-11.25,0);
}
void meet(double t){
 if(t<.12)t=.12;
 mergePaths(11.74+t*.768);
}
void ending(double t,int f){
 if(t<5.04){
   take("rust",clamp(f+2,0,143));
   credit("Rust","Highest mean score   /   86.88",F(t,.04,.44,4.43,4.96));return;
 }
 const double mark[]={0,5.04,8.03,10.97,14.09,16.53,19.18};
 const int first[]={0,31,48,30,44,14,36};
 if(t<22.64){
  int i=1;while(i<6&&t>=mark[i+1])i++;
  laureate(i,ride(t,mark[i],first[i]),t-mark[i]);
  return;
 }
 // When the rider leaves, move to two of the remaining films at the exact score change.
 double time=t-22.64;
 double remove=E(time,3.91,4.72);
 bg(base);
 word("Mean blind score",61,127,72,pen,1,0,serif);
 word("All six films",1858,119,47,FP::sub,1-S(remove,0,.53),1,med);
 word("Without the pelican",1858,119,47,FP::terra,S(remove,.47,1),1,med);
 for(int j:{0,1}){
  Str k=j?"torch":"rust";bool top=(j==0)==(remove<.5);
  Box view=widescreen(60+j*932,206,868);
  if(remove<1)take(k,ride(time,0,17),view);
  if(remove>0)Charts::stripe(view,remove,[&](){take(k+"-05",ride(time,3.91,5),view);});
  double x=view.x;
  word(title(k),x,811,63,pen);
  double score=remove<.5?fullSet.at(k).quality:Trial::otherFive(k);
  U col=top?FP::terra:pen;
  word(fmtdecimal(score),view.right(),811,90,col,1,1);
  for(int index=0;index<6;++index){
   const double a=index==5?1-remove:1;
   const Str names[]={"Horse","Street","Wing","Wave","Dancer","Pelican"};
   double pos=x+index*146;
   rect(pos,868,135*a,4,index==5?FP::red:FP::rule);
   word(names[index],pos+67,921,27,FP::sub,a,.5,med);
   word(fmtdecimal(points.at(k+"-"+two(index+1))),pos+67,980+27*(1-a),35,index==5?FP::terra:pen,a,.5);
  }
 }
}
} // namespace Screen
