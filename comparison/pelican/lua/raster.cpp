// A small, scene-independent Lua surface and triangle rasterization module.
// Materials, camera and light setup, palettes and geometry are supplied by Lua.
extern "C" {
#include <lua.h>
#include <lauxlib.h>
}
#include <cstdio>
#include <vector>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
using std::min;
using std::max;
using std::vector;
constexpr float TAU=6.28318530718f;
struct V {
  float x,y,z;
  V operator+(V b)const{return{x+b.x,y+b.y,z+b.z};}
  V operator-(V b)const{return{x-b.x,y-b.y,z-b.z};}
  V operator*(V b)const{return{x*b.x,y*b.y,z*b.z};}
  V operator*(float b)const{return{x*b,y*b,z*b};}
  V operator/(float b)const{return *this*(1.f/b);}
  V& operator+=(V b){return *this=*this+b;}
};
static inline float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
static inline V cross(V a,V b){return {a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x};}
static inline V norm(V v){return v*(1.f/std::sqrt(max(1e-22f,dot(v,v))));}
static inline float sat(float x){return min(1.f,max(x,0.f));}
static inline V mix(V a,V b,float t){return a+(b-a)*t;}
static inline float sq(float x){return x*x;}
static inline float pw(float x,float n){return x<=0.f ? 0.f : std::pow(x,n);}
static float num(lua_State* L,int i){return luaL_checknumber(L,i);}
static int integer(lua_State* L,int i){return luaL_checkinteger(L,i);}
static float field(lua_State* L,int arg,int index){lua_rawgeti(L,arg,index);float f=lua_tonumber(L,-1);lua_pop(L,1);return f;}
static V vec(lua_State* L,int i,int index=1){return {field(L,i,index),field(L,i,index+1),field(L,i,index+2)};}
struct Vertex{V p,n,c;float phase=0;};
struct Face{int a,b,c,m;};
struct Material{float shine,spec,metal,wrap,trans,emit,ao,shadow,gloss,grain,wave,coverage;};
struct Plane{V origin,right,up,dir;float fx;};
struct Light{
 V top,bottom,sun,fill,fd,rim,reflhi,refllo,air,clear;
 float nearAir,farAir,gain,knee,ambientOcc,ssaorange,shadowBias,shadowSize,bloom,cut,vignette,noise;
};
static V white{1,1,1};
static Plane cam,sm;
static Light light;
static vector<Vertex> vert;
static vector<Face> faces;
static vector<int> transparent;
static vector<Material> material;
static int W,H,S,SW;
static int init(lua_State* L){
 W=integer(L,1);H=integer(L,2);S=integer(L,3);SW=integer(L,4);
 auto setPlane=[L](int i)->Plane{return{vec(L,i,1),vec(L,i,4),vec(L,i,7),vec(L,i,10),field(L,i,13)};};
 cam=setPlane(5);sm=setPlane(6);
 auto v=[L](int i){return vec(L,7,i);};auto f=[L](int i){return field(L,7,i);};
 light={v(1),v(4),v(7),v(10),v(13),v(16),v(19),v(22),v(25),v(28),f(31),f(32),f(33),f(34),f(35),f(36),f(37),f(38),f(39),f(40),f(41),f(42)};
 vert.clear();faces.clear();material.clear();transparent.clear();
 return 0;
}
static int newmat(lua_State* L){
 lua_pushinteger(L,material.size());material.push_back({num(L,1),num(L,2),num(L,3),num(L,4),num(L,5),num(L,6),num(L,7),num(L,8),num(L,9),num(L,10),(float)luaL_optnumber(L,11,0),(float)luaL_optnumber(L,12,1)});return 1;
}
static void gridfaces(int o,int m,int u,int v,bool wrapU,bool wrapV,bool smooth){
 if(smooth){
   for(int j=0;j<v;j++)for(int i=0;i<u;i++){
     int k=o+j*u+i;
     V d=vert[k+(i<u-1?1:wrapU?1-u:0)].p-vert[k+(i>0?-1:wrapU?u-1:0)].p;
     V e=vert[k+(j<v-1?u:wrapV?u*(1-v):0)].p-vert[k+(j>0?-u:wrapV?u*(v-1):0)].p;
     vert[k].n=norm(cross(d,e));
   }
 }
 for(int j=0;j<v-!wrapV;j++)for(int i=0;i<u-!wrapU;i++){
    int a=o+j*u+i, b=a+(i+1==u?1-u:1),d=a+(j+1==v?u*(1-v):u),c=d+(b-a);
    faces.push_back({a,b,c,m});faces.push_back({a,c,d,m});
 }
}
static int grid(lua_State* L){
 int m=integer(L,1),u=integer(L,2),v=integer(L,3),o=vert.size();
 bool wn=lua_toboolean(L,7),phase=lua_toboolean(L,8); int stride=(wn?9:6)+(int)phase;
 luaL_argcheck(L,(int)lua_rawlen(L,4)>=u*v*stride,4,"grid too short");
 for(int i=1;i<=u*v*stride;i+=stride)vert.push_back({vec(L,4,i),wn?vec(L,4,i+6):V{},vec(L,4,i+3),phase?field(L,4,i+stride-1):0});
 gridfaces(o,m,u,v,lua_toboolean(L,5),lua_toboolean(L,6),!wn);return 0;
}
static int ball(lua_State* L){
 int m=integer(L,1),u=integer(L,7),v=integer(L,8),o=vert.size();
 V c=vec(L,2),a=vec(L,3),b=vec(L,4),d=vec(L,5),col=vec(L,6);
 V na=a/dot(a,a),nb=b/dot(b,b),nd=d/dot(d,d);
 V q[256],nq[256];
 luaL_argcheck(L,u<=256,7,"resolution");
 for(int i=0;i<u;i++){
   float s=std::sin(TAU*i/u),t=std::cos(TAU*i/u);
   q[i]=a*t+d*s;nq[i]=na*t+nd*s;
 }
 for(int j=0;j<=v;j++){
    float p=(j/(float)v-.5f)*TAU*.5f,y=std::sin(p),r=std::cos(p);
    for(int i=0;i<u;i++)vert.push_back({c+b*y+q[i]*r,norm(nb*y+nq[i]*r),col});
 }
 gridfaces(o,m,u,v+1,true,false,false);return 0;
}
static int sweep(lua_State* L){
 int m=integer(L,1),u=integer(L,2),v=lua_rawlen(L,5)/12,o=vert.size();
 bool closed=lua_toboolean(L,3),cap=lua_toboolean(L,4);
 float ss[256],tt[256];luaL_argcheck(L,u<=256,2,"resolution");
 for(int i=0;i<u;i++){ss[i]=std::sin(TAU*i/u);tt[i]=std::cos(TAU*i/u);}
 for(int j=0;j<v;j++){
   int k=j*12+1;
   V c=vec(L,5,k),a=vec(L,5,k+3),b=vec(L,5,k+6),col=vec(L,5,k+9);
   for(int i=0;i<u;i++)vert.push_back({c+a*tt[i]+b*ss[i],{},col});
 }
 gridfaces(o,m,u,v,true,closed,true);
 if(cap&&!closed)for(int j=0;j<v;j+=v-1){
   int k=o+j*u,index=vert.size();
   V n=norm(cross(vert[k+1].p-vert[k].p,vert[k+2].p-vert[k].p));
   for(int i=0;i<u;i++)vert.push_back({vert[k+i].p,n,vert[k+i].c});
   for(int i=1;i<u-1;i++)faces.push_back({index,index+i,index+i+1,m});
 }
 return 0;
}
static int rod(lua_State* L){
 int m=integer(L,1),u=integer(L,7),o=vert.size();
 V a=vec(L,2),b=vec(L,3),c=vec(L,6);
 float r=num(L,4),s=num(L,5);
 V w=norm(b-a),p=norm(cross(w,std::abs(w.x)<.8f?V{1,0,0}:V{0,1,0})),q=cross(w,p);
 for(int j=0;j<2;j++)for(int i=0;i<u;i++){
   V n=p*std::cos(TAU*i/u)+q*std::sin(TAU*i/u);vert.push_back({(j?b:a)+n*(j?s:r),n,c});
 }
 gridfaces(o,m,u,2,true,false,false);
 if(lua_toboolean(L,8))for(int j=0;j<2;j++){
   int index=vert.size();for(int i=0;i<u;i++)vert.push_back({vert[o+j*u+i].p,w,c});
   for(int i=1;i<u-1;i++)faces.push_back({index,index+i,index+i+1,m});
 }
 return 0;
}
struct Pixel{float z;int id;};
static vector<V> projected;
static vector<float> shadows;
static vector<Pixel> screen;
static vector<V> canvas;
static vector<unsigned char> bytes;
struct Coverage{
 float x,y,xx,xy,yx,yy;
 Coverage(V a,V b,V c){
   x=a.x;y=a.y;V r=b-a,s=c-a;float det=r.x*s.y-r.y*s.x;
   float d=std::abs(det)>1.e-10f?1.f/det:0;
   xx=s.y*d;xy=-s.x*d;yx=-r.y*d;yy=r.x*d;
 }
 float u(float px,float py)const{return xx*(px-x)+xy*(py-y);}
 float v(float px,float py)const{return yx*(px-x)+yy*(py-y);}
};
static float dx[4],dy[4];
template<int N>
static void draw(){
 const bool shadow=N==0;
 const int w=shadow?SW:W,h=shadow?SW:H;
 Plane camera=shadow?sm:cam;
 projected.resize(vert.size());
 for(size_t i=0;i<vert.size();i++){
   V pos=vert[i].p-camera.origin;
   float z=dot(pos,camera.dir);if(!shadow)z=1.f/z;
   float s=shadow?camera.fx:camera.fx*z;
   projected[i]={w*.5f+dot(pos,camera.right)*s,h*.5f-dot(pos,camera.up)*s,z};
 }
 for(int id=0;id<(int)faces.size();id++){
   Face f=faces[id];
   if(shadow&&material[f.m].shadow<.5f)continue;
   if(!shadow&&material[f.m].coverage<1){transparent.push_back(id);continue;}
   V a=projected[f.a],b=projected[f.b],c=projected[f.c];
   if(!shadow&&min(a.z,min(b.z,c.z))<=0.f)continue;
   int xmin=max(0,(int)min(a.x,min(b.x,c.x))),xmax=min(w-1,(int)max(a.x,max(b.x,c.x)));
   int ymin=max(0,(int)min(a.y,min(b.y,c.y))),ymax=min(h-1,(int)max(a.y,max(b.y,c.y)));
   if(xmin>xmax||ymin>ymax)continue;
   Coverage cov(a,b,c);
   if(cov.xx==0&&cov.xy==0)continue;
   for(int y=ymin;y<=ymax;y++){
     if constexpr(shadow){
       for(int x=xmin;x<=xmax;x++){
         float u=cov.u(x+.5f,y+.5f),v=cov.v(x+.5f,y+.5f),r=1.f-u-v;
         if(min(r,min(u,v))< -1e-6f)continue;
         float z=a.z*r+b.z*u+c.z*v;
         float &q=shadows[y*w+x];q=max(z,q);
       }
     }else{
       for(int x=xmin;x<=xmax;x++){
        Pixel* p=&screen[(y*w+x)*N];
        for(int k=0;k<N;k++){
          float u=cov.u(x+dx[k],y+dy[k]),v=cov.v(x+dx[k],y+dy[k]),r=1.f-u-v;
          if(min(r,min(u,v))< -1.e-6f)continue;
          float z=a.z*r+b.z*u+c.z*v;
          if(z>p[k].z)p[k]={z,id};
        }
       }
     }
   }
 }
}
static inline float visibility(V p,V n){
 V d=p-sm.origin+n*light.shadowBias;
 float x=SW*.5f+dot(d,sm.right)*sm.fx,y=SW*.5f-dot(d,sm.up)*sm.fx;
 if(min(x,y)<5||max(x,y)>SW-5)return 1;
 float z=dot(d,sm.dir)+light.shadowBias;
 float sum=0;
 static constexpr float v[][2]={{.22f,.37f},{-.27f,-.24f},{.77f,-.17f},{-.75f,.28f},{-.11f,.82f},{.15f,-.89f},{.72f,.6f},{-.71f,-.67f}};
 for(auto &t:v)sum+=shadows[(int)(y+t[1]*light.shadowSize)*SW+(int)(x+t[0]*light.shadowSize)]<z;
 return sum*.125f;
}
static inline float occlusion(int x,int y,V n,V view,float depth){
 float step=light.ssaorange*cam.fx/depth;
 if(step<.8f)return 1;
 float nx=dot(n,cam.right),ny=-dot(n,cam.up),nz=-dot(n,view);
 float sum=0,unit=depth/cam.fx;
 static constexpr float v[][2]={{.10f,.014f},{-.07f,.08f},{-.03f,-.12f},{.12f,.13f},{-.18f,-.05f},{.215f,-.15f},{-.03f,.31f},{-.22f,-.33f},{.45f,.067f},{-.44f,.32f},{.15f,-.62f},{.38f,.69f},{-.78f,-.37f},{.87f,-.16f}};
 for(auto& t:v){
   int i=(int)std::round(t[0]*step),j=(int)std::round(t[1]*step);
   if((unsigned)(x+i)>=(unsigned)W||(unsigned)(y+j)>=(unsigned)H)continue;
   float iz=screen[((y+j)*W+x+i)*S].z;
   if(iz<.00001f)continue;
   float dz=1.f/iz-depth,dx=i*unit,dy=j*unit;
   float l2=dx*dx+dy*dy+dz*dz;
   if(l2<1.e-9f||l2>sq(light.ssaorange))continue;
   float co=(dx*nx+dy*ny+dz*nz-.001f)/std::sqrt(l2);
   sum+=max(0.f,co-.055f)*(1-l2/sq(light.ssaorange));
 }
 return 1.f-min(.75f,sum*(light.ambientOcc/14.f));
}
static inline float hash(uint32_t n){
 n^=n>>16;n*=0x7feb352d;n^=n>>15;n*=0x846ca68b;n^=n>>16;
 return (n&65535)*(1.f/65535.f)-.5f;
}
static inline V shade(int x,int y,int id,float xx,float yy){
 if(id<0)return light.clear;
 Face f=faces[id];Material m=material[f.m];
 V a=projected[f.a],b=projected[f.b],c=projected[f.c];Coverage cv(a,b,c);
 float u=cv.u(xx,yy),v=cv.v(xx,yy),w=(1-u-v)*a.z;u*=b.z;v*=c.z;
 float depth=1.f/(u+v+w);u*=depth;v*=depth;w*=depth;
 auto &i=vert[f.a],&j=vert[f.b],&k=vert[f.c];
 V color=i.c*w+j.c*u+k.c*v;
 // Optional curved, analytically filtered surface striations. The ordered
 // phase field is attached to the submitted vertices and travels with them.
 if(m.wave>0){
   float du=j.phase-i.phase,dv=k.phase-i.phase;
   float width=sq(du*cv.xx+dv*cv.yx)+sq(du*cv.xy+dv*cv.yy);
   float weight=sat(1.f-.103f*width);
   float phase=i.phase+du*u+dv*v;
   color=color*(1.f+m.wave*weight*(std::sin(phase)+.36f*sat(1.f-.38f*width)*std::sin(phase*2.2f)));
 }
 float haze=sat((depth-light.nearAir)/(light.farAir-light.nearAir));
 if(m.emit>=1.f)return color*m.emit;
 V p=i.p*w+j.p*u+k.p*v,n=norm(i.n*w+j.n*u+k.n*v),view=norm(cam.origin-p);
 float nv=dot(view,n);if(nv<0){n=n*(-1);nv=-nv;}
 float ao=m.ao>0?1.f-m.ao*(1-occlusion(x,y,n,view,depth)):1.f;
 float sun=m.shadow>0?visibility(p,n):1.f;
 V refl=n*(2*nv)-view;
 float ndl=dot(n,sm.dir),ndf=dot(n,light.fd),rim=sq(1-nv)*(1-nv);
 V sky=mix(light.bottom,light.top,.5f+.5f*n.y);
 float diff=sat((ndl+m.wrap)/(1+m.wrap))+m.trans*sat(-ndl);
 float difffill=sat((ndf+m.wrap)/(1+m.wrap));
 V lighting=(sky+light.fill*difffill)*ao + light.sun*(diff*sun);
 V shine=light.sun*(pw(dot(refl,sm.dir),m.shine)*sun)
         +light.fill*pw(dot(refl,light.fd),m.shine*.55f);
 V env=mix(light.refllo,light.reflhi,sat(.5f+.5f*refl.y));
 env=env*(.36f+.64f*sq(sat(.5f+.5f*refl.y*20.f)));
 float fresnel=.06f+.94f*rim;
 V out=color*lighting*(1.f-.82f*m.metal)
      +mix(white,color,m.metal)*(shine*m.spec+env*((fresnel*m.gloss+m.metal)*ao))
      +light.rim*(sun*rim*sat(.60f+ndl)*(.40f+m.trans));
 if(m.grain>0)out=out*(1+hash(y*W+x)*m.grain);
 if(m.emit>0)out=mix(out,color,m.emit);
 return mix(out,light.air,haze);
}
static void resolve(){
 canvas.resize(W*H);
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){
   Pixel *p=&screen[S*(y*W+x)];V col={};
   if(S==2){
     if(p[0].id==p[1].id)col=shade(x,y,p[0].id,x+.5f,y+.5f);
     else col=(shade(x,y,p[0].id,x+dx[0],y+dy[0])+shade(x,y,p[1].id,x+dx[1],y+dy[1]))*.5f;
   }else{
     int seen=0;
     for(int k=0;k<S;k++){
       if(seen&(1<<k))continue;
       int count=1;float xx=dx[k],yy=dy[k];
       for(int j=k+1;j<S;j++)if(p[j].id==p[k].id){seen|=1<<j;count++;xx+=dx[j];yy+=dy[j];}
       col+=shade(x,y,p[k].id,x+xx/count,y+yy/count)*((float)count/S);
     }
   }
   canvas[y*W+x]=col;
 }
}
// Coverage-weighted fragment compositing, in submission order.
static void composite(){
 for(int id:transparent){
   Face f=faces[id];
   V a=projected[f.a],b=projected[f.b],c=projected[f.c];
   if(min(a.z,min(b.z,c.z))<=0.f)continue;
   int xmin=max(0,(int)min(a.x,min(b.x,c.x))),xmax=min(W-1,(int)max(a.x,max(b.x,c.x)));
   int ymin=max(0,(int)min(a.y,min(b.y,c.y))),ymax=min(H-1,(int)max(a.y,max(b.y,c.y)));
   if(xmin>xmax||ymin>ymax)continue;
   Coverage cov(a,b,c);
   if(cov.xx==0&&cov.xy==0)continue;
   for(int y=ymin;y<=ymax;y++)for(int x=xmin;x<=xmax;x++){
     float xx=0,yy=0;int samples=0;
     for(int k=0;k<S;k++){
       float u=cov.u(x+dx[k],y+dy[k]),v=cov.v(x+dx[k],y+dy[k]),w=1.f-u-v;
       if(min(w,min(u,v))<0)continue;
       if(a.z*w+b.z*u+c.z*v<=screen[(y*W+x)*S+k].z)continue;
       xx+=dx[k];yy+=dy[k];samples++;
     }
     if(samples>0){
       V col=shade(x,y,id,x+xx/samples,y+yy/samples);
       auto &out=canvas[y*W+x];
       out=mix(out,col,samples*material[f.m].coverage/S);
     }
   }
 }
}
static inline unsigned char channel(float v,float d){
 float h=light.knee;
 if(v>h)v=h+(1-h)*(v-h)/(1+v-2*h);
 return (unsigned char)min(255.f,max(0.f,std::sqrt(max(0.f,v))*255.f+d+.5f));
}
static void finish(){
 int stride=max(2,W/340),w=(W-1)/stride+1,h=(H-1)/stride+1;
 vector<V> g(w*h),b(w*h);
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){
   V p=canvas[y*W+x];float l=dot(p,{.27f,.62f,.11f});
   if(l>light.cut)g[(y/stride)*w+x/stride]+=p*(min(6.f,l-light.cut)/(l*stride*stride));
 }
 for(int it=0;it<3;it++){
   for(int y=0;y<h;y++)for(int x=0;x<w;x++){
    V s={};for(int i=-4;i<=4;i++)s+=g[y*w+max(0,min(w-1,x+i))];b[y*w+x]=s/9;
   }
   for(int y=0;y<h;y++)for(int x=0;x<w;x++){
    V s={};for(int i=-4;i<=4;i++)s+=b[max(0,min(h-1,y+i))*w+x];g[y*w+x]=s/9;
   }
 }
 bytes.resize((size_t)W*H*3);
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){
   int idx=y*W+x;float u=max(0.f,((x+.5f)/stride-.5f)),v=max(0.f,((y+.5f)/stride-.5f));
   int a=(int)u,b=(int)v,c=min(w-1,a+1),d=min(h-1,b+1);
   V bloom=mix(mix(g[b*w+a],g[b*w+c],u-a),mix(g[d*w+a],g[d*w+c],u-a),v-b);
   float q=sq((x+.5f)/W-.5f)+sq((y+.5f)/H-.5f);
   V col=(canvas[idx]+bloom*light.bloom)*(light.gain*(1-q*light.vignette));
   auto *ptr=&bytes[idx*3];
   float noise=hash(idx)*light.noise;
   ptr[0]=channel(col.x,noise);ptr[1]=channel(col.y,noise);ptr[2]=channel(col.z,noise);
 }
 std::fwrite(bytes.data(),1,bytes.size(),stdout);
}
static int mark(lua_State *L){
 lua_pushinteger(L,vert.size());return 1;
}
static int pose(lua_State *L){
 size_t start=integer(L,1);
 V offset=vec(L,2),x=vec(L,3),y=vec(L,4),z=vec(L,5);
 auto rotate=[x,y,z](V p)->V{return x*p.x+y*p.y+z*p.z;};
 for(size_t i=start;i<vert.size();i++){
   vert[i].p=offset+rotate(vert[i].p);
   vert[i].n=rotate(vert[i].n);
 }
 return 0;
}
static int bounds(lua_State *L){
 size_t start=integer(L,1);
 float left=W,top=H,right=W,bottom=H;
 for(size_t i=start;i<vert.size();i++){
   V p=vert[i].p-cam.origin;
   float k=cam.fx/dot(p,cam.dir);
   float x=W*.5f+dot(p,cam.right)*k,y=H*.5f-dot(p,cam.up)*k;
   left=min(x,left);right=min(W-x,right);top=min(y,top);bottom=min(H-y,bottom);
 }
 lua_pushnumber(L,left);lua_pushnumber(L,top);lua_pushnumber(L,right);lua_pushnumber(L,bottom);return 4;
}
static int render(lua_State*L){
 shadows.assign(SW*SW,-1e8f);draw<0>();screen.assign(W*H*S,Pixel{0,-1});
 if(S==2){dx[0]=.25f;dx[1]=.75f;dy[0]=.25f;dy[1]=.75f;draw<2>();}
 else{dx[0]=.375f;dx[1]=.875f;dx[2]=.125f;dx[3]=.625f;
 dy[0]=.125f;dy[1]=.375f;dy[2]=.625f;dy[3]=.875f;draw<4>();}
 resolve();composite();finish();
 lua_pushinteger(L,vert.size());lua_pushinteger(L,faces.size());return 2;
}
extern "C" int luaopen_raster(lua_State* L){
 static const luaL_Reg api[]={{"init",init},{"material",newmat},{"grid",grid},{"sweep",sweep},{"ball",ball},{"rod",rod},{"frame",render},{"mark",mark},{"pose",pose},{"bounds",bounds},{nullptr,nullptr}};
 luaL_newlib(L,api);return 1;
}
