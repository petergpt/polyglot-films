#include "monsoon.hpp"
using namespace rain;
namespace {
void city(Image& im,float time){
 Draw d{im};
 Dice r{912861};
 for(int j=0;j<im.h;++j)for(int i=0;i<im.w;++i){
  V p=im.pt(i,j);
  if(p.y>650)continue;
  float cloud=.64f*noise(.0028f*p.x+.022f*time,.0082f*p.y)+.36f*noise(p.x*.009f+.033f*time,.021f*p.y);
  C c=mix(hex(0x173969),hex(0x96d8e2),sat((p.y+98*cloud)/539));
  im(i,j)=c*(.76f+.25f*cloud);
 }
 auto facade=[&](float x,float w,float y,float h,C wall,float prob){
  d.rect(x,y,w,h,wall);
  d.rect(x-6,y-6,w+12,7,wall*.83f);
  d.rect(x+7,y-12,w-13,7,wall*.98f);
  d.line({x+w*.64f,y-1},{x+w*.64f,y-31},1.4f,wall);
  float dy=max(11.f,w/4.5f);
  for(float b=y+dy*.31f;b<y+h-10;b+=dy){
   for(float a=x+6;a<x+w-11;a+=dy*.62f){
    C tint=r()<prob?mix(warm,bulb,r()*.67f):wall*.56f;
    d.rect(a,b,dy*.33f,dy*.53f,tint);
    d.rect(a,b+dy*.11f,dy*.33f,1.8f,wall*.81f);
    d.rect(a+dy*.15f,b,1.4f,dy*.53f,wall*.73f);
   }
   d.rect(x-2,b+dy*.57f,w+5,dy*.094f,wall*.67f);
   d.rect(x-3,b+dy*.68f,w+5,1.7f,wall*1.3f);
  }
 };
 for(float x=0;x<1900;){
  float w=r(46,111),y=r(317,463);
  facade(x,w,y,570-y,mix(hex(0x346691),hex(0x5282a2),r()),.17f);
  x+=w*.9f;
 }
 for(float x=0;x<790;){
  float w=r(85,173),y=93+.36f*x+r(-73,61);
  facade(x,w,y,585-y,mix(hex(0x162b43),hex(0x355673),r()),.255f);
  x+=w*.91f;
 }
 for(int j=0;j<4;++j){
  float x=r(614,755),h=r(197,304);
  V c={x,540-h};
  d.cubic(c,c+V{20,80},V{x-8,456},V{x-17,556},4.2f,hex(0x173f59));
  for(int k=0;k<17;++k){
   float a=r(0,TAU),w=r(42,92);
   V q=c+axis(a)*w;
   V b=mix(c,q,.42f)-V{0,35},m=mix(c,q,.74f)-V{0,27};
   d.cubic(c,b,m,q,2.7f,hex(0x173b50));
   for(int z=3;z<20;++z){
    float t=z/20.f;
    V p=bez(c,b,m,q,t);
    V tip=p+V{cos(a)*9,18*sin(t*PI)};
    d.line(p,tip,1.65f,hex(0x1b4054));
   }
  }
 }
 // Taut feeders and drooping cables between the stalls.
 for(int i=0;i<11;++i){
  float a=r(-182,180),b=r(-116,165);
  d.cubic({-20,a},{316,a+r(49,147)},{664,b+r(214,348)},{1294,b},r(.97f,3.5f),hex(0x08182c),.73f);
 }
 for(float x:{73.f,310.f,539.f,693.f}){
  float h=134+(x/760)*217;
  d.line({x,h},{x,595},7,hex(0x091929));
  for(int j=0;j<3;++j)d.line({x-23,h+j*12},{x+29,h+j*12},4,hex(0x091929));
  d.cubic({x,h+115},{x+7,h+62},{x+42,h+63},{x+67,h+94},4,hex(0x153049));
  d.oval({x+67,h+95},{10,0},{0,5},bulb);
  d.glow({x+67,h+95},78,warm,.68f);
 }
 d.rect(0,432,1220,138,hex(0x5b89a0),.18f);
 for(int j=0;j<140;++j){
  V p{r(514,1124),r(423,538)};
  d.disk(p,r(1,3.3f),r()<.47f?bulb:hex(0xed6451),.68f);
 }
}
void market(Image& im,float t){
 Draw d{im};Dice r{147721};
 d.fill({{0,443},{712,471},{712,base(712)},{0,base(0)}},hex(0x142339));
 for(int shop=4;shop>=0;--shop){
  float k=1.f/(1+.34f*shop),x=742*(1-k)-35,y=HORIZ-216*k;
  float w=344*k,h=240*k;
  d.gradient({{x,y},{x+w,y+32*k},{x+w,y+h},{x,y+h+63*k}},{x,y},{x,y+h},hex(0x091421),hex(0x4a2a22));
  for(int lamp=0;lamp<5;++lamp){
   float a=x+w*(lamp+.15f)/5;
   V p{a,y+h*.38f};
   d.line(p,p-V{0,55*k},1.7f,night);
   d.oval(p,{5*k,0},{0,8*k},bulb);
   d.glow(p,58*k,warm,.93f);
  }
  for(int bin=0;bin<4;++bin){
   float a=x+bin*w*.23f,b=y+h-24*k;
   d.rect(a,b,76*k,48*k,hex(0x462622));
   d.line({a,b},{a+77*k,b},4*k,hex(0xab6743));
   for(int m=0;m<70;++m){
    V p{a+r(3,72)*k,b-r(0,18)*k};
    float rad=r(2,6)*k;
    C c=bin%2?hex(0xd35a26):hex(0xe3a745);
    d.disk(p,rad,c*r(.36f,1));
    d.disk(p-V{.36f*rad,.28f*rad},rad*.35f,bulb,.41f);
   }
  }
  C a=shop%2?hex(0x116e7e):hex(0xb72c2a),b=shop%2?hex(0x385374):hex(0xe28f52);
  V roof{x-11,y-34*k};
  for(int j=0;j<12;++j){
   float u=j/12.f,v=(j+1)/12.f;
   V p=roof+V{u*w,.19f*u*w},q=roof+V{v*w,.19f*v*w};
   V m=p+V{49*k,82*k},n=q+V{49*k,82*k};
   C c=j%2?b:a;
   d.gradient({p,q,n,m},p,m,c*.48f,c*1.17f);
   d.line(m,p,1.1f,hex(0x89a7b0),.39f);
   Path tab{m,n};curve(tab,n+V{0,19*k},m+V{0,24*k},m);
   d.fill(tab,c*.72f);
   d.line(m,n,2.3f,hex(0xedded0),.47f);
  }
  for(float a:{x+39*k,x+w+42*k}){
   d.line({a,y+44*k},{a,base(a)},6*k,night);
   for(int l=0;l<4;++l){
    float t0=fract(t*2.4f+l*.25f);
    V p={a+7*k+9*t0,y+(66+155*t0)*k};
    d.line(p,p+V{2,12},1.2f,hex(0xd7edf1),.54f);
   }
  }
 }
 // Small umbrella silhouettes behind the curb.
 for(int i=0;i<9;++i){
  float x=r(54,734),s=r(.41f,.95f),y=base(x);
  V p{x+2.1f*sin(2*t+1.93f*i),y-126*s};
  C tone=i%3==0?hex(0x5f2938):hex(0x15202b);
  d.line(p+V{6*s,65*s},{x+8*s,y},9*s,night);
  d.line(p+V{-4*s,63*s},{x-9*s,y},10*s,night);
  Path coat{p+V{-18*s,78*s},p+V{-14*s,32*s}};
  curve(coat,p+V{-13*s,21*s},p+V{11*s,20*s},p+V{13*s,35*s});
  coat.push_back(p+V{16*s,78*s});
  d.gradient(coat,p-V{15*s,0},p+V{11*s,0},tone,night);
  d.line(p+V{-13*s,31*s},p+V{-19*s,51*s},8*s,night);
  d.line(p+V{-19*s,51*s},p+V{4*s,43*s},7*s,night);
  d.disk(p+V{0,17*s},10*s,night);
  d.disk(p+V{6*s,19*s},5*s,hex(0x76493a));
  d.line(p-V{0,8*s},p+V{8*s,54*s},1.9f,hex(0xb9c2b4));
  Path umbrella{p-V{52*s,1}};curve(umbrella,p+V{-51*s,-34*s},p+V{37*s,-47*s},p+V{53*s,0});
  C c=i%3==0?hex(0xb0403f):hex(0x162946);
  d.gradient(umbrella,p,p-V{0,27*s},c*.46f,c);
  d.stroke(umbrella,1.6f,hex(0x97e2e3),.51f);
 }
}
struct Cinema{
 Draw d;
 float t;
 void architecture(){
  // The portico is drawn in perspective. A projecting bow terminates the
  // illuminated marquee and the tower rises behind it.
  C wall=hex(0x87685a),stucco=hex(0xc4a077),shade=hex(0x341c28);
  d.gradient({{1050,233},{1449,-36},{1980,-17},{1980,665},{1052,570}},{1490,381},{1516,19},hex(0x624231),hex(0x243a52));
  for(float x=1072;x<1950;x+=59){
   float y=198-(x-1060)*.6f;
   d.line({x,y},{x,365},10,wall*.64f);
   d.line({x+7,y},{x+7,365},4,stucco*.52f);
   d.line({x+23,y+3},{x+23,337},14,shade);
   d.line({x+19,y},{x+19,330},3,hex(0xfd7954));
  }
  for(int j=0;j<5;++j){
   d.line({1036.f,231.f-j*9},{1435.f,-44.f-j*12},6,j%2?shade:stucco*.71f);
  }
  for(int j=-4;j<=4;++j){
   float u=1477+j*43;
   d.rect(u-21,-15,42,342,abs(j)<2?hex(0x893328):shade);
   d.rect(u-17,-3,7,334,hex(0xb47442));
   d.rect(u-11,-3,2.6f,326,bulb);
   d.rect(u+11,-3,3.3f,326,hex(0xee6247));
  }
  V med{1474,120};
  d.disk(med,81,shade);
  for(float r:{80.f,72.f,63.f}){
   d.oval(med,{r,0},{0,r},black,1,hex(0xf0b65d),3.4f);
  }
  for(int j=0;j<16;++j){
   float a=TAU*j/16;
   V n=axis(a),l=n.perp();
   Path petal{med+n*6};curve(petal,med+n*25+l*14,med+n*44+l*6,med+n*59);
   curve(petal,med+n*44-l*6,med+n*25-l*14,med+n*6);
   d.gradient(petal,med,med+n*63,bulb,hex(0xb24e2d));
  }
  d.disk(med,12,bulb);d.glow(med,98,warm,.36f);
  // Recessed entry doors. Bronze mullions catch the light from the foyer.
  for(float x=1047;x<1960;){
   float u=(x-963)/937,s=.44f+.73f*u,w=131*s,y=base(x);
   float h=216*s;
   d.gradient({{x,y},{x+w,y+w*.083f},{x+w,y-h-12*s},{x,y-h}},{x,y},{x,y-h},hex(0x6c2b22),hex(0xffc761));
   for(int i=0;i<5;++i){
    float u=x+i*w*.2f;
    d.rect(u,y-h-5,6*s,h+11,shade);
   }
   for(int i=1;i<5;++i)d.line({x,y-h*.2f*i},{x+w,y-h*.2f*i-4*s},3.3f*s,shade);
   d.rect(x-7*s,y-h-8*s,25*s,h+11*s,shade);
   d.rect(x-6*s,y-h-8*s,6*s,h+11*s,stucco);
   d.rect(x+8*s,y-h-8*s,3*s,h+11*s,hex(0xfd924b));
   d.glow({x+w*.56f,y-h*.64f},121*s,warm,.37f);
   x+=w;
  }
  for(int j=0;j<3;++j)
   d.line({1012,base(1012.f)-j*5.f},{1980,base(1980.f)-j*14.f},6,j%2?hex(0xb1724e):hex(0x321d29));
 }
 V front(float u,float v)const{
  float x=954+1040*u;
  float y=312-u*151+v*(89+84*u);
  if(u<.19f){
   float k=1-u/.19f;
   x+=87*k*k;
   y+=(-24+56*v)*k*k;
  }
  return {x,y};
 }
 Path band(float a,float b){
  Path p;for(int j=0;j<=68;++j)p.push_back(front(j/68.f,a));
  for(int j=68;j>=0;--j)p.push_back(front(j/68.f,b));
  return p;
 }
 void marquee(){
  C brass=hex(0xdeb572),velvet=hex(0x671f24);
  Path roof{front(0,1),front(1,1),V{1990,417},V{1060,473}};
  d.gradient(roof,{1333,339},{1347,474},hex(0x482b30),hex(0xb77248));
  for(int j=0;j<8;++j){
   float v=j/8.f;
   d.line(mix(front(0,1),V{1060,473},v),mix(front(1,1),V{1990,417},v),3,hex(0x361e24));
   for(int i=0;i<20;++i){
    V p=mix(mix(front(0,1),V{1060,473},v),mix(front(1,1),V{1990,417},v),i/20.f);
    if(j%2){d.disk(p,2.8f,bulb);d.glow(p,17,warm,.44f);}
   }
  }
  d.gradient(band(-.09f,1.05f),{1311,243},{1327,399},velvet*.47f,velvet);
  for(int i=0;i<64;++i){
   float u=i/64.f;
   d.line(front(u,.24f),front(u,.79f),5.3f,hex(0x270f19));
   d.line(front(u+.002f,.24f),front(u+.002f,.79f),1.7f,brass,.69f);
  }
  for(float a:{-.10f,-.05f,.03f,.21f,.275f,.69f,.764f,.82f,1.f,1.05f}){
   d.fill(band(a,a+.027f),a<0||a>1?bulb:brass);
   d.fill(band(a+.027f,a+.045f),hex(0x3a1923));
  }
  for(float a:{.312f,.48f,.658f}){
   Path p;
   for(int i=0;i<=80;++i)p.push_back(front(i/80.f,a));
   d.stroke(p,4.2f,hex(0xf7583d),.91f,false,true);
   d.stroke(p,9.7f,hex(0xee4b2a),.23f,false,true);
  }
  for(int row=0;row<3;++row)for(int j=0;j<79;++j){
   float u=(j+.45f)/79,s=.74f+.41f*u;
   V p=front(u,row==0?.131f:row==1?.883f:.98f);
   float a=sq(.5f+.5f*cos(TAU*((j+row*1.4f)/11-(row?1:-1)*t*1.47f)));
   d.disk(p,5.42f*s,hex(0x48212a));d.disk(p,4.2f*s,bulb*(.22f+1.01f*a));
   d.glow(p,31*s,warm,(.16f+1.04f*a));
  }
  for(int j=0;j<8;++j){
   V p=front((j+.82f)/8,.49f);
   float rad=16+2*j;
   Path star;
   for(int k=0;k<16;++k)star.push_back(p+axis(k*PI/8)*(k%2?.34f*rad:rad));
   d.fill(star,hex(0x5e2024));
   d.stroke(star,1.8f,bulb,.89f,true);d.disk(p,4.4f,bulb);
   d.glow(p,32,warm,.57f);
  }
 }
 void draw(){architecture();marquee();}
};
struct Rickshaw{
 Draw d;Auto a;bool mirror;
 V p(float x,float y,float b)const{return a.project(x,y+a.lift,b,mirror);}
 C jet=hex(0x060a14),rubber=hex(0x080e1a),trim=hex(0x597184),chrome=hex(0xb2c8ce);
 C saffron=hex(0xffb41a),umber=hex(0xa34a0c);
 void wheel(float x,float b,bool front){
  auto P=[&](float w,float y,float z){return a.project(x+w,y,b+z,mirror);};
  float r=front?.232f:.219f;
  for(int k=0;k<10;++k){
   float w=(k-4.5f)*.017f;
   Path arc;
   for(int j=0;j<56;++j){
    float u=TAU*j/56,rad=r*(.953f+.047f*sin(k*PI/9.f));
    arc.push_back(P(w,r+rad*cos(u),rad*sin(u)));
   }
   d.gradient(arc,P(w,.12f,-.17f),P(w,.32f,-.12f),jet,k%3?hex(0x1f2834):hex(0x34404c));
   d.stroke(arc,.95f,rubber,.87f,true);
  }
  auto rim=[&](float r0,C c,C edge){
   Path q;for(int j=0;j<48;++j)q.push_back(P(.08f,r+r0*cos(j*TAU/48),r0*sin(j*TAU/48)));
   d.fill(q,c);d.stroke(q,2,edge,.96f,true);
  };
  rim(.131f,trim,chrome);rim(.11f,rubber,jet);rim(.074f,trim,chrome);rim(.033f,jet,chrome);
  for(int k=0;k<8;++k){
   float u=k*TAU/8-3.52f*a.t/r;
   d.line(P(.085f,r+.045f*cos(u),.045f*sin(u)),P(.085f,r+.109f*cos(u),.109f*sin(u)),1.7f,chrome);
  }
 }
 void side(){
  wheel(-.525f,1.68f,false);wheel(.525f,1.68f,false);
  Path back{p(-.616f,.241f,.72f),p(.635f,.238f,.68f),p(.635f,.334f,2.08f),p(-.614f,.34f,2.08f)};
  d.fill(back,jet);
  Path cabin{p(-.58f,.36f,.39f),p(-.58f,1.56f,.55f),p(.48f,1.61f,1.04f),p(.62f,1.5f,2.f),p(.62f,.39f,2.09f)};
  d.gradient(cabin,cabin[0],cabin[2],hex(0x1b1216),hex(0x111a29));
  // Bench and rim visible through the open passenger side.
  Path seat{p(-.43f,.529f,1.42f),p(.54f,.53f,1.39f),p(.53f,.54f,1.92f),p(-.43f,.54f,1.97f)};
  d.fill(seat,hex(0x5d3931));d.stroke(seat,2,hex(0x9a7354),1,true);
  Path backrest{p(-.43f,.55f,1.91f),p(.55f,.55f,1.86f),p(.57f,.94f,1.99f),p(-.43f,.93f,1.98f)};
  d.gradient(backrest,backrest[1],backrest[2],hex(0x23151d),hex(0x764737));
  d.stroke(backrest,2.6f,hex(0x9c6640),1,true);
  for(float z:{.88f,1.16f,1.91f}){
   d.line(p(.599f,.36f,z),p(.605f,1.59f,z+.068f),7.6f,trim);
   d.line(p(.605f,.37f,z),p(.611f,1.58f,z+.066f),1.8f,chrome);
  }
  Path panel{p(.529f,.27f,.36f),p(.647f,.26f,.68f),p(.661f,.247f,1.43f),p(.66f,.415f,1.53f),p(.657f,.48f,1.68f),p(.653f,.41f,1.88f),p(.64f,.29f,1.957f),p(.59f,.306f,2.17f),p(.61f,1.23f,2.03f),p(.614f,1.205f,1.77f),p(.636f,.565f,1.71f),p(.632f,.52f,1.08f),p(.578f,.56f,.583f)};
  d.gradient(panel,p(.632f,.562f,1.1f),p(.657f,.277f,1.08f),hex(0x242d38),jet);
  d.stroke(panel,2.6f,trim,1,true);
  for(float y:{.374f,.396f,.455f})d.line(p(.663f,y,.68f),p(.654f,y,1.32f),2,chrome);
  Path rearFabric{p(.59f,1.627f,1.57f),p(.609f,1.59f,2.11f),p(.609f,1.53f,2.18f),p(.616f,.71f,2.16f),p(.646f,.734f,1.784f)};
  d.gradient(rearFabric,rearFabric[0],rearFabric[3],hex(0x1b3142),jet);
  d.stroke(rearFabric,2.9f,trim,1,true);
  // Stitched edge and warm running reflections down the wet canopy.
  for(int k=0;k<6;++k){
   float b=1.806f+k*.051f;
   d.cubic(p(.635f,.785f,b),p(.624f,1.097f,b+.022f),p(.621f,1.337f,b-.018f),p(.608f,1.597f,b),2.1f,trim,.31f);
  }
  d.line(p(.629f,.802f,1.804f),p(.626f,.799f,2.158f),3.1f,umber);
  d.line(p(.623f,.751f,1.795f),p(.629f,.744f,2.156f),5.8f,saffron);
  V tail=p(.637f,.569f,2.102f);
  d.oval(tail,p(.635f,.569f,2.138f)-tail,p(.636f,.645f,2.102f)-tail,hex(0xe44829),1,chrome,2.3f);
  d.glow(tail,24,hex(0xb53e2b),.38f);
  d.line(p(.605f,.285f,1.98f),p(.604f,.285f,2.22f),5.8f,chrome);
 }
 void canopy(){
  Path top{p(-.654f,1.526f,.356f)};
  curve(top,p(-.638f,1.782f,.43f),p(-.36f,1.806f,.448f),p(.083f,1.805f,.45f));
  curve(top,p(.501f,1.802f,.455f),p(.591f,1.799f,1.76f),p(.637f,1.689f,2.016f));
  curve(top,p(.663f,1.643f,2.152f),p(.68f,1.609f,2.174f),p(.649f,1.553f,2.216f));
  top.push_back(p(.65f,1.506f,.487f));
  d.gradient(top,p(.064f,1.54f,.55f),p(.076f,1.81f,.55f),jet,hex(0x22354a));
  d.stroke(top,2.4f,trim,1,true);
  Path brow{p(-.663f,1.499f,.351f)};
  curve(brow,p(-.671f,1.704f,.36f),p(-.55f,1.732f,.373f),p(.03f,1.724f,.339f));
  curve(brow,p(.517f,1.728f,.372f),p(.656f,1.699f,.368f),p(.668f,1.527f,.398f));
  brow.push_back(p(.657f,1.469f,.413f));
  curve(brow,p(.392f,1.552f,.34f),p(-.47f,1.551f,.34f),p(-.663f,1.468f,.382f));
  d.gradient(brow,p(.361f,1.51f,.375f),p(.368f,1.712f,.371f),umber,saffron);
  d.stroke(brow,3.1f,jet,1,true);
  d.cubic(p(-.581f,1.679f,.372f),p(-.477f,1.738f,.369f),p(.411f,1.726f,.374f),p(.601f,1.667f,.382f),2.3f,hex(0xffdb55));
  Path rim{p(.649f,1.5f,.387f),p(.658f,1.67f,.53f),p(.639f,1.691f,2.02f),p(.671f,1.578f,2.193f),p(.639f,1.501f,2.17f)};
  d.gradient(rim,rim.front(),rim[1],jet,hex(0x273543));
  d.line(p(.658f,1.523f,.398f),p(.664f,1.55f,2.183f),10,jet);
  d.line(p(.658f,1.54f,.398f),p(.664f,1.576f,2.183f),3.5f,saffron);
 }
 void windshield(){
  Path surround{p(-.569f,.853f,.145f),p(.569f,.853f,.145f),p(.608f,1.546f,.433f),p(-.608f,1.546f,.433f)};
  d.gradient(surround,surround[0],surround[3],saffron,umber);
  auto glass=[&](float x,float y){return p(x,y,.135f+(y-.88f)*.386f);};
  Path g{glass(-.485f,.938f)};
  curve(g,glass(-.553f,.951f),glass(-.562f,1.017f),glass(-.55f,1.125f));
  g.push_back(glass(-.54f,1.405f));
  curve(g,glass(-.53f,1.566f),glass(.524f,1.562f),glass(.539f,1.408f));
  g.push_back(glass(.543f,1.048f));
  curve(g,glass(.543f,.951f),glass(.518f,.91f),glass(.49f,.92f));
  curve(g,glass(.29f,.908f),glass(-.34f,.91f),glass(-.485f,.938f));
  d.gradient(g,glass(0,.961f),glass(0,1.451f),hex(0x132c3d),hex(0x2c4859));
  // Driver, shoulder line, hand and handlebars under the glass.
  V face=glass(.109f,1.246f),dx=glass(.209f,1.246f)-face,dy=glass(.109f,1.127f)-face;
  d.oval(face,dx,dy,hex(0x291f22));
  d.oval(face-dy*.5f,dx*1.13f,dy*.64f,jet);
  d.fill({face+dx*.04f-dy*.02f,face+dx*.53f-dy*.16f,face+dx*.74f+dy*.41f,face+dx*.17f+dy*.83f,face-dx*.16f+dy*.6f},hex(0x654135));
  d.line(face+dy*.29f,face+dy*.46f-dx*.19f,2.1f,hex(0x2a131b));
  d.line(face+dx*.15f+dy*.17f,face+dx*.48f+dy*.13f,2.8f,jet);
  d.line(face-dx*.57f+dy*.17f,face-dx*.24f+dy*.13f,2.6f,jet);
  Path shoulders{glass(-.166f,.942f)};
  curve(shoulders,glass(-.102f,1.124f),glass(-.033f,1.087f),glass(.061f,1.139f));
  shoulders.push_back(glass(.162f,1.143f));
  curve(shoulders,glass(.261f,1.073f),glass(.336f,1.114f),glass(.375f,.942f));
  d.fill(shoulders,hex(0x161825));
  d.line(glass(.055f,1.123f),glass(.111f,1.063f),3.7f,trim);
  d.line(glass(.111f,1.063f),glass(.163f,1.123f),3.7f,trim);
  d.line(glass(-.376f,1.021f),glass(.354f,1.033f),6.5f,jet);
  d.line(glass(.214f,1.088f),glass(.299f,1.024f),len(dx)*.43f,hex(0x31212a));
  d.oval(glass(.299f,1.024f),dx*.41f,dy*.28f,hex(0x704235));
  for(int k=0;k<4;++k){
   float u=.284f+k*.013f;
   d.line(glass(u,1.039f),glass(u-.004f,1.013f),2.1f,hex(0x452a25));
  }
  d.gradient(g,glass(-.371f,1.047f),glass(.398f,1.396f),hex(0x3489a9),hex(0x8ec6ca),.146f);
  d.fill({glass(-.486f,.948f),glass(-.209f,1.497f),glass(.017f,1.5f),glass(-.322f,.94f)},hex(0xa8cadc),.11f);
  d.fill({glass(.127f,.952f),glass(.454f,1.429f),glass(.502f,1.411f),glass(.263f,.934f)},hex(0xf4ca9d),.098f);
  d.stroke(g,7.1f,jet,1,true);d.stroke(g,1.48f,trim,1,true);
  Dice r{8637};
  for(int j=0;j<213;++j){
   float u=r(-.496f,.5f),v=1.429f-.452f*fract(a.t*r(.23f,.45f)+r());
   d.line(glass(u,v),glass(u,v-.017f),.97f,chrome,r(.07f,.33f));
  }
  float sweep=sin(7.4f*a.t)*.37f;
  d.line(glass(.026f,.922f),glass(sweep,1.22f),3.9f,jet);
  d.line(glass(sweep*.57f,1.09f),glass(sweep*1.24f,1.367f),5,jet);
 }
 void cowl(){
  Path tub{p(-.514f,.34f,.283f),p(-.594f,.814f,.17f)};
  curve(tub,p(-.595f,.919f,.128f),p(.55f,.914f,.128f),p(.591f,.814f,.171f));
  tub.push_back(p(.618f,.404f,.39f));
  curve(tub,p(.456f,.274f,.337f),p(-.34f,.266f,.278f),p(-.514f,.34f,.283f));
  d.gradient(tub,tub.front(),tub[1],hex(0x040914),hex(0x253946));
  d.stroke(tub,2.6f,trim,1,true);
  Path gold{p(-.57f,.797f,.174f)};
  curve(gold,p(-.232f,.701f,-.018f),p(.32f,.774f,-.021f),p(.59f,.787f,.169f));
  gold.push_back(p(.572f,.962f,.162f));
  curve(gold,p(.215f,.922f,.113f),p(-.191f,.91f,.113f),p(-.577f,.958f,.173f));
  d.gradient(gold,p(.12f,.784f,.171f),p(.13f,.941f,.16f),umber,saffron);
  d.stroke(gold,2.3f,hex(0xffd75b),1,true);
  for(float side:{-1.f,1.f}){
   d.line(p(.566f*side,1.047f,.224f),p(.742f*side,1.207f,.181f),3.6f,chrome);
   V m=p(.758f*side,1.213f,.19f);
   V u=p((.758f+.078f)*side,1.213f,.19f)-m,v=p(.758f*side,1.315f,.19f)-m;
   d.oval(m,u,v,jet,1,chrome,2.8f);
   for(float y:{.49f,.533f,.576f,.619f}){
    d.line(p(.205f*side,y,.113f),p(.475f*side,y+.003f,.173f),4.6f,jet);
    d.line(p(.218f*side,y-.017f,.119f),p(.466f*side,y-.012f,.174f),1.7f,trim);
   }
   V light=p(.457f*side,.708f,.129f);
   d.oval(light,u*.89f,v*.44f,hex(0xf57c17),1,trim,2.3f);
   d.glow(light,19,warm,.57f);
   d.line(p(.593f*side,.356f,.31f),p(.242f*side,.322f,.106f),7.1f,chrome);
   d.line(p(.576f*side,.37f,.31f),p(.236f*side,.339f,.106f),2.1f,white);
  }
  wheel(0,0,true);
  d.line(p(.101f,.234f,.01f),p(.109f,.574f,.102f),10,jet);
  d.line(p(.102f,.247f,.011f),p(.113f,.557f,.098f),3.1f,trim);
  Path guard{p(-.121f,.355f,-.184f)};
  curve(guard,p(-.149f,.538f,-.198f),p(-.12f,.549f,.203f),p(.112f,.481f,.201f));
  curve(guard,p(.12f,.51f,.124f),p(.162f,.46f,-.198f),p(.115f,.345f,-.211f));
  curve(guard,p(.08f,.389f,-.215f),p(-.099f,.401f,-.216f),guard[0]);
  d.gradient(guard,p(.11f,.374f,-.187f),p(.11f,.511f,-.091f),umber,saffron);
  d.stroke(guard,2.4f,chrome);
  V center=p(0,.692f,-.079f);
  V u=p(.124f,.692f,-.079f)-center,v=p(0,.816f,-.079f)-center;
  d.oval(center,u*1.21f,v*1.21f,jet,1,trim,3.4f);
  d.oval(center,u,v,bulb,1,chrome,3.1f);
  d.oval(center,u*.74f,v*.744f,C{2.9,2.4,1.51});
  d.glow(center,len(v)*3.2f,bulb,.73f);
 }
 void draw(){
  if(a.t>5.48f)return;
  side();windshield();canopy();cowl();
 }
};
void atmosphere(Image& im,float t,Auto car){
 Draw d{im};Dice r{7612};
 for(int j=0;j<4900;++j){
  float scale=r(.29f,1.34f),vy=scale*1875,angle=-.184f+.024f*sin(1.6f*t);
  float u=fract(r()+vy*t/1320);
  V p{fract(r()+u*angle*.55f)*2230-150,u*1320-180};
  float alpha=r(.065f,.353f)*(.54f+.55f*scale);
  C ink=mix(C{.589,.829,.954},C{1,.788,.52},ss(889,1230,p.x)*ss(638,337,p.y));
  float l=scale*r(13,61);
  d.line(p,p+V{l*angle,l},scale*r(.51f,1.32f),ink,alpha);
 }
 }
void drops(Image& im,float t){
 Draw d{im};Dice r{267721};
 for(int j=0;j<2076;++j){
  float x=r(0,1920),v=r(),y=base(x)+v*(1083-base(x));
  float age=fract(t*r(1.8f,5.7f)+r());
  float radius=(.24f+v)*r(6,23)*sqrt(age);
  float alpha=(1-age)*r(.08f,.56f);
  V p{x,y};
  C ink=x<956?hex(0x9fd8e4):hex(0xffcca0);
  d.cubic(p-V{radius,0},p-V{radius*.51f,radius*.19f},p+V{radius*.63f,-radius*.13f},p+V{radius,0},1.2f,ink,alpha);
  if(age<.24f)d.line(p,p+V{1,-radius*1.41f},1.5f,ink,alpha*1.2f);
 }
}
void reflections(Image& im,const Image& set,const Image& vehicle,Auto a){
 float t=a.t;
 V lamp=a.project(0,.694f,-.079f);
 float groundY=a.project(0,0,-.079f).y;
 float gain=ss(5.23f,4.75f,t)*(.27f+.73f*ss(16,4,a.z));
 for(int j=max(0,int(HORIZ*im.scale));j<im.h;++j)for(int i=0;i<im.w;++i){
  V p=im.pt(i,j);
  float curb=base(p.x);
  if(p.y<curb)continue;
  float depth=ss(546,1073,p.y),run=p.y-curb;
  float n=noise(p.x*.015f,p.y*.143f+1.91f*t)-.5f;
  float m=noise(p.x*.039f-1.72f*t,p.y*.451f)-.5f;
  float wide=noise(p.x*.004f+1.23f*t,p.y*.076f+.67f*t)-.5f;
  float ripple=0,highlight=0;
  if(t>4){
   float r=len(V{p.x-789,(p.y-707)*3.6f});
   float age=t-4;
   ripple=sin(.068f*r-27*age)*exp(-.44f*age)*ss(549*age,387*age,r);
   for(int k=0;k<5;++k){
    float a=age-.101f*k;
    if(a<=0)continue;
    float radius=638*a-51*a*a;
    V c{789-114.f*k,707+21.f*k};
    V q{p.x-c.x,(p.y-c.y)*3.31f};
    float dist=len(q)-radius+2.3f*m+7.5f*wide;
    float h=ss(22,1,abs(dist))*ss(2.52f,.58f,a)*ss(0,.1f,a);
    ripple+=h*(1.04f*ss(-9,9,dist)-.46f);
    highlight+=h*(.67f*ss(-7,7,dist)-.27f)*(.65f+.81f*m+.6f*wide);
   }
   if(age>.38f){
    float wake=ss(.38f,.75f,age)*ss(2.49f,1.22f,age);
    float d=abs(p.y-(865-.162f*p.x))*.0035f;
    ripple+=wake*ss(1.03f,.19f,d)*sin(.012f*p.x+.11f*p.y-14*age)*.61f;
   }
  }
  float dx=(12*n+19*wide+15*m+21*ripple)*(.37f+depth);
  float dy=(95*n+112*wide+93*m+154*ripple)*(.29f+depth)*ss(0,39,run);
  V other{p.x+dx,2*curb-p.y+dy};
  C c=set.at(other)*.46f+set.at(other+V{2,13})*.23f+set.at(other+V{-4,-9})*.11f;
  c+=C{.018,.065,.116}*(.8f+.7f*n+1.01f*wide);
  C shade=vehicle.at({p.x-dx,p.y-dy*.5f});
  if(lum(shade)>.001f)c=mix(c,shade*.69f,.87f);
  float sheen=ss(groundY-22,groundY+49,p.y)*gain;
  float width=12+228/max(.39f,a.z)+depth*73;
  float streak=exp(-sq((p.x-lamp.x+dx*2.5f)/width));
  c+=C{1.17,.803,.389}*(streak*sheen*(.97f+1.18f*n+1.36f*m+1.48f*wide));
  c+=C{1.31,1.14,.726}*(sq(streak)*sheen*ss(-.33f,.44f,m+n+.17f*wide));
  c*=.84f+.31f*n+.21f*m;
  c+=mix(C{.44,.69,.83},C{.95,.61,.33},ss(750,1423,p.x))*highlight;
  c={max(0.f,c.r),max(0.f,c.g),max(0.f,c.b)};
  im(i,j)=c;
 }
}
void fountain(Image& im,float t){
 Draw d{im};
 auto project=[](float x,float y,float z){
  float m=F/max(.41f,z);
  return V{VP+x*m,HORIZ+(eye-y)*m};
 };
 // Small wakes below the wheels precede the main curtain.
 if(t<5.25f){
  Dice r{423749};
  for(int j=0;j<981;++j){
   float age=fract(r()+t*r(3.17f,5.61f))*.29f;
   Auto car(t-age);
   float offset=j%3==0?-.501f:j%3==1?.501f:0.f;
   float rear=j%3?1.68f:0;
   float x=car.x+offset*car.ct+rear*car.st+age*r(-1.13f,1.24f);
   float z=car.z+rear*car.ct-offset*car.st+age*r(-.39f,.54f);
   float extra=rear?ss(4.21f,4.46f,t)*ss(5.17f,4.64f,t):0;
   float y=r(.19f,1.3f+extra*1.58f)*age-5.93f*sq(age);
   x+=age*extra*offset*4.4f;
   float alpha=r(.17f,.68f),size=r(.36f,2.32f);
   if(y<0)continue;
   V p=project(x,y,z);
   d.disk(p,size*min(1.f,3.11f/max(z,.41f)),C{.79,.946,1},alpha);
  }
 }
 if(t<4||t>5.62f)return;
 for(int side:{-1,1}){
  float dt=t-4,delay=min(.503f,dt);
  for(int layer=0;layer<3;++layer){
   V prev[13]={};
   float opacity=ss(0,.09f,dt)*ss(1.28f,.63f,dt);
   for(int i=0;i<=217;++i){
    float s=i/217.f,start=4+delay*(1-s),age=t-start;
    Auto car(start);
    float detail=noise(s*23,layer+4*side),fine=noise(s*62,layer+33+side*4);
    float force=ss(.542f,.19f,start-4);
    float velocity=(2.06f+.47f*layer+1.23f*detail+.753f*fine)*force*(side<0?.884f:1.07f);
    float y=max(0.f,age*velocity-5.56f*sq(age));
    float baseX=car.x+side*.061f-car.st*age*.41f;
    float lateral=side*age*(2.49f+.66f*layer+.31f*noise(s*3,layer+7));
    float z=car.z-age*(.34f+.33f*layer);
    V lastTop=prev[12],prior{},priorOld{};
    for(int j=0;j<=12;++j){
     float h=j/12.f;
     V p=project(baseX+lateral*(.41f+.59f*h+.21f*h*(1-h)),y*h,z+.16f*(1-h));
     if(i&&j&&y>0){
      float how=.25f+sq(h)*.39f;
      float froth=noise(s*75,.6f*j+side*18);
      C tint=side>0?C{.87,.819,.683}:C{.38,.67,.898};
      C ink=mix(tint,C{.985,1,1},.31f*h+froth*.61f);
      float density=(.017f+.56f*powf(froth,3))*how*opacity;
      d.fill({priorOld,prev[j],p,prior},ink,density);
      if((i+7*layer)%5==0)d.line(prior,p,1.46f,ink,.51f*opacity*h);
     }
     priorOld=prev[j];prior=p;prev[j]=p;
    }
    if(y>.008f&&i){
     V p=prev[12];
     d.line(lastTop,p,1.36f,white,(.18f+fine*.57f)*opacity);
     d.disk(p,.86f+fine*2.73f,white,opacity*.58f);
    }
   }
  }
  // Particles share ballistic origins with the sheets but leave them with
  // a distribution of velocities. Smaller droplets reach higher.
  Dice r{side==1?674251u:1390083u};
  for(int i=0;i<9281;++i){
   float e=4+.5f*sq(r()),age=t-e;
   float u=r(.38f,1.09f),r0=r(.52f,3.27f),lateral=r(.63f,5.03f);
   float vy=r(.48f,5.21f)*u*ss(.55f,.14f,e-4);
   float vz=r(-1.75f,.55f),brightness=r(.21f,1.f),hue=r();
   if(age<=0||age>1.16f)continue;
   float y=age*vy-5.09f*sq(age);
   if(y<=0)continue;
   Auto car(e);
   float x=car.x+side*(.087f+age*lateral)-.42f*car.st*age;
   float z=car.z+age*vz;
   V p=project(x,y,z);
   if(p.x<-5||p.x>1925||p.y<0||p.y>1080)continue;
   V v=project(x+side*.004f*lateral,y+.004f*(vy-10.18f*age),z+.004f*vz);
   float gain=brightness*ss(0,.031f,age)*ss(1.16f,.67f,age)*.87f;
   C tint=mix(side>0?C{.84,.76,.67}:C{.52,.719,.94},C{1.32,1.39,1.46},hue);
   d.line(p,v,r0,tint,gain);
  }
 }
}

void flare(Image& im,Auto a){
 V lamp=a.project(0,.694f+a.lift,-.079f);
 float radius=std::clamp(476.f/max(.3f,a.z),53.f,352.f);
 Draw d{im};
 d.glow(lamp,radius*2,bulb,.413f);
 d.glow(lamp,radius,warm,.712f);
 for(int j=0;j<13;++j){
  V dir=axis(PI*j/13)*radius*(.59f+.39f*rand1(j));
  d.line(lamp-dir,lamp+dir,1.61f,bulb,.091f,true);
 }
}
void grade(Image& im,float t){
 Image bloom((im.w+3)/4,(im.h+3)/4);
 for(int j=0;j<bloom.h;++j)for(int i=0;i<bloom.w;++i){
  C c=im.at(bloom.pt(i,j));
  bloom(i,j)=c*ss(.58f,1.05f,lum(c));
 }
 bloom.blur(max(1,int(im.scale*5)),3);
 for(int j=0;j<im.h;++j)for(int i=0;i<im.w;++i){
  V p=im.pt(i,j);
  C c=im(i,j)+bloom.at(p)*.39f;
  auto film=[](float a){return a<.662f?a:.662f+.338f*(1-exp(-3*(a-.662f)));};
  c={film(c.r),film(c.g),film(c.b)};
  c*=1-.124f*sq((p.y-490)/624)-.116f*sq((p.x-960)/1060);
  im(i,j)=c+C{.007,.012,.024};
 }
}
}
void scene(Image& frame,float t){
 Image im(frame.w*3/2,frame.h*3/2);
 Auto a(t);
 city(im,t);
 im.blur(max(1,int(2.3f*im.scale)));
 market(im,t);
 Cinema{{im},t}.draw();
 Image set=im;
 Image reflected(im.w,im.h);
 Rickshaw{{reflected},a,true}.draw();
 reflections(im,set,reflected,a);
 drops(im,t);
 Rickshaw{{im},a,false}.draw();
 flare(im,a);
 fountain(im,t);
 atmosphere(im,t,a);
 grade(im,t);
 for(int j=0;j<frame.h;++j)for(int i=0;i<frame.w;++i){
  V p=frame.pt(i,j),u={.247f*frame.dx,.247f*frame.dy};
  frame(i,j)=(im.at(p-u)+im.at(p+u)+im.at(p-u.perp())+im.at(p+u.perp()))*.25f;
 }
}
