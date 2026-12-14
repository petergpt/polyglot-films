// Device for an RGB screen, vector paths and sampled layers. All coordinates, paths,
// gradients, displacements and order of operations arrive through stdin.
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <math.h>
#include <string.h>
#include <dlfcn.h>
#include <cairo.h>
typedef uint32_t Pixel;
static int W,H;
static double S,T;
static Pixel *buffer,*temp;
static cairo_surface_t *raster,*tex[16];
static cairo_t *ctx;
static unsigned char *out;
static void fail(const char *s) { fprintf(stderr,"ink: %s\n",s);exit(1); }
static void snapshot(int i) {
  cairo_surface_flush(raster);
  if(!tex[i])tex[i]=cairo_image_surface_create(CAIRO_FORMAT_ARGB32,W,H);
  cairo_surface_flush(tex[i]); memcpy(cairo_image_surface_get_data(tex[i]),buffer,W*H*4);
  cairo_surface_mark_dirty(tex[i]);
}
// Sliding separable box kernels, including alpha.
static void axis(Pixel *restrict src,Pixel *restrict dst,int r,int n,int m,int sx,int sy){
  const int len=2*r+1;
  for(int y=0;y<m;y++,src+=sy,dst+=sy){
    int a=0,b=0,c=0,d=0;
    for(int x=-r;x<=r;x++){
      Pixel v=src[(x<0?0:x>=n?n-1:x)*sx];a+=(v>>24);b+=((v>>16)&255);c+=((v>>8)&255);d+=(v&255);
    }
    for(int x=0;x<n;x++){
      dst[x*sx]=((a+r)/len<<24)|((b+r)/len<<16)|((c+r)/len<<8)|((d+r)/len);
      Pixel v=src[(x+r+1>=n?n-1:x+r+1)*sx],u=src[(x-r<0?0:x-r)*sx];
      a+=(int)(v>>24)-(int)(u>>24);b+=((v>>16)&255)-((u>>16)&255);
      c+=((v>>8)&255)-((u>>8)&255);d+=(v&255)-(u&255);
    }
  }
}
static void blur(int i,int r,int passes){
  if(r<1)return;
  if(!temp)temp=malloc(W*H*4);
  cairo_surface_flush(tex[i]); Pixel *p=(Pixel*)cairo_image_surface_get_data(tex[i]);
  for(int j=0;j<passes;j++){axis(p,temp,r,W,H,1,W);axis(temp,p,r,H,W,W,1);}
  cairo_surface_mark_dirty(tex[i]);
}
static inline int bound(int x,int n) {return x<0?0:x<n?x:n-1;}
static inline Pixel mix(Pixel a,Pixel b,int w) {
  const uint32_t mask=0x00ff00ffu;
  uint32_t rb=((a&mask)*(256-w)+(b&mask)*w+0x800080u)>>8;
  uint32_t ag=(((a>>8)&mask)*(256-w)+((b>>8)&mask)*w+0x800080u);
  return (rb&mask)|(ag&~mask);
}
static inline Pixel sample(Pixel *p,float x,float y){
  x=fmaxf(0,fminf(x,W-1.001f));y=fmaxf(0,fminf(y,H-1.001f));
  int j=(int)y,i=(int)x; p+=j*W+i;
  int tx=(int)((x-i)*256),ty=(int)((y-j)*256);
  int ex=W>1,ey=H>1?W:0;
  return mix(mix(p[0],p[ex],tx),mix(p[ey],p[ey+ex],tx),ty);
}
static void remap(float *a){
  cairo_surface_flush(raster); int slot=a[0],nx=a[5],ny=a[6];
  cairo_surface_flush(tex[slot]); Pixel *p=(Pixel*)cairo_image_surface_get_data(tex[slot]);
  float x0=a[1]*S,y0=a[2]*T,x1=x0+a[3]*S,y1=y0+a[4]*T;
  int lx=bound(ceilf(x0-.5f),W+1),ly=bound(ceilf(y0-.5f),H+1);
  int rx=bound(ceilf(x1-.5f),W+1),ry=bound(ceilf(y1-.5f),H+1);
  float dx=nx/(x1-x0),dy=ny/(y1-y0);
  float *q=a+7;
  for(int y=ly;y<ry;y++){
    float v=(y+.5f-y0)*dy; int j=bound((int)v,ny);v-=j;
    for(int x=lx;x<rx;x++){
      float u=(x+.5f-x0)*dx;int i=bound((int)u,nx);u-=i;
      float *t=q+3*(j*(nx+1)+i),*s=t+3*(nx+1);
      float d[3];
      for(int k=0;k<3;k++)d[k]=((1-u)*t[k]+u*t[k+3])*(1-v)+((1-u)*s[k]+u*s[k+3])*v;
      int o=x+y*W;
      buffer[o]=mix(buffer[o],sample(p,d[0]*S-.5f,d[1]*T-.5f),bound((int)(256*d[2]),257));
    }
  }cairo_surface_mark_dirty(raster);
}
static void path(float *p,int n){
  cairo_new_path(ctx);
  while(n>0){
    int op=*p++;n--;
    switch(op){
      case 0:cairo_move_to(ctx,p[0],p[1]);p+=2;n-=2;break;
      case 1:cairo_line_to(ctx,p[0],p[1]);p+=2;n-=2;break;
      case 2:cairo_curve_to(ctx,p[0],p[1],p[2],p[3],p[4],p[5]);p+=6;n-=6;break;
      case 3:cairo_close_path(ctx);break;
      case 4:cairo_rectangle(ctx,p[0],p[1],p[2],p[3]);p+=4;n-=4;break;
      case 5:cairo_save(ctx);cairo_translate(ctx,p[0],p[1]);cairo_rotate(ctx,p[4]);cairo_scale(ctx,fmax(.001,p[2]),fmax(.001,p[3]));cairo_new_sub_path(ctx);cairo_arc(ctx,0,0,1,0,6.28318530718);cairo_close_path(ctx);cairo_restore(ctx);p+=5;n-=5;break;
      default:fail("path");
    }
  }
}
static void source(float *p,int n){
  if(*p==0){int col=p[1];cairo_set_source_rgba(ctx,(col>>16)/255.,((col>>8)&255)/255.,(col&255)/255.,p[2]);return;}
  int i=*p==1?5:7;
  cairo_pattern_t *g=*p==1?cairo_pattern_create_linear(p[1],p[2],p[3],p[4]):
    cairo_pattern_create_radial(p[1],p[2],p[3],p[4],p[5],p[6]);
  for(;i<n;i+=3){int col=p[i+1];cairo_pattern_add_color_stop_rgba(g,p[i],(col>>16)/255.,((col>>8)&255)/255.,(col&255)/255.,p[i+2]);}
  cairo_set_source(ctx,g);cairo_pattern_destroy(g);
}
static void shader(float *p,int n){
  typedef void (*filter)(int,int,Pixel*,Pixel**,float*,int);
  static filter fn[32];int id=*p++;
  if(!fn[id]){char loc[80];snprintf(loc,sizeof loc,"./.work/filter%d.dylib",id);
    void *module=dlopen(loc,RTLD_NOW|RTLD_LOCAL); if(!module)fail(dlerror());
    fn[id]=(filter)dlsym(module,"shade");if(!fn[id])fail(dlerror());}
  cairo_surface_flush(raster);Pixel *data[16]={0};
  for(int i=0;i<16;i++)if(tex[i]){cairo_surface_flush(tex[i]);data[i]=(Pixel*)cairo_image_surface_get_data(tex[i]);}
  fn[id](W,H,buffer,data,p,n-1);cairo_surface_mark_dirty(raster);
}
int main(int argc,char **argv){
  if(argc!=3)return 1;
  W=atoi(argv[1]);H=atoi(argv[2]);S=W/1920.;T=H/1080.;
  raster=cairo_image_surface_create(CAIRO_FORMAT_ARGB32,W,H);
  ctx=cairo_create(raster);buffer=(Pixel*)cairo_image_surface_get_data(raster);
  out=malloc(W*H*3);cairo_scale(ctx,S,T);cairo_set_line_cap(ctx,CAIRO_LINE_CAP_ROUND);
  cairo_set_line_join(ctx,CAIRO_LINE_JOIN_ROUND);
  uint32_t code;size_t cap=128; float *p=malloc(4*cap);
  while(fread(&code,4,1,stdin)){
    uint32_t op=code&255;size_t n=code>>8;
    if(n>cap){cap=n+128;p=realloc(p,cap*4);}
    if(fread(p,4,n,stdin)!=n)fail("truncated command");
    switch(op){
      case 0:{cairo_surface_flush(raster);for(int i=0;i<W*H;i++){Pixel v=buffer[i];out[3*i]=v>>16;out[3*i+1]=v>>8;out[3*i+2]=v;}
        if(fwrite(out,3,W*H,stdout)!=(size_t)(W*H)) return 1;
        fflush(stdout);break;}
      case 1:source(p,n);break;case 2:path(p,n);break;
      case 3:if(*p>0){cairo_set_line_width(ctx,*p);cairo_stroke_preserve(ctx);}else cairo_fill_preserve(ctx);break;
      case 4:cairo_save(ctx);break;case 5:cairo_restore(ctx);break;
      case 6:cairo_clip(ctx);break;
      case 7:cairo_translate(ctx,p[0],p[1]);cairo_rotate(ctx,p[2]);cairo_scale(ctx,p[3],p[4]);break;
      case 8:cairo_set_operator(ctx,*p==1?CAIRO_OPERATOR_ADD:*p==2?CAIRO_OPERATOR_SCREEN:*p==3?CAIRO_OPERATOR_MULTIPLY:CAIRO_OPERATOR_OVER);break;
      case 9:snapshot(*p);break;
      case 10:blur(*p,(int)(p[1]*S+.5),p[2]);break;
      case 11:cairo_save(ctx);cairo_identity_matrix(ctx);cairo_set_source_surface(ctx,tex[(int)*p],0,0);cairo_paint_with_alpha(ctx,p[1]);cairo_restore(ctx);break;
      case 12:cairo_save(ctx);cairo_set_operator(ctx,CAIRO_OPERATOR_CLEAR);cairo_paint(ctx);cairo_restore(ctx);break;
      case 13:remap(p);break;
      case 14:shader(p,n);break;
      case 15:cairo_paint_with_alpha(ctx,*p);break;
      case 16:cairo_set_dash(ctx,n>1?(double[]){p[0],p[1]}:NULL,n>1?2:0,n>2?p[2]:0);break;
      case 17:cairo_new_path(ctx);cairo_move_to(ctx,p[1],p[2]);for(size_t i=3;i<n;i+=2)cairo_line_to(ctx,p[i],p[i+1]);if(p[0]>0){cairo_set_line_width(ctx,p[0]);cairo_stroke(ctx);}else cairo_fill(ctx);break;
      default:fail("command");
    }
    if(cairo_status(ctx)!=CAIRO_STATUS_SUCCESS)fail(cairo_status_to_string(cairo_status(ctx)));
  }return 0;
}
