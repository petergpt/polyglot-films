#ifndef CAMERA_H
#define CAMERA_H
#include <math.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

// A small software canvas. Coordinates are in 1920 by 1080 film space.
typedef float P __attribute__((ext_vector_type(2)));
typedef float C __attribute__((ext_vector_type(3)));
typedef float Q __attribute__((ext_vector_type(4)));
typedef struct { int w,h; C *p; } Film;
#define p2(a,b) ((P){(a),(b)})
#define rgb(a,b,c) ((C){(a),(b),(c)})
#define grey(a) ((C)(a))
#define PI 3.14159265358979323846f
#define TAU 6.28318530717958647692f
#define each(F) for(int y=0;y<(F).h;y++)for(int x=0;x<(F).w;x++)
#define pixel(F,x,y) ((F).p[(y)*(F).w+(x)])
#define repeat(i,n) for(int i=0;i<(n);i++)
#define blend(a,b,k) ((a)+((b)-(a))*(k))
static Film frame;
static int W,H;
static float S,I;
static inline float clamp(float x,float lo,float hi){return fminf(hi,fmaxf(lo,x));}
static inline float sat(float x){return clamp(x,0,1);}
static inline float sq(float x){return x*x;}
static inline float cube(float x){return x*x*x;}
static inline float pow4(float x){x*=x;return x*x;}
static inline float pow8(float x){x*=x; x*=x; return x*x;}
static inline float smooth(float t){return t*t*(3-2*t);}
static inline float ss(float a,float b,float t){return smooth(sat((t-a)/(b-a)));}
static inline float frac(float x){return x-floorf(x);}
static inline float dot(P a,P b){return a.x*b.x+a.y*b.y;}
static inline float mag(P a){return sqrtf(dot(a,a));}
static inline P unit(P a){return a/fmaxf(.0001f,mag(a));}
static inline P perp(P a){return p2(-a.y,a.x);}
static inline P dir(float a){return p2(cosf(a),sinf(a));}
static inline P rot(P d,float a){return d*cosf(a)+perp(d)*sinf(a);}
static inline P lerp(P a,P b,float k){return blend(a,b,k);}
static inline C mix(C a,C b,float k){return blend(a,b,k);}
static inline float luma(C a){return a.x*.26f+a.y*.61f+a.z*.13f;}
static inline unsigned hash(unsigned a){
    a^=a>>16; a*=0x7feb352du; a^=a>>15; a*=0x846ca68bu; a^=a>>16;return a;
}
static inline float rnd(unsigned key){return (float)(hash(key)>>8)*(1/16777216.f);}
static inline float rand2(int x,int y){return rnd((unsigned)x*113693u+(unsigned)y*127409u);}
static inline float noise(float u,float v){
    int x=(int)floorf(u), y=(int)floorf(v);
    float a=smooth(u-x),b=smooth(v-y);
    float m=blend(rand2(x,y),rand2(x+1,y),a),n=blend(rand2(x,y+1),rand2(x+1,y+1),a);
    return blend(m,n,b);
}
static inline float oct(float x,float y){
    return .56f*noise(x,y)+.28f*noise(1.61f*x+1.31f*y,1.61f*y-1.31f*x)+.16f*noise(4.1f*x-1.1f*y,1.1f*x+4.1f*y);
}
static Film film(int w,int h){return (Film){w,h,calloc((size_t)w*h,sizeof(C))};}
static void release(Film a){free(a.p);}
static inline C fetch(Film f,float x,float y){
    if(f.w<2||f.h<2)return f.p[0];
    x=clamp(x,0,f.w-1.001f);y=clamp(y,0,f.h-1.001f);
    int i=(int)x,j=(int)y;
    C* b=f.p+j*f.w+i;
    return mix(mix(b[0],b[1],x-i),mix(b[f.w],b[f.w+1],x-i),y-j);
}
static Film halfFilm(Film a){
    if(a.w<2||a.h<2){Film b=film(1,1);b.p[0]=a.p[0];return b;}
    Film b=film(a.w/2,a.h/2);
    each(b){
        C *s=&pixel(a,2*x,2*y);pixel(b,x,y)=(s[0]+s[1]+s[a.w]+s[a.w+1])*.25f;
    }
    return b;
}
static inline C level(Film a,float x,float y,float n){return fetch(a,(x+.5f)/n-.5f,(y+.5f)/n-.5f);}
static inline C hex(unsigned n){return rgb(n>>16,(n>>8)&255,n&255)*(1.f/255);}
static inline unsigned char encode(float k,float d){return (unsigned char)clamp(k*255.f+d+.5f,0,255);}
static void render(float t);
int main(int argc,char **argv){
    if(argc!=6)return 2;
    W=atoi(argv[1]);H=atoi(argv[2]);
    int start=atoi(argv[3]),count=atoi(argv[4]),total=atoi(argv[5]);
    if(W<4||H<4||total<1||start<0||count<0||start+count>total)return 2;
    S=W/1920.f;I=1/S;
    frame=film(W,H);
    unsigned char *row=malloc(W*3);
    for(int seq=start;seq<start+count;seq++){
        memset(frame.p,0,(size_t)W*H*sizeof(C));
        render(seq*6.f/total);
        for(int y=0;y<H;y++){
            repeat(x,W){
                C a=pixel(frame,x,y);
                float d=rand2(x,y)-.5f;
                row[x*3]=encode(a.x,d);row[x*3+1]=encode(a.y,d);row[x*3+2]=encode(a.z,d);
            }
            if(fwrite(row,3,W,stdout)!=(size_t)W)return 1;
        }
    }
    free(row);release(frame);return 0;
}
#endif
