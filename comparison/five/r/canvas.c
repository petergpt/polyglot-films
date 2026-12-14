// Batched Cairo bindings for R. No temporal, composition or subject logic.
#include <R.h>
#include <Rinternals.h>
#include <cairo.h>
#include <stdint.h>
#include <math.h>
#include <stdlib.h>
#include <stdio.h>
#define MAXSURF 32
static cairo_surface_t *s[MAXSURF];
static cairo_t *cr[MAXSURF], *g;
static int w,h;
static double sx,sy;
static unsigned char *temp;
#define D(a) REAL(a)
#define N(a) Rf_length(a)
#define VAL(a,i) (D(a)[(i)%N(a)])
#define DB(a) Rf_asReal(a)
#define INT(a) Rf_asInteger(a)
#define NIL R_NilValue
#define RGBA(c) (((c)>>24)&255)/255., (((c)>>16)&255)/255., (((c)>>8)&255)/255., ((c)&255)/255.
static inline void color(SEXP colors,int j) {
  if (N(colors)) { uint32_t c=(uint32_t)VAL(colors,j); cairo_set_source_rgba(g,RGBA(c)); }
}
SEXP cvinit(SEXP width,SEXP height,SEXP vx,SEXP vy){
  w=INT(width); h=INT(height); sx=w/DB(vx); sy=h/DB(vy); temp=malloc((size_t)w*h*4);
  if(!temp) Rf_error("allocation error");
  return NIL;
}
SEXP cvtarget(SEXP target, SEXP clear) {
  int i=INT(target); if(i<0||i>=MAXSURF) Rf_error("invalid canvas");
  if(!s[i]){
    s[i]=cairo_image_surface_create(CAIRO_FORMAT_ARGB32,w,h);
    cr[i]=cairo_create(s[i]);
    cairo_scale(cr[i],sx,sy); cairo_set_line_join(cr[i],CAIRO_LINE_JOIN_ROUND);
    cairo_set_line_cap(cr[i],CAIRO_LINE_CAP_ROUND);
  }
  g=cr[i];
  if(INT(clear)){cairo_save(g);cairo_set_operator(g,CAIRO_OPERATOR_CLEAR);cairo_paint(g);cairo_restore(g);}
  return NIL;
}
SEXP cvop(SEXP action,SEXP args){
  double *a=D(args);
  switch(INT(action)){
    case 0:cairo_save(g);break;
    case 1:cairo_restore(g);break;
    case 2:cairo_translate(g,a[0],a[1]);cairo_rotate(g,a[2]);cairo_scale(g,a[3],a[4]);break;
    case 3:cairo_set_operator(g,(cairo_operator_t)a[0]);break;
    case 4:cairo_rectangle(g,a[0],a[1],a[2],a[3]);cairo_clip(g);break;
    case 5:cairo_set_antialias(g,(cairo_antialias_t)a[0]);break;
    case 6:cairo_set_line_cap(g,(cairo_line_cap_t)a[0]);break;
    case 7:cairo_set_fill_rule(g,(cairo_fill_rule_t)a[0]);break;
  }
  return NIL;
}
SEXP cvgradient(SEXP pos,SEXP colors,SEXP stops){
  double *a=D(pos);
  cairo_pattern_t *p=N(pos)==4 ? cairo_pattern_create_linear(a[0],a[1],a[2],a[3]) :
       cairo_pattern_create_radial(a[0],a[1],a[2],a[3],a[4],a[5]);
  for(int j=0;j<N(colors);j++){
    uint32_t c=(uint32_t)D(colors)[j]; cairo_pattern_add_color_stop_rgba(p,D(stops)[j],RGBA(c));
  }
  cairo_set_source(g,p);cairo_pattern_destroy(p);return NIL;
}
static inline void finish(double width){
  if(width==0) cairo_fill(g);
  else if(width<0) cairo_clip(g);
  else {cairo_set_line_width(g,width);cairo_stroke(g);}
}
SEXP cvpaths(SEXP xx, SEXP yy, SEXP nn, SEXP colors, SEXP widths, SEXP mode){
  int count=N(xx), flags=INT(mode);
  if(N(yy)!=count) Rf_error("unequal x and y");
  double *x=D(xx),*y=D(yy);
  for(int j=0,k=0;k<count;j++){
    int n=INTEGER(nn)[j%N(nn)], end=k+n;
    if(n<1||end>count||((flags&1)&&((n-1)%3))) Rf_error("invalid path sizes");
    color(colors,j);
    cairo_move_to(g,x[k],y[k]);k++;
    if(flags&1){
      for(;k<end;k+=3)cairo_curve_to(g,x[k],y[k],x[k+1],y[k+1],x[k+2],y[k+2]);
    } else {for(;k<end;k++)cairo_line_to(g,x[k],y[k]);}
    if(flags&2)cairo_close_path(g);finish(VAL(widths,j));
  }
  return NIL;
}
SEXP cvellipses(SEXP xx,SEXP yy,SEXP rx,SEXP ry,SEXP angle,SEXP colors,SEXP widths,SEXP type){
  int n=N(xx);if(N(yy)>n)n=N(yy);if(N(rx)>n)n=N(rx);if(N(ry)>n)n=N(ry);
  for(int j=0;j<n;j++){
    double x=VAL(xx,j),y=VAL(yy,j),r=VAL(rx,j),q=VAL(ry,j),a=VAL(angle,j);
    if(r<=0||q<=0)continue;
    color(colors,j);
    if(INT(type)) cairo_rectangle(g,x,y,r,q);
    else {
      if(a==0 && r==q)cairo_arc(g,x,y,r,0,6.283185307179586);
      else {
        cairo_save(g);cairo_translate(g,x,y);cairo_rotate(g,a);cairo_scale(g,r,q);
        cairo_arc(g,0,0,1,0,6.283185307179586);cairo_restore(g);
      }
    }
    finish(VAL(widths,j));
  } return NIL;
}
SEXP cvlayer(SEXP src,SEXP opacity){
  int i=INT(src);
  if(!s[i]) Rf_error("missing image");
  cairo_save(g);cairo_scale(g,1/sx,1/sy);cairo_set_source_surface(g,s[i],0,0);
  cairo_paint_with_alpha(g,DB(opacity));cairo_restore(g);return NIL;
}
static inline int clamp(int a,int b){return a<0?0:(a>=b?b-1:a);}
static void pass(unsigned char *from, unsigned char *to,int r,int m,int n,int u,int v){
  int len=r*2+1;
  double f=1./len;
  for(int x=0;x<n;x++){
    unsigned char *s0=from+x*v,*d0=to+x*v; int b[4]={0};
    for(int i=-r;i<=r;i++)for(int k=0;k<4;k++)b[k]+=s0[clamp(i,m)*u+k];
    for(int i=0;i<m;i++){
      unsigned char *p=s0+clamp(i-r,m)*u,*q=s0+clamp(i+r+1,m)*u;
      for(int k=0;k<4;k++){d0[i*u+k]=(unsigned char)(b[k]*f+.5); b[k]+=q[k]-p[k];}
    }
  }
}
static unsigned char *getbuf(int i){
  if(!s[i])Rf_error("missing surface"); cairo_surface_flush(s[i]);return cairo_image_surface_get_data(s[i]);
}
SEXP cvblur(SEXP src,SEXP dst,SEXP radius,SEXP rounds){
  int i=INT(src),j=INT(dst),r=round(DB(radius)*sx); unsigned char *a=getbuf(i),*b=getbuf(j);
  if(r<1&&a!=b)memcpy(b,a,(size_t)w*h*4);
  else if(r>0)for(int l=0;l<INT(rounds);l++){
    pass(a,temp,r,w,h,4,w*4);pass(temp,b,r,h,w,w*4,4);a=b;
  }
  cairo_surface_mark_dirty(s[j]);return NIL;
}
// Resample a layer through an R-defined regular grid of source coordinates.
static inline double interp(double *data,int a,int b,int pitch,double x,double y){
  double *p=data+a+b*pitch;
  return (p[0]*(1-x)+p[1]*x)*(1-y)+(p[pitch]*(1-x)+p[pitch+1]*x)*y;
}
SEXP cvmesh(SEXP src,SEXP dst,SEXP box,SEXP xx,SEXP yy,SEXP alpha,SEXP cols){
  int i=INT(src),j=INT(dst),nx=INT(cols),ny=N(xx)/nx;
  if(i==j||nx<2||ny<2||N(xx)!=N(yy)||N(xx)!=nx*ny||(N(alpha)!=1&&N(alpha)!=N(xx)))Rf_error("mesh size");
  unsigned char *a=getbuf(i), *b=getbuf(j);
  double x0=D(box)[0]*sx,y0=D(box)[1]*sy,dx=(nx-1)/(D(box)[2]*sx),dy=(ny-1)/(D(box)[3]*sy);
  for(int y=0;y<h;y++){
    double v=(y+.5-y0)*dy;if(v<0||v>=ny-1)continue;int iy=v;v-=iy;
    for(int x=0;x<w;x++){
      double u=(x+.5-x0)*dx;if(u<0||u>=nx-1)continue;int ix=u;u-=ix;
      double X=interp(D(xx),ix,iy,nx,u,v)*sx-.5,Y=interp(D(yy),ix,iy,nx,u,v)*sy-.5;
      double op=N(alpha)==1?D(alpha)[0]:interp(D(alpha),ix,iy,nx,u,v);
      if(X<0||Y<0||X>=w-1||Y>=h-1||op<=0)continue;
      int x1=X,y1=Y; X-=x1;Y-=y1;
      unsigned char *p=a+4*(x1+y1*w), *q=p+w*4,*d=b+4*(x+y*w);
      for(int k=0;k<4;k++)d[k]=(unsigned char)((((p[k]*(1-X)+p[4+k]*X)*(1-Y)+(q[k]*(1-X)+q[4+k]*X)*Y))*op+.5);
    }
  }cairo_surface_mark_dirty(s[j]);return NIL;
}
SEXP cvwrite(SEXP src){
  int i=INT(src); if(cairo_status(cr[i])!=CAIRO_STATUS_SUCCESS) Rf_error("Cairo drawing error");
  unsigned char *a=getbuf(i);
  for(int p=0;p<w*h;p++){temp[3*p]=a[4*p+2];temp[3*p+1]=a[4*p+1];temp[3*p+2]=a[4*p];}
  if(fwrite(temp,3,(size_t)w*h,stdout)!=(size_t)w*h) Rf_error("RGB write");return NIL;
}
