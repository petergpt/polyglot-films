#include "plot.hpp"
namespace FP {
constexpr int fps=48,span=120,nFrames=9*span;
void imageAt(int index,int frame,Box q){
 const int n=clamp(45+(frame+span*9-index*span)/2-span*9/2,0,143);
 auto key=ds().front.at(index);
 // Each 24 Hz master is read on its native frame clock for 2.5 seconds.
 take(key,n,q);
}
void titles(int index,double part){
 const auto& item=ds().all.at(ds().front.at(index));
 const double al=S(1-abs(part),.48,.96);
 if(al<.002)return;
 double m=part*53;
 word(shortName(item.key),1084,245+m,78,pen,al,0,heavy);
 word(two(index+1)+" / 09",1857,127+m*.45,24,sub,al,1,mono);
}
void reading(int index,double elapsed){
 const auto& item=ds().all.at(ds().front.at(index));
 const double pulse=1-S(elapsed,0.,.28);
 auto show=[&](double x,Str value,Str inc){
  double y=904+pulse*5;
  word(value,x,y,78,pen);
  if(index&&index!=4&&index!=6){
    double a=S(elapsed,.05,.3);
    word(inc,x+tw(value,78,strong)+17,y-5+(1-a)*9,35,terra,a,0,med);
  }
 };
 const auto& old=ds().all.at(ds().front.at(max(0,index-1)));
 // The two gains compare the printed figures. The line uses the unrounded points.
 auto delta=[](double now,double old){return stod(fmtdecimal(now))-stod(fmtdecimal(old));};
 double changeCost=delta(item.cost,old.cost),changeScore=delta(item.score,old.score);
 show(1084,money(item.cost),"+"+money(changeCost));
 show(1500,fmtdecimal(item.score),"+"+fmtdecimal(changeScore));
 if(index==4||index==6){
  double a=F(elapsed,.03,.31,2.16,2.43);
  Str amount=changeCost<1.?num(ir(changeCost*100))+"¢":money(changeCost);
  Str gain=fmtdecimal(changeScore)+" points";
  auto from=at(index-1),to=at(index);
  V here=mix(from,to,.5);
  V elbow=index==4?V{345,410}:V{482,414};
  double ux=elbow.x,uy=elbow.y-13;
  const Str note=amount+" more for "+gain;
  double right=min(631.,151+tw(note,37,strong));
  double sx=150.,sy=379+11*(1-a);
  rect(sx-8,sy-44,right-sx+18,61,base,.95*a);
  word(note,sx,sy,37,terra,a);
  line(ux,uy,here.x,here.y-39,terra,1.8,a);
  line(here.x,here.y-39,here.x,here.y-9,terra,1.8,a);
  disc(here.x,here.y-8,3.2,terra,a);
 }
 
}
void frameAt(int frame){
 const double t=frame/double(fps);
 bg(base);
 require(frame>=0&&frame<nFrames,"sample outside the edit");
 const int boundary=clamp(ir(frame/double(span)),1,8);
 const double phase=(frame-boundary*span)/double(fps);
 const double m=E(phase,-.335,.335);
 const double pendulum=boundary-1+m;
 const Box q=widescreen(1085,279,774);
 word("Cost per film vs. blind quality",60,143,67,pen,1,0,heavy);
 grid();
 journey(pendulum,t);
 label("PELICAN EXPRESS",1087,126,22,sub);
 word("Mean AI cost per generation",1086,804,26,sub,1,0,med);
 word("Score across six films",1502,804,26,sub,1,0,med);
 reading(frame/span,(frame%span)/double(fps));
 double z=E(phase,-.235,.235);
 titles(boundary-1,-z);
 titles(boundary,1-z);
 if(z<1)imageAt(boundary-1,frame,q);
 if(z>0){
  Save art;
  q.open();
  const double x=blend(q.x-71.,q.right()+71.,z);
  cairo_move_to(c,q.x,q.y);cairo_line_to(c,x+54,q.y);cairo_line_to(c,x-54,q.bottom());cairo_line_to(c,q.x,q.bottom());cairo_close_path(c);cairo_clip(c);
  imageAt(boundary,frame,q);if(z<1)line(x+54,q.y,x-54,q.bottom(),base,8);
 }
 // Nine aligned sections act as a single time ruler for the films.
 for(int j=0;j<9;j++){
  const double gap=6.,width=(q.w-8*gap)/9;
  double x=q.x+j*(gap+width);
  rect(x,q.bottom()+15,width,5,0xDCDDD2);
  rect(x,q.bottom()+15,width*sat((frame+1-j*span)/double(span)),5,red);
 }

}
}
int main(int argc,char**argv){
 if(argc<4)return 1;
 type();FP::titleFont();
 int w=atoi(argv[1]),h=w*9/16,from=atoi(argv[2]),count=atoi(argv[3]);
 preset=w<=1280?1:0;device=w/1920.;
 Pix im(w,h);
 c=cairo_create(im.p);cairo_set_antialias(c,CAIRO_ANTIALIAS_BEST);cairo_scale(c,device,device);
 auto opts=cairo_font_options_create();cairo_font_options_set_hint_style(opts,CAIRO_HINT_STYLE_NONE);
 cairo_font_options_set_hint_metrics(opts,CAIRO_HINT_METRICS_OFF);cairo_font_options_set_antialias(opts,CAIRO_ANTIALIAS_GRAY);cairo_set_font_options(c,opts);cairo_font_options_destroy(opts);
 try{
  for(int j=0;j<count;j++){
   Save z;int n=from+j*(argc<5?1:atoi(argv[4]));
   FP::frameAt(n);cairo_surface_flush(im.p);
   if(fwrite(im.buf.data(),4,size_t(w)*h,stdout)!=size_t(w)*h)return 4;
  }
 }catch(exception&e){cerr<<e.what()<<"\n";return 3;}
 cairo_destroy(c);
}
