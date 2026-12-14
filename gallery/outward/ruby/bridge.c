/*
 * Generic, single-threaded raster primitives for Ruby.
 *
 * A thin Cairo command buffer, a separable box blur, scalar noise maps
 * and elementwise float-array operators. No film, material or time logic.
 * Float expressions are evaluated in 32-pixel blocks to avoid allocating
 * a full-size array for each intermediate Ruby expression.
 */
#include <cairo.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <stdio.h>
#define LIMIT 40
#define TILE 32
#define MAX_OPS 1400
static int w,h;
static float sx,sy,dx,dy;
static cairo_surface_t* layers[LIMIT];
static float* maps[LIMIT];

void setup(int width,int height){
    w=width;h=height;sx=w/1600.f;sy=h/900.f;dx=1/sx;dy=1/sy;
}
static cairo_surface_t* surface(int i){
    if (!layers[i]) layers[i]=cairo_image_surface_create(CAIRO_FORMAT_ARGB32,w,h);
    return layers[i];
}
static uint32_t* pixels(int i){
    cairo_surface_t *s=surface(i);cairo_surface_flush(s);
    return (uint32_t*)cairo_image_surface_get_data(s);
}

void paint(int layer,int n,const double* p){
    const double *end=p+n;
    cairo_t *cr=cairo_create(surface(layer));
    cairo_scale(cr,sx,sy);
    cairo_set_line_join(cr,CAIRO_LINE_JOIN_ROUND);
    cairo_set_line_cap(cr,CAIRO_LINE_CAP_ROUND);
    while(p<end){
        int op=(int)*p++;
        switch(op){
            case 0:cairo_new_path(cr);break;
            case 1:cairo_move_to(cr,p[0],p[1]);p+=2;break;
            case 2:cairo_line_to(cr,p[0],p[1]);p+=2;break;
            case 3:cairo_curve_to(cr,p[0],p[1],p[2],p[3],p[4],p[5]);p+=6;break;
            case 4:cairo_close_path(cr);break;
            case 5:cairo_arc(cr,p[0],p[1],p[2],p[3],p[4]);p+=5;break;
            case 6:cairo_arc_negative(cr,p[0],p[1],p[2],p[3],p[4]);p+=5;break;
            case 7:cairo_rectangle(cr,p[0],p[1],p[2],p[3]);p+=4;break;
            case 8:cairo_set_source_rgba(cr,p[0],p[1],p[2],p[3]);p+=4;break;
            case 9:cairo_set_line_width(cr,*p++);break;
            case 10:cairo_fill(cr);break;
            case 11:cairo_stroke(cr);break;
            case 12:cairo_fill_preserve(cr);break;
            case 13:cairo_clip(cr);break;
            case 14:cairo_save(cr);break;
            case 15:cairo_restore(cr);break;
            case 16:cairo_translate(cr,p[0],p[1]);p+=2;break;
            case 17:cairo_rotate(cr,*p++);break;
            case 18:cairo_scale(cr,p[0],p[1]);p+=2;break;
            case 19:cairo_set_operator(cr,(int)*p++);break;
            case 20:cairo_paint_with_alpha(cr,*p++);break;
            case 21:cairo_set_fill_rule(cr,(int)*p++);break;
            case 22:cairo_stroke_preserve(cr);break;
            case 23:case 24:{
                cairo_pattern_t *pt;
                if (op==23){pt=cairo_pattern_create_linear(p[0],p[1],p[2],p[3]);p+=4;}
                else {pt=cairo_pattern_create_radial(p[0],p[1],p[2],p[3],p[4],p[5]);p+=6;}
                int stops=(int)*p++;
                while(stops--){
                    cairo_pattern_add_color_stop_rgba(pt,p[0],p[1],p[2],p[3],p[4]);
                    p+=5;
                }
                cairo_set_source(cr,pt); cairo_pattern_destroy(pt);
                break;
            }
            case 25:{
                cairo_save(cr);cairo_translate(cr,p[1],p[2]);cairo_scale(cr,dx,dy);
                cairo_set_source_surface(cr,surface((int)p[0]),0,0);
                cairo_paint_with_alpha(cr,p[3]);
                cairo_restore(cr);p+=4;break;
            }
            case 26:{
                cairo_save(cr);cairo_set_operator(cr,CAIRO_OPERATOR_CLEAR);cairo_paint(cr);
                cairo_restore(cr);break;
            }
            case 27:cairo_set_line_cap(cr,(int)*p++);break;
            case 28:{int count=(int)*p++;cairo_set_dash(cr,p+1,count,p[0]);p+=count+1;break;}
            case 29:{
                cairo_save(cr);cairo_translate(cr,p[1],p[2]);cairo_scale(cr,dx,dy);
                cairo_mask_surface(cr,surface((int)p[0]),0,0);cairo_restore(cr);p+=3;break;
            }
            case 30:{
                cairo_matrix_t m;cairo_matrix_init(&m,p[0],p[1],p[2],p[3],p[4],p[5]);
                cairo_transform(cr,&m);p+=6;break;
            }
            case 31:cairo_new_sub_path(cr);break;
            default:fprintf(stderr,"Unknown Cairo command %d\n",op);abort();
        }
    }
    cairo_status_t status=cairo_status(cr);
    if (status!=CAIRO_STATUS_SUCCESS){fprintf(stderr,"Cairo error: %s\n",cairo_status_to_string(status));abort();}
    cairo_destroy(cr);
}

