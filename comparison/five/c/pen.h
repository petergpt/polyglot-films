// Immediate mode software primitives, in film space.
#ifndef PEN_H
#define PEN_H
#include "camera.h"
typedef struct {P a,b,c,d;} Arc;
static inline Arc arc(P a,P b,P c,P d){return (Arc){a,b,c,d};}
static inline Arc curve(float ax,float ay,float bx,float by,float cx,float cy,float dx,float dy){
    return arc(p2(ax,ay),p2(bx,by),p2(cx,cy),p2(dx,dy));
}
static inline P cubic(Arc a,float t){
    float v=1-t;
    return a.a*(v*v*v)+3*(a.b*v+a.c*t)*(v*t)+a.d*(t*t*t);
}
static inline P tangent(Arc a,float t){
    return unit((a.b-a.a)*sq(1-t)+(a.c-a.b)*(2*(1-t)*t)+(a.d-a.c)*t*t);
}
static inline float det(P a,P b){return a.x*b.y-b.x*a.y;}
static inline void ink(int x,int y,C c,float alpha,int add){
    C *dst=&pixel(frame,x,y);
    if(add)*dst+=c*alpha;else *dst=mix(*dst,c,sat(alpha));
}
static inline void stroke(P a,P b,float width,C c,float alpha,int add){
    a*=S;b*=S;
    float w=width*S*.5f;
    if(w<=0)return;
    alpha*=sat(2*w);w=fmaxf(.5f,w);
    int x0=fmaxf(0,floorf(fminf(a.x,b.x)-w-.45f)),x1=fminf(W,ceilf(fmaxf(a.x,b.x)+w+.45f));
    int y0=fmaxf(0,floorf(fminf(a.y,b.y)-w-.45f)),y1=fminf(H,ceilf(fmaxf(a.y,b.y)+w+.45f));
    P u=b-a;float k=1/fmaxf(.00001f,dot(u,u));
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
        P d=p2(x+.5f,y+.5f)-a;P r=d-u*sat(dot(d,u)*k);
        float z=dot(r,r);
        if(z>sq(w+.5f))continue;
        ink(x,y,c,alpha*sat(w+.5f-sqrtf(z)),add);
    }
}
static inline void line(P a,P b,float w,C c,float alpha){stroke(a,b,w,c,alpha,0);}
static inline void ray(P a,P b,float w,C c,float alpha){stroke(a,b,w,c,alpha,1);}
static void drawArc(Arc a,float width,C c,float alpha,int n,int add){
    P prev=a.a;
    for(int i=1;i<=n;i++){P q=cubic(a,(float)i/n);stroke(prev,q,width,c,alpha,add);prev=q;}
}
static void ellipse(P a,P radius,C c,float alpha,int add){
    a*=S;radius*=S;
    if(radius.x<=0||radius.y<=0)return;
    float k=fminf(radius.x,radius.y);
    alpha*=sat(k*2);
    radius.x=fmaxf(.5f,radius.x);radius.y=fmaxf(.5f,radius.y);
    int x0=fmaxf(0,floorf(a.x-radius.x-.5f)),x1=fminf(W,ceilf(a.x+radius.x+.5f));
    int y0=fmaxf(0,floorf(a.y-radius.y-.5f)),y1=fminf(H,ceilf(a.y+radius.y+.5f));
    k=fmaxf(.5f,k);
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
        P v=(p2(x+.5f,y+.5f)-a)/radius;
        float s=mag(v);
        ink(x,y,c,alpha*sat((1-s)*k+.5f),add);
    }
}
static inline void disk(P p,float r,C c,float a){ellipse(p,p2(r,r),c,a,0);}
static inline void gem(P p,float r,C c,float a){ellipse(p,p2(r,r),c,a,1);}
static void halo(P a,P r,C c,float alpha){
    a*=S;r*=S;
    if(r.x<.05f||r.y<.05f)return;
    int x0=fmaxf(0,floorf(a.x-r.x)),x1=fminf(W,ceilf(a.x+r.x));
    int y0=fmaxf(0,floorf(a.y-r.y)),y1=fminf(H,ceilf(a.y+r.y));
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
        P d=(p2(x+.5f,y+.5f)-a)/r;
        float e=sat(1-dot(d,d));
        ink(x,y,c,alpha*pow4(e),1);
    }
}
static void tri(P a,P b,P c,C ca,C cb,C cc,float alpha){
    a*=S;b*=S;c*=S;
    int x0=fmaxf(0,fminf(a.x,fminf(b.x,c.x))),x1=fminf(W,ceilf(fmaxf(a.x,fmaxf(b.x,c.x))));
    int y0=fmaxf(0,fminf(a.y,fminf(b.y,c.y))),y1=fminf(H,ceilf(fmaxf(a.y,fmaxf(b.y,c.y))));
    P u=b-a,v=c-a;float k=det(u,v);if(fabsf(k)<1e-6f)return;
    u/=k;v/=k;
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
        P d=p2(x+.5f,y+.5f)-a;
        float bx=det(d,v),cx=det(u,d);
        if(bx>=0&&cx>=0&&bx+cx<=1.00001f)ink(x,y,ca+(cb-ca)*bx+(cc-ca)*cx,alpha,0);
    }
}
static inline void quad(P a,P b,P c,P d,C ca,C cb,C cc,C cd,float alpha){
    tri(a,b,c,ca,cb,cc,alpha);tri(a,c,d,ca,cc,cd,alpha);
}
static inline void block(P a,P b,P c,P d,C col,float alpha){quad(a,b,c,d,col,col,col,col,alpha);}
static inline void box(float x,float y,float w,float h,C c,float alpha){
    int x0=fmaxf(0,roundf(x*S)),x1=fminf(W,roundf((x+w)*S));
    int y0=fmaxf(0,roundf(y*S)),y1=fminf(H,roundf((y+h)*S));
    for(int yy=y0;yy<y1;yy++)for(int xx=x0;xx<x1;xx++)ink(xx,yy,c,alpha,0);
}
static inline C tonemap(C c,float k){
    return c/(1+k*c);
}
#endif
