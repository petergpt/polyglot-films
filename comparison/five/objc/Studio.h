#pragma once
#include <objc/objc.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <stdio.h>
#include <math.h>

typedef float P __attribute__((ext_vector_type(2)));
typedef float C __attribute__((ext_vector_type(3)));
typedef unsigned char byte;
typedef struct {
    int w, h, index, frames;
    float t, step, sx, sy;
    byte *pixels;
} Frame;

#define PI 3.14159265358979323846f
#define TAU (PI*2.f)
#define mix(a,b,k) ((a)+((b)-(a))*(k))
#define finline static inline
finline P p(float x,float y){return (P){x,y};}
finline C rgb(float r,float g,float b){return (C){r,g,b};}
finline C hex(int c){return rgb(c>>16,(c>>8)&255,c&255);}
finline float sq(float x){return x*x;}
finline float clip(float x,float a,float b){return fmaxf(a,fminf(b,x));}
finline float sat(float x){return clip(x,0,1);}
finline int maxi(int x,int y){return x>y?x:y;}
finline int mini(int x,int y){return x<y?x:y;}
finline float fract(float x){return x-floorf(x);}
finline float bell(float x){return expf(-x*x);}
finline float ss(float a,float b,float x){float t=sat((x-a)/(b-a));return t*t*(3.f-2.f*t);}
finline float dot(P a,P b){return a.x*b.x+a.y*b.y;}
finline float len2(P a){return dot(a,a);}
finline float len(P a){return sqrtf(len2(a));}
finline P perp(P a){return p(-a.y,a.x);}
finline P unit(P a){return a/sqrtf(.000001f+len2(a));}
finline P dir(float a){return p(cosf(a),sinf(a));}
finline P rot(P v,P r){return v*r.x+perp(v)*r.y;}
finline float dot3(C a,C b){return a.x*b.x+a.y*b.y+a.z*b.z;}
finline float mag(C a){return sqrtf(dot3(a,a));}
finline C norm(C a){return a/sqrtf(.000001f+dot3(a,a));}
finline C cross(C a,C b){return rgb(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
finline uint32_t hash32(uint32_t x){
    x^=x>>16; x*=0x7feb352d; x^=x>>15; x*=0x846ca68b; return x^(x>>16);
}
finline float rnd(uint32_t index){return (hash32(index)>>8)*(1.f/16777216.f);}
finline float noise(float x,float y){
    float i=floorf(x),j=floorf(y); uint32_t k=(int)i+(int)j*65537u;
    x-=i; y-=j; x=x*x*(3-2*x); y=y*y*(3-2*y);
    float a=rnd(k),b=rnd(k+1),c=rnd(k+65537),d=rnd(k+65538);
    return mix(mix(a,b,x),mix(c,d,x),y);
}
finline byte channel(float v){return (byte)clip(v+.5f,0,255);}
finline void expose(byte *pixel,C c){
    pixel[0]=channel(c.x);pixel[1]=channel(c.y);pixel[2]=channel(c.z);
}
finline P bez(P a,P b,P c,P d,float u){
    float v=1-u;
    return a*(v*v*v)+b*(3*v*v*u)+c*(3*v*u*u)+d*(u*u*u);
}
finline P quad(P a,P b,P c,float u){
    float v=1-u;
    return a*(v*v)+b*(2*v*u)+c*(u*u);
}

__attribute__((objc_root_class))
@interface Picture
+ (void)paint:(Frame)frame;
@end

int main(int argc,const char **argv){
    if(argc!=7) return 64;
    int w=atoi(argv[2]),h=atoi(argv[3]),first=atoi(argv[4]),n=atoi(argv[5]),total=atoi(argv[6]);
    if(w<1||h<1||first<0||n<0||total<1||n+first>total) return 64;
    size_t size=(size_t)w*h*3;
    byte *data=malloc(size); if(!data) return 70;
    float step=6.f/total;
    for(int i=first;i<first+n;i++){
        Frame frame={w,h,i,total,i*step,step,1920.f/w,1080.f/h,data};
        [Picture paint:frame];
        if(fwrite(data,1,size,stdout)!=size) return 74;
    }
    free(data);return 0;
}
