/* A small immediate-mode drawing backend. Ruby sends paths in batches to
   amortize FFI. Only generic primitive rasterization and image operations
   live here. All control points, timing and texture coordinates come from Ruby. */
#include <cairo.h>
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
static cairo_t *layers[14];
static int W,H,idx;
static double sx,sy;
static uint32_t *data(cairo_t *cr){
    cairo_surface_t *s=cairo_get_target(cr);
    cairo_surface_flush(s);
    return (uint32_t*)cairo_image_surface_get_data(s);
}
static void selectlayer(int n,int clear){
    idx=n;
    if(!layers[n]){
        cairo_surface_t *s=cairo_image_surface_create(CAIRO_FORMAT_ARGB32,W,H);
        layers[n]=cairo_create(s);
        cairo_surface_destroy(s);
        cairo_scale(layers[n],sx,sy);
        cairo_set_line_cap(layers[n],CAIRO_LINE_CAP_ROUND);
        cairo_set_line_join(layers[n],CAIRO_LINE_JOIN_ROUND);
    }
    if(clear){
        memset(data(layers[n]),0,W*H*4);
        cairo_surface_mark_dirty(cairo_get_target(layers[n]));
    }
}
void start(int w,int h){
    W=w; H=h;
    sx=w/1920.;sy=h/1080.;
    selectlayer(0,1);
}
static void color(cairo_t *cr, const double *p){
    int c=p[0];
    cairo_set_source_rgba(cr,(c>>16)/255.,((c>>8)&255)/255.,(c&255)/255.,p[1]);
}
static void paint(cairo_t *cr,const double *p){
    if(p[0]>0){
        cairo_set_line_width(cr,p[0]);
        cairo_stroke(cr);
    }else cairo_fill(cr);
}
static inline int clamp(int x, int a, int b){return x<a?a:x>b?b:x;}
static inline uint32_t packx(int b,int g,int r,int a){ return b | (g<<8) | (r<<16) | ((uint32_t)a<<24); }
static void soften(uint32_t *src,uint32_t *dest,int w,int h,int radius){
    float inv=1.f/(2*radius+1);
    for(int i=0;i<h;i++){
        int b=0,g=0,r=0,a=0;
        uint8_t *row=(uint8_t*)(src+i*w);
        for(int k=-radius;k<=radius;k++){ uint8_t *v=row+4*clamp(k,0,w-1);
            b+=v[0];g+=v[1];r+=v[2];a+=v[3];}
        for(int j=0;j<w;j++){
            dest[j*h+i]=packx(b*inv+.5f,g*inv+.5f,r*inv+.5f,a*inv+.5f);
            uint8_t *u=row+4*clamp(j-radius,0,w-1),*v=row+4*clamp(j+radius+1,0,w-1);
            b+=v[0]-u[0];g+=v[1]-u[1];r+=v[2]-u[2];a+=v[3]-u[3];
        }
    }
}
static void blur(cairo_t *cr,double radius,int passes){
    int rad=round(radius*sx); if(rad<1)return;
    uint32_t *src=data(cr),*tmp=malloc(W*H*4);
    for(int n=0;n<passes;n++){
        soften(src,tmp,W,H,rad);
        soften(tmp,src,H,W,rad);
    }
    free(tmp);
    cairo_surface_mark_dirty(cairo_get_target(cr));
}
static inline int lrp(int a,int b,int t){return (a*(256-t)+b*t+128)>>8;}
static inline double mix(double a,double b,double t){return a+(b-a)*t;}
/* Draw a rectangular texture through a user-supplied regular grid of UVs
   and opacity. Bilinear interpolation in both grid and source bitmap. */
