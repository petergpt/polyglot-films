// A small software backend. No camera, meshes, materials or motion live here.
// The client sends screen triangles, an optional light-space coordinate,
// and unoccluded / occluded vertex colours. All colours are in display units.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <vector>
#include <unistd.h>
using namespace std;
struct C {
 float r,g,b;
 C operator+(C a)const{return{r+a.r,g+a.g,b+a.b};}
 C operator-(C a)const{return{r-a.r,g-a.g,b-a.b};}
 C operator*(float s)const{return{r*s,g*s,b*s};}
};
struct V{float x,y,z,u,v,w;C hi,lo;float a;};
struct T{uint32_t i,j,k;};
template<class T> bool readItems(T *p,size_t n=1){return fread(p,sizeof(T),n,stdin)==n;}
template<class T> T next(){T a{};if(!readItems(&a))exit(1);return a;}
static inline float sat(float x){return min(1.f,max(x,0.f));}
int W,H,S;
vector<C> image,scratch;
vector<float> shadow,depth;
vector<V> verts;
vector<T> triangles;
void shadows(){
 shadow.assign(S*S,-1e8f);
 for(T t:triangles){
  V &a=verts[t.i],&b=verts[t.j],&c=verts[t.k];
  int x0=max(0,(int)floorf(min(a.u,min(b.u,c.u)))),x1=min(S-1,(int)ceilf(max(a.u,max(b.u,c.u))));
  int y0=max(0,(int)floorf(min(a.v,min(b.v,c.v)))),y1=min(S-1,(int)ceilf(max(a.v,max(b.v,c.v))));
  if(x0>x1||y0>y1) continue;
  float bx=b.u-a.u,by=b.v-a.v,cx=c.u-a.u,cy=c.v-a.v,d=bx*cy-by*cx;
  if(fabsf(d)<1e-7f)continue;
  float ux=cy/d,uy=-cx/d,vx=-by/d,vy=bx/d;
  for(int y=y0;y<=y1;y++){
   float u=(x0-a.u)*ux+(y-a.v)*uy,v=(x0-a.u)*vx+(y-a.v)*vy;
   for(int x=x0;x<=x1;x++,u+=ux,v+=vx)if(min(u,v)>=0&&u+v<=1){
    float &z=shadow[y*S+x];z=max(z,a.w+u*(b.w-a.w)+v*(c.w-a.w));
   }
  }
 }
}
inline float occlusion(float x,float y,float z,float bias){
 if(x<1.f||x>=S-2||y<1.f||y>=S-2)return 0;
 int i=(int)x,j=(int)y;
 auto p=&shadow[i+j*S];
 float f=x-i,g=y-j;
 float a=sat((p[0]-z)*bias-0.95f),b=sat((p[1]-z)*bias-.95f);
 float c=sat((p[S]-z)*bias-.95f),d=sat((p[S+1]-z)*bias-.95f);
 return (a+(b-a)*f)*(1-g)+(c+(d-c)*f)*g;
}
constexpr int tile=48;
template<int res> void raster(float bias) {
 int nx=(W+tile-1)/tile,ny=(H+tile-1)/tile;
 vector<vector<int>> bins(nx*ny);
 for(int n=0;n<(int)triangles.size();n++){
  T t=triangles[n];auto &a=verts[t.i],&b=verts[t.j],&c=verts[t.k];
  int x0=max(0,(int)floorf(min(a.x,min(b.x,c.x))/tile)),x1=min(nx-1,(int)floorf(max(a.x,max(b.x,c.x))/tile));
  int y0=max(0,(int)floorf(min(a.y,min(b.y,c.y))/tile)),y1=min(ny-1,(int)floorf(max(a.y,max(b.y,c.y))/tile));
  for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++)bins[x+y*nx].push_back(n);
 }
 constexpr int L=tile*res;
 C rgb[L*L];float zd[L*L];
 for(int ty=0;ty<ny;ty++)for(int tx=0;tx<nx;tx++){
  const auto& bin=bins[tx+ty*nx];if(bin.empty())continue;
  int xx=tx*tile,yy=ty*tile,w=min(W-xx,tile),h=min(H-yy,tile);
  for(int y=0;y<h*res;y++)for(int x=0;x<w*res;x++){
   rgb[y*L+x]=image[xx+x/res+(yy+y/res)*W];zd[y*L+x]=-1e8f;
  }
  for(auto id:bin){
   T t=triangles[id];const V &a=verts[t.i],&b=verts[t.j],&c=verts[t.k];
   const float ax=(a.x-xx)*res-.5f,ay=(a.y-yy)*res-.5f;
   float bx=(b.x-a.x)*res,by=(b.y-a.y)*res,cx=(c.x-a.x)*res,cy=(c.y-a.y)*res;
   float d=bx*cy-by*cx;if(fabsf(d)<1e-8f)continue;
   int x0=max(0,(int)ceilf(ax+min(0.f,min(bx,cx)))),x1=min(w*res-1,(int)floorf(ax+max(0.f,max(bx,cx))));
   int y0=max(0,(int)ceilf(ay+min(0.f,min(by,cy)))),y1=min(h*res-1,(int)floorf(ay+max(0.f,max(by,cy))));
   float ux=cy/d,uy=-cx/d,vx=-by/d,vy=bx/d;
   float uz=b.z-a.z,vz=c.z-a.z;
   for(int y=y0;y<=y1;y++){
    float u=(x0-ax)*ux+(y-ay)*uy,v=(x0-ax)*vx+(y-ay)*vy;
    int k=y*L+x0;
    for(int x=x0;x<=x1;x++,k++,u+=ux,v+=vx){
     if(min(u,v)<-0.000001f||u+v>1.000001f)continue;
     float z=a.z+u*uz+v*vz;
     if(z<=zd[k])continue;
     C top=a.hi+(b.hi-a.hi)*u+(c.hi-a.hi)*v;
     if(S){
      float occ=occlusion(a.u+u*(b.u-a.u)+v*(c.u-a.u),a.v+u*(b.v-a.v)+v*(c.v-a.v),a.w+u*(b.w-a.w)+v*(c.w-a.w),bias);
      if(occ>0){C lo=a.lo+(b.lo-a.lo)*u+(c.lo-a.lo)*v;top=top+(lo-top)*occ;}
     }
     float alpha=a.a+u*(b.a-a.a)+v*(c.a-a.a);
     rgb[k]=alpha>=1?top:rgb[k]+(top-rgb[k])*alpha;zd[k]=z;
    }
   }
  }
  for(int y=0;y<h;y++)for(int x=0;x<w;x++){
   int i=x*res+y*res*L,k=xx+x+(yy+y)*W;
   if(res==1)image[k]=rgb[i];
   else image[k]=(rgb[i]+rgb[i+1]+rgb[i+L]+rgb[i+L+1])*.25f;
   depth[k]=zd[i];
  }
 }
}
void blur(vector<C>&src,vector<C>&tmp,int w,int h,int radius){
 if(radius<=0)return;
 float f=1.f/(2*radius+1);
 for(int y=0;y<h;y++){
  C *a=src.data()+y*w,*b=tmp.data()+y*w,s=a[0]*(radius+1);
  for(int i=1;i<=radius;i++)s=s+a[min(i,w-1)];
  for(int i=0;i<w;i++){
   b[i]=s*f;s=s+a[min(w-1,i+radius+1)]-a[max(0,i-radius)];
  }
 }
 for(int x=0;x<w;x+=64){
  C sums[64]{};int n=min(w-x,64);
  for(int i=-radius;i<=radius;i++)for(int j=0;j<n;j++)sums[j]=sums[j]+tmp[x+j+min(h-1,max(0,i))*w];
  for(int i=0;i<h;i++){
   auto *a=tmp.data()+x+min(h-1,i+radius+1)*w,*b=tmp.data()+x+max(0,i-radius)*w;
   for(int j=0;j<n;j++){src[x+j+i*w]=sums[j]*f;sums[j]=sums[j]+a[j]-b[j];}
  }
 }
}
void ambient(float amount,float range,float radius) {
 // Opposite depth samples suppress darkening of tilted flat surfaces.
 int a=max(1,(int)(radius*.33f)),b=max(1,(int)(radius*.85f)),r=max(a,b);
 const int off[]={a,a*W,b+b*W,b-b*W,b,b*W};
 for(int y=r;y<H-r;y++)for(int x=r;x<W-r;x++){
  int k=y*W+x;float z=depth[k];if(z<=-1e6f)continue;
  float sum=0;
  for(int q:off){float d1=(depth[k+q]-z)*range,d2=(depth[k-q]-z)*range;
   if(d1<1.5f&&d2<1.5f&&d1>-1.5f&&d2>-1.5f)
    sum+=sat((d1+d2)*5.f-.01f)*sat(1.25f-max(d1,d2));
  }
  image[k]=image[k]*(1-amount*sum/6.f);
 }
}
void layer(){
 int aa=next<int>();S=next<int>();int nv=next<int>(),nt=next<int>();
 float bias=next<float>(),ao=next<float>(),range=next<float>(),radius=next<float>();
 int softness=next<int>();
 verts.resize(nv);triangles.resize(nt);
 if(!readItems(verts.data(),nv)||!readItems(triangles.data(),nt))exit(2);
 if(S)shadows();
 if(ao)fill(depth.begin(),depth.end(),-1e8f);
 if(aa==2)raster<2>(bias);else raster<1>(bias);
 if(ao)ambient(ao,range,radius);
 if(softness){scratch.resize(W*H);blur(image,scratch,W,H,softness);}
}
void finish(){
 float exposure=next<float>(),threshold=next<float>(),gain=next<float>();
 int radius=(int)next<float>();float vignette=next<float>(),grain=next<float>();
 int w=(W+7)/8,h=(H+7)/8;
 vector<C> glow(w*h),temp(w*h);
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){
  C a=image[y*W+x];
  float s=max(0.f,(a.r*.25f+a.g*.6f+a.b*.15f-threshold)/(255-threshold));
  int k=(x/8)+(y/8)*w;glow[k]=glow[k]+a*(s*gain/64);
 }
 for(int j=0;j<3;j++)blur(glow,temp,w,h,max(1,radius/8));
 vector<unsigned char> row(W*3);
 uint32_t hash=14327859;
 for(int y=0;y<H;y++){
  float v=max(0.f,(y-3.5f)/8);int iy=(int)v;v-=iy;
  float ny=(y-H*.5f)/H;
  for(int x=0;x<W;x++){
   int k=y*W+x;float u=max(0.f,(x-3.5f)/8);int ix=(int)u;u-=ix;
   int l=iy*w+ix,m=min(iy+1,h-1)*w+ix,n=ix+1<w;
   C g=(glow[l]*(1-u)+glow[l+n]*u)*(1-v)+(glow[m]*(1-u)+glow[m+n]*u)*v;
   float nx=(x-W*.5f)/W;
   C c=(image[k]+g)*(exposure-vignette*(nx*nx+ny*ny));
   hash^=hash<<13;hash^=hash>>17;hash^=hash<<5;
   float jitter=0.5f+((hash&1023)/1023.f-.5f)*grain;
   auto encode=[&](float x){return (unsigned char)clamp(x+jitter,0.f,255.f);};
   row[x*3]=encode(c.r);row[x*3+1]=encode(c.g);row[x*3+2]=encode(c.b);
  }
  if(fwrite(row.data(),1,row.size(),stdout)!=row.size())exit(3);
 }
 fflush(stdout);
}
int main(){
 int cmd;
 while(readItems(&cmd)){
  if(cmd==1){W=next<int>();H=next<int>();image.assign(W*H,{});depth.resize(W*H);}
  else if(cmd==2) layer();
  else if(cmd==3) finish();
  else return 4;
  if(cmd!=1 && write(3,".",1)!=1)return 5;
 }
}