static inline int clamp(int x,int lim){return x<0?0:x>=lim?lim-1:x;}
static inline float sat(float p){return fmaxf(0,fminf(p,1));}
static inline float lerp(float a,float b,float f){return a+(b-a)*f;}
static inline float ease(float a){return a*a*(3-2*a);}
static inline uint32_t hash(uint32_t x){
    x^=x>>16;x*=0x7feb352d;x^=x>>15;x*=0x846ca68b;x^=x>>16;return x;
}
static inline float random2(int x,int y,unsigned seed){
    return (float)(hash((uint32_t)x*0x12328a11u+(uint32_t)y*0x93af01f3u+seed)>>8)/16777215.f;
}
void noise(int id,double scale,double stretch,double angle,int count,double decay,int seed){
    if (!maps[id]) maps[id]=malloc(w*h*sizeof(float));
    float *q=maps[id];memset(q,0,w*h*sizeof(float));
    float amp=1,total=0;
    for(int j=0;j<count;++j,scale*=.5,amp*=decay){
        total+=amp;
        float co=cosf(angle)/scale,si=sinf(angle)/scale;
        unsigned k=hash(seed+j*397u);
        for(int y=0;y<h;++y){
            float Y=(y+.5f)*dy;
            for(int x=0;x<w;++x){
                float X=(x+.5f)*dx;
                float u=X*co+Y*si+14.73f, v=(Y*co-X*si)/stretch+8.34f;
                int i=floorf(u),l=floorf(v);u=ease(u-i);v=ease(v-l);
                q[y*w+x]+=amp*lerp(lerp(random2(i,l,k),random2(i+1,l,k),u),
                                  lerp(random2(i,l+1,k),random2(i+1,l+1,k),u),v);
            }
        }
    }
    for(int i=0;i<w*h;++i)q[i]/=total;
}
static uint32_t *tmp;
static void blur_axis(const uint32_t* in,uint32_t* out,int width,int height,int r){
    float f=1.f/(2*r+1);
    for(int y=0;y<height;++y){
        const uint32_t *row=in+y*width;
        int b=0,g=0,a=0,c=0;
        for(int s=-r;s<=r;s++){
            uint32_t p=row[clamp(s,width)];b+=p&255;g+=(p>>8)&255;c+=(p>>16)&255;a+=(p>>24);
        }
        for(int x=0;x<width;++x){
            out[x*height+y]=(unsigned)(b*f+.5f)|((unsigned)(g*f+.5f)<<8)|
                ((unsigned)(c*f+.5f)<<16)|((unsigned)(a*f+.5f)<<24);
            uint32_t l=row[clamp(x-r,width)],u=row[clamp(x+r+1,width)];
            b+=(int)(u&255)-(int)(l&255);g+=(int)((u>>8)&255)-(int)((l>>8)&255);
            c+=(int)((u>>16)&255)-(int)((l>>16)&255);a+=(int)(u>>24)-(int)(l>>24);
        }
    }
}
void blur(int from,int to,double radius,int passes){
    if (!tmp) tmp=malloc(w*h*4);
    int r=(int)fmax(1,round(radius*sx));
    uint32_t *in=pixels(from),*out=pixels(to);
    for(int j=0;j<passes;j++){blur_axis(in,tmp,w,h,r);blur_axis(tmp,out,h,w,r);in=out;}
    cairo_surface_mark_dirty(surface(to));
}

