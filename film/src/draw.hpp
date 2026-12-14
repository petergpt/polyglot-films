#pragma once
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>
#include <array>
#include <map>
#include <memory>
#include <fstream>
#include <stdexcept>
#include <iostream>
#include <utility>
#include <bitset>
#include <numeric>
#include <CoreGraphics/CoreGraphics.h>
#include <CoreText/CoreText.h>
#include <cairo.h>
#include <cairo-quartz.h>
extern "C" {
#include <libavformat/avformat.h>
#include <libswscale/swscale.h>
#include <libavcodec/avcodec.h>
}
#include "timeline.h"
using namespace std;
using U=uint32_t;
using Str=std::string;
using Buf=std::vector<U>;
constexpr double PI=M_PI;
constexpr int W=1920,H=1080;
constexpr U paper=0xFFF4DE,ink=0x241911,black=0x0B070C,gold=0xFFE23F,
    mint=0xC4FC87,coral=0xF6461C,muted=0xDAD3C4,ivory=0xFFFEF5,red=0xC8320B,grape=0x392521;
constexpr int body=0,med=1,strong=2,mono=3,heavy=4,serif=5;
double sat(double t){return clamp(t,0.,1.);}
double blend(double a,double b,double m){return a+(b-a)*m;}
double lin(double t,double a,double b){return sat((t-a)/(b-a));}
double ease(double t){t=sat(t);return t*t*t*(t*(6*t-15)+10);}
double E(double t,double a,double b){return ease((t-a)/(b-a));}
double S(double t,double a,double b){double z=lin(t,a,b);return z*z*(3.-2*z);}
double F(double t,double a,double b,double c,double d){return S(t,a,b)*S(t,d,c);}
double easeOut(double t){return 1.-pow(1.-sat(t),3);}
double bump(double t,double a,double b){double q=lin(t,a,b);return sin(PI*q)*sin(PI*q);}
double hash01(unsigned k){k=(k^61)^(k>>16);k+=k<<3;k^=k>>4;k*=0x27d4eb2d;k^=k>>15;return (k&0xFFFFFF)/16777216.;}
int ir(double v){return int(round(v));}
Str num(int n){return to_string(n);}
Str two(int n){return (n<10?"0":"")+num(n);}
Str comma(int n){Str s=num(n);for(int i=int(s.size())-3;i>0;i-=3)s.insert(i,",");return s;}
void require(bool ok,Str what){if(!ok)throw runtime_error(what);}
struct V{
 double x=0,y=0;
 V operator+(V b)const{return{x+b.x,y+b.y};}
 V operator-(V b)const{return{x-b.x,y-b.y};}
 V operator*(double v)const{return{x*v,y*v};}
 double length()const{return hypot(x,y);}
};
V mix(V a,V b,double k){return a+(b-a)*k;}
U change(U a,U b,double m){m=sat(m);U r=0;for(int i:{0,8,16})r|=U(ir(blend((a>>i)&255,(b>>i)&255,m)))<<i;return r;}
cairo_t *c;
array<cairo_font_face_t*,6> faces;
void type(){
 const char* names[]={"HelveticaNeue","HelveticaNeue-Medium","HelveticaNeue-Bold","Menlo-Regular","AvenirNextCondensed-Heavy","Georgia-Italic"};
 for(int j=0;j<6;j++){
  auto s=CFStringCreateWithCString(nullptr,names[j],kCFStringEncodingUTF8);
  auto face=CTFontCreateWithName(s,32,nullptr);
  auto f=CTFontCopyGraphicsFont(face,nullptr);
  faces[j]=cairo_quartz_font_face_create_for_cgfont(f);
  require(cairo_font_face_status(faces[j])==CAIRO_STATUS_SUCCESS,names[j]);
  CGFontRelease(f); CFRelease(face); CFRelease(s);
 }
}
struct Save{ Save(){cairo_save(c);} ~Save(){cairo_restore(c);} };
void color(U a,double o=1){cairo_set_source_rgba(c,((a>>16)&255)/255.,((a>>8)&255)/255.,(a&255)/255.,sat(o));}
void stop(cairo_pattern_t*g,double x,U a,double o){cairo_pattern_add_color_stop_rgba(g,x,((a>>16)&255)/255.,((a>>8)&255)/255.,(a&255)/255.,sat(o));}
void rect(double x,double y,double w,double h,U a,double o=1){if(o<=0||w==0||h==0)return; color(a,o);cairo_rectangle(c,x,y,w,h);cairo_fill(c);}
void bg(U a,double o=1){rect(0,0,W,H,a,o);}
void grad(double x1,double y1,double x2,double y2,U a,double o1,U b,double o2){
 auto g=cairo_pattern_create_linear(x1,y1,x2,y2);stop(g,0,a,o1);stop(g,1,b,o2);cairo_set_source(c,g);cairo_paint(c);cairo_pattern_destroy(g);
}
void glow(double x,double y,double r,U a,double o){
 if(o<=0||r<=0)return;
 auto g=cairo_pattern_create_radial(x,y,0,x,y,r);stop(g,0,a,o);stop(g,.49,a,o*.38);stop(g,1,a,0);cairo_set_source(c,g);cairo_rectangle(c,x-r,y-r,2*r,2*r);cairo_fill(c);cairo_pattern_destroy(g);
}
void clip(double x,double y,double w,double h){cairo_rectangle(c,x,y,w,h);cairo_clip(c);}
void line(double x,double y,double u,double v,U a,double d=2,double o=1){
 if(o<=0||d<=0)return; color(a,o);cairo_set_line_width(c,d);cairo_move_to(c,x,y);cairo_line_to(c,u,v);cairo_stroke(c);
}
void frame(double x,double y,double w,double h,U a,double d=2,double o=1){
 if(o<=0||d<=0)return; color(a,o);cairo_set_line_width(c,d);cairo_rectangle(c,x,y,w,h);cairo_stroke(c);
}
void disc(double x,double y,double r,U a,double o=1){
 if(o<=0||r<=0)return;color(a,o);cairo_new_sub_path(c);cairo_arc(c,x,y,r,0,2*PI);cairo_fill(c);
}
void ring(double x,double y,double r,U a,double w=2,double o=1,double start=0,double end=2*PI){
 if(o<=0||r<=0||w<=0)return;color(a,o);cairo_set_line_width(c,w);cairo_new_sub_path(c);cairo_arc(c,x,y,r,start,end);cairo_stroke(c);
}
void path(vector<V> pts,U a,double w=2,double o=1,bool fill=false){
 if(o<=0||pts.empty())return;color(a,o);cairo_set_line_width(c,w);cairo_move_to(c,pts[0].x,pts[0].y);
 for(size_t i=1;i<pts.size();i++)cairo_line_to(c,pts[i].x,pts[i].y);
 if(fill)cairo_fill(c);else cairo_stroke(c);
}
void arrow(V u,V v,U a,double w=3,double o=1,double size=17){
 auto d=v-u;double n=d.length();if(n<3)return;d=d*(1./n);auto s=V{-d.y,d.x};size=min(size,n*.65);
 auto p=v-d*size;line(u.x,u.y,p.x,p.y,a,w,o);path({p+s*(size*.47),v,p-s*(size*.47)},a,1,o,true);
}
void font(int i,double size){cairo_set_font_face(c,faces[i]);cairo_set_font_size(c,size);}
double tw(Str s,double size,int i=body){
 font(i,size);cairo_text_extents_t b;cairo_text_extents(c,s.c_str(),&b);return b.x_advance;
}
void txt(Str s,double x,double y,double size,U a=paper,int i=body,double align=0,double o=1){
 if(o<=0||s.empty())return;
 font(i,size);if(align!=0)x-=align*tw(s,size,i);color(a,o);cairo_move_to(c,x,y);cairo_show_text(c,s.c_str());
}
void spaced(Str s,double x,double y,double size,U a=paper,double o=1,double align=0,double track=3){
 if(o<=0)return;double w=0;
 for(auto ch:s)w+=tw(Str(1,ch),size,med)+track;
 x-=align*(w-track);
 for(auto ch:s){Str v(1,ch);txt(v,x,y,size,a,med,0,o);x+=tw(v,size,med)+track;}
}
void haloText(Str s,double x,double y,double size,U a=paper,int i=body,double align=0,double o=1,double w=6){
 if(o<=0)return;Save it;font(i,size);x-=align*tw(s,size,i);cairo_move_to(c,x,y);cairo_text_path(c,s.c_str());
 color(black,o*.77);cairo_set_line_width(c,w);cairo_set_line_join(c,CAIRO_LINE_JOIN_ROUND);cairo_stroke_preserve(c);color(a,o);cairo_fill(c);
}
void drawSurface(cairo_surface_t *s,double x,double y,double w,double h,double o=1,bool sharp=false){
 if(o<=0||w<.01||h<.01)return;
 Save it;cairo_set_antialias(c,CAIRO_ANTIALIAS_NONE);int sw=cairo_image_surface_get_width(s),sh=cairo_image_surface_get_height(s);
 cairo_translate(c,x,y);cairo_scale(c,w/sw,h/sh);
 clip(0,0,sw,sh);
 cairo_set_source_surface(c,s,0,0);
 auto p=cairo_get_source(c);cairo_pattern_set_filter(p,sharp?CAIRO_FILTER_NEAREST:CAIRO_FILTER_BILINEAR);cairo_pattern_set_extend(p,CAIRO_EXTEND_PAD);
 cairo_paint_with_alpha(c,sat(o));
}
struct Pix{
 int w=0,h=0;Buf buf; cairo_surface_t* p=nullptr;
 Pix()=default;
 Pix(int width,int height){init(width,height);}
 void init(int width,int height){
  if(p)cairo_surface_destroy(p);
  w=width;h=height;buf.resize(size_t(w)*h);p=cairo_image_surface_create_for_data((uint8_t*)buf.data(),CAIRO_FORMAT_RGB24,w,h,4*w);
  require(cairo_surface_status(p)==CAIRO_STATUS_SUCCESS,"surface missing");
 }
 void changed(){cairo_surface_mark_dirty(p);}
 U at(int x,int y)const{return buf[clamp(y,0,h-1)*w+clamp(x,0,w-1)]&0xFFFFFF;}
 void put(double x,double y,double a,double b,double alpha=1,bool crisp=false){drawSurface(p,x,y,a,b,alpha,crisp);}
 ~Pix(){if(p)cairo_surface_destroy(p);}
 Pix(const Pix&)=delete;
 Pix& operator=(const Pix&)=delete;
};
// Local MP4 only. Retain one decompressed image per source and seek on cut.
struct Player:Pix{
 AVFormatContext *av=nullptr;AVCodecContext *dec=nullptr;
 AVPacket *pkt=nullptr;AVFrame *f=nullptr;SwsContext *sws=nullptr;
 Str name;int stream=-1,frameNo=-1,nb=0;AVRational base={1,24};
 int rate=24;
 Player(Str file,int r=24):name(file),rate(r){
   require(avformat_open_input(&av,name.c_str(),nullptr,nullptr)>=0,"file "+name);
   require(avformat_find_stream_info(av,nullptr)>=0,"streams "+file);
   const AVCodec *codec=nullptr;stream=av_find_best_stream(av,AVMEDIA_TYPE_VIDEO,-1,-1,&codec,0);
   require(stream>=0&&codec,"video "+file);
   auto st=av->streams[stream];base=st->time_base; nb=st->nb_frames;
   dec=avcodec_alloc_context3(codec);avcodec_parameters_to_context(dec,st->codecpar);
   dec->thread_count=1;require(avcodec_open2(dec,codec,nullptr)>=0,"decoder");
   pkt=av_packet_alloc();f=av_frame_alloc();init(dec->width,dec->height);
   require(nb>0&&st->avg_frame_rate.num==rate*st->avg_frame_rate.den,"frame rate");
 }
 Player& get(int i){
   require(i>=0&&i<nb,name+" requested "+num(i));if(i==frameNo)return *this;
   if(i<frameNo||i>frameNo+16){
    require(av_seek_frame(av,stream,av_rescale_q(i,{1,rate},base),AVSEEK_FLAG_BACKWARD)>=0,"seek "+name);
    avcodec_flush_buffers(dec);
   }
   for(;;){
    int ret=avcodec_receive_frame(dec,f);
    if(ret==AVERROR(EAGAIN)){
     do{av_packet_unref(pkt);ret=av_read_frame(av,pkt);}while(ret>=0&&pkt->stream_index!=stream);
     int sent=avcodec_send_packet(dec,ret<0?nullptr:pkt);av_packet_unref(pkt);
     require(sent>=0,"feed "+name);continue;
    }
    require(ret==0,"empty "+name+" "+num(i));
    int64_t m=av_rescale_q(f->best_effort_timestamp,base,{1,rate});
    require(m<=i,name+" missed target "+num(i)+" "+num(m));
    if(m<i)continue;
    if(!sws){
     sws=sws_getContext(w,h,(AVPixelFormat)f->format,w,h,AV_PIX_FMT_BGRA,SWS_BILINEAR|SWS_FULL_CHR_H_INT,nullptr,nullptr,nullptr);
     const int* yuv=sws_getCoefficients(SWS_CS_ITU709);sws_setColorspaceDetails(sws,yuv,0,yuv,1,0,1<<16,1<<16);
    }
    uint8_t *dst[4]={(uint8_t*)buf.data(),nullptr,nullptr,nullptr};int line[4]={4*w,0,0,0};
    require(sws_scale(sws,f->data,f->linesize,0,h,dst,line)==h,"convert");changed();frameNo=i;return *this;
   }
 }
 ~Player(){if(sws)sws_freeContext(sws);av_packet_free(&pkt);av_frame_free(&f);avcodec_free_context(&dec);avformat_close_input(&av);}
};
