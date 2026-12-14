#pragma once
#include "wings.h"
namespace sea {
float frac(float a){return a-std::floor(a);}
float noise(float x,float y){
 int ix=(int)std::floor(x),iy=(int)std::floor(y);
 float dx=x-ix,dy=y-iy;dx=dx*dx*(3-2*dx);dy=dy*dy*(3-2*dy);
 unsigned id=57u*ix+13127u*iy;
 return mix(mix(rnd(id),rnd(id+57),dx),mix(rnd(id+13127),rnd(id+13184),dx),dy);
}
float cloud(float x,float y){
 return .5f*noise(x,y)+.263f*noise(x*2.12f+12,y*2.045f)+.142f*noise(x*3.93f,y*4.21f)+.072f*noise(x*8.3f,y*7.91f)+.035f*noise(x*16.38f,y*16.5f);
}
V along,away;
float seaLevel=-.914f,azSun;
V place(float x,float y,float depth){
 return V(cam.eye.x,y,cam.eye.z)+along*x+away*depth;
}
// Three receding colours of coastline, a few crags breaking the surface.
void crag(V p,float r,float h,int seed,float haze,bool green){
 const int n=15;
 V a=mix(V(113,116,150),V(217,161,136),haze);
 V b=mix(V(75,98,129),V(198,154,147),haze);
 V top=mix(V(79,111,116),V(220,159,128),haze);
 if(!green)top=a*1.08f;
 int start=verts.size();
 for(int i=0;i<=5;++i)for(int k=0;k<n;++k){
  int id=seed*41+k;
  float u=k*tau/n;
  float s=(1+.19f*randc(id))*(1-i/9.f+.109f*randc(id+i*171))*sstep(5,3,i);
  float level=i==5?1.f:i*.237f;
  V q=p+(along*cos(u)+away*sin(u)*.8f)*(r*s)+Y*(h*(level+.049f*randc(id+i*432)));
  V color=mix(a,b,.5f+.5f*cos(u));
  if(i>=4&&green)color=top;
  color= mix(color, V(246,182,132), .23f*sstep(.44f,1.f,-cos(u))*sstep(1,4,i));
  vert(q,{},color*(.956f+.086f*rnd(id)),emissive);
 }
 strip(start,5,n,true);
}
void scenery(){
 along=cam.rt;away=cross(Y,along);azSun=(-.328f-.058f*sstep(-.4f,4.2f,act.t))*cam.w/cam.lens;
 float tx=act.road;
 for(int layer=0;layer<3;++layer){
  float D=121.f-36*layer;
  for(int i=0;i<29;++i){
   int id=i*23+layer;
   float x=D*(.038f+.088f*layer+.0157f*i)+8-tx*.595f;
   float h=D*(.019f+.085f*sstep(-.18f,.4f,i*.0157f))*(.67f+.33f*noise(i*.247f,layer+27))*sstep(-4,9,i);
   if(layer==0)h*=1.31f;
   if(layer==2)h*=.616f;
   V root=place(x,seaLevel,D+randc(id)*1.78f);
   crag(root,D*(.019f+.018f*rnd(id)),h,id,1-.356f*layer,layer>0);
  }
 }
 // The headland and lantern tower sit well beyond the rider.
 float D=42,center=.253f*D+6.12f-.223f*tx;
 V island=place(center,seaLevel,D);
 for(int i=0;i<45;++i){
  float d=randc(73*i+334)*5.2f;
  float h=(1-sq(d/5.7f))*(1.395f+.346f*rnd(i));
  crag(island+along*d+away*randc(i*371),.72f+rnd(i)*.77f,h,1295+i,.115f,true);
 }
 V base=island+Y*1.41f;
 V sand(245,206,164),red(192,79,55),steel(71,87,113);
 auto tower=[&](float y0,float y1,float r0,float r1,V tint){
  int first=verts.size();int n=24;
  for(int i=0;i<=1;++i)for(int k=0;k<n;++k){
   float a=k*tau/n;
   V n=along*cos(a)+away*sin(a);
   V c=mix(tint,V(108,106,134),.8f*sstep(-1,.55f,cos(a)));
   vert(base+Y*(i?y1:y0)+n*(i?r1:r0),{},c,emissive);
  }
  strip(first,1,n,true);
 };
 tower(0,.87,.402,.343,sand);
 tower(.87,1.39,.343,.311,red);
 tower(1.39,2.32,.312,.256,sand);
 tower(2.32,2.48,.27,.374,steel);
 tower(2.48,2.563,.374,.372,steel);
 tower(2.563,2.94,.232,.232,V(254,189,98));
 tower(2.94,3.03,.312,.314,steel);
 tower(3.03,3.263,.314,.027,red);
 tower(3.263,3.495,.015,.012,steel);
 for(int k=0;k<8;++k){
  V d=along*cos(k*pi/4)+away*sin(k*pi/4);
  rod(base+d*.232f+Y*2.546f,base+d*.232f+Y*2.952f,.018f,steel,emissive,6);
 }
 for(int i=0;i<2;++i){
  V p=base+Y*(.542f+1.215f*i)-away*(.384f-.084f*i);
  box(p,along*.048f,Y*.104f,away*.025f,steel,emissive);
 }
 for(int k=0;k<13;++k){
  V p=base+along*(.48f+2.34f*rnd(234+k))+Y*.095f+away*randc(k*338);
  float h=.284f+.398f*rnd(k+22);
  ball(p+Y*h*.53f,{.131f,h,.131f},V(51,91,104)*(1+.255f*rnd(k*321)),emissive,9,9);
 }
 V hut=base+along*.74f;
 box(hut,along*.454f,Y*.354f,away*.447f,sand*.87f,emissive);
 box(hut+Y*.362f,along*.515f,Y*.065f,away*.485f,red*.89f,emissive);
 // Whitewashed keepers' houses and ochre pitched roofs among the cypresses.
 for(int i=0;i<8;++i){
  float d=.56f+i*.413f;
  V p=island+along*d+Y*(1.631f-.090f*d*d)+away*(-1.21f+.32f*randc(432+i));
  float w=.185f+.119f*rnd(138+i),h=.144f+.173f*rnd(i*47);
  box(p,along*w,Y*h,away*.21f,sand*(.83f+.145f*rnd(i+85)),emissive);
  for(int s:{-1,1}){
   box(p+Y*(h+.061f)+along*(w*s*.51f),along*(w*.593f*s)-Y*.086f,Y*.026f,away*.257f,red*(.87f+.12f*rnd(i)),emissive);
   box(p+along*(w*.5f*s)-away*.216f+Y*.054f,along*.036f,Y*.046f,away*.007f,steel,emissive);
  }
 }
 for(int i=0;i<86;++i){
  float u=randc(i+730)*6.98f;
  V p=island+along*u-away*(2.162f+.751f*randc(i*137));
  float w=.059f+.286f*rnd(i*17);
  float t=act.t*2.11f+u*.91f;
  p+=Y*(.018f+.006f*sin(t));
  ball(p,{w*(.81f+.21f*sin(t)),.014f+.009f*cos(t),.13f},V(189,208,198),emissive,7,5);
 }
 // Tiny white sails and a moving flock, placed in the quieter swath of water.
 for(int j=0;j<3;++j){
  float z=j==0?31.f:j==1?46.f:35.f;
  float x=z*(j==0?-.293f:j==1?-.19f:-.125f)-tx*.281f;
  V p=place(x,seaLevel,z);
  float sz=j==0?1.273f:j==1?.701f:.854f;
  V hull(96,108,119);
  auto sail=[&](V p,V a,V b,V c,V col){
   int s=verts.size();vert(p+a,{},col,emissive);vert(p+b,{},col*.87f,emissive);vert(p+c,{},col,emissive);tri(s,s+1,s+2);
  };
  sail(p,Y*(sz*1.29f),Y*.133f-along*.016f,Y*.171f-along*(.39f*sz),V(252,226,177));
  sail(p,Y*(sz*1.14f),Y*.116f+along*.034f,Y*.148f+along*(.294f*sz),V(236,182,146));
  ball(p+Y*.057f,{.431f,.066f,.219f},hull,emissive,15,8);
  rod(p,p+Y*(sz*1.32f),.009f,hull,emissive,6);
  for(int k=0;k<5;++k){
   V q=p-along*(.137f*k)-away*(.069f*k);
   ball(q+Y*.017f,{.223f,.009f,.028f},V(216,218,205),emissive,7,5);
  }
 }
 for(int j=0;j<5;++j){
  float x=7.38f+.802f*j-1.163f*act.t;
  V p=place(x,4.494f+.531f*randc(j+397)+.269f*sin(.862f*act.t+1.16f*j),27.f+randc(23+j)*3);
  float beat=sin(4.56f*act.t+j*1.38f);
  for(float s:{-1.f,1.f}){
   V wing=along*s*(.167f+.13f*rnd(37+j));
   arc(p,p+wing*.37f+Y*(.094f+.047f*beat),p+wing*.55f+Y*(.08f+.116f*beat),p+wing+Y*(.146f*beat),.016f,V(130,109,117),emissive,7,5,.002f);
  }
 }
}
V sky(float x,float y){
 float sx=x-azSun,sy=y-.076f;
 float dist=sqrt(sx*sx+sy*sy);
 float value=std::exp(-dist*6.244f);
 V c=mix(V(252,174,116),V(66,141,193),sstep(-.032f,.221f,y));
 c+=V(19,19,11)*sstep(.132f,.051f,y);
 float wind=.069f*act.t;
 float u=5.65f*x-.12f*wind+1.35f;
 float v=15.55f*y+.86f*noise(u,.81f);
 float m=cloud(u,v);
 float m2=cloud(u*.744f-17,v*2.31f-.112f*wind);
 float cloud1=sstep(.527f,.701f,m)*(1-sstep(.132f,.226f,y)*.8f);
 float cloud2=sstep(.573f,.699f,m2)*.75f;
 V tint=mix(V(255,211,148),V(215,151,149),sstep(.512f,.736f,m));
 c=mix(c,mix(V(244,202,163),tint,sstep(.031f,.198f,y)),cloud1);
 c=mix(c,V(255,201,154),cloud2*sstep(.18f,.036f,y));
 c+=V(134,63,5)*value+V(145,114,57)*sq(value)*sq(value);
 c+=V(310,305,261)*sstep(.0228f,.0218f,dist);
 c+=V(64,52,29)*std::exp(-55*abs(sy))*value;
 return roll(c);
}
V ocean(V ray,float x){
 float depth=std::min(1000.f,(seaLevel-cam.eye.y)/ray.y);
 V point=cam.eye+ray*depth;
 float u=point.x+act.road,v=point.z;
 float sx=x-azSun;
 float fog=sstep(8,69,depth);
 float fade=sstep(156,19,depth);
 float scale=sqrt(1+sq(depth*.041f));
 float n=noise(u*.67f,v*.964f-act.t*.64f);
 float wave=noise((u+n*.28f)/scale*2.57f,(v-act.t*.41f+n*.122f)/scale*9.5f);
 float rip=noise(u/scale*7,(v+.23f*act.t+n*.09f)/scale*19);
 float crest=(.6f*wave+.4f*rip-.5f)*fade;
 V horizon(138,165,184);
 V color=mix(V(30,120,146),horizon,fog);
 color+=V(29,68,68)*n*fade+V(56,87,94)*crest;
 float glitter=std::exp(-sx*sx*78);
 float cut=sstep(.228f,.409f,crest+.44f*glitter-.183f);
 color=mix(color,V(255,177,93),glitter*(.387f+.282f*fog));
 color+=V(258,164,57)*(cut*glitter);
 color+=V(182,169,138)*(sstep(.252f,.394f,crest)*(.286f+glitter));
 color+=V(82,94,78)*sstep(.731f,.894f,n+crest*.4f)*fade;
 color=mix(color,V(239,190,151),.53f*sstep(95,575,depth));
 return roll(color);
}
V stones(V p,bool wall,bool cap,float width){
 float x=p.x+act.road,z=p.z;
 float row=wall?p.y*1.9f:z*1.74f;
 float joint=frac(row);
 float id=std::floor(row);
 float u=x/(wall?1.535f:1.957f)+id*.357f;
 float edge=frac(u)*1.68f;
 float blem=noise(x*1.025f,z*7.09f+p.y*5.52f)-.5f;
 float grit=noise(x*46.f,83.f*(z+p.y))-.5f;
 float block=rnd(static_cast<int>(std::floor(u))+static_cast<int>(id)*31)-.5f;
 V shade;
 if(wall){
  shade=mix(V(165,116,87),V(184,135,92),p.y/.36f);
  shade=mix(shade,V(109,81,79),sstep(.234f,.284f,p.y));
  if(p.y>.286f)shade=mix(V(178,127,88),V(199,150,104),sstep(.277f,.343f,p.y));
  shade+=V(44,36,29)*sstep(.342f,.363f,p.y);
  if(cap)shade=V(233,181,117);
  shade+=V(25,26,20)*block;
  shade*=.74f+.26f*sstep(.0f,.019f+width,abs(edge));
  shade+=V(20,14,12)*sstep(.02f,.0f,1.68f-edge);
 }else{
  float wash=sstep(-1.71f,-.91f,z);
  shade=mix(V(136,100,87),V(218,159,106),wash);
  shade+=V(18,16,15)*block;
  float off=std::min(edge,1.68f-edge);
  float seam=std::min(joint,1-joint);
  float blend=sstep(.001f,.008f+width,off)*sstep(.001f,.009f+width,seam);
  shade*=.851f+.149f*blend;
  shade+=V(18,14,12)*sstep(.011f+width,.003f,joint);
  V ray=unit(cam.eye-p);
  shade+=V(52,51,30)*std::exp(-45*sq(dot(ray,along)+azSun));
  float shadow=1-sun.light(p,.002f);
  shade=mix(shade,V(106,89,98),.741f*shadow);
  for(V axle:{cycle::front,cycle::rear}){
   float d=p.x-axle.x;
   float s=sq(d/.327f)+sq(z/.068f);
   float contact=1/(1+s);
   shade*=1-.767f*contact-.12f/(1+.38f*s);
  }
 }
 return roll(shade+V(26,23,18)*blem+V(14,14,14)*grit);
}
V backdrop(int i,int j){
 float x=(i+.5f-cam.w*.5f)/cam.lens,y=(cam.h*.5f-j-.5f)/cam.lens;
 V ray=cam.fw+cam.rt*x+cam.up*y;
 if(ray.y>=0)return sky(x,ray.y);
 float width=1.91f/cam.h;
 constexpr float wall=-1.54f,cap=-1.878f,height=.36f;
 V eye=cam.eye;
 if(ray.z<0){
  V front=eye+ray*((wall-eye.z)/ray.z);
  if(front.y<0)return stones(eye-ray*(eye.y/ray.y),false,false,width);
  if(front.y<=height)return stones(front,true,false,width);
  V top=eye+ray*((height-eye.y)/ray.y);
  if(top.z>=cap)return stones(top,true,true,width);
 }
 return ocean(ray,x);
}
}
#include "surf.h"
#include "optics.h"
void coast(){sea::scenery();sea::breaker();}
void finish(){
 vector<V>pixels(buf.span);
 for(int y=0;y<cam.h;++y)for(int x=0;x<cam.w;++x){
  int i=y*cam.w+x;
  V col;int n=0;
  for(int k=0;k<4;++k){
   auto &d=buf.data[k*buf.span+i];
   if(d.z>cam.dist+.92f&&y>cam.h*.49f){
    V ray=cam.fw+cam.rt*((x+.5f-cam.w*.5f)/cam.lens)+cam.up*((cam.h*.5f-y-.5f)/cam.lens);
    float nearDepth=(-1.54f-cam.eye.z)/ray.z;
    if(ray.y<0){
     float farDepth=min((sea::seaLevel-cam.eye.y)/ray.y,99.f);
     float atWall=cam.eye.y+nearDepth*ray.y;
     if(atWall<.36f)farDepth=min(farDepth,nearDepth);
     if(d.z>=farDepth){
      d.z=farDepth;
      ++n;continue;
     }
    }
   }
   if(d.z==99)++n;else col+=unpack(d.rgb);
  }
  if(n)col+=n*sea::backdrop(x,y);
  pixels[i]=col*.25f;
 }
 focus(pixels);
 spin(pixels);
 sea::spray(pixels);
 Glare film;film.bake(pixels);
 vector<unsigned char> line(cam.w*3);
 for(int y=0;y<cam.h;++y){
  for(int x=0;x<cam.w;++x){
   V col=film.resolve(x,y,pixels[y*cam.w+x]);
   line[x*3]=sat(col.x/255)*255;line[x*3+1]=sat(col.y/255)*255;line[x*3+2]=sat(col.z/255)*255;
  }
  fwrite(line.data(),1,line.size(),stdout);
 }
}
