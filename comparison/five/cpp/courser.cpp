#include "main.hpp"
namespace {
constexpr float ground=814, footTime=.212f;
constexpr C copper{1.f,.375f,.092f};
constexpr C core{1.f,.683f,.294f};
using Path=vector<V>;
struct Cubic{
 V a,b,c,d;
 V operator()(float t)const{return bez(a,b,c,d,t);}
};
float phase(float t){
 float u=ss(2.6f,3.45f,t);
 return .27f+1.82f*t+.173f*(t-3.f)*u;
}
float road(float cycles){
 // Integral of the changing distance per stride, including the transition.
 float a=std::clamp((cycles-5.f)*.5f,0.f,1.f);
 return 1815*cycles+302*(2*a*a*a*(1-.5f*a)+max(0.f,cycles-7.f));
}
float stride(float cycles){return ss(5,7,cycles);}
struct Step {float p,x,y,angle;};
Step tween(const vector<Step>& keys,float p){
 int j=0;
 while(j+2<int(keys.size())&&p>keys[j+1].p)++j;
 Step a=keys[j],b=keys[j+1],left=keys[max(0,j-1)],right=keys[min((int)keys.size()-1,j+2)];
 float dt=b.p-a.p,k=(p-a.p)/dt;
 auto spline=[&](float Step::* v){
  float m0=(b.*v-left.*v)*dt/(b.p-left.p);
  float m1=(right.*v-a.*v)*dt/(right.p-a.p);
  return mix(a.*v,b.*v,smooth(k))+(m0*(1-k)-m1*k)*k*(1-k);
 };
 return {p,spline(&Step::x),spline(&Step::y),spline(&Step::angle)};
}
float plant(bool front,float beat,float p){
 return (front?1207.f:680.f)+road(beat+.105f)-road(beat+p);
}
Step step(bool front,float beat,float p){
 if(p<=footTime)return {p,plant(front,beat,p),ground,0};
 float k=stride(beat+.45f),a=plant(front,beat,footTime),b=plant(front,beat+1,0);
 vector<Step> keys={{footTime-.05f,plant(front,beat,footTime-.05f),ground,0},{footTime,a,ground,0}};
 if(front)keys.insert(keys.end(),{
  {.273f,a-87,762,1.18f},{.36f,900-28*k,655,1.82f},{.47f,1002,598,2.29f},
  {.6f,1143,592,2.16f},{.708f,1274,616,1.50f},{.813f,1481+22*k,610-17*k,.58f},
  {.886f,1577+39*k,651-14*k,-.29f},{.943f,b+91,744,-.18f}});
 else keys.insert(keys.end(),{
  {.27f,a-95,756,1.23f},{.355f,291-56*k,655-39*k,1.84f},
  {.445f,315-42*k,587-24*k,2.12f},{.55f,493-37*k,580,2.38f},
  {.679f,669,654,1.54f},{.804f,864+50*k,724,.68f},
  {.912f,b+72,750,.11f}});
 keys.push_back({1,b,ground,0});
 keys.push_back({1.05f,plant(front,beat+1,.05f),ground,0});
 Step out=tween(keys,p);
 out.y=min(out.y,ground-27.f*max(0.f,sin(out.angle)));
 return out;
}
struct Frame{
 float t,c,p,angle;
 V origin;
 Frame(float time):t(time),c(phase(t)),p(TAU*c),
  angle(-.056f*cos(p-.43f)),
  origin{932+9*sin(p-.3f)+35*ss(2.6f,3.47f,t),373+24*sin(p-.93f)} {}
 V body(V v)const{return origin+turn(v-V{932,373},angle);}
 V head(V v)const{
  V n=v-V{1280,258};
  return body(V{1280,258}+turn(n,.076f*sin(p+.82f))+V{17*sin(p-.33f)+12*stride(c),25+20*sin(p+.7f)});
 }
};
struct Leg{
 bool front,near;
 float p,key;
 V root,joint,knee,ankle,hoof;
 float toe;
 Leg(Frame f,bool fore,bool side):front(fore),near(side){
  float offset=(fore?.326f:0)+(side?.143f:0);
  p=fract(f.c-offset);key=f.c-p;
  Step s=step(front,key,p);
  hoof={s.x,s.y-(near?0:8.f)};
  toe=s.angle;
  V pastern=turn({16,50},front?toe*.85f:toe*.81f);
  ankle=hoof-pastern;
  if(front){
   root=f.body({1209+23*cos(TAU*(p+.136f)),420+14*sin(TAU*p)});
   float d=len(ankle-root);
   V e=unit(ankle-root);
   float fold=ss(.201f,.43f,p)*ss(.865f,.61f,p);
   float hum=133,forearm=157,shaft=139;
   float cosine=(d*d+hum*hum-sq(forearm+shaft-2))/(2*d*hum);
   float a=std::acos(std::clamp(cosine,-.33f,.9999f));
   a=mix(a,.66f,fold);
   a=min(a,1.46f);
   joint=root+turn(e,a)*hum;
   V w=ankle-joint;
   float L=len(w);
   V dir=unit(w);
   float x=.5f*(L+(sq(forearm)-sq(shaft))/max(1.f,L));
   knee=joint+dir*x-dir.perp()*sqrt(max(0.f,sq(forearm)-x*x));
  }else{
   root=f.body({693+11*sin(TAU*(p+.19f)),363+11*sin(TAU*p)});
   float d=len(ankle-root);
   V e=unit(ankle-root);
   float shaft=144,thigh=168,shin=170;
   float cosine=(d*d+shaft*shaft-sq(thigh+shin-6))/(2*d*shaft);
   float a=std::acos(std::clamp(cosine,.02f,.9999f));
   float fold=ss(.24f,.45f,p)*ss(.86f,.72f,p);
   a=min(a,.55f+.37f*fold-.63f*ss(.145f,.35f,p)*ss(.675f,.395f,p));
   a=max(.067f,a);
   knee=ankle-turn(e,-a)*shaft;
   float L=len(knee-root);
   V dir=unit(knee-root);
   float x=.5f*(L+(sq(thigh)-sq(shin))/max(1.f,L));
   joint=root+dir*x-dir.perp()*sqrt(max(0.f,sq(thigh)-x*x));
  }
 }
};
struct Painter{
 Image &im;
 Frame F;
 Dice random{7619};
 float light=1;
 Painter(Image& I,Frame f):im(I),F(f){}
 void fill(const Path& poly,C c,float alpha=1){
  float lo=1081,hi=-1;
  for(auto v:poly)lo=min(lo,v.y),hi=max(hi,v.y);
  vector<float> edges;
  for(int j=max(0,int(lo*im.scale));j<=min(im.h-1,int(hi*im.scale));j++){
   float y=(j+.5f)*im.dy;
   edges.clear();
   V a=poly.back();
   for(V b:poly){
    if((a.y>y)!=(b.y>y))edges.push_back((a.x+(b.x-a.x)*((y-a.y)/(b.y-a.y)))*im.scale);
    a=b;
   }
   std::sort(edges.begin(),edges.end());
   for(int k=1;k<int(edges.size());k+=2){
    int i0=max(0,int(edges[k-1])),i1=min(im.w-1,int(edges[k]));
    for(int i=i0;i<=i1;++i)im.blend(i,j,c,alpha*sat(min(float(i+1)-edges[k-1],edges[k]-i)));
   }
  }
 }
 void strand(Cubic q,float width,C ink,float intensity,int segments=31,float falloff=0){
  V a=q.a;
  for(int j=1;j<=segments;++j){
   float u=float(j)/segments;
   V b=q(u);
   float k=intensity*light*(1-falloff*sq(2*u-1));
   im.line(a,b,width,ink,k,true);
   a=b;
  }
 }
 // A bundle is interpolated between two cubic rails. Tangent rails carry
 // the brightest filaments and the interior contains displaced split fibres.
 void muscle(Cubic a,Cubic b,int count,float gain,float solid=0,float tips=.66f){
  if(solid>0){
   Path p;
   for(int i=0;i<=31;++i)p.push_back(a(i/31.f));
   for(int i=31;i>=0;--i)p.push_back(b(i/31.f));
   fill(p,{.028,.008,.008},solid);
  }
  for(int i=0;i<count;++i){
   float u=(i+random())/count,edge=std::pow(abs(2*u-1),5);
   float scale=random(.65f,1.25f);
   float amplitude=min(7.f,len(a.c-b.c)*.045f+1.2f)*(.2f+.8f*(1-edge));
   auto jit=[&](){return V{random(-1,1),random(-1,1)}*amplitude;};
   Cubic q{mix(a.a,b.a,u)+jit()*.38f,mix(a.b,b.b,u)+jit(),mix(a.c,b.c,u)+jit(),mix(a.d,b.d,u)+jit()*.38f};
   float strength=gain*(.057f+.43f*sq(random())+.26f*edge);
   C colour=mix(C{.91,.204,.04},core,.19f+.46f*sq(random()));
   float f=random(.052f,.97f),w=scale*(.84f+.29f*edge);
   V prev=q.a;
   int steps=std::clamp(int((len(q.b-q.a)+len(q.c-q.b)+len(q.d-q.c))/9),11,59);
   for(int j=1;j<=steps;++j){
    float t=float(j)/steps;
    V v=q(t);
    float g=(1-tips*sq(2*t-1))*(.62f+.75f*ss(.25f,.01f,abs(t-f)));
    float pulse=ss(.175f,0,abs(F.t-3.05f-(1050-v.x)*.00048f));
    im.line(prev,v,w,colour,strength*light*g*(1+.7f*pulse),true);
    prev=v;
   }
  }
 }
 void stroke(Cubic a,float w=1.3f,float power=1,C ink=core){strand(a,w,ink,power,34,.84f);}
 void bone(V a,V b,float r,float s,float bow,float gain,float alpha=1){
  V d=b-a,e=unit(d),n=e.perp();
  muscle({a+n*r,b*.29f+a*.71f+n*(r*.97f+bow),b*.8f+a*.2f+n*(s*.83f+bow),b+n*s},
         {a-n*r,b*.29f+a*.71f+n*(-r+bow),b*.8f+a*.2f+n*(-s*.8f+bow),b-n*s},
         int((r+s)*1.3f)+12,gain,alpha,.51f);
 }
 void stitch(const Leg& L){
  // Wrap continuous tendons around each articulated joint.
  V P[]={L.root,L.joint,L.knee,L.ankle,L.hoof-turn(V{0,14},L.toe)};
  float radii[]={48,L.front?34.f:40.f,16,15,15};
  for(int k=1;k<=3;++k){
   V a=P[k-1],b=P[k],d=P[k+1];
   V n=unit(b-a).perp(),m=unit(d-b).perp();
   for(int j=0;j<33;++j){
    float t=random(-1,1);
    V h=unit(n+m)*radii[k]*t;
    float x=k==1?.52f:.31f,y=k==3?.67f:.35f;
    V q=mix(b,a,x)+n*(mix(radii[k],radii[k-1],x)*t);
    V r=mix(b,d,y)+m*(mix(radii[k],radii[k+1],y)*t);
    float energy=(.16f+.48f*sq(random()))*(.75f+.7f*abs(t));
    strand({q,b+n*(radii[k]*t)+h*.45f,b+m*(radii[k]*t)+h*.45f,r},random(.73f,1.21f),copper,energy,14,.9f);
   }
  }
 }
 void limb(const Leg& L){
  auto [front,side,p,key,A,B,D,E,H,toe]=L;
  light=side?1.f:.415f;
  V d=unit(H-E),t=turn(V{1,0},toe),n=t.perp();
  V u=H-n*19;
  Path outline={H-t*23,H-t*17-n*25,H+t*9-n*29,H+t*27-n*4,H+t*27,H-t*21};
  fill(outline,{.09,.03,.01},1);
  muscle({H-t*22,H-t*14-n*4,H+t*9,H+t*27-n*2},
         {H-t*17-n*25,H-t*11-n*32,H+t*3-n*32,H+t*10-n*28},27,.76f,.38f,.14f);
  stroke({H-t*19,H-t*6,H+t*13,H+t*27},2.3f,1.29);
  bone(u,E,15,16,1,.96f,.70f);
  bone(E,D,15,16,-4,.96f);
  bone(D,B,18,front?33:42,front?-6.f:7.f,.76f);
  if(!side)bone(B,A,front?44:61,front?73:92,4,.69f);
  V normal=unit(E-D).perp();
  stroke({E+normal*12,E+normal*9-(E-D)*.4f,D+normal*16+(E-D)*.22f,D+normal*17},1.9f,1.04f);
  stroke({D-unit(D-B).perp()*14,D+(B-D)*.34f-normal*21,B-normal*23,B-normal*28},1.3f,.84f);
  for(auto k:{D,E}){
   for(int j=0;j<10;++j){
    float a=random(0,TAU);
    V h=axis(a)*random(9,17);
    strand({k-h,k-h+h.perp(),k+h+h.perp(),k+h},.82f,copper,.28f,13,.53f);
   }
  }
 }
 void barrel(){
  auto b=[&](float x,float y){return F.body({x,y});};
  // The back, ribcage and underside move on a gently pitching spine.
  muscle({b(586,344),b(686,181),b(868,317),b(1070,258)},
         {b(586,422),b(748,446),b(856,585),b(1138,509)},282,.97,1);
  muscle({b(731,292),b(861,263),b(986,298),b(1110,246)},
         {b(732,407),b(853,557),b(1020,547),b(1179,479)},135,.65,.37);
  muscle({b(766,318),b(834,356),b(915,433),b(1082,374)},
         {b(766,318),b(787,459),b(961,537),b(1082,374)},70,.67,.45);
  stroke({b(630,285),b(724,212),b(862,306),b(1085,253)},1.6f,.97f);
  stroke({b(722,426),b(862,477),b(944,556),b(1128,491)},1.6f,.94f);
  for(int j=0;j<8;++j){
   float x=816+j*26;
   stroke({b(x+5,295),b(x-60,333),b(x-47,447),b(x+28,474)},.9f,.33,copper);
  }
 }
 void haunch(const Leg& L){
  V A=L.root,B=L.joint,D=L.knee;
  auto b=[&](float x,float y){return F.body({x,y});};
  V r=unit(D-B),n=r.perp();
  muscle({b(831,277),b(657,187),b(525,318),b(599,445)},
         {b(831,277),b(754,332),b(783,411),b(599,445)},134,.91,1);
  muscle({b(661,270),b(522,317),b(594,480),B+V{-43,31}},
         {b(661,270),b(742,237),A+V{143,17},B+V{44,3}},196,.83,.85);
  muscle({A+V{55,-85},A+V{112,-40},B+V{72,-51},B+r*45},
         {A+V{55,-85},A+V{108,14},B+V{-18,27},B+r*45},66,.75,.7);
  muscle({b(602,358),b(565,433),B+n*43,D+n*16},
         {b(602,358),A+V{45,-82},B-n*89,D-n*14},96,.81,.76);
  stroke({b(653,270),b(519,324),b(632,514),B+V{-20,10}},1.76f,1.24f);
  stroke({A+V{-68,-38},A+V{53,-101},B+V{62,-116},B+V{45,-12}},1.1f,.95f);
 }
 void chest(const Leg& L){
  V A=L.root,B=L.joint,D=L.knee;
  auto b=[&](float x,float y){return F.body({x,y});};
  V n=unit(D-B).perp();
  muscle({b(1006,283),b(1085,220),A+V{101,-151},A+V{48,15}},
         {b(1006,283),b(953,418),B+V{-53,99},A+V{48,15}},189,.92,1);
  muscle({b(1088,257),b(1197,295),A+V{124,-64},mix(B,D,.29f)-n*14},
         {b(1088,257),b(1122,356),A+V{-99,-12},mix(B,D,.27f)+n*23},143,.91,.91);
  muscle({b(1082,274),b(981,351),B+n*87,D+n*15},
         {b(1082,274),b(1147,399),B-n*80,D-n*17},93,.79,.92);
  stroke({b(1111,242),b(1034,261),b(1012,407),B+V{-33,10}},1.4f,.87f);
  stroke({b(1188,274),A+V{54,-84},A+V{79,41},B+V{24,7}},1.9f,.98f);
 }
 void hair(bool tail){
  auto b=[&](float x,float y){return F.body({x,y});};
  auto h=[&](float x,float y){return F.head({x,y});};
  int count=tail?271:258;
  for(int j=0;j<count;++j){
   float u=random(),a=random(-1,1),k=random(),r=random();
   float power=(.085f+.53f*sq(k))*(tail?.86f:.81f);
   V root=tail?b(628-16*u,290+42*u):bez(b(1048,281),b(1170,217),h(1294,94),h(1439,133),u);
   V prev=root;
   float L=tail?random(332,532):random(143,365);
   float lean=random(-.15f,.19f);
   for(int i=1;i<=47;++i){
    float v=i/47.f,x=v*L;
    float delay=F.p-x*(tail?.011f:.017f)+r*.51f;
    float rad=tail?(16+73*v):(12+29*v);
    float wave=sin(delay*.86f+u*.37f)*(tail?39.f:16.f)+sin(2*delay+a)*(tail?10.f:6.f);
    float y=tail?(-56*sin(v*4.3f)+96*sq(v)+40*v):(30*sq(v)-29*sin(v*3.7f)+19*v);
    y+=lean*x+(rad*a+wave)*ss(0,.27f,v)+6*sin(v*18+u*11)*v;
    V q=root+V{-x,y};
    float pulse=ss(.21f,0,abs(F.t-3.03f-(tail?.24f:.11f)-x*.00067f));
    float glint=.41f+3.55f*pulse+.5f*sq(sin(v*6+r*TAU));
    C tone=mix(copper,core,pulse*.84f+r*.16f);
    im.line(prev,q,randomWidth(r,v),tone,power*glint*(1-.79f*v*v),true);
    prev=q;
   }
  }
 }
 static float randomWidth(float r,float v){return (.77f+.45f*r)*(1-.33f*v);}
 void head(){
  auto b=[&](float x,float y){return F.body({x,y});};
  auto h=[&](float x,float y){return F.head({x,y});};
  muscle({b(984,286),b(1186,236),h(1238,81),h(1454,137)},
         {b(1084,424),b(1242,510),h(1333,259),h(1464,264)},249,.93,1);
  muscle({b(1034,292),b(1169,204),h(1281,120),h(1412,140)},
         {b(1034,292),b(1168,342),h(1336,129),h(1412,140)},90,.79,.37);
  muscle({b(1183,398),b(1215,283),h(1321,210),h(1427,201)},
         {b(1183,398),b(1307,391),h(1279,301),h(1427,201)},72,.85,.6);
  stroke({b(1050,286),b(1190,222),h(1271,96),h(1416,133)},1.7f,1.21f);
  for(int i=0;i<2;++i){
   float sx=i?1416:1440;
   V top=h(sx+(i?-18:36),52+i*9);
   muscle({h(sx-22,156),h(sx-42,134),h(sx-24,89),top},
          {h(sx+18,154),h(sx+33,121),h(sx+10,102),top},36,1.12,1);
   stroke({h(sx-11,144),h(sx-17,115),h(sx-9,92),top},1.1f,.74f);
  }
  V start=h(1388,141),tip=h(1651,325);
  muscle({start,h(1515,94),h(1541,197),tip},
         {start,h(1323,256),h(1463,294),h(1617,385)},144,.91,1);
  muscle({h(1400,165),h(1479,114),h(1529,233),h(1491,256)},
         {h(1400,165),h(1357,288),h(1455,305),h(1491,256)},74,.78,.78);
  muscle({h(1491,189),h(1553,186),h(1607,261),h(1663,334)},
         {h(1491,189),h(1478,266),h(1570,316),h(1645,359)},74,.85,.84);
  muscle({h(1589,296),h(1651,282),h(1693,326),h(1656,358)},
         {h(1589,296),h(1544,372),h(1624,433),h(1656,358)},79,.86,1);
  stroke({h(1459,139),h(1530,145),h(1561,229),h(1641,301)},1.72f,1.14f);
  stroke({h(1404,255),h(1447,305),h(1527,269),h(1605,368)},1.43f,.91f);
  Path mouth;
  for(int i=0;i<=25;++i)mouth.push_back(bez(h(1586,346),h(1611,355),h(1636,364),h(1661,352),i/25.f));
  mouth.push_back(h(1630,376));
  fill(mouth,{.008,.003,.004});
  stroke({h(1586,347),h(1610,359),h(1634,371),h(1667,350)},1.48f,1.5f);
  V eye=h(1491,187),nose=h(1636,323);
  for(int i=0;i<2;++i){
   Path ring;
   for(int j=0;j<41;++j){
    V r=axis(j*TAU/40);
    ring.push_back((i?nose:eye)+turn({r.x*(i?15.f:14.f),r.y*(i?10.f:7.f)},i?.77f:-.26f));
   }
   fill(ring,{.002,.001,.004});
   for(int j=1;j<int(ring.size());++j)im.line(ring[j-1],ring[j],1.7f,core,j>20?.75f:.27f,true);
  }
  im.point(eye,6.4f,{.96,.46,.061});
  im.point(eye,4.5f,black);
  im.point(eye+V{2,-3},2.75f,white,2,true);
  stroke({h(1464,190),h(1475,171),h(1498,166),h(1514,180)},2.8f,1.02f);
  for(int j=0;j<25;++j){
   float y=random(-8,8);
   strand({h(1403,139),h(1452,96+y),h(1499,113+y),h(1530+random(-13,14),163+y)},.94f,copper,random(.18f,.73f),28,.8f);
  }
 }
 void horse(){
  Leg RH(F,false,false),LH(F,false,true),RF(F,true,false),LF(F,true,true);
  limb(RH);stitch(RH);limb(RF);stitch(RF);light=1;
  hair(true);hair(false);barrel();head();limb(LH);haunch(LH);stitch(LH);limb(LF);chest(LF);stitch(LF);
 }
};
void sparks(Image& im,Frame F){
 for(bool near:{false,true})for(bool front:{false,true}){
  Leg l(F,front,near);
  for(int event=0;event<2;++event){
   float begin=event?footTime-.021f:0;
   float age=fract(l.p-begin);
   if(age>.54f)continue;
   float beat=F.c-age-begin;
   float x=plant(front,beat,begin)+road(beat+begin)-road(F.c);
   V p={x,ground-(near?1.f:8.f)};
   Dice dice{hash32(129u*int(beat*100.f)+712u*event)};
   for(int j=0;j<(event?56:107);++j){
    float time=age-dice(0,.048f);
    float v=dice(49,735),h=dice(-733,779);
    float y=v*time-1490*sq(time);
    float a=dice(.41f,1.52f)*ss(.5f,0,time);
    float r=dice(.56f,2.7f),span=dice(1,21),temp=dice();
    if(time<0||y<0)continue;
    V u=p+V{time*h,-y};
    im.line(u,u+V{span,.006f*(v-2900*time)},r,mix(core,copper,temp),a,true);
   }
   float e=ss(.154f,0.f,age);
   im.line(p-V{64,0},p+V{34,0},4,copper,e,true);
   im.line(p-V{39,3},p+V{34,-3},2.8f,core,e*2.4f,true);
  }
 }
}
C expose(C v){
 auto compress=[](float a){return 1-exp(-a);};
 return {compress(v.r*1.52f),compress(v.g*1.33f),compress(v.b*.97f)};
}
void background(Image &im,Frame f){
 float dist=road(f.c);
 for(int i=0;i<im.w;++i){
  float x=(i+.5f)*im.dx;
  float hills[4];
  for(int k=0;k<4;++k){
   float u=x+dist*(.016f+k*k*.0077f);
   hills[k]=591+k*39-175*noise(u*.0027f,k+5)-37*noise(u*.012f,k+7)-13*noise(u*.05f,k+3);
  }
  for(int j=0;j<im.h;++j){
   float y=(j+.5f)*im.dy;
   float mist=ss(22,659,y);
   float haze=noise(.002f*(x+dist*.003f),.009f*y);
   C c=mix(C{.009,.017,.035},C{.15,.30,.47},mist*(.68f+.47f*haze));
   for(int k=0;k<4;++k)if(y>hills[k]){
    float h=sat((y-hills[k])/145);
    c=C{.117,.226,.348}*((.62f-.165f*k)*(.68f+.51f*h));
   }
   if(y>699){
    float a=(y-699)/381;
    c=C{.018,.048,.064}*(.77f+.5f*noise((x+dist)*.004f,y*.29f))*ss(0,.47f,a);
   }
   im(i,j)=c*(1-.35f*sq((x-960)*.001f));
  }
 }
 Dice r{654317};
 for(int j=0;j<670;++j){
  V p{fract(r()-dist*.000001f)*1920,r(0,439)};
  im.point(p,r(.35f,1.1f),C{.53,.68,.97},r(.13f,.71f)*ss(400,154,p.y),true);
 }
 for(int j=0;j<1820;++j){
  float y=r(697,1080),z=(y-697)/381;
  float u=fract(r()-(.06f+.8f*z)*dist/2280)*2280-330;
  float size=r(17,190)*z;
  im.line({u,y},{u+size,y},r(.52f,2.3f),C{.22,.57,.76},sq(r())*(.07f+.23f*z),true);
 }
}
}
void scene(Image& im,float time){
 Frame f(time);
 Image ink(im.w,im.h);
 Painter p(ink,f);
 p.horse();
 sparks(ink,f);
 background(im,f);
 im.blur(max(1,int(2.2f*im.scale)));
 for(int j=max(0,int((ground-10)*im.scale));j<im.h;++j)for(int i=0;i<im.w;++i){
  V q=im.pt(i,j);
  float a=(q.y-ground)/265;
  float u=(q.x+road(f.c))*.013f;
  float m=noise(u,q.y*.51f),r=noise(u*.24f,q.y*.235f);
  float y=ground-(q.y-ground)*1.72f+(m-.5f)*(29+137*a)+(r-.5f)*31;
  float x=q.x+(r-.5f)*(22+48*a);
  float amount=(.21f+.73f*m*m+.27f*r)*ss(-.031f,.01f,a);
  y=min(ground-3,y);
  C reflection=ink.at({x,y})*.57f+ink.at({x+8,y+12})*.28f+ink.at({x-4,y-17})*.15f;
  ink(i,j)+=reflection*amount;
 }
 Image near=ink;
 near.blur(max(1,int(3.74f*im.scale)),2);
 Image wide((im.w+3)/4,(im.h+3)/4);
 for(int j=0;j<wide.h;++j)for(int i=0;i<wide.w;++i)wide(i,j)=near.at(wide.pt(i,j));
 wide.blur(max(1,int(9*im.scale)),3);
 for(int j=0;j<im.h;++j)for(int i=0;i<im.w;++i){
  V q=im.pt(i,j);
  C k=ink(i,j)+near(i,j)*C{.52,.26,.16}+wide.at(q)*C{.66,.26,.13};
  float wet=ss(731,800,q.y)*ss(1140,868,q.y);
  C pool=C{.103,.043,.013}*(wet*ss(936,0,abs(q.x-958)));
  float occlusion=1-.95f*ss(.033f,.27f,near(i,j).r);
  im(i,j)=expose(k+im(i,j)*occlusion+pool);
 }
}
