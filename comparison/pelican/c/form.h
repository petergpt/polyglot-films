// SPLASH • geometry workshop. X along the road, Y up, Z towards the lens.
// Clang short vectors let us keep the transforms and lighting in ordinary C.
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <math.h>
#include <string.h>
#include <time.h>
typedef float f;
typedef float P __attribute__((ext_vector_type(3)));
typedef int I __attribute__((ext_vector_type(3)));
typedef unsigned char U;
typedef uint32_t Pixel;
#define V(a,b,c) ((P){a,b,c})
#define X V(1,0,0)
#define Y V(0,1,0)
#define Z V(0,0,1)
#define O V(0,0,0)
#define PI 3.14159265358979f
#define TAU (2*PI)
#define RAD (PI/180.f)
#define blend(a,b,t) ((a)+((b)-(a))*(t))
#define LEN(arr) ((int)(sizeof(arr)/sizeof(*(arr))))
#define loop(i,n) for(int i=0;i<(n);i++)
static inline f mn(f a,f b){return a<b?a:b;}
static inline f mx(f a,f b){return a>b?a:b;}
static inline f sat(f a){return mn(1,mx(0,a));}
static inline f sq(f a){return a*a;}
static inline f q4(f a){return sq(sq(a));}
static inline f q8(f a){return sq(q4(a));}
static inline f frac(f a){return a-floorf(a);}
static inline f smooth(f a,f b,f x){f t=sat((x-a)/(b-a)); return t*t*(3-2*t);}
static inline f bump(f x,f a,f b,f c,f d){return smooth(a,b,x)*smooth(d,c,x);}
static inline f dot(P a,P b){P k=a*b;return k.x+k.y+k.z;}
static inline P cross(P a,P b){return a.yzx*b.zxy-a.zxy*b.yzx;}
static inline f length(P a){return sqrtf(dot(a,a));}
static inline P unit(P a){return a*(1.f/sqrtf(dot(a,a)+1.e-22f));}
static inline P orth(P a,P n){return unit(a-dot(a,n)*n);}
static inline P rot(P p,P axis,f a){return p*cosf(a)+cross(axis,p)*sinf(a)+axis*(dot(axis,p)*(1-cosf(a)));}
static inline P rgb(int c){return V((c>>16)&255,(c>>8)&255,c&255);}
static inline P tint(P a,P b,f t){return a+(b-a)*t;}
static inline P ramp(int a,int b,f t){return tint(rgb(a),rgb(b),t);}
static inline uint32_t hash32(uint32_t n){n^=n>>16;n*=0x7feb352du;n^=n>>15;n*=0x846ca68bu;n^=n>>16;return n;}
static inline f rng(int k){return (hash32(k)>>8)*0x1p-24f;}
static inline f noise(int k){return 2.f*rng(k)-1.f;}
static inline P bez(P a,P b,P c,P d,f t){f r=1-t;return a*(r*r*r)+b*(3*t*r*r)+c*(3*t*t*r)+d*(t*t*t);}
static inline P bezdir(P a,P b,P c,P d,f t){f r=1-t;return (b-a)*(r*r)+(c-b)*(2*t*r)+(d-c)*(t*t);}
typedef struct {P o,x,y,z;} Matrix;
#define ID ((Matrix){O,X,Y,Z})
static Matrix model;
static inline P vec(Matrix m,P p){return p.x*m.x+p.y*m.y+p.z*m.z;}
static inline P pos(Matrix m,P p){return m.o+vec(m,p);}
static inline Matrix pivot(Matrix m,P center,P axis,f angle){
    P k=pos(m,center);
    axis=vec(m,axis);
    m.x=rot(m.x,axis,angle);m.y=rot(m.y,axis,angle);m.z=rot(m.z,axis,angle);
    m.o+=k-pos(m,center);return m;
}
static inline Matrix shift(Matrix m,P p){m.o+=vec(m,p); return m;}
typedef struct {P p,n,c; int m; f ao,light;} Vertex;
typedef struct {int a,b,c;} Tri;
static Vertex *verts;
static Tri *tris;
static int nv,nt,cv,ct;
enum {SATIN,PLUME,PEARL,BEAK,POUCH,SKIN,GLASS,PUPIL,GLEAM,STEEL,GILT,PAINT,RUBBER,HIDE,ROCK,WATER,FOAM,DROPLET,UNLIT};
static inline int vertex(P p,P n,P c,int m){
    if(nv>=cv){cv=cv?2*cv:131072;verts=realloc(verts,cv*sizeof(*verts));if(!verts)abort();}
    verts[nv]=(Vertex){pos(model,p),vec(model,n),c,m,0,1};return nv++;
}
static inline void tri(int a,int b,int c){
    if(nt>=ct){ct=ct?ct*2:262144;tris=realloc(tris,ct*sizeof(*tris));if(!tris)abort();}
    tris[nt++]=(Tri){a,b,c};
}
static inline void quad(int a,int b,int c,int d){tri(a,b,d);tri(b,c,d);}
static void sheet(int i0,int nu,int nr,int looped){
    for(int i=1;i<nr;i++)for(int j=0;j<nu-1+looped;j++){
        int a=i0+(i-1)*nu+j,b=j==nu-1?a+1-nu:a+1;
        quad(a,b,b+nu,a+nu);
    }
}
static void normals(int i0,int nu,int nr,int looped){
    loop(i,nr)loop(j,nu){
        int a=i0+i*nu+j;
        P du=verts[j<nu-1?a+1:looped?a+1-nu:a].p-verts[j>0?a-1:looped?a+nu-1:a].p;
        P dv=verts[i<nr-1?a+nu:a].p-verts[i>0?a-nu:a].p;
        P n=cross(du,dv);f l=dot(n,n);
        Vertex *v=verts+a;
        if(l>1.e-19f) v->n=n*((dot(v->n,n)<0?-1.f:1.f)/sqrtf(l));
    }
}
static void ell(P o,P a,P b,P c,P col,int mat,int num){
    int i0=nv,nr=(num+1)/2;
    P ai=a/dot(a,a),bi=b/dot(b,b),ci=c/dot(c,c);
    loop(j,num) {
        f th=TAU*j/num;
        P r=a*cosf(th)+c*sinf(th),rn=ai*cosf(th)+ci*sinf(th);
        for(int i=0;i<=nr;i++){
            f t=PI*(i/(f)nr-.5f),x=cosf(t),y=sinf(t);
            vertex(o+r*x+b*y,unit(rn*x+bi*y),col,mat);
        }
    }
    loop(j,num){
        int a=i0+j*(nr+1),b=j==num-1?i0:a+nr+1;
        loop(i,nr)quad(a+i,b+i,b+i+1,a+i+1);
    }
}
static void egg(P o,P r,P col,int mat,int n){ell(o,X*r.x,Y*r.y,Z*r.z,col,mat,n);}
static void ball(P o,f r,P col,int mat,int n){egg(o,V(r,r,r),col,mat,n);}
static void almond(P a,P b,P axis,f r,f s,P col,int mat,int n){
    P x=unit(b-a),z=unit(cross(x,axis));ell((a+b)*.5f,(b-a)*.5f,cross(z,x)*r,z*s,col,mat,n);
}
static P radial(P n){return unit(cross(n,fabsf(n.z)<.9f?Z:Y));}
static void cone(P a,P b,f r1,f r2,P col,int mat,int n,int caps){
    P d=b-a,u=unit(d),r=radial(u),s=cross(u,r);
    int i0=nv;
    f k=(r1-r2)/length(d);
    loop(i,n){
        f t=TAU*i/n;P p=r*cosf(t)+s*sinf(t),normal=unit(p+u*k);
        vertex(a+p*r1,normal,col,mat);vertex(b+p*r2,normal,col,mat);
    }
    loop(i,n){
        int j=i0+2*i,k=i==n-1?i0:j+2;
        quad(j,k,k+1,j+1);
    }
    if(caps)loop(i,2){
        int o=vertex(i?b:a,i?u:-u,col,mat);
        loop(j,n){P p=verts[i0+2*j+i].p;int v=vertex(O,i?u:-u,col,mat);verts[v].p=p;}
        loop(j,n)tri(o,o+j+1,j==n-1?o+1:o+j+2);
    }
}
static void rod(P a,P b,f r,P c,int m,int n){cone(a,b,r,r,c,m,n,1);}
static void pipe3(P a,P b,P c,P d,f r,f s,P col,int m,int l,int n){
    int i0=nv;P u=radial(unit(bezdir(a,b,c,d,0)));
    for(int i=0;i<=l;i++){
        f t=i/(f)l;P ctr=bez(a,b,c,d,t),dir=unit(bezdir(a,b,c,d,t));
        u=orth(u,dir);P v=cross(dir,u);
        loop(j,n){f ph=TAU*j/n;P nr=u*cosf(ph)+v*sinf(ph);vertex(ctr+nr*blend(r,s,t),nr,col,m);}
    }sheet(i0,n,l+1,1);
}
static void arc(P o,P a,P b,f r,f start,f end,f minor,f deep,P col,int m,int l,int n){
    P z=unit(cross(a,b));
    int i0=nv;
    for(int i=0;i<=l;i++){
        f th=blend(start,end,i/(f)l);P u=a*cosf(th)+b*sinf(th);
        loop(j,n){
            f ph=TAU*j/n;
            P q=u*(r+minor*cosf(ph))+z*(deep*sinf(ph));
            vertex(o+q,unit(u*(deep*cosf(ph))+z*(minor*sinf(ph))),col,m);
        }
    }
    sheet(i0,n,l+1,1);
}
static void tor(P o,P a,P b,f r,f minor,P col,int m,int l,int n){arc(o,a,b,r,0,TAU,minor,minor,col,m,l,n);}
static void plate(P a,P b,P n,P col,int m){
    int k=nv;P x=V(b.x,a.y,a.z),y=V(a.x,b.y,b.z);
    vertex(a,n,col,m);vertex(x,n,col,m);vertex(b,n,col,m);vertex(y,n,col,m);quad(k,k+1,k+2,k+3);
}
static void box(P o,P a,P b,P c,P col,int m){
    P ax[3]={a,b,c};loop(i,3)for(int k=-1;k<=1;k+=2){
        P n=ax[i]*k,u=ax[(i+1)%3],v=ax[(i+2)%3],h=o+n; n=unit(n);
        int q=nv;vertex(h-u-v,n,col,m);vertex(h+u-v,n,col,m);vertex(h+u+v,n,col,m);vertex(h-u+v,n,col,m);quad(q,q+1,q+2,q+3);
    }
}
// Cubic longitudinal cross-sections, with independently tiltable ellipses.
typedef struct {P o,a,b,c;} Ring;
static P cat(P a,P b,P c,P d,f t){
    return b+.5f*t*((c-a)+t*((2*a-5*b+4*c-d)+t*(-a+3*b-3*c+d)));
}
static Ring segment(Ring *rs,int count,f z){
    int i=(int)z;if(i>=count-1)return rs[count-1];
    Ring a=rs[i?i-1:i],b=rs[i],c=rs[i+1],d=rs[i<count-2?i+2:i+1];f t=z-i;
    #define CT(k) cat(a.k,b.k,c.k,d.k,t)
    return (Ring){CT(o),CT(a),CT(b),CT(c)};
    #undef CT
}
static void shell(Ring *rs,int count,int sub,int nu,int m){
    int i0=nv,nl=(count-1)*sub;
    for(int i=0;i<=nl;i++){
        Ring k=segment(rs,count,i/(f)sub);
        loop(j,nu){f phi=TAU*j/nu;P off=k.a*cosf(phi)+k.b*sinf(phi);
            vertex(k.o+off,unit(off),k.c,m);
        }
    }
    normals(i0,nu,nl+1,1);sheet(i0,nu,nl+1,1);
}
