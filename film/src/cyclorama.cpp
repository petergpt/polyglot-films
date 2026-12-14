// Fresh photography of the original rider. Integrate light and shadow on a continuous studio floor.
// No changes to the film studio itself. The temporary camera overrides only live in this shoot.
#include "coast.h"
#include <cstdlib>
float now,powder;
vector<float> penumbra;
void resin(){
 const int n=sun.n;
 vector<float> a(n*n),b(n*n);
 for(int i=0;i<n*n;i++)a[i]=sun.z[i]>-90;
 for(int j=0;j<6;j++){
   int r=12;
   for(int y=0;y<n;y++){
     float sum=0;
     for(int x=-r;x<n;x++){
       if(x+r<n)sum+=a[y*n+x+r];
       if(x>r)sum-=a[y*n+x-r-1];
       if(x>=0)b[x*n+y]=sum/(2*r+1);
     }
   }
   a.swap(b);
 }
 penumbra.swap(a);
}
int shotID;
V low,keycolour;
float gauss(float a){return expf(-a*a);}
V ground(V p,float f){
 float d=std::sqrt(p.x*p.x+p.z*p.z);
 float shade=1;
 if(d<6){
  V h=sun.uv(p);
  int x=int(h.x),y=int(h.y);
  if(x>0&&x<sun.n-2&&y>0&&y<sun.n-2){
   auto at=[&](int i){return mix(penumbra[i],penumbra[i+1],h.x-x);};
   shade-=.36f*mix(at(y*sun.n+x),at((y+1)*sun.n+x),h.y-y);
  }
  for(float x:{-.754f,.799f}){
   float u=sq((p.x-x)/.212f)+sq(p.z/.082f);
   shade*=1-.29f*sat(1/(1+u))-.49f*sat(1/(1+u*12));
  }
  shade*=1-.24f*gauss(d/1.12f);
 }
 float spec=.4f*gauss(p.x*.32f)*gauss((p.z+1.4f)*.67f);
 V col=mix(low,keycolour,spec);
 float here=p.x+act.road;
 float dashed=.04f*sstep(.009f,.003f,abs((here-floorf(here+.5f))))*sstep(.014f,.008f,abs((p.z-floorf(p.z+.5f))));
 col=col*(1-dashed*sstep(.1f,.31f,f));
 return mix(col*(V(.69f,.9f,.98f)+V(.31,.1,.02)*shade)*shade,keycolour,.48f*sstep(1.4f,7.7f,d));
}
V colorBackdrop(int x,int y){
 float u=(x+.5f)/cam.w-.5f,v=(y+.5f)/cam.h-.5f;
 V r=cam.fw+cam.rt*(u*cam.w/cam.lens)-cam.up*(v*cam.h/cam.lens);
 V bg=mix(keycolour,low,.56f*sstep(.22f,-.43f,v))+
    V(15,27,17)*gauss((u-.09f)*3.f)*gauss((v+.11f)*1.9f);
 if(r.y<-.0001f){
  V p=cam.eye+r*((-.004f-cam.eye.y)/r.y);
  float fac=sstep(10.5f,3.85f,sqrtf(p.x*p.x+p.z*p.z));
  if(fac>0)bg=mix(bg,ground(p,fac),fac);
 }
 return bg;
}
void shoot(int w,int h){
 verts.clear();faces.clear();
 float s=now; // seconds on the explainer clock
 float t;
 if(shotID==0){
   t=.03f+.354f*now+2.3f*sstep(4.f,10.3f,now);
   t=min(t,5.99f);
   act.set(t,w,h);
   float pull=sstep(-.95f,4.5f,s),swing=sstep(.5f,8.8f,s),lift=pulse(t,2.54f,3.56f,4.33f,5.33f);
   float yaw=1.092f-1.422f*swing+.23f*sstep(8,10.5f,s);
   float viewheight=3.5f+.06f*pull+.92f*lift;
   V target(.01f+.07f*pull,1.37f+.068f*pull+.205f*lift,0);
   cam.place(target,5.24f+1.14f*pull+2.25f*lift,-.042f+.182f*pull-.088f*lift,yaw,viewheight,w,h);
   powder=1-sstep(5.5f,8.57f,now);
   float lx=sstep(5.1f,9.1f,s);
   direct=unit(V(-.73f+.41f*lx,.81f-.21f*lx,.36f-.98f*lx));
   fill=unit(V(.82f,.53f,.725f)); 
   low=mix(V(204,87,55),V(244,162,46),lx);
   keycolour=mix(V(254,156,99),V(255,213,104),lx);
 }else{
   // Start very close to the chain, travel up over the shoulder as it opens.
   t=.725f+.465f*now;
   act.set(t,w,h);
   float climb=sstep(3.65f,5.63f,now),right=sstep(0,5.8f,now);
   float beat=sstep(5.61f,7.28f,now);
   V target(-.56f+.65f*right-.29f*climb,.49f+1.655f*climb,0.02f);
   cam.place(target,3.26f+1.83f*climb+.24f*now,-.082f+.149f*climb,-.71f+.96f*right+.22f*beat,1.22f+.355f*right+.374f*climb+.48f*beat,w,h);
   direct=unit(V(-.72f,.53f,-.45f));fill=unit(V(.41f,.55f,.79f));
   powder=0;low=V(181,49,46);keycolour=V(255,130,45);
 }

 cycle::make();bird::make();
 int nv=verts.size(),nf=faces.size();
 if(powder>0){
  for(auto&v:verts){
   if(v.m==glass)continue;
   float f=sstep(.032f,.89f,powder+.11f*(v.p.y-1.4f)+.11f*v.p.x);
   if(v.m==paint||v.m==metal) v.c=mix(v.c,V(232,177,133),f);
   if(v.m==rubber||v.m==coal||v.m==ink||v.m==quill||v.m==skin||v.m==beak||v.m==leather||v.m==gel)
     v.c=mix(v.c,V(205,177,150),f);
   if(v.m==snow)v.c=mix(v.c,V(215,192,169),f);
  }
 }
 interreflection(nv,nf);
 sun.build(1424,6.32f,direct,nv,nf);bounce.build(885,4.72f,fill,nv,nf);
 resin();buf.setup(w,h);buf.draw();
 vector<V>pixels(buf.span);
 for(int y=0;y<h;y++)for(int x=0;x<w;x++){
  int i=y*w+x,n=0;V col;
  for(int j=0;j<4;j++){
    Sample d=buf.data[j*buf.span+i];
    if(d.z==99)++n;else col+=unpack(d.rgb);
  }
  if(n)col+=n*colorBackdrop(x,y);
  pixels[i]=col*.25f;
 }
 spin(pixels);
 Glare mist;mist.bake(pixels);
 vector<unsigned char>line(w*3);
 for(int y=0;y<h;y++){
  for(int x=0;x<w;x++){
   V c=mist.resolve(x,y,pixels[y*w+x]);
   line[x*3]=255*sat(c.x/255);line[x*3+1]=255*sat(c.y/255);line[x*3+2]=255*sat(c.z/255);
  }
  fwrite(line.data(),1,line.size(),stdout);
 }
}
int main(int argc,char**argv){
 if(argc<5)return 1;
 shotID=atoi(argv[1]);int w=atoi(argv[2]),fr=atoi(argv[3]),n=atoi(argv[4]),stride=argc>5?atoi(argv[5]):1;
 for(int i=0;i<n;i++){now=(fr+i*stride)/24.f;shoot(w,w*9/16);}
 return std::ferror(stdout)?2:0;
}
