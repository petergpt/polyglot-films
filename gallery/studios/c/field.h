/*
 * FIELD NOTES
 * Fifteen creatures, all generated in C. Each invocation prints only RGB24.
 */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <math.h>
#include <stdbool.h>
#include <float.h>

#define PI 3.14159265359f
#define TAU 6.28318530718f
#define rep(i,n) for(int i=0; i<(n); i++)
#define min(a,b) fminf((a),(b))
#define max(a,b) fmaxf((a),(b))
#define lerp(a,b,t) ((a)+((b)-(a))*(t))
#define sq(a) ((a)*(a))
typedef struct {float x,y,z;} V;
#define v(a,b,c) ((V){a,b,c})
#define black v(0,0,0)
#define white v(1,1,1)
#define cl(i) v(((i>>16)&255)*(1.f/255),((i>>8)&255)*(1.f/255),(i&255)*(1.f/255))
static inline V add(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);}
static inline V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);}
static inline V mul(V a,float s){return v(a.x*s,a.y*s,a.z*s);}
static inline V dotc(V a,V b){return v(a.x*b.x,a.y*b.y,a.z*b.z);}
static inline float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
static inline float norm2(V a){return dot(a,a);}
static inline float norm(V a){return sqrtf(norm2(a));}
static inline V unit(V a){return mul(a,1.f/sqrtf(1e-18f+norm2(a)));}
static inline V cross(V a,V b){return v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
static inline V plus(V a,V b,float w){return add(a,mul(b,w));}
static inline V mix(V a,V b,float w){return plus(a,sub(b,a),w);}
static inline float sat(float a){return min(1,max(0,a));}
static inline float fit(float a,float b,float t){return sat((t-a)/(b-a));}
static inline float s3(float t){return t*t*(3-2*t);}
static inline float sm(float a,float b,float t){return s3(fit(a,b,t));}
static inline float bell(float t){return expf(-t*t);}
static inline float fract(float t){return t-floorf(t);}
static inline float len(float x,float y){return sqrtf(x*x+y*y);}
static inline float mn(float x,float y,float z){return min(x,min(y,z));}
static inline float mx(float x,float y,float z){return max(x,max(y,z));}
static inline float wav(float x){return .5f+.5f*sinf(x);}
static inline float pow4(float x){x*=x;return x*x;}
static inline float pow8(float x){x*=x;x*=x;return x*x;}
static inline uint32_t hash(uint32_t i){i^=i>>16;i*=0x7feb352d;i^=i>>15;i*=0x846ca68b;return i^(i>>16);}
static inline float hashf(uint32_t i){return (hash(i)>>8)*(1.f/16777216);}
static inline uint32_t pair(int x,int y){return x*0x8da6b343u+y*0xd8163841u;}
static inline float rand2(int x,int y){return hashf(pair(x,y));}
static inline float noise(float x,float y){
 int i=(int)floorf(x),j=(int)floorf(y);
 float a=s3(x-i),b=s3(y-j);
 return lerp(lerp(rand2(i,j),rand2(i+1,j),a),lerp(rand2(i,j+1),rand2(i+1,j+1),a),b);
}
static inline float fbm(float x,float y){
 return noise(x,y)*.52f+noise(2.13f*y+12.3f,-2.13f*x+21.2f)*.28f
    +noise(4.31f*x-2.3f,4.31f*y+4.1f)*.14f+noise(-8.72f*y+3.5f,8.72f*x+27.4f)*.06f;
}
static inline V rx(V a,float t){float c=cosf(t),s=sinf(t);return v(a.x,c*a.y-s*a.z,s*a.y+c*a.z);}
static inline V ry(V a,float t){float c=cosf(t),s=sinf(t);return v(c*a.x+s*a.z,a.y,-s*a.x+c*a.z);}
static inline V rz(V a,float t){float c=cosf(t),s=sinf(t);return v(c*a.x-s*a.y,s*a.x+c*a.y,a.z);}
static inline V reflect(V a,V n){return sub(a,mul(n,2*dot(a,n)));}
static inline V bez(V a,V b,V c,float t){return mix(mix(a,b,t),mix(b,c,t),t);}
static inline V cubic(V a,V b,V c,V d,float t){return mix(bez(a,b,c,t),bez(b,c,d,t),t);}
typedef struct {V col;float z;} Pixel;
extern int W,H,scene;
extern float T,px;
extern Pixel *film;
extern unsigned char *rgb;
static inline unsigned char byte(float f){return (unsigned char)(255*sat(f)+.5f);}
static inline float roll(float a){return a<.8f?a:.8f+.2f*(1-1.f/(1+(a-.8f)*5));}
static inline void storepixel(int i,V c,float grain){
 rgb[i*3]=byte(roll(c.x)+grain);
 rgb[i*3+1]=byte(roll(c.y)+grain);
 rgb[i*3+2]=byte(roll(c.z)+grain);
}

