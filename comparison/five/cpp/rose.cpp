#include "rose.hpp"
using namespace court;
namespace {
constexpr C sandstone{.981,.793,.539},rust{.68,.23,.117},bone{1,.908,.731},ceramic{.073,.314,.315};
struct Palace{
 Canvas& view;Dice dice{438199};
 void column(W root,float height,float radius){
  auto course=[&](float a,float b,float r,float s,C c){
   view.rod(root+Y*a,root+Y*b,radius*r,radius*s,c,STONE,24);
  };
  course(0,52,1.37f,1.37f,ceramic);
  course(51,63,1.44f,1.23f,sandstone);
  course(62,74,1.22f,1.1f,bone);
  course(73,height-63,1.04f,.87f,bone);
  for(int j=0;j<14;++j){
   float a=j*TAU/14;
   W n={sin(a),0,cos(a)};
   view.rod(root+Y*75+n*(radius*1.026f),root+Y*(height-65)+n*(radius*.856f),1.46f,1.17f,sandstone,STONE,5);
  }
  course(height-64,height-52,.91f,1.03f,sandstone);
  course(height-51,height-40,1.18f,1.19f,bone);
  course(height-40,height-23,1.09f,1.34f,ceramic);
  course(height-34,height-8,1.17f,1.41f,sandstone);
  for(int j=0;j<13;++j){
   float a=j*TAU/13;
   W o=root+V3(a)*(radius*1.32f)+Y*(height-19);
   view.sphere(o,X*6.1f,Y*10.3f,Z*6.2f,bone,STONE,8);
  }
  course(height-10,height+2,1.51f,1.51f,bone);
 }
 W V3(float a){return{sin(a),0,cos(a)};}
 void arch(W center,W across,W normal,float spring,float span,float band,float facade,C brick,float gain){
  float radius=span*.5f-band;
  W pivot=center+Y*spring;
  auto pt=[&](float angle,float r,float front=0.f){return pivot+(across*cos(angle)+Y*sin(angle))*r+normal*front;};
  auto slab=[&](float a,float b,float r0,float r1,float front,C c){
   view.quad(pt(a,r0,front),pt(b,r0,front),pt(b,r1,front),pt(a,r1,front),c*gain);
  };
  for(int j=0;j<29;++j){
   float a=j*PI/29,b=(j+1)*PI/29;
   C ink=(j%2?brick:bone)*dice(.953f,1.053f);
   C shadow=ink*(.58f+.23f*abs(cos(a)));
   for(int k=0;k<3;++k){
    float u=mix(a,b,k/3.f),v=mix(a,b,(k+1)/3.f);
    slab(u,v,radius,radius+band,0,ink);
    slab(u,v,radius,radius+5,4,sandstone);
    slab(u,v,radius+band-11,radius+band-6,4,ceramic);
    slab(u,v,radius+band-4,radius+band,3,bone);
    view.quad(pt(u,radius),pt(u,radius,-79),pt(v,radius,-79),pt(v,radius),shadow*gain);
    W l=pt(u,radius+band),r=pt(v,radius+band);
    W m=l,n=r;m.y=facade;n.y=facade;
    view.quad(l,r,n,m,sandstone*(gain*.929f));
   }
   slab(a,a+.0026f,radius+5,radius+band-8,3,bone*.72f);
  }
  W right=pivot+across*(span*.5f),left=pivot-across*(span*.5f);
  for(float h:{facade-8,facade-25,facade-31}){
   W a=left+Y*(h-spring)+normal*5,b=right+Y*(h-spring)+normal*5;
   view.quad(a,b,b+Y*5,a+Y*5,bone*gain);
  }
  for(float s:{-1.f,1.f}){
   W c=pivot+across*(span*.416f*s)+Y*(span*.367f)+normal*3;
   for(int k=0;k<8;++k){
    W n=across*cos(k*PI*.25f)+Y*sin(k*PI*.25f);
    W m=across*(-sin(k*PI*.25f))+Y*cos(k*PI*.25f);
    view.quad(c,c+n*19+m*8,c+n*37,c+n*19-m*8,ceramic*(gain*.96f));
   }
   view.ball(c,7,bone,STONE);
  }
 }
 void orangeTree(W base,float s,int seed){
  Dice r{hash32(seed)};
  view.rod(base,base+Y*(84*s),41*s,64*s,hex(0xa1492f),STONE,19);
  view.rod(base+Y*(78*s),base+Y*(91*s),66*s,66*s,hex(0xc87746),STONE,23);
  view.rod(base+Y*(90*s),base+Y*(216*s),9*s,6*s,hex(0x685036),STONE);
  W head=base+Y*(226*s);
  for(int i=0;i<650;++i){
   float a=r()*TAU,b=r(-1,1);
   W n=V3(a)*sqrt(1-b*b)+Y*b;
   W c=head+n*(s*r(49,102));
   float rad=r(7,20)*s;
   W ax=V3(r()*TAU)*rad,ay=Y*(rad*r(.42f,1.2f));
   C color=mix(hex(0x104437),hex(0x87a037),r())*(.56f+.49f*sat(n.y+.52f)+.31f*sat(-n.x));
   view.quad(c-ax,c+ay,c+ax,c-ay,color);
   if(i%21==0)view.ball(c+n*7,6.7f*s,hex(0xff9218),LEAF,9);
  }
 }
 void facadeDetail(W root,float width,W axis,W n){
  auto box=[&](float x,float h,float a,float b,C col,float z){
   W p=root+axis*x+Y*h+n*z;
   view.quad(p,p+axis*a,p+axis*a+Y*b,p+Y*b,col);
  };
  box(-width*.5f,0,width,1260,sandstone*.81f,0);
  box(-width*.5f,0,width,161,ceramic,1);
  for(float h:{17.f,136.f,149.f,163.f,177.f})
   box(-width*.5f,h,width,5,bone*.86f,3);
  for(int i=-4;i<=4;++i){
   float x=width*i/10;
   for(float y:{46.f,78.f,110.f}){
    W p=root+axis*x+Y*y+n*3;
    view.quad(p-axis*13,p+Y*14,p+axis*13,p-Y*14,sandstone*.84f);
   }
  }
  box(-width*.32f,225,width*.64f,454,bone*.76f,2);
  box(-width*.28f,239,width*.56f,429,hex(0x1a4247),4);
  for(float h=248;h<662;h+=35)
   box(-width*.28f,h,width*.56f,6,ceramic*.86f,5);
  for(int i=0;i<7;++i)
   box(-width*.268f+width*i*.086f,239,6,429,ceramic*.92f,6);
  // Pierced brass pendant backed by the dark recess.
  W v=root+n*83+Y*489;
  view.rod(v+Y*51,v+Y*193,2,2,hex(0x62492b),STONE);
  view.rod(v+Y*43,v+Y*79,43,3,hex(0x77522c),METAL,8);
  view.rod(v-Y*44,v+Y*45,33,31,hex(0xffcc61),METAL,8);
  view.rod(v-Y*72,v-Y*41,3,38,hex(0x6e5038),METAL,8);
  for(int j=0;j<8;++j){
   W q=v+V3(j*PI*.25f)*33;
   view.rod(q-Y*43,q+Y*44,3,3,hex(0x392a22),STONE);
  }
 }
 void draw(){
  W back{0,0,-4700};
  view.quad(back-X*5000,back+X*5000,back+X*5000+Y*1900,back-X*5000+Y*1900,C{1.129,.948,.711});
  for(float s:{-1.f,1.f}){
   for(int i=0;i<5;++i){
    W base{s*(173+i*195),0,-3530+dice(-185,172)};
    float h=dice(378,733);
    for(int j=0;j<471;++j){
     float a=dice(0,TAU),v=dice();
     W c=base+Y*(h*v)+V3(a)*(87*powf(sin(v*PI),.41f)*dice(.37f,1.08f));
     W u=V3(a*.86f)*dice(13,37),w=Y*dice(19,54);
     C tint=mix(hex(0x1b5748),hex(0x718343),dice())*(.67f+.61f*v);
     view.quad(c-u,c+w,c+u,c-w,tint);
    }
   }
  }
  arch({0,0,-1692},X,Z,419,1032,71,1240,rust,.966f);
  for(float s:{-1.f,1.f}){
   column({s*516,0,-1692},419,48);
   facadeDetail({s*682,0,-1695},348,X,Z);
   W wall{s*1011,0,-1696};
   view.quad(wall-X*179,wall+X*179,wall+X*179+Y*1230,wall-X*179+Y*1230,hex(0x584137));
   orangeTree({s*414,0,-1410},1.11f,33+int(s));
   for(int i=0;i<4;++i){
    float z=588-570*i;
    W a{831*s,0,z};
    arch(a-Z*285,Z,X*(-s),452,570,58,1300,rust,s<0?.77f:1.028f);
    column(a,452,44);
    if(i==3)column(a-Z*570,452,44);
    W b{1163*s,0,z-285};
    facadeDetail(b,578,Z,X*(-s));
   }
   orangeTree({s*915,0,-448},1.18f,44+int(s));
  }
  for(int i=-2;i<=2;++i){
   W origin{float(i*758),0,-2810};
   arch(origin,X,Z,385,758,61,1216,hex(0xb37047),.81f);
   column(origin-X*379,385,43);
  }
  // The upper cornice, horizontal tiles and each inset stone are meshes.
  for(float y:{956.f,969.f,989.f,1017.f}){
   W p{-845,y,-1679};
   view.quad(p,p+X*1690,p+X*1690+Y*10,p+Y*10,y<960?ceramic:bone);
  }
  for(int i=0;i<48;++i){
   W p{-823+i*35.f,995,-1674};
   view.quad(p-X*15,p+Y*14,p+X*15,p-Y*14,i%2?rust:ceramic);
  }
  // Sky between the galleries. The inverted half of the same projection
  // supplies the far background for the water reflection.
  for(int j=0;j<view.height;++j)for(int i=0;i<view.width;++i){
   V p=view.image.pt(i,j);
   int k=j*view.width+i;
   C &c=view.image(i,j);
   if(!view.depth[k])c=mix(C{.424,.706,.805},C{1.08,.931,.732},ss(-75,384,p.y));
   else{
    float grain=noise(.026f*p.x,.036f*p.y)+.48f*noise(.27f*p.x,.33f*p.y);
    c*=.956f+.071f*grain;
   }
   float glow=exp(-sq((p.x-391)/560)-sq((p.y-74)/434));
   c=mix(c,C{1.21,.99,.687},.331f*glow);
  }
  view.image.blur(max(1,int(2.1f*view.scale)),2);
 }
};
float turnAngle(float time){
 float x=sat((time-1.5f)/3.f);
 constexpr float e=.118f;
 float a=x<e?.5f*x*x/e:x>1-e?1-e-.5f*sq(1-x)/e:x-.5f*e;
 return 2*TAU*a/(1-e);
}
struct Dancer{
 Canvas& pic;
 float t,spin,flare,raise,release,swing,lift,tiltBody,shoulders,head;
 W pelvis;
 Dancer(Canvas& image,float time):pic(image),t(time){
  spin=turnAngle(t);
  flare=ss(1.54f,2.41f,t)*ss(5.495f,4.06f,t);
  raise=ss(.06f,1.48f,t);
  release=ss(4.16f,5.795f,t);
  swing=sin(spin+.21f)*flare;
  lift=10*ss(1.58f,1.96f,t)*ss(4.65f,4.19f,t)-12*exp(-sq((t-1.45f)/.236f))-12*exp(-sq((t-4.46f)/.217f))+2.5f*sin(2.89f*t);
  tiltBody=.055f*(1-raise)+.038f*swing-.026f*release;
  shoulders=spin+.133f*sin(spin)+.24f*(1-raise)-.105f*ss(4.49f,5.06f,t)*(1-release);
  head=spin-.55f*sin(spin)+.141f*(1-raise);
  pelvis={-9+14*swing,349+lift,0};
 }
 W body(W point)const{return pelvis+yaw(roll(point-Y*349,tiltBody),shoulders);}
 W face(W local)const{
  W center=body({0,633,5});
  float bow=.124f*(1-raise)+.087f*exp(-sq((t-4.65f)/.37f))-.039f*sin(t*2.1f);
  return center+yaw(roll(pitch(local,bow),tiltBody*.75f-.065f*cos(t*1.66f)),head);
 }
 template<class R>
 void shaped(W a,W b,R radius,C color,Kind material,int seg=16){
  W d=unit(b-a),u=unit(cross(d,abs(d.z)<.89f?Z:X)),v=cross(u,d);
  pic.grid(seg,13,[&](float x,float y){
   return mix(a,b,y)+(u*sin(x*TAU)+v*cos(x*TAU))*radius(y);
  },[&](float,float,W p,W n){return lightAt(color,n,material,p);});
 }
 void legs(){
  float balance=ss(.73f,1.98f,t)*ss(5.1f,4.24f,t);
  for(float s:{-1.f,1.f}){
   W hip=pelvis+yaw({s*36,0,0},spin);
   float rise=s<0?.49f*balance:balance;
   float footYaw=spin+s*(.23f+.41f*(1-balance));
   W toe=s<0?W{-8,0,18}:W{-8,0,18}+yaw({98-50*balance,47*balance,16-76*balance},spin);
   auto shoe=[&](W q){return toe+yaw(pitch(q,rise*.71f),footYaw);};
   W ankle=shoe({0,43,-40});
   W axis=unit(ankle-hip);
   float length=len(ankle-hip);
   W forward=yaw({s*.36f,0,1},spin);
   W bend=unit(forward-axis*dot(forward,axis));
   W knee=mix(hip,ankle,.49f)+bend*sqrt(max(81.f,sq(162.f)-sq(length*.5f)));
   shaped(hip,knee,[](float v){return 34-15*v+3.2f*sin(TAU*v);},skin,SKIN,20);
   pic.ball(knee,18.89f,skin,SKIN,19);
   shaped(knee,ankle,[](float v){return 17.6f-7.1f*v+6.6f*exp(-sq((v-.31f)/.215f));},skin,SKIN);
   pic.ball(ankle,11.1f,skin,SKIN);
   W u=shoe({1,0,0})-toe,v=shoe({0,1,0})-toe,w=shoe({0,0,1})-toe;
   W toeUp=s<0?Y:v,toeForward=s<0?yaw(Z,footYaw):w;
   pic.sphere(toe+toeUp*10.4f,u*17,toeUp*10.4f,toeForward*23.5f,wine,SATIN,26);
   pic.sphere(shoe({0,32,-36}),u*13,v*10,w*15,wine,SATIN,20);
   pic.rod(shoe({0,2,-44}),shoe({0,30,-43}),4.3f,6.4f,wine,SATIN);
   pic.rod(shoe({0,15,-19}),shoe({0,32,-36}),13,12.5f,skin,SKIN);
   pic.rod(shoe({0,36,-39}),shoe({0,42,-39}),12.4f,12.8f,gold,METAL);
   pic.sphere(toe+toeUp*15-toeForward*3,u*17,toeUp*7.2f,toeForward*3,gold,METAL,17);
  }
 }
 void torso(){
  struct Section{float y,x,z,d;};
  static const Section sections[]={
   {340,74,49,-1},{368,63,43,-1},{402,50,34,0},{426,46,33,0},{459,53,39,2},
   {477,58,44,6},{494,65,50,10},{511,68,47,10},{524,70,37,5},{538,77,34,1},
   {546,76,32,0},{554,68,28,0},{561,41,24,0},{568,25,19,0},{583,19,19,1},{610,20,21,4}
  };
  auto contour=[&](float a,float y,float pad){
   int j=0;while(j<14&&y>sections[j+1].y)++j;
   auto low=sections[j],high=sections[j+1];
   float v=sat((y-low.y)/(high.y-low.y));
   float d=mix(low.d,high.d,v),x=mix(low.x,high.x,v),z=mix(low.z,high.z,v);
   return body({sin(a)*(x+pad),y,d+cos(a)*(z+pad)});
  };
  pic.grid(70,39,[&](float u,float v){return contour(u*TAU,340+270*v,0);},
   [&](float,float,W p,W n){return lightAt(skin,n,SKIN,p);});
  auto neck=[&](float a){return 532-32*sq(sq(cos(a)))+8*sq(sin(a*3.f));};
  pic.grid(129,37,[&](float u,float v){
   float a=u*TAU;
   return contour(a,mix(338.f,neck(a),v),2.9f+1.29f*sin(a*21+v*3));
  },[&](float u,float v,W p,W n){
   float thread=.84f+.19f*sq(cos(31*u*TAU+.85f*sin(v*8)));
   return lightAt(ruby*thread,n,SATIN,p);
  });
  pic.pipe(9,129,[&](float u){return contour(u*TAU,neck(u*TAU),4.2f);},2.14f,gold,METAL);
  for(float y:{415.f,430.f})pic.pipe(8,90,[&](float u){return contour(u*TAU,y,5.2f);},2.6f,gold,METAL);
  for(int k=0;k<23;++k){
   float u=TAU*k/23;
   pic.ball(contour(u,422,5.1f),k?2.88f:6.1f,gold,METAL,10);
  }
  pic.pipe(6,85,[&](float u){float a=u*TAU;return contour(a,552-31*sq(sat(cos(a))),1.88f);},1.37f,gold,METAL);
  pic.ball(contour(0,516,3.7f),5.1f,gold,METAL,13);
  pic.ball(contour(0,516,7.5f),3.5f,ruby,SATIN,10);
 }
 void hand(W wrist,W along,W outward,float sign){
  W side=unit(cross(along,outward));
  W palm=unit(cross(side,along));
  float open=.08f+.08f*sin(3.7f*t+sign)+.56f*release;
  W thumb=side*(sign<0?1.f:-1.f);
  pic.sphere(wrist+along*14,side*11.6f,along*18,palm*6.4f,skin,SKIN,16);
  for(int i=0;i<4;++i){
   float u=i-1.5f;
   W base=wrist+along*(25.f-abs(u))+thumb*(u*5.05f);
   float l=i==0?19.f:i==1?24.f:i==2?27.f:24.f;
   W d=unit(along+thumb*(u*(.044f+.181f*open))+palm*(.17f-.25f*open));
   W j=base+d*(l*.53f);
   W d2=unit(d-palm*(.35f-.27f*open+.08f*u));
   W tip=j+d2*(l*.46f);
   pic.rod(base,j,2.46f,2.27f,skin,SKIN,8);
   pic.ball(j,2.25f,skin,SKIN,8);
   pic.rod(j,tip,2.21f,1.54f,skin,SKIN,8);
   pic.ball(tip,1.71f,skin,SKIN,8);
   pic.ball(tip+palm*1.14f,1.17f,ruby,SATIN,7);
  }
  W start=wrist+along*8+thumb*6;
  W middle=start+thumb*9+along*7;
  pic.rod(start,middle,4.6f,3.4f,skin,SKIN);
  pic.ball(middle,3.4f,skin,SKIN);
  pic.rod(middle,middle+thumb*(6+5*open)+along*8,3.4f,2.1f,skin,SKIN);
 }
 // A single sweep through the elbow, with a tangent-continuous fillet where
 // the upper arm and forearm meet. Radius varies along both bones.
 void armVolume(W root,W elbow,W wrist){
  W a=mix(root,elbow,.829f),b=mix(elbow,wrist,.19f);
  auto bone=[&](float q){
   if(q<.425f)return mix(root,a,q/.425f);
   if(q>.588f)return mix(b,wrist,(q-.588f)/.412f);
   float k=(q-.425f)/.163f;
   return mix(mix(a,elbow,k),mix(elbow,b,k),k);
  };
  pic.grid(23,45,[&](float u,float q){
   W center=bone(q);
   W d=unit(bone(q+.001f)-bone(q-.001f));
   W r=unit(cross(d,yaw(Z,shoulders))),n=cross(r,d);
   float radius=mix(20.4f,12.65f,ss(.03f,.48f,q))+2.6f*exp(-sq((q-.21f)/.135f));
   radius+=2.41f*exp(-sq((q-.642f)/.113f))-4.16f*ss(.71f,1,q);
   return center+(r*sin(u*TAU)+n*cos(u*TAU)*.946f)*radius;
  },[&](float,float q,W p,W n){
   float occlusion=ss(.224f,.116f,q)*.153f+exp(-sq((q-.521f)/.035f))*.043f;
   return lightAt(skin*(1-occlusion),n,SKIN,p);
  });
 }
 void arms(){
  for(float sign:{-1.f,1.f}){
   float delay=sign<0?.08f:-.03f;
   float rise=ss(.1f+delay,1.55f+delay,t);
   float open=ss(4.05f-delay,5.43f-delay,t);
   float lower=ss(1.78f,2.58f,t)*ss(4.03f,3.3f,t);
   float u=mix(.48f+.13f*sign,2.418f+.035f*sign,rise)-lower*(sign<0?.798f:.14f)+.092f*swing;
   float v=mix(.066f,3.81f,rise)-lower*(sign<0?1.57f:.07f)+.083f*sin(t*3.42f);
   u=mix(u,1.18f+.109f*sign,open);
   v=mix(v,1.86f+.12f*sign,open);
   W root=body({sign*76,544,1});
   float z=.11f+.15f*sign*sin(t*2.37f)*flare;
   auto direction=[&](float a,float depth){return yaw(unit(W{sign*sin(a),-cos(a),depth}),shoulders);};
   W elbow=root+direction(u,z)*126;
   W wrist=elbow+direction(v,.22f+z)*108;
   pic.ball(root,21.6f,skin,SKIN,20);
   armVolume(root,elbow,wrist);
   pic.ball(wrist,8.6f,skin,SKIN,16);
   for(float x:{.814f,.906f,.962f})pic.rod(mix(elbow,wrist,x),mix(elbow,wrist,x+.031f),11.6f,11.3f,gold,METAL,18);
   W w=unit(elbow-root),ax=unit(cross(w,yaw(Z,shoulders))),ay=cross(ax,w);
   // A small pleated sleeve turns with the deltoid.
   for(int k=0;k<2;++k){
    pic.grid(79,7,[&](float a,float b){
     float lam=a*TAU,r=22.8f+(9+3.8f*sin(lam*11))*b;
     return root+w*(6+14*k+b*23)+(ax*sin(lam)+ay*cos(lam))*r;
    },[&](float,float v,W pos,W n){return v>.92f?lightAt(gold,n,METAL):lightAt(ruby,n,SATIN);});
   }
   float wristAngle=v+.12f*sin(t*3+sign)+.37f*rise*(1-open)-.37f*open;
   W normal=yaw({0,.1f,1},shoulders);
   hand(wrist,direction(wristAngle,.25f),normal,sign);
  }
 }
 void portrait(){
  auto dimensions=[](float y){
   float a=sqrt(max(.00001f,1-sq(y/48)));
   return V{a*(32.8f+3.1f*ss(-24,2,y)),a*35.9f};
  };
  auto surface=[&](float x,float y,float bump=0.f){
   V r=dimensions(y);
   float z=r.y*sqrt(max(0.f,1-sq(x/max(.01f,r.x))));
   z+=8.2f*exp(-sq(x/4.7f)-sq((y+9)/11.2f));
   z+=1.67f*exp(-sq(x/10)-sq((y+20)/8));
   return face({x,y,z+bump});
  };
  pic.grid(85,65,[&](float u,float v){
   float a=u*TAU,y=(v-.5f)*95.97f;
   V r=dimensions(y);
   float x=r.x*sin(a);
   if(cos(a)>0)return surface(x,y);
   return face({x,y,r.y*cos(a)});
  },[&](float u,float v,W p,W n){
   float a=u*TAU,y=(v-.5f)*96;
   float x=dimensions(y).x*sin(a);
   float blush=exp(-sq((abs(x)-19)/9)-sq((y+11)/6))*sat(cos(a));
   float occlusion=.16f*exp(-sq((y+14)/3.78f)-sq(x/6.65f))+.13f*exp(-sq((y-7)/3.51f)-sq((abs(x)-13)/10));
   return lightAt(mix(skin,C{.924,.282,.197},.57f*blush)*(1-occlusion),n,SKIN,p);
  });
  C lash=hex(0x25121a);
  for(float s:{-1.f,1.f}){
   auto eye=[&](float v,float y,float pad){return surface(s*(13.5f+v*8.37f),2.36f+v*1.36f+y,pad);};
   float blink=1-.96f*exp(-sq((t-1.23f)/.059f))-.94f*exp(-sq((t-4.84f)/.071f));
   pic.grid(19,3,[&](float a,float b){float u=2*a-1;
    return eye(u,(b-.42f)*4.3f*(1-u*u)*blink,1.2f);
   },[&](float,float,W,W){return C{.91,.779,.646};},false);
   W iris=eye(-.12f,.26f,1.7f);
   W dx=yaw(X,head),dz=yaw(Z,head);
   pic.sphere(iris,dx*2.25f,Y*(2.23f*blink),dz*1.36f,lash,HAIR,11);
   pic.ball(iris+Y*1.2f+dz*1.35f,.62f,white,METAL,8);
   pic.pipe(7,18,[&](float u){float a=u*2.21f-1;
    return eye(a,2.43f*(1-a*a)*blink+3.71f*ss(.72f,1.38f,a),2.2f);
   },1.1f,lash,HAIR);
   pic.pipe(7,18,[&](float u){return eye(2.18f*u-1.07f,7.3f+1.84f*sin(PI*u),1.2f);},1.23f,hair,HAIR);
   pic.ball(surface(s*2.97f,-12.7f,1.47f),.63f,hex(0x6e382e),SKIN,8);
   W ear=face({34.9f*s,-1,1});
   pic.sphere(ear,dx*5,Y*9,dz*4.5f,skin,SKIN,14);
   W pin=face({37.3f*s,-8,4});
   W jewel=pin-Y*18+yaw(X,head)*s*(2.4f+6*flare)+yaw(Z,head)*(2.51f*sin(5.1f*t+2*s));
   pic.ball(pin,3.7f,gold,METAL);
   pic.rod(pin,jewel,1.02f,.8f,gold,METAL);
   pic.sphere(jewel,dx*3.77f,Y*6.32f,dz*4.4f,gold,METAL,14);
  }
  pic.grid(34,6,[&](float u,float v){
   float x=(u-.5f)*21;
   float y=-20.6f+.026f*x*x+(v-.5f)*(5.84f+1.42f*cos(x*.81f))*(1-sq(x/10));
   return surface(x,y,1.61f+1.01f*sin(v*PI));
  },[&](float,float v,W,W){return mix(hex(0xdd433d),wine,v);},false);
  pic.pipe(5,16,[&](float v){float x=(v-.5f)*19;return surface(x,-20.6f+.026f*x*x,2.75f);},.54f,wine,SATIN);
  // Radially combed hair and a rose pinned beside the bun.
  pic.grid(131,24,[&](float u,float v){
   float a=TAU*u,limit=28-66*ss(.84f,-.78f,cos(a))+3.7f*abs(sin(2*a));
   float y=mix(limit,50.8f,v);
   float r=sqrt(max(.001f,1-sq(y/51)));
   float x=r*(39+1.3f*sin(39*a+v*3));
   return face({x*sin(a),y,x*cos(a)-1.1f});
  },[&](float u,float,W p,W n){return lightAt(hair*(.87f+.41f*sq(sin(u*231))),n,HAIR,p);});
  W bun=face({0,22,-41});
  pic.sphere(bun,yaw(X,head)*34,Y*28,yaw(Z,head)*29,hair,HAIR,34);
  W rose=face({-34,25,3});
  for(int i=0;i<19;++i){
   float a=2.39996f*i;
   W axis=yaw({-.69f,0,.724f},head),width=yaw({.724f,0,.69f},head);
   pic.grid(9,5,[&](float x,float v){
    float l=(x-.5f)*1.87f;
    float r=(2+.46f*i)+v*(3.1f+.36f*i)*(1-sq(l));
    W d=width*cos(a+l)+Y*sin(a+l);
    return rose+d*r+axis*(5+4*v-.21f*i+2.3f*sin(v*PI));
   },[&](float,float v,W p,W n){return lightAt(mix(wine,C{.97,.069,.033},v),n,PETAL,p);},false);
  }
 }
 // Each tier is a separate swept surface. The bottom of a flounce
 // extends over the tier below and carries two bands of metallic braid.
 void dress(){
  float settle=max(0.f,t-4.31f);
  float retained=sin(10*settle)*exp(-2.87f*settle);
  float f=flare+.078f*retained;
  auto panel=[&](float tier,float u,float row,float outer){
   float a=TAU*u,v=(tier+row*1.17f)/6.f;
   float angle=a+turnAngle(t-.217f*v)+.135f*retained*v;
   float fold=sin(13*a-1.78f*v+.26f*sin(4.31f*t+4*a))+.245f*sin(19*a+v*4.29f)+.21f*sin(7*a-v*3.5f);
   float small=sin(26*a+3.24f*row+t*.7f+tier*1.033f);
   float wave=sin(4*a+v*3.57f+1.771f*t)+.42f*sin(7*a+3.1f*t)+.26f*sin(2*a-t*2.03f);
   float rest=49+71*v+91*v*v+8*v*sin(4*a+.84f*t);
   float spread=52+389*v;
   float r=mix(rest,spread,f)+v*(14-7*f)*fold+(11+v*17+7.4f*small)*row*row+outer*(1-.57f*f);
   float sweep=exp(-sq((t-4.68f)/.65f));
   float y=415-329*v+195*f*v+23*(1-f)*sq(v)*sat(cos(angle));
   y+=(1-f)*(9.1f+4.1f*v)*v*sin(9*a+2.14f*v-.91f*t);
   y+=v*(3.24f+26*f+11*sweep)*wave+sq(v)*(3.17f+12*f)*fold+row*row*(3.2f+6.83f*f)*small;
   y+=outer*.73f*f+6.2f*v*sin(a+3.18f*t);
   return pelvis+W{r*sin(angle),y-349,r*cos(angle)};
  };
  // Continuous bias-cut lining under the six independent flounces.
  pic.grid(399,63,[&](float u,float v){
   return panel(6.04f*v,u,0,-7.1f)-Y*(6*flare);
  },[&](float,float,W p,W n){return lightAt(wine*.68f,n,SATIN,p);},true,true);
  for(int k=0;k<6;++k){
   pic.grid(472,14,[&](float u,float v){return panel(k,u,v,0);},
    [&](float u,float v,W p,W n){
     float red=.454f+.25f*ss(.09f,.65f,v)+.057f*sin(u*TAU*13+k);
     C c=mix(wine,ruby,red)*(.577f+.423f*ss(.05f,.56f,v));
     return lightAt(c,n,SATIN,p);
    },true,true);
   for(float v:{.849f,.987f}){
    pic.grid(516,3,[&](float u,float h){return panel(k,u,v-(v<.9f?.021f:.061f)*(1-h),1.54f);},
     [&](float,float vv,W p,W n){return lightAt(gold*(.76f+.26f*sin(PI*vv)),n,METAL,p);},true,true);
   }
   for(int j=0;j<82;++j){
    W p=panel(k,j/82.f,.751f+.03f*cos(j*PI),1.7f);
    pic.ball(p,1.48f,gold,METAL,6);
   }
  }
 }
 void petals(){
  Dice random{89540};
  for(int i=0;i<156;++i){
   float a=random()*TAU,r=random(178,671);
   float birth=random(1.24f,3.45f),end=random(4.54f,5.84f);
   float age=sat((t-birth)/(end-birth));
   float zeta=ss(0,.261f,age)*ss(1,.67f,age);
   float phase=a+(5.09f+r*.0013f)*(age-.092f*sin(TAU*age))+random(.39f,1.21f)*sin(PI*age);
   float h=random(295,796)*powf(max(.0f,sin(age*PI)),.85f);
   float size=random(6.7f,14.9f);
   float dist=r+97*age+35*zeta*sin(9*age+1.54f*a);
   W center{dist*sin(phase),4+h,dist*cos(phase)};
   float twist=phase+age*10;
   C ink=mix(ruby,C{1,.161,.196},random());
   auto orient=[&](W p){return yaw(pitch(roll(p,zeta*(.49f+2.28f*sin(a+15*age))),zeta*(1.33f+.98f*sin(13*age+a))),twist);};
   pic.grid(11,4,[&](float u,float v){
    float x=(u-.5f)*2,z=(v-.5f)*2;
    float e=sqrt(max(.0001f,1-x*x));
    W p={size*x,size*(.25f*z*z+.24f*x*x+.12f*x),size*e*.73f*z};
    return center+orient(p);
   },[&](float,float,W p,W n){return lightAt(ink,n,PETAL,p);},false);
  }
 }
 void draw(){legs();torso();arms();portrait();dress();petals();}
};
struct Court{
 Canvas background;
 Court(int w,int h):background(w,h){Palace{background}.draw();}
// Screen-space velocity follows the derivative of the world-space turn
 // around the planted toe. Sample only adjacent fragments on the dress,
 // leaving the face, hands, petals and column silhouettes sharp.
 C shutter(const Canvas& dancer,int k,V p,float omega){
  C c=dancer.image.data[k];
  if(omega<=.1f)return c;
  float d=dancer.depth[k],y=(p.y-540)*d/fp;
  float height=cameraY-(y*ca+d*sa);
  if(height<159||height>418||c.r<.16f||c.b>.23f)return c;
  float z=cameraZ-(d*ca-y*sa),x=(p.x-960)*d/fp+9;
  V speed{(fp*z-(p.x-960)*x*ca)/d,-x*(fp*sa+(p.y-540)*ca)/d};
  V delta=speed*(omega*.0023f);
  float radius=len(delta);
  if(radius<.56f)return c;
  delta*=min(1.f,5.f/radius);
  C sum=c;float count=1;
  for(int j=-5;j<=5;++j){
   if(!j)continue;
   V q=p+delta*(j*.2f);
   V px=dancer.image.px(q);
   int idx=std::clamp(int(px.y+.5f),0,dancer.height-1)*dancer.width+std::clamp(int(px.x+.5f),0,dancer.width-1);
   if(abs(dancer.depth[idx]-d)>95)continue;
   float w=1-.028f*j*j;
   sum+=dancer.image.at(q)*w;count+=w;
  }
  return sum/count;
 }
 C floor(V screen,float t,const Canvas& dancer){
  W p=floorPoint(screen);
  float grass=noise(.021f*p.x,.023f*p.z);
  float scale=172;
  float x=p.x/scale,z=p.z/scale;
  int i=std::floor(x),j=std::floor(z);
  V tile{fract(x)-.5f,fract(z)-.5f};
  float a=abs(tile.x),b=abs(tile.y),edge=max(a,b);
  float line=ss(.481f,.498f,edge);
  float star=min(edge,.707f*(a+b));
  C base=((i+j)&1)?C{.796,.611,.414}:C{.91,.772,.546};
  if((i+j)&1){
   if(star<.35f)base=mix(hex(0x427976),hex(0x387178),ss(.19f,.21f,star));
   if(star<.17f)base=sandstone;
   if(star<.061f)base=ceramic;
  }else{
   if(star<.276f&&star>.241f)base=rust;
   if(a+b>.727f)base=ceramic;
  }
  base=mix(base,hex(0x856a55),line);
  base*=.927f+.112f*grass+.045f*rand2(i,j);
  float ray=(p.x+831)*1.79f;
  float hit=p.z+ray*.49f;
  float side=abs(fract((588-hit)/570)-.5f)*570;
  float sun=ss(241,209,len(V{side,max(0.f,ray-452)}));
  sun=max(sun,ss(1081,1131,ray));
  sun*=ss(-1650,-1030,p.z);
  float shade=.51f+.57f*sun;
  for(float a:{-1.f,1.f})for(int k=0;k<=4;++k){
   V q{p.x-a*831,p.z-(588-570*k)};
   float v=sat(dot(q,V{.0022f,-.00194f}));
   V b=q-V{252,-221}*v;
   shade*=.52f+.48f*ss(46,69,len(b));
  }
  float pool=noise(x*.7f-t*.26f,z*.96f);
  shade*=.89f+.12f*pool;
  // Soft directional penumbra, moving as the skirt opens and closes.
  float flare=ss(1.55f,2.38f,t)*ss(5.59f,4.13f,t);
  float width=196+226*flare;
  float s=sq((p.x-158)/width)+sq((p.z+125)/width);
  shade*=1-.5f*ss(1.42f,.73f,s)-.22f*exp(-sq(p.x/107)-sq(p.z/61));
  base*=shade;
  base=mix(base,C{.424,.451,.386},ss(-1083,-2285,p.z)*.89f);
  float r=len(V{p.x+8,p.z-18});
  float ring=0;
  for(float birth:{.32f,1.32f,2.16f,3.02f,3.78f,4.47f,5.03f}){
   float age=t-birth;
   if(age<0||age>2.2f)continue;
   float phase=r-281*age;
   ring+=exp(-sq(phase/52))*sin(phase*.177f)*ss(2.2f,.16f,age)*ss(0,.121f,age);
  }
  float grains=noise(p.x*.018f+t*.62f,p.z*.059f+1.01f*t)-.5f;
  float fine=noise(p.x*.07f-t*.89f,p.z*.126f+t*1.25f)-.5f;
  float ripple=ring+.28f*grains+.128f*fine;
  float dy=ripple*18.4f;
  V q=screen+V{ripple*7.8f,dy};
  V pixel=dancer.image.px(q);
  int k=std::clamp(int(pixel.y+.5f),0,dancer.height-1)*dancer.width+std::clamp(int(pixel.x+.5f),0,dancer.width-1);
  bool mirror=dancer.depth[k]<0;
  C reflected=mirror?dancer.image.at(q):background.image.at(q);
  float l=mirror?.77f:.453f;
  C c=mix(base,reflected,l);
  c=mix(c,C{.347,.481,.427},ss(-1859,-3968,p.z)*.81f);
  c+=C{1.11,.884,.537}*(.19f*ring+.129f*ss(.282f,.51f,fine)*sat(grains+.59f));
  return c;
 }
 void render(Image& output,float t){
  Canvas dancer(background.width,background.height);
  Dancer scene(dancer,t);
  scene.draw();
  Image picture=dancer.image;
  float omega=(turnAngle(t+.001f)-turnAngle(t-.001f))/.002f;
  for(int j=0;j<dancer.height;++j)for(int i=0;i<dancer.width;++i){
   int k=j*dancer.width+i;
   V p=dancer.image.pt(i,j);
   C c;
   if(dancer.depth[k]>0){
    c=shutter(dancer,k,p,omega);
    auto soften=[](float v){return v>.76f?.76f+.24f*(1-exp(-(v-.76f)/.27f)):v;};
    c={soften(c.r),soften(c.g),soften(c.b)};
   }
   else if(background.depth[k]>0||p.y<282)c=background.image.data[k];
   else c=floor(p,t,dancer);
   c*=1-.121f*sq((p.x-960)/980)-.081f*sq((p.y-548)/555);
   picture.data[k]=c;
  }
  for(int j=0;j<output.h;++j)for(int i=0;i<output.w;++i){
   V p=output.pt(i,j),u{output.dx*.25f,output.dy*.25f};
   output(i,j)=(picture.at(p-u)+picture.at(p+u)+picture.at(p+u.perp())+picture.at(p-u.perp()))*.25f;
  }
 }
};
}
void scene(Image& image,float t){
 static Court courtyard(image.w*3/2,image.h*3/2);
 courtyard.render(image,t);
}