static void warp(cairo_t *cr,const double *p){
    double x0=p[0]*sx, y0=p[1]*sy, w=p[2]*sx, h=p[3]*sy;
    int nx=p[4],ny=p[5];
    uint32_t *src=data(layers[(int)p[6]]),*out=data(cr);
    p+=7;
    int left=clamp(ceil(x0-.5),0,W),right=clamp(ceil(x0+w-.5),0,W);
    int top=clamp(ceil(y0-.5),0,H),bottom=clamp(ceil(y0+h-.5),0,H);
    for(int y=top;y<bottom;y++){
        double gy=(y-y0+.5)*ny/h;int j=clamp((int)gy,0,ny-1);gy-=j;
        for(int x=left;x<right;x++){
            double gx=(x-x0+.5)*nx/w;int i=clamp((int)gx,0,nx-1);gx-=i;
            const double *u=p+3*(j*(nx+1)+i), *v=u+3*(nx+1);
            double a=mix(mix(u[2],u[5],gx),mix(v[2],v[5],gx),gy);
            if(a<=0) continue;
            double xx=mix(mix(u[0],u[3],gx),mix(v[0],v[3],gx),gy)*sx-.5;
            double yy=mix(mix(u[1],u[4],gx),mix(v[1],v[4],gx),gy)*sy-.5;
            if(xx<0)xx=0;if(yy<0)yy=0;
            if(xx>W-1.001)xx=W-1.001;if(yy>H-1.001)yy=H-1.001;
            int xi=xx,yi=yy,fx=(xx-xi)*256,fy=(yy-yi)*256,al=clamp(a*256,0,256);
            uint8_t *c=(uint8_t*)(src+yi*W+xi),*d=c+4*W,*o=(uint8_t*)(out+y*W+x);
            int z=lrp(lrp(c[3],c[7],fx),lrp(d[3],d[7],fx),fy);
            int k=256-((z*al+127)/255);
            for(int m=0;m<4;m++){
                int s=lrp(lrp(c[m],c[m+4],fx),lrp(d[m],d[m+4],fx),fy);
                o[m]=(s*al+o[m]*k+128)>>8;
            }
        }
    }
    cairo_surface_mark_dirty(cairo_get_target(cr));
}
void draw_batch(const double *p,long count){
    const double *end=p+count;
    cairo_t *cr=layers[idx];
    while(p<end){
        int op=*p++;
        switch(op){
        case 1: color(cr,p);p+=2; break;
        case 2: case 3:{
            cairo_pattern_t *pat;
            if(op==2){pat=cairo_pattern_create_linear(p[0],p[1],p[2],p[3]);p+=4;}
            else{pat=cairo_pattern_create_radial(p[0],p[1],0,p[2],p[3],p[4]);p+=5;}
            int n=*p++;for(int i=0;i<n;i++){
                int c=p[1];
                cairo_pattern_add_color_stop_rgba(pat,p[0],(c>>16)/255.,((c>>8)&255)/255.,(c&255)/255.,p[2]);p+=3;
            }
            cairo_set_source(cr,pat);cairo_pattern_destroy(pat);break;
        }
        case 4:cairo_move_to(cr,p[0],p[1]);p+=2;break;
        case 5:cairo_line_to(cr,p[0],p[1]);p+=2;break;
        case 6:cairo_curve_to(cr,p[0],p[1],p[2],p[3],p[4],p[5]);p+=6;break;
        case 7:cairo_close_path(cr);break;
        case 8:paint(cr,p++);break;
        case 9:cairo_rectangle(cr,p[0],p[1],p[2],p[3]);paint(cr,p+4);p+=5;break;
        case 10:
            if(p[2]>0&&p[3]>0){
                cairo_save(cr);cairo_translate(cr,p[0],p[1]);
                if(p[4])cairo_rotate(cr,p[4]);cairo_scale(cr,p[2],p[3]);
                cairo_arc(cr,0,0,1,0,2*M_PI);cairo_restore(cr);paint(cr,p+5);}
            p+=6;break;
        case 11:cairo_save(cr);break;
        case 12:cairo_restore(cr);break;
        case 13:cairo_clip(cr);break;
        case 14:cairo_translate(cr,p[0],p[1]);cairo_rotate(cr,p[2]);cairo_scale(cr,p[3],p[4]);p+=5;break;
        case 15:selectlayer(p[0],p[1]);cr=layers[idx];p+=2;break;
        case 16:cairo_save(cr);cairo_identity_matrix(cr);
            cairo_set_operator(cr,p[2]);cairo_set_source_surface(cr,cairo_get_target(layers[(int)p[0]]),p[3]*sx,p[4]*sy);
            cairo_paint_with_alpha(cr,p[1]);cairo_restore(cr);p+=5;break;
        case 17:blur(cr,p[0],p[1]);p+=2;break;
        case 18:warp(cr,p); p+=7+3*((int)p[4]+1)*((int)p[5]+1);break;
        case 19:cairo_set_operator(cr,*p++);break;
        case 20:{
            int n=*p++;cairo_move_to(cr,p[0],p[1]);p+=2;
            for(int i=1;i<n;i++){cairo_line_to(cr,p[0],p[1]);p+=2;}
            paint(cr,p++);break;
        }
        default:fprintf(stderr,"unknown command %d\n",op);abort();
        }
        if(cairo_status(cr)!=CAIRO_STATUS_SUCCESS){fprintf(stderr,"%s\n",cairo_status_to_string(cairo_status(cr)));abort();}
    }
}
void rgb(double grain){
    uint8_t *p=(uint8_t*)data(layers[0]);
    uint8_t *dst=malloc(W*H*3);
    uint32_t state=0x148DFB35;
    for(int j=0;j<W*H;j++,p+=4){
        state^=state<<13;state^=state>>17;state^=state<<5;
        double n=grain*((int)(state&255)+(int)((state>>8)&255)-255)/104.1+0.5;
        dst[j*3]=clamp(p[2]+n,0,255);dst[j*3+1]=clamp(p[1]+n,0,255);dst[j*3+2]=clamp(p[0]+n,0,255);
    }
    fwrite(dst,3,W*H,stdout);fflush(stdout);free(dst);
}
