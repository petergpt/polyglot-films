// Scene-independent Cairo canvas, image samplers and RGB24 pipe.
// All five subjects, choreography and lighting calculations live in ARM64.
#include <cairo.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef uint32_t U;
typedef struct { double r,g,b; } RGB;
typedef RGB (*Pixel)(double *,double,double);
static cairo_t *c;
static cairo_surface_t *screen;
static U *frame,*tex[6],*scratch;
static int w,h;
static double sx,sy,v[4096];
static inline double limit(double x,double a,double b){return fmin(b,fmax(a,x));}
static inline U byte(double x){return (unsigned)limit(x+.5,0.,255.);}
static inline U pack(RGB col){return byte(col.r)<<16 | byte(col.g)<<8 | byte(col.b);}
static inline RGB rgb(U q){return (RGB){(q>>16)&255,(q>>8)&255,q&255};}
static inline RGB lerp(RGB a,RGB b,double f){
    return (RGB){a.r+(b.r-a.r)*f,a.g+(b.g-a.g)*f,a.b+(b.b-a.b)*f};
}
static inline double hash(U x){
    x^=x>>16; x*=0x7feb352d; x^=x>>15; x*=0x846ca68b; x^=x>>16;
    return x*(1./4294967296.);
}
double random01(double seed){return hash((U)(int64_t)seed+13213);}
double noise2(double x,double y){
    double i=floor(x),j=floor(y);
    x-=i; y-=j; x=x*x*(3-2*x); y=y*y*(3-2*y);
    U k=(U)(int)i+(U)(int)j*1898519;
    return (hash(k)*(1-x)+hash(k+1)*x)*(1-y)+(hash(k+1898519)*(1-x)+hash(k+1898520)*x)*y;
}
void v_save(void){cairo_save(c);}
void v_restore(void){cairo_restore(c);}
void v_add(void){cairo_set_operator(c,CAIRO_OPERATOR_ADD);}
void v_over(void){cairo_set_operator(c,CAIRO_OPERATOR_OVER);}
void v_screen(void){cairo_set_operator(c,CAIRO_OPERATOR_SCREEN);}
void v_translate(double x,double y){cairo_translate(c,x,y);}
void v_scale(double x,double y){cairo_scale(c,x,y);}
void v_rotate(double theta){cairo_rotate(c,theta);}
void v_rgb(double r,double g,double b,double a){cairo_set_source_rgba(c,r/255,g/255,b/255,a);}
void v_color(U col,double a){RGB q=rgb(col);v_rgb(q.r,q.g,q.b,a);}
void v_paint(void){cairo_paint(c);}
void v_bg(U col,double a){v_color(col,a);v_paint();}
static void stop(cairo_pattern_t *p,double t,U col,double a){
    RGB q=rgb(col);
    cairo_pattern_add_color_stop_rgba(p,t,q.r/255,q.g/255,q.b/255,a);
}
static void gradient(cairo_pattern_t *p,U a,U b,double a0,double a1){
    stop(p,0,a,a0);stop(p,1,b,a1);cairo_set_source(c,p);cairo_pattern_destroy(p);
}
void v_linear(U a,U b,double x,double y,double X,double Y,double a0,double a1){
    gradient(cairo_pattern_create_linear(x,y,X,Y),a,b,a0,a1);
}
void v_radial(U a,U b,double x,double y,double r,double a0,double a1){
    gradient(cairo_pattern_create_radial(x,y,0,x,y,r),a,b,a0,a1);
}
void v_rect(double x,double y,double dx,double dy){cairo_rectangle(c,x,y,dx,dy);cairo_fill(c);}
void v_box(U col,double x,double y,double dx,double dy,double a){v_color(col,a);v_rect(x,y,dx,dy);}
void v_path(void){cairo_new_path(c);}
void v_move(double x,double y){cairo_move_to(c,x,y);}
void v_line(double x,double y){cairo_line_to(c,x,y);}
void v_bez(double x,double y,double X,double Y,double u,double z){cairo_curve_to(c,x,y,X,Y,u,z);}
void v_arc(double x,double y,double r,double a,double b){cairo_arc(c,x,y,r,a,b);}
void v_close(void){cairo_close_path(c);}
void v_clip(void){cairo_clip(c);}
void v_fill(void){cairo_fill(c);}
void v_keep(void){cairo_fill_preserve(c);}
void v_stroke(double d){cairo_set_line_width(c,d);cairo_stroke(c);}
void v_ink(U col,double d,double a){v_color(col,a);v_stroke(d);}
void v_wash(U col,double a){v_color(col,a);v_fill();}
void v_oval(double x,double y,double rx,double ry){
    if(rx<=0||ry<=0)return;
    v_save();v_translate(x,y);v_scale(rx,ry);cairo_new_sub_path(c);cairo_arc(c,0,0,1,0,6.283185307179586);v_restore();
}
void v_disc(U col,double x,double y,double rx,double ry,double a){v_color(col,a);v_oval(x,y,rx,ry);v_fill();}
void v_ring(U col,double x,double y,double rx,double ry,double d,double a){v_oval(x,y,rx,ry);v_ink(col,d,a);}
void v_ray(U col,double x,double y,double X,double Y,double d,double a){v_move(x,y);v_line(X,Y);v_ink(col,d,a);}
void v_glow(U col,double x,double y,double rx,double ry,double a){
    if(rx<=0||ry<=0)return;
    v_save();v_translate(x,y);v_scale(rx,ry);
    cairo_pattern_t *p=cairo_pattern_create_radial(0,0,0,0,0,1);
    stop(p,0,col,a);stop(p,.2,col,a*.67);stop(p,.5,col,a*.22);stop(p,.8,col,a*.033);stop(p,1,col,0);
    cairo_set_source(c,p);cairo_pattern_destroy(p);v_rect(-1,-1,2,2);v_restore();
}
void v_snapshot(double t){
    cairo_surface_flush(screen);
    int n=(int)t;
    if(!tex[n])tex[n]=malloc(w*h*sizeof(U));
    memcpy(tex[n],frame,w*h*sizeof(U));
}
static inline RGB sample(U *buf,double x,double y){
    x=limit(x*sx-.5,0,w-1);y=limit(y*sy-.5,0,h-1);
    int i=(int)x,j=(int)y,dx=i+1<w,dy=j+1<h?w:0;
    U *s=buf+w*j+i;
    return lerp(lerp(rgb(*s),rgb(s[dx]),x-i),lerp(rgb(s[dy]),rgb(s[dy+dx]),x-i),y-j);
}
RGB v_sample(double t,double x,double y){return sample(tex[(int)t],x,y);}
static void boxpass(U *a,U *b,int count,int stride,int step,int lines,int r){
    for(int j=0;j<lines;j++,a+=step,b+=step){
        int p=0,q=0,z=0;
        for(int i=-r;i<count;i++){
            U col=a[(i+r>=count?count-1:i+r)*stride];
            p+=col>>16&255;q+=col>>8&255;z+=col&255;
            if(i==-r){p*=r+1;q*=r+1;z*=r+1;}
            if(i<0)continue;
            int n=r*2+1;
            b[i*stride]=((p+r)/n)<<16|((q+r)/n)<<8|((z+r)/n);
            col=a[(i>r?i-r:0)*stride];
            p-=col>>16&255;q-=col>>8&255;z-=col&255;
        }
    }
}
void v_blur(double t,double radius){
    if(!scratch)scratch=malloc(w*h*sizeof(U));
    int r=(int)(radius*sx+.5);
    if(r<1)return;
    for(int j=0;j<3;j++){
        boxpass(tex[(int)t],scratch,w,1,w,h,r);
        boxpass(scratch,tex[(int)t],h,w,1,w,r);
    }
}
void v_raster(Pixel shader,double x0,double y0,double x1,double y1){
    cairo_surface_flush(screen);
    int a=(int)limit(x0*sx,0,w),b=(int)limit(y0*sy,0,h);
    int m=(int)limit(ceil(x1*sx),0,w),n=(int)limit(ceil(y1*sy),0,h);
    for(int y=b;y<n;y++)for(int x=a;x<m;x++)
        frame[y*w+x]=pack(shader(v,(x+.5)/sx,(y+.5)/sy));
    cairo_surface_mark_dirty(screen);
}
int main(int argc,char **argv){
    if(argc!=7)return 2;
    int id=atoi(argv[1]),start=atoi(argv[4]),count=atoi(argv[5]),total=atoi(argv[6]);
    w=atoi(argv[2]);h=atoi(argv[3]);
    if(w<1||h<1||total<1||count<0||start<0||count+start>total)return 2;
    sx=w/1920.;sy=h/1080.;
    void (*film)(double *)=NULL;
    extern void film1(double*),film2(double*),film3(double*),film4(double*),film5(double*);
#ifdef SCENE_1
    if(id==1)film=film1;
#endif
#ifdef SCENE_2
    if(id==2)film=film2;
#endif
#ifdef SCENE_3
    if(id==3)film=film3;
#endif
#ifdef SCENE_4
    if(id==4)film=film4;
#endif
#ifdef SCENE_5
    if(id==5)film=film5;
#endif
    if(!film)return 3;
    frame=calloc(w*h,sizeof(U));unsigned char *out=malloc(w*h*3);
    screen=cairo_image_surface_create_for_data((unsigned char*)frame,CAIRO_FORMAT_RGB24,w,h,w*4);
    for(int f=start;f<start+count;f++){
        memset(frame,0,w*h*sizeof(U));cairo_surface_mark_dirty(screen);
        c=cairo_create(screen);
        cairo_set_line_cap(c,CAIRO_LINE_CAP_ROUND);cairo_set_line_join(c,CAIRO_LINE_JOIN_ROUND);cairo_scale(c,sx,sy);
        memset(v,0,sizeof(v));v[0]=f*6./total;v[3]=w;v[4]=h;v[5]=3.141592653589793;v[6]=2*v[5];
        film(v);
        if(cairo_status(c)){fprintf(stderr,"%s\n",cairo_status_to_string(cairo_status(c)));return 4;}
        cairo_destroy(c);cairo_surface_flush(screen);
        for(int i=0;i<w*h;i++){U p=frame[i];out[3*i]=p>>16;out[3*i+1]=p>>8;out[3*i+2]=p;}
        if(fwrite(out,1,w*h*3,stdout)!=(size_t)w*h*3)return 5;
    }
    return 0;
}
