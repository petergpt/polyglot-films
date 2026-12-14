// Polyglot, AArch64 lab. A neutral camera to photograph the assembly plates.
// All object geometry, radiances and animation are defined in the .S files.
// Every call consumes and produces four samples packed in a NEON register.
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef float V __attribute__((ext_vector_type(4)));
typedef struct { V b[25]; } Inputs;
typedef void (*Draw)(const Inputs*, V*, V*, int);
typedef struct {
   Draw draw;
   int kind, rows, count, seed;
   float argument[8];
   void (*material)(const Inputs*,const V*,const V*,V*,int);
} Pass;
typedef struct {
   float from[8], to[8];             // yaw, pitch, roll, distance, focal length, target xyz
   float optics[8];                 // focal offset, blur, exposure, bloom, haze, vignette, grain, shutter
   Pass passes[];
} Plate;
#include "plates.inc"
typedef struct { int w,h; V *data,*work; } Film;
typedef struct { V screen,radiance; } Point;
typedef struct {V x,y,z,origin; float distance, focal, focus, aperture, scale;} View;
static const float DEG=0.01745329252f;
static int W,H;
static Film mip[7];
static View view;
static V *film;
static uint8_t *print;
static uint32_t scramble(uint32_t n){
   n ^= n >> 16; n *= 0x7feb352d; n ^= n >> 15; n *= 0x846ca68b; n ^= n >> 16;
   return n;
}
static inline float urand(uint32_t x){return (float)(scramble(x)>>8)*5.960464477539063e-8f;}
static inline V cross(V a,V b){return a.yzxw*b.zxyw-a.zxyw*b.yzxw;}
static inline float dot(V a,V b){V p=a*b; return p.x+p.y+p.z;}
static inline float lerp(float a,float b,float f){return a+f*(b-a);}
static inline V mix(V a,V b,float f){return a+f*(b-a);}
static void setup_camera(float t,const Plate *s){
   float k[8];
   for(int i=0;i<8;i++)k[i]=lerp(s->from[i],s->to[i],t);
   float y=k[0]*DEG,p=k[1]*DEG,r=k[2]*DEG;
   V f=(V){sinf(y)*cosf(p),sinf(p),cosf(y)*cosf(p),0};
   V u=(V){cosf(y),0,-sinf(y),0},v=cross(f,u);
   view.x=u*cosf(r)-v*sinf(r); view.y=v*cosf(r)+u*sinf(r); view.z=f;
   view.origin=(V){k[5],k[6],k[7],0};
   view.distance=k[3]; view.focal=k[4]*H; view.focus=k[3]-s->optics[0];
   view.scale=H/1080.f; view.aperture=s->optics[1]*view.scale;
}
static inline Point project(V p,V c){
   V d=p-view.origin; float z=view.distance-dot(d,view.z);
   float q=1.f/fmaxf(z,.04f);
   float w=p.w*view.focal*q*(1.f/540);
   float dof=fabsf(view.focus*q-1)*view.aperture;
   return (Point){(V){W*.5f+dot(d,view.x)*view.focal*q,H*.5f-dot(d,view.y)*view.focal*q,w,dof},z>.04?c:(V)0};
}
// Continuous energy-conserving kernels for thread and grain photography.
static inline void expose(float x,float y,float r2,V light){
   if(r2<1.2f){
      x-=.5f;y-=.5f;
      if(x<0||x>=(W-1)||y<0||y>=(H-1))return;
      int a=(int)x,b=(int)y;
      float u=x-a,v=y-b;
      V *p=film+b*W+a;
      p[0]+=light*((1-u)*(1-v)); p[1]+=light*(u*(1-v));
      p[W]+=light*((1-u)*v); p[W+1]+=light*(u*v);
   }else{
      float r=fminf(160,sqrtf(r2+.6f));
      int x0=(int)fmaxf(0,x-r+.5f),x1=(int)fminf(W,x+r+.5f);
      int y0=(int)fmaxf(0,y-r+.5f),y1=(int)fminf(H,y+r+.5f);
      float k=1/(r*r);
      light*=.95492966f*k;
      for(int j=y0;j<y1;j++){
         float dy=(j+.5f)-y, a=1-dy*dy*k;
         V *row=film+j*W;
         for(int i=x0;i<x1;i++){
            float dx=(i+.5f)-x,b=fmaxf(0,a-dx*dx*k);
            row[i]+=light*(b*b);
         }
      }
   }
}
static inline void grain(Point p){
   float w=p.screen.z, b=p.screen.w;
   if(w>0) expose(p.screen.x,p.screen.y,b*b+w*w,p.radiance*(w*w));
}
static inline void thread(Point a,Point b){
   V d=b.screen-a.screen;
   float l2=d.x*d.x+d.y*d.y;
   float s=fmaxf(fmaxf(a.screen.z,b.screen.z),fmaxf(a.screen.w,b.screen.w));
   float m=s+2.f;
   if(s<=0.f||l2>(float)W*W||l2<.000001f||
      fmaxf(a.screen.x,b.screen.x)<-m||fminf(a.screen.x,b.screen.x)>W+m||
      fmaxf(a.screen.y,b.screen.y)<-m||fminf(a.screen.y,b.screen.y)>H+m) return;
   float len=sqrtf(l2);
   int n=(int)(len/fmaxf(.78f,.46f*s))+1;
   float dt=1.f/n, step=len*dt;
   for(int j=0;j<n;j++){
       float t=(j+.5f)*dt;
       V q=a.screen+t*d;
       if(q.z>0) expose(q.x,q.y,q.z*q.z+q.w*q.w,mix(a.radiance,b.radiance,t)*(q.z*step));
   }
}
static void *zalloc(size_t n, size_t sz){void *p=calloc(n,sz);if(!p){perror("allocation");exit(2);}return p;}
static float *depth;
// Deferred material mode interpolates unit normals instead of colour, so a thin
// highlight can move down a polished surface without locking onto mesh points.
static V *normal_buffer;
static float jitter_x,jitter_y;
typedef struct { V screen,radiance,normal; } Facet;
static inline Facet mesh_project(V p,V c,V normal){
   V d=p-view.origin;
   float q=1.f/fmaxf(view.distance-dot(d,view.z),.01f);
   return (Facet){(V){W*.5f+dot(d,view.x)*view.focal*q+jitter_x,H*.5f-dot(d,view.y)*view.focal*q+jitter_y,q,p.w},c*q,normal*q};
}
static inline void triangle(Facet a,Facet b,Facet c,int deferred){
   V v0=a.screen,v1=b.screen,v2=c.screen;
   if(fmaxf(v0.z,fmaxf(v1.z,v2.z))>24.f)return;
   int x0=(int)fmaxf(0,ceilf(fminf(v0.x,fminf(v1.x,v2.x))-.5f));
   int x1=(int)fminf(W,floorf(fmaxf(v0.x,fmaxf(v1.x,v2.x))+.5f));
   int y0=(int)fmaxf(0,ceilf(fminf(v0.y,fminf(v1.y,v2.y))-.5f));
   int y1=(int)fminf(H,floorf(fmaxf(v0.y,fmaxf(v1.y,v2.y))+.5f));
   if(x0>=x1||y0>=y1)return;
   V u=v1-v0,v=v2-v0;
   float det=u.x*v.y-u.y*v.x;
   if(fabsf(det)<1e-9f)return;
   float inv=1.f/det;
   float ux=v.y*inv,uy=-v.x*inv,vx=-u.y*inv,vy=u.x*inv;
   V ca=a.radiance,cb=b.radiance-ca,cc=c.radiance-ca;
   V na=a.normal,nb=b.normal-na,nc=c.normal-na;
   for(int j=y0;j<y1;j++){
      float k=j+.5f-v0.y;
      int offset=j*W;
      for(int i=x0;i<x1;i++){
         float d=i+.5f-v0.x;
         float r=d*ux+k*uy,s=d*vx+k*vy;
         if(r>=-.000014f&&s>=-.000014f&&r+s<=1.000014f){
            float q=v0.z+r*u.z+s*v.z;
            if(q>depth[i+offset]){
               depth[i+offset]=q;
               film[i+offset]=(ca+r*cb+s*cc)*(1.f/q);
               if(deferred)normal_buffer[i+offset]=(na+r*nb+s*nc)*(1.f/q);
            }
         }
      }
   }
}
// Small screen-space shadow tools. The optional material channel contains
// foreground obscurance. Backdrop shadows are cast onto an out-of-focus plane.
static inline float visibility(int x,int y,float q){
   if(q<=0)return 1;
   float sum=0.f;
   const float d[12][2]={{-3,-2},{-1,-6},{-5,-6},{1,-9},{-13,-6},{-8,-17},{-19,-17},{-9,-27},{-32,-17},{-23,-36},{-52,-27},{-33,-61}};
   for(int n=0;n<12;n++){
      int i=x+(int)(view.scale*d[n][0]),j=y+(int)(view.scale*d[n][1]);
      if(i<0||j<0||i>=W||j>=H)continue;
      float slope=(depth[j*W+i]-q)/(q*q);
      float weight=slope/(.008f+.0056f*n+.001f*n*n)-1.f;
      sum+=fminf(1.f,fmaxf(0.f,weight));
   }
   return 1.f-sum*.071f;
}
static void screen_shadow(const Pass *p){
   if(!depth)return;
   int w=(W+3)/4,h=(H+3)/4;
   float *a=zalloc(w*h,sizeof(float)),*b=zalloc(w*h,sizeof(float));
   const float *k=p->argument;
   for(int j=0;j<H;j++)for(int i=0;i<W;i++)a[(j/4)*w+i/4]+=depth[j*W+i]>0?.0625f:0.f;
   int radius=(int)fmaxf(1.f,k[2]*H*.25f);
   float weight=1.f/(2*radius+1);
   for(int pass=0;pass<3;pass++){
      for(int y=0;y<h;y++){
         float v=0;
         for(int x=-radius;x<w;x++){
            if(x+radius<w)v+=a[y*w+x+radius];
            if(x>radius)v-=a[y*w+x-radius-1];
            if(x>=0)b[y*w+x]=v*weight;
         }
      }
      for(int x=0;x<w;x++){
         float v=0;
         for(int y=-radius;y<h;y++){
            if(y+radius<h)v+=b[(y+radius)*w+x];
            if(y>radius)v-=b[(y-radius-1)*w+x];
            if(y>=0)a[y*w+x]=v*weight;
         }
      }
   }
   for(int y=0;y<H;y++)for(int x=0;x<W;x++){
      if(depth[y*W+x]>0)continue;
      float xx=(x-k[0]*H)*.25f,yy=(y-k[1]*H)*.25f;
      int i=(int)xx,j=(int)yy;
      if(i<0||i+1>=w||j<0||j+1>=h)continue;
      float *q=a+j*w+i;
      float v=lerp(lerp(q[0],q[1],xx-i),lerp(q[w],q[w+1],xx-i),yy-j);
      film[y*W+x]*=1.f-(V){k[3],k[4],k[5],0}*v;
   }
   free(a);free(b);
}
static void apply_material(const Pass *p,Inputs *in){
   int step=((W+3)/4)*4;
   V eye=view.origin+view.z*view.distance;
   V *xyz=zalloc(step,sizeof(V)),*norm=zalloc(step,sizeof(V)),*c=zalloc(step,sizeof(V));
   for(int j=0;j<H;j++){
      int off=j*W;
      V ray=-view.z+view.y*((H*.5f-.5f+jitter_y-j)/view.focal);
      for(int i=0;i<W;i++){
         V normal=normal_buffer[off+i];
         V direction=ray+view.x*((i+.5f-W*.5f-jitter_x)/view.focal);
         V pos=eye+direction*(1.f/fmaxf(.001f,depth[off+i]));
         pos.w=normal.w;
         if(p->kind&16)normal.w=visibility(i,j,depth[off+i]);
         xyz[i]=pos; norm[i]=normal; c[i]=film[off+i];
      }
      p->material(in,xyz,norm,c,step/4);
      for(int i=0;i<W;i++){
         V n=norm[i];
         if(dot(n,n)>0.f)film[off+i]=c[i];
      }
   }
   free(xyz); free(norm); free(c);
}
static void surface(const Pass *p, Inputs *in, int n, int rows){
   V eye=view.origin+view.z*view.distance;
   in->b[19]=eye.x;in->b[20]=eye.y;in->b[21]=eye.z;
   int step=((n+3)/4)*4;
   V *pos=zalloc(step*3,sizeof(V)),*attrs=zalloc(step*3,sizeof(V)),*norm=zalloc(step,sizeof(V));
   Facet *top=zalloc(n*2,sizeof(Facet)),*bot=top+n;
   int deferred=((p->kind&15)==4);
   if(deferred){
      if(!normal_buffer)normal_buffer=zalloc(W*H,sizeof(V));
      else memset(normal_buffer,0,sizeof(V)*W*H);
   }
   int instances=1+(p->kind>>8);
   for(int a=0;a<instances;a++){
   in->b[22]=(float)a; in->b[23]=(a+.5f)/instances;
   in->b[24]=urand((uint32_t)p->seed*697+a*1973);
   for(int j=-1;j<rows;j++){
      if(j+1<rows){
         in->b[2]=(j+1)/(float)(rows-1);
         uint32_t hash=scramble(j+2+(uint32_t)p->seed*15731+a*899u);
         for(int a=3;a<10;a++){hash+=0x9e3779b9u;in->b[a]=urand(hash);}
         int l=((j+1)%3)*step;
         p->draw(in,pos+l,attrs+l,step/4);
      }
      if(j<0)continue;
      int l=(j%3)*step;
      V *here=pos+l,*prev=j?pos+((j+2)%3)*step:here,*next=j+1<rows?pos+((j+1)%3)*step:here;
      for(int i=0;i<n;i++)norm[i]=cross(here[i+(i+1<n)]-here[i-(i>0)],next[i]-prev[i]);
      in->b[2]=j/(float)(rows-1);
      if(!deferred)p->material(in,here,norm,attrs+l,step/4);
      for(int i=0;i<n;i++){
         V g=norm[i];
         if(deferred){ g*=1.f/sqrtf(fmaxf(1e-30f,dot(g,g)));g.w=here[i].w; }
         bot[i]=mesh_project(here[i],attrs[l+i],g);
      }
      if(j>0)for(int i=1;i<n;i++){
         triangle(top[i-1],top[i],bot[i-1],deferred);
         triangle(top[i],bot[i],bot[i-1],deferred);
      }
      Facet *swap=top;top=bot;bot=swap;
   }
   }
   free(pos);free(attrs);free(norm);free(top<bot?top:bot);
   if(deferred)apply_material(p,in);
}
static inline V fetch(Film,float,float);
// Fine, absorbing threads. Integrate the projected line width on two adjacent
// pixels. They attenuate the underlying image and respect the opaque depth.
static void wire(V a,V b,V c){
   float qa=1.f/fmaxf(.02f,view.distance-dot(a-view.origin,view.z));
   float qb=1.f/fmaxf(.02f,view.distance-dot(b-view.origin,view.z));
   Point p=project(a,c),q=project(b,c);
   V u=p.screen,v=q.screen;
   u.x+=jitter_x;u.y+=jitter_y;v.x+=jitter_x;v.y+=jitter_y;
   if(u.y>v.y){V swap=u;u=v;v=swap;float f=qa;qa=qb;qb=f;}
   float r=1.f/fmaxf(.0001f,v.y-u.y);
   int y0=(int)fmaxf(0,ceilf(u.y-.5f)),y1=(int)fminf(H,ceilf(v.y-.5f));
   for(int y=y0;y<y1;y++){
      float t=(y+.5f-u.y)*r;
      float x=lerp(u.x,v.x,t)-.5f;
      if(x<0.f||x>=(W-1))continue;
      int k=y*W+(int)x;
      float inv=lerp(qa,qb,t),opacity=fminf(1,lerp(u.z,v.z,t)),f=x-(int)x;
      if(!depth||depth[k]<=inv)film[k]*=1.f-c*(opacity*(1-f));
      if(!depth||depth[k+1]<=inv)film[k+1]*=1.f-c*(opacity*f);
   }
}
static void shoot(float t,const Pass *p){
   if(p->kind==6){screen_shadow(p);return;}
   int sky=p->kind==2||p->kind==5||p->kind==8;
   V *source=NULL;
   if(p->kind==5){
      source=zalloc(W*H,sizeof(V));
      memcpy(source,film,W*H*sizeof(V));
   }
   int n=sky?W:p->count,count=(n+3)/4, rows=sky?H:p->rows;
   V *xyz=zalloc(count*4,sizeof(V)), *rgb=zalloc(count*4,sizeof(V));
   Inputs in={0};
   in.b[0]=t;
   in.b[1]=(V){0,1,2,3}/(float)(sky?n:n-1);
   if(sky) in.b[1]+=(.5f+(p->kind==8?jitter_x:0.f))/n;
   in.b[10]=4.f/(sky?n:n-1);
   for(int a=0;a<8;a++)in.b[a+11]=p->argument[a];
   if((p->kind&15)==3||(p->kind&15)==4){
      if(!depth)depth=zalloc(W*H,sizeof(float));
      surface(p,&in,n,rows); free(xyz); free(rgb); return;
   }
   for(int j=0;j<rows;j++){
      in.b[2]=(j+.5f-(p->kind==8?jitter_x:0.f))/(float)rows;
      uint32_t hash=scramble(j+1+(uint32_t)p->seed*15731);
      if(!sky)for(int a=3;a<10;a++){
         hash+=0x9e3779b9u;
         if(p->kind==1)in.b[a]=(V){urand(hash),urand(hash+1),urand(hash+2),urand(hash+3)};
         else in.b[a]=urand(hash);
      }
      p->draw(&in,xyz,rgb,count);
      switch(p->kind){
         case 0:{
            Point a=project(xyz[0],rgb[0]);
            for(int i=1;i<n;i++){
               Point b=project(xyz[i],rgb[i]);
               thread(a,b); a=b;
            }
         }break;
         case 1: for(int i=0;i<n;i++)grain(project(xyz[i],rgb[i])); break;
         case 2: memcpy(film+j*W,xyz,n*sizeof(V)); break;
         case 8: for(int i=0;i<n;i++){
            V *q=film+j*W+i; *q=mix(*q,xyz[i],xyz[i].w);
         }break;
         case 7: for(int i=1;i<n;i++)wire(xyz[i-1],xyz[i],rgb[i-1]); break;
         case 5:{
            Film mirror={W,H,source,NULL};
            for(int i=0;i<n;i++){
               V st=xyz[i];
               float x=fminf(W-.5f,fmaxf(.5f,st.x*W));
               float y=fminf(H-.5f,fmaxf(.5f,st.y*H));
               film[j*W+i]=fetch(mirror,x,y)*st.z+st.w;
            }
         }break;
      }
   }
   free(xyz);free(rgb);free(source);
}
// Optical halo from multiple overlapping pyramid levels.
static void reduce(Film a, Film b){
   int w=b.w,h=b.h;
   V *p=b.data,*tmp=b.work;
   for(int y=0;y<h;y++){
      V *row=a.data+2*y*a.w, *next=row+(2*y+1<a.h?a.w:0);
      for(int x=0;x<w;x++){
         int j=x*2,k=j+(j+1<a.w);
         p[y*w+x]=(row[j]+row[k]+next[j]+next[k])*.25f;
      }
   }
   for(int y=0;y<h;y++){
      V *row=p+y*w;
      for(int x=0;x<w;x++)tmp[y*w+x]=(row[x]*2.f+row[x?x-1:x]+row[x+1<w?x+1:x])*.25f;
   }
   for(int y=0;y<h;y++){
      V *row=tmp+y*w,*prev=row-(y?w:0),*next=row+(y+1<h?w:0);
      for(int x=0;x<w;x++)p[y*w+x]=(row[x]*2.f+prev[x]+next[x])*.25f;
   }
}
static void lift(Film a,Film b,float r,float s){
   for(int y=0;y<b.h;y++){
      int k=y/2,j=(y%2)?(k+1<a.h?k+1:k):(k?k-1:k);
      V *p=a.data+k*a.w,*q=a.data+j*a.w,*row=b.data+y*b.w;
      for(int x=0;x<b.w;x++){
         int i=x/2, u=(x%2)?(i+1<a.w?i+1:i):(i?i-1:i);
         row[x]=row[x]*r+((p[i]*3.f+p[u])*3.f+q[i]*3.f+q[u])*(s*.0625f);
      }
   }
}
static inline V positive(V x){return __builtin_elementwise_max(x,(V)0);}
static inline V fetch(Film m,float x,float y){
   float u=fmaxf(0.f,x-.5f),v=fmaxf(0.f,y-.5f);
   int l=(int)u,t=(int)v;
   int r=l+(l+1<m.w),b=t+(t+1<m.h);
   V *a=m.data+t*m.w,*c=m.data+b*m.w;
   return mix(mix(a[l],a[r],u-l),mix(c[l],c[r],u-l),v-t);
}
static void defocus(void){
   for(int j=0;j<H;j++)for(int i=0;i<W;i++){
      int k=j*W+i;
      float q=depth[k];
      if(q<=0.f)continue;
      float r=fabsf(q*view.focus-1.f)*view.aperture*.43f;
      if(r<.04f)continue;
      float scale=.5f;
      int level=1;
      while(r>2.f&&level<6){r*=.5f;scale*=.5f;level++;}
      V d=fetch(mip[level],(i+.5f)*scale,(j+.5f)*scale);
      if(level==1)film[k]=mix(film[k],d,fminf(1,r*.5f));
      else {
         V p=fetch(mip[level-1],(i+.5f)*scale*2,(j+.5f)*scale*2);
         film[k]=mix(p,d,fminf(1,r-1));
      }
   }
}
static void develop(const Plate *s,float t){
   for(int i=1;i<7;i++)reduce(mip[i-1],mip[i]);
   if(depth&&view.aperture>.01f)defocus();
   for(int i=5;i>0;i--)lift(mip[i+1],mip[i],.14f,i==5?s->optics[4]:1.f);
   lift(mip[1],mip[0],1.f,s->optics[3]);
   float exposure=s->optics[2],vignette=s->optics[5],sensor=s->optics[6];
   int k=0;
   for(int y=0;y<H;y++){
      float v=(y+.5f)/H-.5f;
      uint32_t r=scramble(y+(int)(t*1000)*577u);
      for(int x=0;x<W;x++){
         float u=(x+.5f)/W-.5f;
         V c=positive(film[y*W+x]*(exposure*(1.f-vignette*(u*u+v*v))));
         V g=c*(2.22f*c+.109f)/(c*(2.20f*c+.69f)+.185f);
         r^=r<<13;r^=r>>17;r^=r<<5;
         float noise=((r>>8)*5.960464477539063e-8f-.5f)*sensor;
         V d=__builtin_elementwise_min((V)255,positive(__builtin_elementwise_sqrt(g)*255.f+(.5f+noise)));
         print[k++]=(uint8_t)d.x; print[k++]=(uint8_t)d.y; print[k++]=(uint8_t)d.z;
      }
   }
}
int main(int argc,char **argv){
   if(argc!=7){fputs("render ID WIDTH HEIGHT FIRST COUNT TOTAL\n",stderr);return 2;}
   int id=atoi(argv[1]),first=atoi(argv[4]),count=atoi(argv[5]),total=atoi(argv[6]);
   W=atoi(argv[2]); H=atoi(argv[3]);
   if(W<4||H<4||W>16384||H>16384||id<1||id>15||!plates[id]||first<0||count<1||total<1||first+count>total)return 2;
   const Plate *plate=plates[id];
   int w=W,h=H;
   for(int i=0;i<7;i++){
      mip[i]=(Film){w,h,zalloc(w*h,sizeof(V)),i?zalloc(w*h,sizeof(V)):NULL};
      w=(w+1)/2; h=(h+1)/2;
   }
   film=mip[0].data; print=zalloc(W*H,3);
   int taps=(int)fabsf(plate->optics[7]);
   if(taps<1)taps=1;
   V *open=taps>1?zalloc(W*H,sizeof(V)):NULL;
   for(int f=first;f<first+count;f++){
      float t=f/(float)(total>1?total-1:1);
      float shutter=(fabsf(plate->optics[7])-taps);
      for(int a=0;a<taps;a++){
         float dt=((a+.5f)/taps-.5f)*shutter/fmaxf(143,total-1);
         float phase=t+dt;
         if(taps>1){
            jitter_x=(a+.5f)/taps-.5f;
            jitter_y=((a*2+(taps==4?a/2:0))%taps+.5f)/taps-.5f;
         }
         setup_camera(phase,plate); memset(film,0,W*H*sizeof(V));
         if(depth)memset(depth,0,W*H*sizeof(float));
         for(const Pass *p=plate->passes;p->draw;p++)shoot(phase,p);
         if(taps>1){
            if(!a)memcpy(open,film,W*H*sizeof(V));
            else if(a+1<taps)for(int i=0;i<W*H;i++)open[i]+=film[i];
            else for(int i=0;i<W*H;i++)film[i]=(open[i]+film[i])*(1.f/taps);
         }
      }
      develop(plate,t);
      if(fwrite(print,3,W*H,stdout)!=(size_t)(W*H))return 3;
   }
   return fflush(stdout)!=0;
}
