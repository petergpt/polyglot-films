#pragma once
#include "prices.hpp"
// Each surface is decoded from the original query in its exact depth range.
struct ArtParts{
 array<cairo_surface_t*,9> face{};
 void init(){
   if(face[0])return;
   for(int i=0;i<9;i++){
    auto s=cairo_image_surface_create_from_png(("evidence/layers/"+to_string(i)+".png").c_str());
    require(cairo_surface_status(s)==CAIRO_STATUS_SUCCESS,"SQL artwork");
    face[i]=s;
   }
 }
 ~ArtParts(){for(auto s:face)if(s)cairo_surface_destroy(s);}
} parts;
void depthPlanes(double t){
 // An orthographic camera above the left edge of the stack. A travelling rack of separated planes.
 parts.init();
 const double open=E(t,9.91,12.56);
 double center=E(t,12.43,18.38);
 double m=open*(1-E(t,19.28,22.58));
 double yaw=m*(.858+.11*(.5-center)),pitch=m*(.164+.069*center);
 double step=166.*m;
 double size=1.-m*.507;
 double focus=-1.20+1.75*center;
 double flatten=E(t,22.55,24.38);
 bg(0x201823);
 grad(0,1040,340,120,0x6B3342,.87,0x231422,0);
 // All layers converge to the unmodified SQL drawing. There is no reconstructed geometry.
 for(int i=0;i<9;i++){
  double burst=S(t,10.15+i*.087,12.5+i*.12)*(1-E(t,18.9+.13*i,21.53+.115*i));
  double z=(i-4.-focus)*step;
  double down=z*sin(pitch)*cos(yaw);
  bool accent=i==3;
  double x=960+z*sin(yaw),y=540+down+39*m;
  Save it;
  cairo_translate(c,x,y);cairo_scale(c,size,size);
  cairo_matrix_t mat;
  cairo_matrix_init(&mat,cos(yaw),-sin(yaw)*sin(pitch),0,cos(pitch),0,0);
  cairo_transform(c,&mat);cairo_translate(c,-960,-540);
  rect(0,0,W,H,por,.038*burst);
  frame(0,0,W,H,accent?saffron:por,accent?4.:2.05,burst*(accent?.91:.49));
  drawSurface(parts.face[i],0,0,1920,1080,1);
  if(burst>.01&&i!=0)frame(0,0,W,H,por,1,.14*burst);
 }
 double titleA=F(t,10.78,11.86,19.4,20.56);
 if(titleA>0){
  word("SQL",68,112,66,lemon,titleA);
  word("7,170 rows",246,112,65,por,titleA);
  word("One drawing",1842,109,49,por,titleA,1,serif);
 }
 if(flatten>.0001)take("sql",91,canvas,flatten);
}
void statement(const vector<pair<Str,U>>& words,double x,double y,double size,double a) {
 if(a<.001)return;
 for(auto& [s,u]:words){
   word(s,x,y,size,u,a,0,mono);
   x+=tw(s,size,mono);
 }
}
#include "pedals.h"
#include "act.h"
namespace Query{
constexpr U night=0x221929,cream=0xFCF8EF;
constexpr Box panel{960,0,960,1080};
struct Foot{
 cairo_surface_t* image=nullptr,*outline=nullptr;
 Foot(){
  image=cairo_image_surface_create_from_png("evidence/Foot.png");
  outline=cairo_image_surface_create_from_png("evidence/Outline.png");
  for(auto p:{image,outline})require(cairo_surface_status(p)==CAIRO_STATUS_SUCCESS,"foot");
 }
 ~Foot(){cairo_surface_destroy(image);cairo_surface_destroy(outline);}
};
V toScreen(double x,double y){return {960+(x-598)*960/552,(y-383)*1080/621};}
void pose(double t){
 static Foot art;
 const auto a=toScreen(sequence[0].px,sequence[0].py);
 double zoom=E(t,2.54,4.16);
 double down=E(t,8.74,10.23);
 double edge=E(t,4.66,5.98)*(1-E(t,8.06,9.47));
 double x=blend(blend(1003.07,1399.,zoom),a.x,down);
 double y=blend(blend(869.72,631.,zoom),a.y,down);
 double s=blend(blend(1.,4.43,zoom),960./552.,down);
 bg(night);
 grad(900,1000,1780,220,0x462439,.96*(1-down),night,0);
 if(t<4.26){
  double pan=1+1.78*zoom;
  take("sql",64,{x-pan*1003.07,y-pan*869.72,1920*pan,1080*pan},1.-S(zoom,.24,.91));
 }
 if(down>0)take("pedal",0,panel,S(down,.39,1));
 {
  Save layer;
  cairo_translate(c,x,y);cairo_rotate(c,-2.71*PI/180.);cairo_scale(c,s*1.07,s*1.12);
  drawSurface(art.image,-88,-86,200,125,S(zoom,.1,.42)*(1-.74*edge));
  if(edge>0){
    Save h;
    clip(-88,-86,200*E(t,4.18,6.24),125);
    drawSurface(art.outline,-88,-86,200,125,edge);
  }
 }
 const double l=960*zoom;
 Save copy;clip(0,0,l,1080);
 rect(0,0,960,1080,cream);
 double r=E(t,9.22,9.98);
 if(r<1){
  cairo_translate(c,0,-144*r);
  word("One fixed outline",62,181,79,ink,1-r,0,serif);
  label("SVG PATH",67,345,32,deep,0,S(t,4.18,4.68)*(1-r));
  vector<Str> rows={"<path d=\"M-65 -52","Q-45 -71 -28 -54","C-9 -50 34 -39 65 -35","C78 -33 87 -26 79 -23","Q66 -20 58 -21"};
  for(int i=0;i<5;i++){
   double p=S(t,4.79+i*.36,5.15+i*.36);
   word(rows[i],65,467+73*i+16*(1-p),51,i?ink:deep,p*(1-r),0,mono);
  }
  word("…",66,823,50,ash,S(t,6.76,7.08)*(1-r));
  word("Same path in all 144 frames",66,950,45,deep,S(t,8.,8.68)*(1-r));
 }
}
void compute(double t){
 const int j=clamp(tick(t,10.45),0,216);
 const auto& a=sequence[j];
 double alpha=E(t,9.64,10.25);
 double select=S(t,17.61,18.63);
 if(t>=10.23){bg(night);take("pedal",j,panel);}
 rect(0,0,960,1080,cream,alpha);
 if(alpha<=0)return;
 double leave=E(t,20.42,20.82);
 double one=alpha*(1-leave);
 word("DuckDB SQL",61,159,81,ink,one);
 char ss[48];snprintf(ss,sizeof(ss),"%.3f s",a.n/24.);
 word("Time in the film",66,285,43,ash,one,0,med);
 word(ss,890,289,49,deep,one,1,mono);
 line(68,331,890,331,0xD5C9B7,3,one);
 rect(68,328,822*j/216.,6,deep,one);
 word("Pedal position",63,478,59,ink,one,0,serif);
 auto read=[&](int i,Str v){
   double x=66+i*410;
   word(i?"Y":"X",x,605,44,ash,one,0,med);
   word(v,x+62,607,70,deep,one,0,mono);
 };
 read(0,a.x);read(1,a.y);
 double bend=S(t,15.03,15.77)*(1-select);
 if(bend>0){
  word("Leg joint",65,797,49,ink,bend);
  word(fmtdecimal(a.mx)+"   "+fmtdecimal(a.my),65,885,53,deep,bend,0,mono);
 }
 if(select>0){
  line(65,695,890,695,0xCEC3B1,2,one*select);
  label("SVG OUTPUT",65,788,32,deep,0,one*select);
  statement({{"translate(",ink},{a.x,deep},{" ",ink},{a.y,deep},{" )",ink}},65,887,49,one*select);
  statement({{"rotate(",ink},{a.angle,deep},{")",ink}},65,965,46,one*select);
 }
 if(j<217){
  Save leg;panel.open();
  V p=toScreen(a.px,a.py),b=toScreen(a.mx,a.my),ax=toScreen(a.ax,a.ay);
  double lit=F(t,11.62,12.88,18.35,19.62),knee=F(t,15.02,15.51,17.55,18.42);
  ring(ax.x,ax.y,92*960/552.,por,2.8,lit*.53);
  line(ax.x,ax.y,p.x,p.y,lemon,3.5,lit*.82);
  disc(ax.x,ax.y,6.,por,lit);
  ring(p.x,p.y,21,black,7,lit*.87);ring(p.x,p.y,21,lemon,4,lit);
  disc(p.x,p.y,7,lemon,lit);
  ring(b.x,b.y,36,black,7,knee*.7);
  ring(b.x,b.y,36,lemon,4,knee);disc(b.x,b.y,7,lemon,knee);
  line(960,0,960,1080,cream,2,alpha);
  word("1/8 speed",1854,107,37,cream,alpha*(1.-leave),1,med);
 }
}
void textShare(double t){
 const U palette[]={ink,0x13525A,0xC94215,0x93601D};
 double reveal=E(t,-.30,.75),leave=E(t,9.71,10.69);
 // The last shot ends on exposure 108. The following split starts on 109.
 constexpr double endCut=160./24.;
 const int n=t<.75?ride(t,23.92-Act::sourceText,91):t<endCut?ride(t,.75):ride(t,endCut);
 bg(cream);
 double filmHandoff=1.-reveal+leave;
 Box right=panel;
 if(filmHandoff>0)right=tween(panel,canvas,filmHandoff);
 if(t<.75)crop("sql",n,right,1+.115*reveal,.482,.478);
 else if(t<endCut){
  double m=E(t,.8,6.65);
  crop("sql",n,right,1.84-.35*m,.664-.144*m,.261+.395*m);
 }else crop("sql",n,right,1.,.602,.449);
 if(leave<1){
  const double a=reveal*(1-leave);
  double scale=1;
  if(t<2.34){
   Save view;
   clip(right.x,0,right.w,right.h);
   scale=S(t,2.34,1.15)*a;
   rect(right.x,0,right.w,right.h,night,scale);
   for(const auto& chunk:wordmap){
    double y=97+chunk.line%377*2.32;
    int group=chunk.line/377;
    double x=990+group*303+1.36*chunk.start;
    constexpr U inkColors[]={por,0x83CFC6,0xFF8349,0xFFCF74};
    U col=inkColors[chunk.kind];
    rect(x,y,1.36*chunk.count,1.62,col,scale);
   }
  }
  Save paper;clip(0,0,right.x,H);
  const double entry=91*(1-reveal);
  cairo_translate(c,-entry-215*leave,0);
  word("Inside scene.sql",60,146,73,ink,a,0,serif);
  word("53,175 characters",63,245,54,ink,a);
  subtle("Excluding comments and whitespace",65,305,34,ash,a);
  const array<int,3> counts{37405,8134,7636};
  const Str labels[]={"SQL","SVG instructions","Other strings"};
  const double start[]={.87,4.36,7.57};
  double x=64;
  for(int j=0;j<3;j++){
   double fill=E(t,start[j],start[j]+1.01),u=counts[j]/53175.;
   double y=566+142*j;
   rect(x,370,825*u-4,70,0xE9E4DB,a);
   rect(x,370,(825*u-4)*fill,70,palette[j+1],a);
   x+=825*u;
   disc(84,y-18,13,palette[j+1],fill*a);
   word(labels[j],128,y,50,ink,a*fill);
   char str[32];snprintf(str,sizeof(str),"%.1f%%",100*u);
   word(str,886,y+3,68,palette[j+1],a*fill,1);
  }
 }
}
}
void database(double t,int f){
 if(t<2.54){
   take("sql",clamp(f,0,64));
   nameOn("SQL",F(t,-.1,.37,1.93,2.47));return;
 }
 if(t<20.75){
  if(t<10.23)Query::pose(t);
  if(t>=9.64)Query::compute(t);
  return;
 }
 if(t<23.92){
   depthPlanes(9.91+(t-20.75)*(24.38-9.91)/(23.92-20.75));return;
 }
 double r=t-Act::sourceText;
 if(r<-.3){
   take("sql",ride(t,23.92,91));
   nameOn("resvg paints the pixels",F(t,23.88,24.12,24.78,25.10),52);return;
 }
 Query::textShare(r);
}
