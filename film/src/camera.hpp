#pragma once
#include "draw.hpp"
#include "facts.h"
#include <sstream>
#include <list>
#include <tuple>
#include <filesystem>
using namespace std;
constexpr U por=0xFFF8E8, toast=0xEDDECA, dark=0x20160F, coal=0x1C1411, ash=0x75635A,saffron=0xFFCA35,orange=0xEB3E0C,vermilion=0xD53006, deep=0xA92403, lilac=0xEDE0FB, lemon=0xFFE233,punch=0xF95522,pistachio=0xC3E866;
int showFrame=0;double device=1;int preset=0;
const Fact& fact(Str s){return dataMap.at(s);}
Str money(double x){char s[52];snprintf(s,sizeof(s),"$%.2f",x);return s;}
Str duration(double x){return num(ir(x)/60)+"m "+two(ir(x)%60)+"s";}
Str fmtdecimal(double x){char s[52];snprintf(s,sizeof(s),"%.2f",x);return s;}
struct Box{
 double x=0,y=0,w=1920,h=1080;
 double cx()const{return x+w*.5;}double cy()const{return y+h*.5;}
 double right()const{return x+w;}double bottom()const{return y+h;}
 Box move(double u,double v)const{return{x+u,y+v,w,h};}
 Box size(double f)const{return{cx()-w*.5*f,cy()-h*.5*f,w*f,h*f};}
 void open()const{clip(x,y,w,h);}
 void fill(U col,double a=1)const{rect(x,y,w,h,col,a);}
 void edge(U col,double wt=2,double a=1)const{frame(x,y,w,h,col,wt,a);}
 bool inside()const{return right()>0&&x<1920&&bottom()>0&&y<1080&&w>0&&h>0;}
};
const Box canvas{};
Box widescreen(double x,double y,double w){return{x,y,w,w*.5625};}
Box centerbox(double x,double y,double w){return widescreen(x-w*.5,y-w*.28125,w);}
Box tween(Box a,Box b,double f){return{blend(a.x,b.x,f),blend(a.y,b.y,f),blend(a.w,b.w,f),blend(a.h,b.h,f)};}
map<Str,unique_ptr<Player>> opened;
list<Str> recency;
const vector<Str> tools={"three","blender","rust","torch","sql"};
Str movieName(const Str& k){
 static const vector<Str> plates={"wall","extra","hero","swap","tri","pedal","lens","model","arc","parts"};
 if(find(plates.begin(),plates.end(),k)!=plates.end())return "inputs/"+k+".mp4";
 auto id=k.find('-')==Str::npos?k+"-06":k;
 // A full-resolution master takes precedence over an optional downloaded screening copy.
 Str path="../masters/study/"+id+".mp4";
 const char* proxy=getenv("SCREENING_COPIES");
 if(!filesystem::exists(path)&&proxy&&Str(proxy)=="1")return "../media/study/"+id+".mp4";
 return path;
}
Player& movie(const Str& k,int n){
 if(!opened.count(k)){
  while(opened.size()>=5){opened.erase(recency.back());recency.pop_back();}
  auto path=movieName(k);
  if(!filesystem::exists(path))throw runtime_error("Missing "+path);
  opened[k]=make_unique<Player>(path,k=="hero"?60:24);
 }
 recency.remove(k);recency.push_front(k);
 return opened.at(k)->get(n);
}
void paste(Pix& p,Box src,Box dst,double a=1){
 if(a<=0||!dst.inside())return;
 Save it;cairo_set_antialias(c,CAIRO_ANTIALIAS_NONE);dst.open();
 double sx=dst.w/src.w,sy=dst.h/src.h;
 p.put(dst.x-src.x*sx,dst.y-src.y*sy,p.w*sx,p.h*sy,a);
}
void take(Str key,int n,Box q=canvas,double alpha=1){
 if(!q.inside()||alpha<=0)return;
 movie(key,n).put(q.x,q.y,q.w,q.h,alpha);
}
void crop(Str key,int n,Box q,double mul,double px=.5,double py=.5,double alpha=1){
 if(!q.inside()||alpha<=0)return;
 auto& m=movie(key,n);
 double f=min(m.w/q.w,m.h/q.h)/mul;
 double w=q.w*f,h=q.h*f;
 paste(m,{clamp(px*m.w-w*.5,0.,max(0.,m.w-w)),clamp(py*m.h-h*.5,0.,max(0.,m.h-h)),w,h},q,alpha);
}
Box slot(int i){return{768.*(i%5),432.*(i/5),768,432};}
void wallcrop(Str code,int n,Box dst,double a=1){
 if(!dst.inside()||a<=.0001)return;
 auto index=find(wallOrder.begin(),wallOrder.end(),code)-wallOrder.begin();
 if(index<20)paste(movie("wall",n),slot(index),dst,a);
 else {
   int x=int(find(tools.begin(),tools.end(),code)-tools.begin());
   require(x<5,code);
   paste(movie("extra",n),slot(x),dst,a);
 }
}
int tick(double t,double start=0){return ir((t-start)*24);}
int ride(double t,double from=0,int start=0){return clamp(tick(t,from)+start,0,143);}
void label(Str s,double x,double y,double size,U col=ink,double align=0,double a=1){
 if(a<=.001)return;
 spaced(s,x,y,size,col,a,align,size*.067);
}
void stamp(Str s,double x,double y,double sz=32,U fg=ink,U ground=gold,double a=1,double align=0){
 if(a<=0)return;double w=tw(s,sz,strong)+sz*1.14;
 x-=w*align;rect(x,y,w,sz*1.54,ground,a);
 txt(s,x+w*.5,y+sz*1.12,sz,fg,strong,.5,a);
}
void kicker(Str s,double x,double y,double sz,U col=ink,double a=1){
 txt(s,x,y,sz,col,strong,0,a);
}
void word(Str s,double x,double y,double sz,U col=ink,double a=1,double align=0,int face=strong){
 txt(s,x,y,sz,col,face,align,a);
}
void subtle(Str s,double x,double y,double size=32,U col=ash,double a=1,double align=0){
 word(s,x,y,size,col,a,align,med);
}
void blade(Box b,U fill,double a=1){
 Save it;cairo_translate(c,b.x,b.y);
 path({{0,0},{b.w+b.h*.09,0},{b.w,b.h},{-b.h*.09,b.h}},fill,1,a,true);
}
void scrim(double y=1080,double high=340,double opacity=.68,U col=ink){
 grad(0,y,0,y-high,col,opacity,col,0);
}
void floatTitle(Str s,double x,double y,double sz,double a=1,double at=0,int i=strong,U col=por){
 word(s,x,y+3,sz,black,.36*a,at,i);word(s,x,y,sz,col,a,at,i);
}
void rivets(double left,double top,double w,double h,U col,int count=28){
 double dx=w/count;
 for(int i=0;i<count;i++)rect(left+i*dx+.24*dx,top,dx*.5,h,col);
}
void dotgrid(double x,double y,int cols,int rows,double dx,double dy,double r,U col,double opacity=1){
 for(int i=0;i<cols;i++)for(int j=0;j<rows;j++)disc(x+i*dx,y+j*dy,r,col,opacity);
}
Str ratio(double x){char s[32];snprintf(s,sizeof(s),"%.2f",x);return s;}
void plusSign(double x,double y,double r,U col,double wt=3,double a=1){line(x-r,y,x+r,y,col,wt,a);line(x,y-r,x,y+r,col,wt,a);}
void serial(int val,int of,double x,double y,double a=1,U col=ink,int size=31){
 Str aa=to_string(val),bb=to_string(of);aa=string(bb.size()-aa.size(),'0')+aa;
 word(aa+" / "+bb,x,y,size,col,a,0,mono);
}
void plates(double t,Str s,int n,Box q,double open,bool count=false){
 if(open<=0)return;
 Save it;clip(q.x,q.y,q.w*open,q.h);
 take(s,n,q);if(count)serial(n+1,144,q.x+20,q.y+60);
}
struct Row{int indent,length,flag;};
map<Str,vector<Row>> fullMap;
vector<Row>& source(const Str&s){
 if(!fullMap.count(s)){
  ifstream input("build/"+s+".map");require(input.good(),s+" source map missing");auto& m=fullMap[s];
  Row el;while(input>>el.indent>>el.length>>el.flag)m.push_back(el);
  require(m.size()==size_t(s=="listing"?68137:fact(s).lines),"expected rows for "+s);
 }
 return fullMap.at(s);
}
// Physical rows are kept in file order. No fake code and no per-language constants for line counts.
void sheet(Str name,Box q,int columns,U col,U other,double amount=1,double alpha=1){
 if(alpha<.0001||amount<=0||!q.inside())return;
 auto &rs=source(name);
 int rows=(int(rs.size())+columns-1)/columns,show=ir(rs.size()*sat(amount));
 double w=q.w/columns,h=q.h/rows;
 Save it;q.open();
 for(int fill:{0,1}){
  int acc=0;
  for(int n=0;n<show;n++){
   auto&r=rs[n];
   if((r.flag!=0)!=fill||r.length==r.indent)continue;
   int u=n/rows,v=n%rows;
   double x=q.x+u*w,y=q.y+v*h;
   if(x>W||x+w<0||y>H||y+h<0)continue;
   double l=w*.76*min(.8,r.indent/72.),rgt=w*.82*min(1.,r.length/72.);
   cairo_rectangle(c,x+l,y,max(.45,rgt-l),h*.73);
   if(++acc%600==0){color(fill?other:col,alpha);cairo_fill(c);}
  }
  if(acc%600!=0){color(fill?other:col,alpha);cairo_fill(c);}
 }
}