static inline float component(uint32_t p,int channel){
    if(channel==4)return ((p&255)*.09f+((p>>8)&255)*.7f+((p>>16)&255)*.21f)/255.f;
    return (float)((p>>(8*channel))&255)*(1.f/255.f);
}
static inline float sample(const uint32_t *p,const float *m,int k,int c){
    return p?component(p[k],c):m[k];
}
static inline float bilinear(const uint32_t *p,const float *m,int c,float x,float y){
    x=fmaxf(0,fminf(w-1.001f,x*sx-.5f)); y=fmaxf(0,fminf(h-1.001f,y*sy-.5f));
    int u=(int)x,v=(int)y;float tx=x-u,ty=y-v;int i=v*w+u;
    return lerp(lerp(sample(p,m,i,c),sample(p,m,i+1,c),tx),
        lerp(sample(p,m,i+w,c),sample(p,m,i+w+1,c),tx),ty);
}
typedef struct {int op,a,b,c;float k;} inst;
static float regs[MAX_OPS][TILE];
#define EACH for (int j=0;j<TILE;++j)
void expr(int dst,int n,double *code,int r,int g,int b,int a){
    if(n>=MAX_OPS){fprintf(stderr,"Expression has %d registers, limit %d\n",n,MAX_OPS);abort();}
    uint32_t *sources[LIMIT]={0};
    inst ops[MAX_OPS];
    for(int q=0;q<n;++q){
        double *ins=code+5*q;
        ops[q]=(inst){(int)ins[0],(int)ins[1],(int)ins[2],(int)ins[3],ins[4]};
        if((int)ins[0]==1||(int)ins[0]==24||(int)ins[0]==26)sources[(int)ins[1]]=pixels((int)ins[1]);
    }
    uint32_t *out=pixels(dst);
    for(int y=0;y<h;++y)for(int x=0;x<w;x+=TILE){
        int K=y*w+x,tail=(x+TILE>w)?w-x:TILE;
        for(int i=0;i<n;++i){
            inst o=ops[i];
            float *D=regs[i],*A=regs[o.a],*B=regs[o.b],*C=regs[(unsigned)o.c<MAX_OPS?o.c:0];
            switch(o.op){
            case 0:EACH D[j]=o.k;break;
            case 1:{
                const uint32_t *p=sources[o.a]+K;
                for(int j=0;j<tail;++j)D[j]=component(p[j],o.b);
                break;
            }
            case 2:memcpy(D,maps[o.a]+K,tail*sizeof(float));break;
            case 3:EACH D[j]=(x+j+.5f)*dx;break;
            case 4:EACH D[j]=(y+.5f)*dy;break;
            case 5:EACH D[j]=A[j]+B[j];break;
            case 6:EACH D[j]=A[j]-B[j];break;
            case 7:EACH D[j]=A[j]*B[j];break;
            case 8:EACH D[j]=A[j]/B[j];break;
            case 9:EACH D[j]=fminf(A[j],B[j]);break;
            case 10:EACH D[j]=fmaxf(A[j],B[j]);break;
            case 11:EACH D[j]=fabsf(A[j]);break;
            case 12:EACH D[j]=sqrtf(fmaxf(0,A[j]));break;
            case 13:EACH D[j]=A[j]-floorf(A[j]);break;
            case 14:EACH D[j]=floorf(A[j]);break;
            case 15:EACH D[j]=sinf(A[j]);break;
            case 16:EACH D[j]=cosf(A[j]);break;
            case 17:EACH D[j]=sat(A[j]);break;
            case 18:EACH D[j]=ease(sat(A[j]));break;
            case 19:EACH D[j]=lerp(A[j],B[j],C[j]);break;
            case 20:EACH D[j]=atan2f(A[j],B[j]);break;
            case 21:EACH D[j]=powf(fmaxf(A[j],0),o.k);break;
            case 22:EACH D[j]=A[j]>=B[j]?1.f:0.f;break;
            case 23:EACH D[j]=random2(x+j,y,(unsigned)o.k);break;
            case 24:EACH D[j]=bilinear(sources[o.a],NULL,(int)o.k,B[j],C[j]);break;
            case 25:EACH D[j]=bilinear(NULL,maps[o.a],0,B[j],C[j]);break;
            case 26:case 27:{
                int yy=clamp(y+(int)o.k,h),xx=x+o.c;
                uint32_t *ps= o.op==26?sources[o.a]:NULL;
                float *m=maps[o.a];
                EACH D[j]=sample(ps,m,yy*w+clamp(xx+j,w),o.b);break;
            }
            case 28:EACH D[j]=expf(A[j]);break;
            default:fprintf(stderr,"Unknown array operator %d\n",o.op);abort();
            }
        }
        for(int j=0;j<tail;++j)out[K+j]=(uint32_t)(sat(regs[b][j])*255.f+.5f)|
           ((uint32_t)(sat(regs[g][j])*255.f+.5f)<<8)|((uint32_t)(sat(regs[r][j])*255.f+.5f)<<16)|
           ((uint32_t)(sat(regs[a][j])*255.f+.5f)<<24);
    }
    cairo_surface_mark_dirty(surface(dst));
}
/* Cairo stores premultiplied ARGB. Export straight RGBA to the compositor. */
static inline unsigned char straight(unsigned c,unsigned a){
    unsigned v=(255*c+a/2)/a;
    return v>255?255:v;
}
void rgba_bytes(int src,uint8_t *out){
    uint32_t *p=pixels(src);
    for(int i=0;i<w*h;++i){
        uint32_t v=*p++,a=v>>24;
        if (a==255 || a==0) {
            *out++=(v>>16)&255;*out++=(v>>8)&255;*out++=v&255;
        } else {
            *out++=straight((v>>16)&255,a);
            *out++=straight((v>>8)&255,a);
            *out++=straight(v&255,a);
        }
        *out++=a;
    }
}
