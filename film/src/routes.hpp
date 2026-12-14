#pragma once
#include "riders.hpp"
#include "switch.h"
void modelPass(double t,int f){
 bg(black);
 if(t<2.25){
   // Come straight from the rendered SQL shot and uncover the actual Blender geometry.
   const double m=E(t,-.08,.77),w=E(t,1.49,2.25);
   double split=1923.-962.*m-964.*w;
   Box a{0,0,split-3,1080},b{split+3,0,1917-split,1080};
   if(a.inside()){
    crop("sql",clamp(109+f,0,143),a,1.0,.638,.51);
    Save s;a.open();scrim(1080,249,.76*m);
    floatTitle("SQL",53,985,60,m*(1-w));
    floatTitle("SVG drawing",229,984,48,m*(1-w),0,serif,lemon);
   }
   if(b.inside()){
    crop("model",0,b,1.15-.15*w,.595,.404);
    Save s;b.open();scrim(1080,249,.72);
    floatTitle("Blender",b.x+51,985,60,m);
    floatTitle("3D scene",b.x+341,984,48,m,0,serif,lemon);
   }
   return;
 }
 if(t<8.78){
   int n=ride(t,2.45);
   const double a=E(t,4.27,7.95);
   double cut=-174.+2268.*a;
   if(a<1)take("model",n);
   if(a>0){
    Save s;
    cairo_move_to(c,-210,0);cairo_line_to(c,cut+126,0);cairo_line_to(c,cut-126,1080);cairo_line_to(c,-210,1080);cairo_close_path(c);cairo_clip(c);
    take("blender",n);
   }
   double al=1-S(t,8.08,8.76);
   scrim(1080,245,.77*al);
   floatTitle("Blender",51,985,60,al);
   floatTitle("3D scene",341,984,48,F(t,1,2,4.37,4.98),0,serif,lemon);
   floatTitle("EEVEE renderer",1846,989,54,S(t,5.85,6.32)*al,1,strong,lemon);
   if(a>0&&a<1)line(cut+126,-1,cut-126,1081,lemon,9);
   return;
 }

 // Actual displayed channels of the same moving PyTorch print. Adding them back
 // reconstructs that decoded picture exactly, without tinting a greyscale image.
 auto& src=movie("torch",ride(t,8.78,32));
 const double u=t-8.78,split=E(u,.05,.89)*(1.-E(u,2.77,3.71));
 if(split<.0001){src.put(0,0,W,H);return;}
 static array<Pix,3> channel;
 for(auto& p:channel){
   if(!p.p)p.init(src.w,src.h);
   cairo_surface_flush(p.p);
 }
 for(size_t j=0;j<src.buf.size();j++){
   U a=src.buf[j];
   channel[0].buf[j]=a&0xFF0000;channel[1].buf[j]=a&0x00FF00;channel[2].buf[j]=a&0x0000FF;
 }
 bg(0);
 {
  Save add;cairo_set_operator(c,CAIRO_OPERATOR_ADD);
  for(int i=0;i<3;++i){
   Box q=tween(canvas,widescreen(50.+610*i,328,600),split);
   channel[i].changed();channel[i].put(q.x,q.y,q.w,q.h);
  }
 }
 double a=F(u,.60,.97,2.76,3.06);
 if(a>.0001){
   word("PyTorch",74,202,92,por,a);
   word("Three values for every pixel",1846,200,64,por,a,1,serif);
   const U colours[]={0xFF745E,0xAFF477,0x80C9FF};
   const Str name[]={"Red","Green","Blue"};
   for(int i=0;i<3;i++){
     double x=350.+610.*i;
     word(name[i],x,815,74,colours[i],a,.5);
   }
 }

}
// A sampled overview of three moving images. The uncompressed production grid is 3840 by 2160.
void imageBlocks(Player& img,Box b,int nx,int ny,double opacity){
 double w=b.w/nx,h=b.h/ny;
 Save s;b.open();cairo_set_antialias(c,CAIRO_ANTIALIAS_NONE);
 for(int j=0;j<ny;j++)for(int i=0;i<nx;i++){
   U v=img.at((i*2+1)*img.w/(nx*2),(j*2+1)*img.h/(ny*2));
   rect(b.x+i*w,b.y+j*h,w+.3,h+.3,v,opacity);
 }
}
void mergePaths(double t){
 // Three independently moving images, sharing one spatial and temporal format.
 bg(por);
 Str k[]={"sql","blender","torch"};
 Str event[]={"SVG text","3D scene","RGB values"};
 Str painter[]={"resvg","EEVEE","PyTorch"};
 double u=t-11.74;
 double px=F(u,1.48,2.04,3.78,4.94);
 double show=S(u,.23,.78),head=S(u,.81,1.36);
 const int n=clamp(ir(u*24),0,143);
 for(int i:{0,1,2}){
  Box q=widescreen(52.+609*i,177,593);
  double a=S(u,.08*i,.46+.08*i);
  auto &img=movie(k[i],n);
  img.put(q.x,q.y,q.w,q.h,1);
  if(px>0)imageBlocks(img,q,64,36,px);
  word(title(k[i]),q.cx(),121,66,ink,a,.5);
  double y=588;
  if(i==2){
   word("Direct calculation",q.cx(),y,44,ink,show,.5,med);
  }else{
   double m=q.cx()+6;
   word(event[i],m-49,y,44,ink,show,1,med);
   arrow({m-29,y-16},{m+22,y-16},orange,4,show,14);
   word(painter[i],m+44,y,45,deep,show);
  }
  double down=S(u,.79,1.28);
  if(down>0)arrow({q.cx(),633},{q.cx(),633+88*down},ink,4,down,17);
 }
 if(head>0){
   rect(50,751,1820,244,ink,head);
   word("Finished frames",96,850,72,por,head);
   word("3,840 × 2,160 pixels",99,942,54,por,head,0,med);
   double x=918;
   U colours[]={0xFF694E,0xB6E967,0x7EC8FF};
   for(int i=0;i<3;i++){
    double pos=x+316*i;
    double a=S(u,2.47+.38*i,2.96+.38*i);
    if(a>0){
     rect(pos,811,9,124,colours[i],a);
     word(vector<Str>{"Red","Green","Blue"}[i],pos+36,898,70,colours[i],a);
    }
   }
 }
}
