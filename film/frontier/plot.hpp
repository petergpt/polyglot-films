#pragma once
#include "camera.hpp"
// Labels are set in the plate's coordinates. Dots and the frontier use the full measured values.
namespace FP{
constexpr U base=0xFAF8F2,pen=0x152827,red=0xCB4220,terra=0xAA3115,slate=0x3D5C5A,sub=0x566562,soft=0xDDE0D8,rule=0xBDC6BB;
Str shortName(const Str& k){return k=="arm64"?"Assembly":k=="metal"?"Metal":k=="opencl"?"OpenCL":titleMap.at(k);}
struct Wording{double x,y,al=0;int how=0;};
const map<Str,Wording> loc={
 {"javascript",{190,740}},{"ruby",{191,657,1}},{"metal",{266,818,1}},
 {"typescript",{283,593,1}},{"fortran",{302,676,1,1}},
 {"cpp",{307,542,.5,1}},{"lua",{343,701,1,1}},{"opencl",{340,846,.5,1}},
 {"go",{366,670,.5,1}},{"r",{363,625,0,1}},{"glsl",{383,542,.5,1}},
 {"python",{402,717}},{"arm64",{413,772}},{"java",{407,602,0,1}},
 {"perl",{449,697,0,1}},{"c",{447,649,0,1}},{"objc",{458,513,.5,1}},
 {"kotlin",{515,645}},{"swift",{554,679}},{"postscript",{749,731}},
 {"three",{732,390,.5}},{"blender",{816,542,1}},{"torch",{851,355,.5}},
 {"sql",{932,575}},{"rust",{953,373}}};
struct Studio {Str key;double cost=0,score=0;V p;int best=-1;};
double gx(double cost){return 99+(cost-1.55)*925/3.23;}
double gy(double qual){return 883-(qual-74)*604/15;}
struct Dataset{
 map<Str,Studio> all;vector<Str> front;double medianX=0,medianY=0;
 Dataset(){
  vector<Str> keys;vector<double> marks;
  for(auto& [name,v]:fullSet){
   keys.push_back(name);marks.push_back(v.quality);
   all[name]={name,v.usd/6.,v.quality,{gx(v.usd/6.),gy(v.quality)},-1};
  }
  require(keys.size()==25&&loc.size()==25,"25 versions");
  sort(keys.begin(),keys.end(),[&](auto&a,auto&b){return all.at(a).cost<all.at(b).cost;});
  sort(marks.begin(),marks.end());medianX=all.at(keys[12]).p.x;medianY=gy(marks[12]);
  for(auto& k:keys){
   auto &u=all.at(k);bool able=true;
   for(auto& [id,w]:all)if(w.cost<=u.cost&&w.score>=u.score&&(w.cost<u.cost||w.score>u.score))able=false;
   if(able){u.best=int(front.size());front.push_back(k);}
   require(loc.count(k),"missing position");
  }
  require(front==vector<Str>({"javascript","ruby","typescript","cpp","glsl","objc","three","torch","rust"}),"Recheck frontier label placement");
 }
};
const Dataset& ds(){static Dataset v;return v;}
V at(int i){return ds().all.at(ds().front.at(i)).p;}
void dashed(V p,V q,double width){
 Save state;double dashes[]={7.,7.};cairo_set_dash(c,dashes,2,0);
 line(p.x,p.y,q.x,q.y,0x899B91,width,.85);
}
void titleFont(){
 static bool loaded=false;if(loaded)return;loaded=true;
 auto face=CTFontCreateWithName(CFSTR("Georgia"),32,nullptr);auto f=CTFontCopyGraphicsFont(face,nullptr);
 cairo_font_face_destroy(faces[heavy]);faces[heavy]=cairo_quartz_font_face_create_for_cgfont(f);
 CGFontRelease(f);CFRelease(face);
}
void grid(bool legend=true){
 for(int i=76;i<=88;i+=2){
  double y=gy(i);line(99,y,1024,y,soft,1);
  word(num(i),82,y+8,23,sub,1,1,med);
 }
 for(int i=4;i<=9;i++){
  double x=gx(i*.5);
  line(x,279,x,883,soft,1);word(money(i*.5),x,922,22,sub,1,.5,med);
 }
 line(99,279,99,883,rule,1.5);line(99,883,1024,883,rule,1.5);
 const Str scoreLabel="Mean blind score";
 word(scoreLabel,60,246,30,pen);
 word("/ 100",72+tw(scoreLabel,30,strong),246,25,sub,1,0,med);
 if(legend){
  line(476,236,531,236,red,3.7);disc(503,236,9,base);disc(503,236,6.5,red);
  word("Best score at each budget",549,246,29,terra);
 }
 word("Mean AI cost per generation",(99+1024)*.5,984,30,pen,1,.5);
}
void journey(double stage,double t,double textIn=1,double allIn=1,bool highlight=true){
 const auto& z=ds();
 const int i=clamp(int(floor(stage)),0,8);
 double frac=stage-i;
 V here=mix(at(i),at(min(i+1,8)),frac);
 {
  Save hold;cairo_set_line_join(c,CAIRO_LINE_JOIN_ROUND);cairo_set_line_cap(c,CAIRO_LINE_CAP_ROUND);
  vector<V> pts,done;
  for(int j=0;j<9;j++){pts.push_back(at(j));if(j<=i)done.push_back(at(j));}
  done.push_back(here);
  path(pts,red,3.,.215*allIn);
  path(done,red,4.1,allIn);
 }
 for(auto& [k,p]:z.all){
   auto a=loc.at(k);bool fore=p.best>=0;
   double alpha=S(textIn,p.cost*.105,.48+p.cost*.105);
   double reached=fore?S(stage+.001,p.best-.17,p.best):0;
   double size=fore?26:23;
   double width=tw(shortName(k),size,fore?strong:med);
   if(a.how&&alpha>0){
    V end{clamp(p.p.x,a.x-a.al*width-4,a.x+(1-a.al)*width+4),clamp(p.p.y,a.y-size*.95,a.y+5)};
    line(p.p.x,p.p.y,end.x,end.y,fore?terra:sub,1.42,alpha*.76);
   }
   auto colour=fore?change(0x985A41,terra,reached):pen;
   if(alpha>0){
    Save text;cairo_set_line_join(c,CAIRO_LINE_JOIN_ROUND);
    font(fore?strong:med,size);cairo_move_to(c,a.x-width*a.al,a.y);cairo_text_path(c,shortName(k).c_str());
    color(base,alpha*.86);cairo_set_line_width(c,4);cairo_stroke_preserve(c);color(colour,alpha);cairo_fill(c);
   }
 }
 for(int g:{0,1}){
  for(auto& [k,p]:z.all){
   bool fore=p.best>=0;if(fore!=(g==1))continue;
   double alpha=S(textIn,p.cost*.069,.27+p.cost*.069);
   double r=fore?7.2:(k=="c"||k=="perl"?4.4:5.85);
   U colour=fore?change(0xD08568,red,S(stage+.001,p.best-.18,p.best)):slate;
   disc(p.p.x,p.p.y,r+1.95,base,alpha);
   disc(p.p.x,p.p.y,r,colour,alpha);
  }
 }
 if(highlight){
  double phase=sin(2*PI*t/2.5);
  disc(here.x,here.y,14.7,base,.95);
  ring(here.x,here.y,14+.75*phase,pen,3.2);
  disc(here.x,here.y,8.5,red);
 }
}
}
