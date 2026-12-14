// Minimal Cairo XS bridge, plus generic pigment, halation and reflection filters.
// No subjects, camera choreography, motion curves or procedural shapes are here.
#include <stdlib.h>
#include <stdint.h>
#include <math.h>
#include <string.h>
#include <cairo.h>
#include <EXTERN.h>
#include <perl.h>
#include <XSUB.h>

static int W,H,N;
static float sx,sy;
static cairo_surface_t *page,*cache[24];
static cairo_t *c;
static uint32_t *px;
static uint8_t *paper,*red,*green,*blue,*roughx,*roughy;
static int bw,bh;
static float *scratch,*blo;
#define I(n) ((int)SvIV(ST(n)))
#define F(n) ((double)SvNV(ST(n)))
#define SRC(rgb,a) cairo_set_source_rgba(c,((rgb)>>16 &255)*(1./255),((rgb)>>8&255)*(1./255),((rgb)&255)*(1./255),a)
static inline float sat(float x){return fminf(1.f,fmaxf(x,0.f));}
static inline int byte(float x){return (int)fminf(255.f,fmaxf(0,x+.5f));}
static inline unsigned hash(unsigned x){ x ^= x>>16; x*=0x7feb352du; x^=x>>15; x*=0x846ca68bu; return x^(x>>16); }
static inline float lerp(float a,float b,float x){return a+(b-a)*x;}
static float noise(float x,float y,int z){
 int i=(int)x,j=(int)y;
 unsigned h=i+j*234701u+z*9315u;
 float dx=x-i,dy=y-j;
 dx=dx*dx*(3.f-2.f*dx);dy=dy*dy*(3.f-2.f*dy);
 return lerp(lerp((int)hash(h),(int)hash(h+1),dx),lerp((int)hash(h+234701),(int)hash(h+234702),dx),dy)*(1.f/2147483648.f);
}
static void texture(void){
 paper=malloc(N);red=malloc(N);green=malloc(N);blue=malloc(N);
 roughx=malloc(N);roughy=malloc(N);
 for(int y=0;y<H;y++){
  for(int x=0;x<W;x++){
   int k=y*W+x;
   float u=x/sx,v=y/sy;
   float g=(int)hash(k)*(1.f/2147483648.f);
   float a=0,b=0,h=0,s=1.f/2.05f,f=.42f;
   for(int o=0;o<5;++o){
    a+=noise(u*s,v*s,1+o*5)*f;
    b+=noise(u*s,v*s,2+o*5)*f;
    h+=noise(u*s,v*s,3+o*5)*f;
    f*=.74f; s*=.433f;
   }
   float fiber=noise((u+v*.31f)*.1f,(v+.06f*u)*.46f,30);
   float pool=noise(u*.016f,v*.021f,35)*.6f+noise(u*.037f,v*.042f,36)*.4f;
   roughx[k]=byte(128+126*a);roughy[k]=byte(128+126*b);
   paper[k]=byte(128+g*47+47*h+22*fiber);
   red[k]=byte(128+75*pool+38*noise(u*.085f,v*.11f,41));
   green[k]=byte(128+75*pool+38*noise(u*.085f,v*.11f,42));
   blue[k]=byte(128+75*pool+38*noise(u*.085f,v*.11f,43));
  }
 }
}
XS(xs_init){
 dXSARGS;
 W=I(0);H=I(1);N=W*H;sx=W/F(2);sy=H/F(3);bw=(W+3)/4;bh=(H+3)/4;
 if(W<=0||H<=0||W>12288||H>12288)croak("Bad raster size");
 page=cairo_image_surface_create(CAIRO_FORMAT_ARGB32,W,H);
 c=cairo_create(page);px=(uint32_t*)cairo_image_surface_get_data(page);
 cairo_scale(c,sx,sy);
 cairo_set_line_join(c,CAIRO_LINE_JOIN_ROUND);
 cairo_set_line_cap(c,CAIRO_LINE_CAP_ROUND);
 scratch=malloc(bw*bh*3*sizeof(float));
 blo=malloc(bw*bh*3*sizeof(float));
 texture();
 XSRETURN_EMPTY;
}
XS(xs_save){dXSARGS;cairo_save(c);XSRETURN_EMPTY;}
XS(xs_restore){dXSARGS;cairo_restore(c);XSRETURN_EMPTY;}
XS(xs_transform){dXSARGS;
 cairo_translate(c,F(0),F(1));
 if(items>2) cairo_rotate(c,F(2));
 if(items>3)cairo_scale(c,F(3),items>4?F(4):F(3));
 XSRETURN_EMPTY;
}
XS(xs_mode){dXSARGS;
 int op=I(0);
 cairo_set_operator(c,op==1?CAIRO_OPERATOR_ADD:op==2?CAIRO_OPERATOR_SCREEN:op==3?CAIRO_OPERATOR_MULTIPLY:op==4?CAIRO_OPERATOR_DEST_OUT:CAIRO_OPERATOR_OVER);
 XSRETURN_EMPTY;
}
XS(xs_group){dXSARGS;
 if(!items)cairo_push_group(c);
 else {cairo_pop_group_to_source(c);cairo_paint_with_alpha(c,F(0));}
 XSRETURN_EMPTY;
}
XS(xs_grad){dXSARGS;
 cairo_pattern_t *p;
 if(I(0))p=cairo_pattern_create_radial(F(1),F(2),0,F(1),F(2),F(3)>1e-5?F(3):1e-5);
 else p=cairo_pattern_create_linear(F(1),F(2),F(3),F(4));
 for(int i=5;i+2<items;i+=3){
  int col=I(i+1);
  cairo_pattern_add_color_stop_rgba(p,F(i),(col>>16&255)/255.,(col>>8&255)/255.,(col&255)/255.,F(i+2));
 }
 cairo_set_source(c,p);cairo_pattern_destroy(p);
 XSRETURN_EMPTY;
}
XS(xs_ink){dXSARGS;int co=I(0);SRC(co,(items>1?F(1):1.));XSRETURN_EMPTY;}
XS(xs_rect){dXSARGS;cairo_rectangle(c,F(0),F(1),F(2),F(3));cairo_fill(c);XSRETURN_EMPTY;}
XS(xs_ov){dXSARGS;
 double rx=F(2),ry=items>3?F(3):rx;
 if(fabs(rx)>1.e-6&&fabs(ry)>1.e-6){
  cairo_save(c);cairo_translate(c,F(0),F(1));if(items>4)cairo_rotate(c,F(4));
  cairo_scale(c,rx,ry);cairo_arc(c,0,0,1,0,M_PI*2);cairo_restore(c);
  if(items>5&&F(5)>0){cairo_set_line_width(c,F(5));cairo_stroke(c);}
  else cairo_fill(c);
 }
 XSRETURN_EMPTY;
}
XS(xs_line){dXSARGS; // w, control points in order. Width 0 means filled, negative clip.
 double lw=F(0);
 if(items>4){
  cairo_move_to(c,F(1),F(2));
  for(int i=3;i+1<items;i+=2)cairo_line_to(c,F(i),F(i+1));
  if(lw>0){cairo_set_line_width(c,lw);cairo_stroke(c);}
  else if(lw<0)cairo_clip(c);else cairo_fill(c);
 }
 XSRETURN_EMPTY;
}
XS(xs_curve){dXSARGS; // w, start, triple(s) of bezier controls
 double lw=F(0);
 if(items>=9){
  cairo_move_to(c,F(1),F(2));
  for(int i=3;i+5<items;i+=6)cairo_curve_to(c,F(i),F(i+1),F(i+2),F(i+3),F(i+4),F(i+5));
  if(lw>0){cairo_set_line_width(c,lw);cairo_stroke(c);}
  else if(lw<0)cairo_clip(c);else cairo_fill(c);
 }
 XSRETURN_EMPTY;
}
XS(xs_path){dXSARGS; // strings in absolute M, L, C, Q and Z syntax
 double lw=F(0);
 char *p=SvPV_nolen(ST(1)), *end;
 char cmd='M';
 while(*p){
  if(*p==','||*p<=32){p++;continue;}
  if(*p=='Z'||*p=='z'){cairo_close_path(c);p++;continue;}
  if(*p=='M'||*p=='L'||*p=='C'||*p=='Q')cmd=*p++;
  int n=cmd=='C'?6:cmd=='Q'?4:2;
  double v[6];
  for(int i=0;i<n;i++){
   while(*p==','||(*p&&*p<=32))p++;
   v[i]=strtod(p,&end);
   if(p==end)croak("Invalid path at '%s'",p);
   p=end;
  }
  if(cmd=='M'){cairo_move_to(c,v[0],v[1]);cmd='L';}
  else if(cmd=='L')cairo_line_to(c,v[0],v[1]);
  else if(cmd=='C')cairo_curve_to(c,v[0],v[1],v[2],v[3],v[4],v[5]);
  else {
   double x,y;cairo_get_current_point(c,&x,&y);
   cairo_curve_to(c,x/3+v[0]*2/3,y/3+v[1]*2/3,v[2]/3+v[0]*2/3,v[3]/3+v[1]*2/3,v[2],v[3]);
  }
 }
 if(lw>0){cairo_set_line_width(c,lw);cairo_stroke(c);}
 else if(lw<0)cairo_clip(c);else cairo_fill(c);
 XSRETURN_EMPTY;
}
XS(xs_cache){dXSARGS;
 int slot=I(0);if(slot<0||slot>=24)croak("bad cache slot");
 if(items>1){
  if(cache[slot])cairo_surface_destroy(cache[slot]);
  cache[slot]=cairo_image_surface_create(CAIRO_FORMAT_ARGB32,W,H);
  cairo_surface_flush(page);
  memcpy(cairo_image_surface_get_data(cache[slot]),px,N*4);
  cairo_surface_mark_dirty(cache[slot]);
 }
 else if(cache[slot]){
  cairo_surface_flush(page);
  memcpy(px,cairo_image_surface_get_data(cache[slot]),N*4);
  cairo_surface_mark_dirty(page);
 }
 XSRETURN_IV(cache[slot]!=NULL);
}
// Interpolate packed colour, fixed-point weights.
static inline unsigned mixp(unsigned a,unsigned b,unsigned w){
 unsigned rb=0x00ff00ffu;
 return (((a&rb)*(256-w)+(b&rb)*w)>>8&rb)|((((a>>8&rb)*(256-w)+(b>>8&rb)*w))&~rb);
}
static inline unsigned sample(uint32_t *buf,float x,float y){
 x=fminf(fmaxf(x,0),W-1.001f);
 y=fminf(fmaxf(y,0),H-1.001f);
 int i=(int)x,j=(int)y;
 uint32_t *p=buf+j*W+i;
 int u=(x-i)*256,v=(y-j)*256;
 return mixp(mixp(p[0],p[1],u),mixp(p[W],p[W+1],u),v);
}
XS(xs_water){dXSARGS; // horizon, vertical scale, wave amplitude, phase, colour, near tint, far tint
 int horizon=F(0)*sy;float z=F(1),amp=F(2),t=F(3);
 int col=I(4);float a=F(5),b=F(6);
 if(horizon<2||horizon>=H)croak("invalid reflection bounds");
 cairo_surface_flush(page);
 for(int y=horizon;y<H;y++){
  float d=y-horizon,v=d/(H-horizon),h=d/sy;
  float e=amp*(.12f+v*1.2f);
  float m=sinf(h*.29f+t*1.2f)+.25f*sinf(h*.038f-t*.4f);
  float o=noise(10,h*.35f+100+t,97);
  float fy=horizon-2-d/z;
  unsigned tint=(a+(b-a)*v)*256;
  for(int x=0;x<W;x++){
   int k=y*W+x;
   float u=x/sx;
   float r=noise(u*.015f+60+t*.15f,h*.18f+100+t*.3f,7)+.47f*noise(u*.025f+90-t*.23f,h*.61f+94-t*.48f,31);
   float dx=e*(.3f*m+r+o*.6f),dy=e*(r+.3f*m);
   unsigned color=sample(px,x+sx*dx,fminf(horizon-1.002f,fy+dy*sy));
   px[k]=mixp(color,col|0xff000000,tint);
  }
 }
 cairo_surface_mark_dirty(page);
 XSRETURN_EMPTY;
}
static void boxpass(const float *src,float *dst,int w,int h,int rad){
 float norm=1.f/(2*rad+1);
 for(int y=0;y<h;y++){
  float a=0,b=0,d=0;
  const float *line=src+y*w*3;
  for(int x=-rad;x<=rad;x++){const float *p=line+3*(x<0?0:x<w?x:w-1);a+=p[0];b+=p[1];d+=p[2];}
  for(int x=0;x<w;x++){
   float *v=dst+(x*h+y)*3;v[0]=a*norm;v[1]=b*norm;v[2]=d*norm;
   int l=x-rad<0?0:x-rad,r=x+rad+1>=w?w-1:x+rad+1;
   a+=line[r*3]-line[l*3];b+=line[r*3+1]-line[l*3+1];d+=line[r*3+2]-line[l*3+2];
  }
 }
}
static void blur4(int r,int count){
 for(int i=0;i<count;i++){
  boxpass(blo,scratch,bw,bh,r);
  boxpass(scratch,blo,bh,bw,r);
 }
}
XS(xs_finish){dXSARGS;
 int status=cairo_status(c); if(status!=CAIRO_STATUS_SUCCESS)croak("Cairo failed: %s",cairo_status_to_string(status));
 cairo_surface_flush(page);
 float rough=F(0),pig=F(1),grain=F(2),glow=F(3),vign=F(4);
 if(glow>0){
  memset(blo,0,3*bw*bh*sizeof(float));
  for(int y=0;y<H;y++){
   for(int x=0;x<W;x++){
    int i=y*W+x;
    unsigned u=px[i];int r=u>>16&255,g=u>>8&255,b=u&255;
    float k=sat((.35f*r+.52f*g+.13f*b-139.f)*.0095f);
    float *v=blo+((y>>2)*bw+(x>>2))*3;
    v[0]+=r*k*(1.f/16);v[1]+=g*k*(1.f/16);v[2]+=b*k*(1.f/16);
   }
  }
  blur4(1+(int)(4*sx),3);
 }
 SV *out=newSV(N*4);SvPOK_on(out);SvCUR_set(out,N*4);
 uint8_t *dst=(uint8_t*)SvPVX(out);
 float qa=sx*rough/64.f,qb=sy*rough/64.f;
 for(int y=0;y<H;y++){
  float dy=y*(2.f/H)-1;
  for(int x=0;x<W;x++){
   int i=y*W+x;
   float dx=x*(2.f/W)-1;
   unsigned u=sample(px,x+(roughx[i]-128)*qa,y+(roughy[i]-128)*qb);
   // Cairo stores premultiplied colour. Deliver straight RGBA to the compositor.
   const int alpha=u>>24;
   float un=alpha?255.f/alpha:0.f;
   float r=(u>>16&255)*un,g=(u>>8&255)*un,b=(u&255)*un;
   float dl=dx*dx+dy*dy;
   float vig=1.f-vign*dl*dl*.25f;
   float add=(paper[i]-128)*(grain*.16f);
   float gain=pig*.00165f;
   float *v=blo+((y>>2)*bw+(x>>2))*3;
   if(glow>0){
    r+=v[0]*glow*(1-r/260.f);g+=v[1]*glow*(1-g/260.f);b+=v[2]*glow*(1-b/260.f);
   }
   *dst++=byte(r*(vig+(red[i]-128)*gain*(1-r/300.f))+add);
   *dst++=byte(g*(vig+(green[i]-128)*gain*(1-g/300.f))+add);
   *dst++=byte(b*(vig+(blue[i]-128)*gain*(1-b/300.f))+add);
   *dst++=alpha;
  }
 }
 *dst=0; ST(0)=sv_2mortal(out);XSRETURN(1);
}
#define REG(n) newXS("main::_" #n,xs_ ## n,__FILE__)
XS(boot_Pigment){
 dXSARGS;
 REG(init);REG(save);REG(restore);REG(transform);REG(mode);REG(group);REG(grad);REG(ink);REG(rect);REG(ov);REG(line);REG(curve);REG(path);REG(cache);REG(water);REG(finish);
 XSRETURN_YES;
}
