/* R graphics device for coloured geometry. Inputs are world-space point
   matrices, camera axes, reflectance tables and exposure curves, all from R. */
#include <Rinternals.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>

typedef struct {float x,y,z;} V;
typedef struct {V c; float z;} P;
typedef struct {V p,c,n; float x,y,r,u,v;} Vert;
static inline V v(float x,float y,float z){ return (V){x,y,z}; }
static inline V plus(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);}
static inline V minus(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);}
static inline V mul(V a,V b){return v(a.x*b.x,a.y*b.y,a.z*b.z);}
static inline V scale(V a,float s){return v(a.x*s,a.y*s,a.z*s);}
static inline V lerp(V a,V b,float t){return plus(a,scale(minus(b,a),t));}
static inline float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
static inline V cross(V a,V b){return v(a.y*b.z-b.y*a.z,a.z*b.x-b.z*a.x,a.x*b.y-b.x*a.y);}
static inline V normal(V a){return scale(a,1.f/sqrtf(1e-19f+dot(a,a)));}
static inline V get3(double *p){return v(p[0],p[1],p[2]);}
static inline int lo(float a,int L){return a<0?0:a>L?L:(int)a;}
static inline float sat(float t){return fmaxf(0,fminf(1,t));}
static inline float sq(float t){return t*t;}
static int W,H,S,w,h; static float f,cx,cy,clip;
static P *buf; static V X,Y,Z,O; static Vert *vs; static int nv;
static double *mt,*tex; static int M,ts;
static int res; static float power,extent,bias,softness;
static V L,U,D,T; static P *depth;
SEXP shadowR(SEXP args){
    double *a=REAL(args);
    if(!length(args)){power=0;return R_NilValue;}
    if(res!=(int)a[0]){
        res=(int)a[0]; free(depth); depth=malloc((size_t)res*res*sizeof(P));
        if(!depth)error("No shadow buffer");
    }
    extent=a[1];power=a[2];bias=a[3]*extent/res;softness=a[4]*extent/res;
    L=get3(a+5);U=get3(a+8);D=get3(a+11);T=get3(a+14);
    for(int i=0;i<res*res;i++)depth[i].z=1e8f;
    return R_NilValue;
}
static inline V toLight(V p){
    p=minus(p,T);
    return v(dot(p,U),dot(p,D),dot(p,L)-extent*16.f);
}
static inline float lookupShadow(float x,float y,float z){
    V l=toLight(v((x-cx)*z/f,(cy-y)*z/f,-z)); float s=-res*16.f/l.z;
    float u=res*.5f+s*l.x,v=res*.5f-s*l.y;
    if(u<3||v<3||u>res-4||v>res-4)return 0;
    float oc=0; int i=(int)u+res*(int)v;
    for(int d=-res;d<=res;d+=res)for(int e=-1;e<=1;e++){
        float dz=-l.z-depth[i+d+e].z;
        oc+=sat((dz-bias)/softness);
    }
    return oc*(power/9);
}
static inline V table3(double *b,int n,float x,float y){
    x=sat(x)*(n-1); y=sat(y)*(n-1);
    int a=(int)x, d=(int)y;
    if(a>=n-1)a=n-2; if(d>=n-1)d=n-2;
    double *p=b+3*(a+d*n);
    return lerp(lerp(get3(p),get3(p+3),x-a),lerp(get3(p+3*n),get3(p+3*n+3),x-a),y-d);
}
static inline V light(V col,V n) {
    if(!M) return col;
    float x=.5f+.5f*n.x,y=.5f+.5f*n.y;
    return plus(mul(col,table3(mt,M,x,y)),table3(mt+3*M*M,M,x,y));
}
SEXP beginR(SEXP cfg,SEXP sky) {
    double *a=REAL(cfg);
    int u=a[0],j=a[1],s=a[2];
    if(w!=u||h!=j||S!=s){ w=u; h=j; S=s; W=w*S; H=h*S; free(buf);
        buf=malloc((size_t)W*H*sizeof(P)); if(!buf)error("No frame buffer");}
    f=H*a[3]; cx=W*a[4]; cy=H*a[5]; clip=a[6]; X=get3(a+7); Y=get3(a+10); Z=get3(a+13); O=get3(a+16);
    double *back=REAL(sky); int n=sqrt(length(sky)/3);
    for(int y=0;y<H;y+=S)for(int x=0;x<W;x+=S){
        P rgb={table3(back,n,(x+.5f*S)/W,(y+.5f*S)/H),1e8f};
        for(int j=0;j<S;j++)for(int i=0;i<S;i++)buf[(y+j)*W+x+i]=rgb;
    }
    return R_NilValue;
}
static void triangle(Vert *a,Vert *b,Vert *c,int smooth){
    if(-a->p.z<clip||-b->p.z<clip||-c->p.z<clip)return;
    float dx=b->x-a->x,dy=b->y-a->y,ex=c->x-a->x,ey=c->y-a->y,det=dx*ey-ex*dy;
    if(fabsf(det)<1e-8f)return;
    int x0=lo(ceilf(fminf(a->x,fminf(b->x,c->x))),W),x1=lo(floorf(fmaxf(a->x,fmaxf(b->x,c->x)))+1,W);
    int y0=lo(ceilf(fminf(a->y,fminf(b->y,c->y))),H),y1=lo(floorf(fmaxf(a->y,fmaxf(b->y,c->y)))+1,H);
    if(x0>=x1||y0>=y1)return;
    float db=ey/det,dc=-dy/det,eb=-ex/det,ec=dx/det,za=-1.f/a->p.z,zb=-1.f/b->p.z,zc=-1.f/c->p.z;
    V ca=a->c,cb=b->c,cc=c->c;
    if(M&&!smooth){
        V nn=normal(cross(minus(b->p,a->p),minus(c->p,a->p))); if(nn.z<0)nn=scale(nn,-1);
        ca=light(ca,nn); cb=light(cb,nn); cc=light(cc,nn);
    }
    for(int y=y0;y<y1;y++){
        P *r=buf+y*W;
        float ub=(y-a->y)*eb,uc=(y-a->y)*ec;
        for(int x=x0;x<x1;x++){
            float t=(x-a->x)*db+ub,u=(x-a->x)*dc+uc,g=1-t-u;
            if(t < -2e-5f ||u < -2e-5f ||g < -2e-5f)continue;
            float z=1.f/(za*g+zb*t+zc*u); if(z>=r[x].z)continue;
            g*=z*za; t*=z*zb; u*=z*zc;
            V col=plus(scale(ca,g),plus(scale(cb,t),scale(cc,u)));
            if(ts){
                float x=a->u*g+b->u*t+c->u*u,y=a->v*g+b->v*t+c->v*u;
                x=1-fabsf(1-x+2*floorf(.5f*x)); y=1-fabsf(1-y+2*floorf(.5f*y));
                col=mul(col,table3(tex,ts,x,y));
            }
            if(M&&smooth){V n=normal(plus(scale(a->n,g),plus(scale(b->n,t),scale(c->n,u))));
                if(n.z<0)n=scale(n,-1); col=light(col,n);}
            r[x]=(P){col,z};
        }
    }
}
static void stroke(Vert *a,Vert *b,int blend){
    if(-a->p.z<clip||-b->p.z<clip)return;
    float R=fmaxf(a->r,b->r); if(R<.001f)return;
    int x0=lo(ceilf(fminf(a->x,b->x)-R),W),x1=lo(floorf(fmaxf(a->x,b->x)+R)+1,W);
    int y0=lo(ceilf(fminf(a->y,b->y)-R),H),y1=lo(floorf(fmaxf(a->y,b->y)+R)+1,H);
    if(x0>=x1||y0>=y1)return;
    float dx=b->x-a->x,dy=b->y-a->y,iv=1.f/(1e-10f+dx*dx+dy*dy);
    float dr=b->r-a->r,dz=b->p.z-a->p.z;
    V axis=normal(minus(b->p,a->p)); int point=(a==b);
    for(int y=y0;y<y1;y++){
        float yp=y-a->y;
        P *r=buf+y*W;
        int xs=x0,xe=x1;
        if(!point&&fabsf(dy)>R&&fabsf(dx)>R){
            float xm=a->x+yp*dx/dy, span=R*(1+fabsf(dx/dy));
            xs=lo(fmaxf(xs,xm-span),W); xe=lo(fminf(xe,xm+span+1),W);
        }
        for(int x=xs;x<xe;x++){
            float xp=x-a->x, t=point?0:sat((xp*dx+yp*dy)*iv);
            float rr=a->r+dr*t, qx=xp-t*dx,qy=yp-t*dy,d2=qx*qx+qy*qy;
            if(d2>rr*rr||rr<=0)continue;
            float z=-a->p.z-t*dz;
            if(blend){
                if(z>r[x].z)continue; float k=1-d2/(rr*rr);
                if(blend==1)k=k*k*k; else k=sat(6*k);
                r[x].c=plus(r[x].c,scale(lerp(a->c,b->c,t),k)); continue;
            }
            float qz=sqrtf(fmaxf(0,rr*rr-d2)); z-=qz*z/f;
            if(z>=r[x].z)continue;
            V col=lerp(a->c,b->c,t);
            if(M){
                V n=v(qx,-qy,qz);
                if(!point&&t>0&&t<1){
                    float d=sqrtf(dx*dx+dy*dy+1e-10f);
                    n.x-=qz*axis.z*dx/d; n.y+=qz*axis.z*dy/d;
                }
                col=light(col,scale(n,1/rr));
            }
            r[x]=(P){col,z};
        }
    }
}
/* Mode 1 dots, 2 line strips, 3 triangle soup, 4 flat grid,
   5 smooth grid, 6 arbitrary indexed smooth triangles with normals. */
static void primitives(int n,int mode,int nr,int blend,SEXP idx) {
        if(mode==1){for(int i=0;i<n;i++)stroke(vs+i,vs+i,blend);}
    if(mode==2){for(int i=1;i<n;i++)if(i%nr)stroke(vs+i-1,vs+i,blend);}
    if(mode==3||mode==6){
        int *j=INTEGER(idx);
        for(int i=0;i<length(idx);i+=3)triangle(vs+j[i]-1,vs+j[i+1]-1,vs+j[i+2]-1,mode==6);
    }
    if(mode==4||mode==5){
        if(mode==5&&M)for(int i=0;i<n;i++){
            int j=i%nr;
            V u=minus(vs[j==nr-1?i:i+1].p,vs[j==0?i:i-1].p);
            V v=minus(vs[i>=n-nr?i:i+nr].p,vs[i<nr?i:i-nr].p);
            vs[i].n=normal(cross(u,v));
        }
        for(int i=0;i<n-nr;i++)if((i+1)%nr){
            Vert *a=vs+i,*b=a+1,*c=a+nr,*d=c+1;
            triangle(a,b,c,mode==5); triangle(b,c,d,mode==5);
        }
    }

}
SEXP drawR(SEXP cfg,SEXP vtx,SEXP idx,SEXP material,SEXP image) {
    double *a=REAL(cfg), *d=REAL(vtx); int n=nrows(vtx), mode=a[0], nr=a[1], blend=a[2],pixel=a[3];
    if(!n) return R_NilValue;
    if(n>nv){nv=n; vs=realloc(vs,sizeof(Vert)*nv); if(!vs)error("No vertices");}
    mt=REAL(material); M=sqrt(length(material)/6);
    tex=REAL(image); ts=sqrt(length(image)/3);
    for(int i=0;i<n;i++){
        V p=minus(v(d[i],d[i+n],d[i+2*n]),O);
        V q=v(dot(X,p),dot(Y,p),dot(Z,p)); float scale=-f/q.z;
        vs[i]=(Vert){.p=q,.c=v(d[i+3*n],d[i+4*n],d[i+5*n]),
             .x=cx-.5f+scale*q.x,.y=cy-.5f-scale*q.y,.r=d[i+6*n]*(pixel?S:scale)};
        if(ts){vs[i].u=d[i+7*n];vs[i].v=d[i+8*n];}
        if(mode==6){V m=v(d[i+7*n],d[i+8*n],d[i+9*n]); vs[i].n=v(dot(X,m),dot(Y,m),dot(Z,m));}
    }
    primitives(n,mode,nr,blend,idx);
    if(power>0&&!pixel&&!blend&&a[4]){
        int ww=W,hh=H; float sx=cx,sy=cy,fl=f;P *q=buf;
        W=H=res; cx=cy=res*.5f; f=16*res; buf=depth; M=0;
        for(int i=0;i<n;i++){
            V p=toLight(vs[i].p);float s=-f/p.z;
            vs[i].p=p;vs[i].x=cx-.5f+s*p.x;vs[i].y=cy-.5f-s*p.y;vs[i].r=s*d[i+6*n];
        }
        primitives(n,mode,nr,0,idx);
        W=ww;H=hh;cx=sx;cy=sy;f=fl;buf=q;
    }
    return R_NilValue;
}
/* Small mip chain for defocus and highlight diffusion in linear light. */
typedef struct {int x,y; V *p;} Layer;
static Layer plane[8],shine[8];
static void resize(Layer *b,int u,int k) {
    if(u!=b->x||k!=b->y){
        b->x=u; b->y=k; free(b->p);
        b->p=malloc((size_t)u*k*sizeof(V)); if(!b->p)error("No image layer");
    }
}
static inline V sample(Layer b,float x,float y) {
    x=fmaxf(0,fminf(b.x-1.001f,x));y=fmaxf(0,fminf(b.y-1.001f,y));
    int i=x,j=y; V *p=b.p+j*b.x+i;
    return lerp(lerp(p[0],p[1],x-i),lerp(p[b.x],p[b.x+1],x-i),y-j);
}
static inline V at(Layer *layers,int l,float x,float y){
    return sample(layers[l],(x+.5f)/(1<<l)-.5f,(y+.5f)/(1<<l)-.5f);
}
static void reduced(Layer src,Layer *dst,float cutoff){
    int u=(src.x+1)/2,v=(src.y+1)/2;
    resize(dst,u,v);
    for(int y=0;y<v;y++)for(int x=0;x<u;x++){
        V *p=src.p+2*(x+src.x*y);
        int d=(2*y+1<src.y)*src.x,e=(2*x+1<src.x);
        V c=scale(plus(plus(p[0],p[e]),plus(p[d],p[d+e])),.25f);
        if(cutoff>0) c=scale(c,sat(1.f-cutoff/(.001f+fmaxf(c.x,fmaxf(c.y,c.z)))));
        dst->p[y*u+x]=c;
    }
}
/* Optional, flux-preserving highlight reconstruction. A binomial filter
   before each decimation limits phase-dependent flicker. Work one octave
   finer than the usual mip samples, with a final [1 2 1] pass and a
   non-negative cubic B-spline. The three effective blur radii remain
   approximately 2, 8 and 32 pixels at full resolution. */
static Layer luminous[8];
static inline V filter4(V a,V b,V c,V d) {
    return scale(plus(plus(a,d),scale(plus(b,c),3.f)),.125f);
}
static inline V filter3(V a,V b,V c){
    return scale(plus(plus(a,c),scale(b,2.f)),.25f);
}
static void filteredReduce(Layer src,Layer *dst) {
    int nx=(src.x+1)/2,ny=(src.y+1)/2;
    resize(dst,nx,ny);
    for(int y=0;y<ny;y++) {
        int iy[4];
        for(int k=0;k<4;k++)iy[k]=src.x*lo(2*y+k-1,src.y-1);
        for(int x=0;x<nx;x++){
            V r[4];
            int a=lo(x*2-1,src.x-1),b=x*2,c=lo(b+1,src.x-1),d=lo(b+2,src.x-1);
            for(int k=0;k<4;k++){
                V *p=src.p+iy[k];
                r[k]=filter4(p[a],p[b],p[c],p[d]);
            }
            dst->p[x+y*nx]=filter4(r[0],r[1],r[2],r[3]);
        }
    }
}
static void softened(Layer src,Layer *dst){
    resize(dst,src.x,src.y);
    for(int y=0;y<src.y;y++)for(int x=0;x<src.x;x++){
        V r[3];
        int l=lo(x-1,src.x-1),h=lo(x+1,src.x-1);
        for(int k=0;k<3;k++){
            V *p=src.p+src.x*lo(y+k-1,src.y-1);
            r[k]=filter3(p[l],p[x],p[h]);
        }
        dst->p[y*src.x+x]=filter3(r[0],r[1],r[2]);
    }
}
typedef struct {int a,b,c,d; float u,v,w,t;} Spline;
static inline Spline weights(int i,int l,int n){
    float x=(i+.5f)/(1<<l)-.5f;
    int k=floorf(x);
    float t=x-k,u=1.f-t;
    return (Spline){lo(k-1,n-1),lo(k,n-1),lo(k+1,n-1),lo(k+2,n-1),
        u*u*u/6.f,(4.f-6.f*t*t+3.f*t*t*t)/6.f,
        (4.f-6.f*u*u+3.f*u*u*u)/6.f,t*t*t/6.f};
}
static inline V splineSum(V a,V b,V c,V d,Spline t){
    return plus(plus(scale(a,t.u),scale(b,t.v)),plus(scale(c,t.w),scale(d,t.t)));
}
static void addGlowRow(Layer src,int l,int y,float amount,V *tmp,V *out){
    Spline q=weights(y,l,src.y);
    V *a=src.p+src.x*q.a,*b=src.p+src.x*q.b,*c=src.p+src.x*q.c,*d=src.p+src.x*q.d;
    for(int x=0;x<src.x;x++)tmp[x]=splineSum(a[x],b[x],c[x],d[x],q);
    for(int x=0;x<w;x++){
        Spline t=weights(x,l,src.x);
        V color=splineSum(tmp[t.a],tmp[t.b],tmp[t.c],tmp[t.d],t);
        out[x]=plus(out[x],scale(color,amount));
    }
}
static inline V cubicAt(Layer src,int l,int x,int y){
    Spline s=weights(x,l,src.x), t=weights(y,l,src.y);
    V *a=src.p+src.x*t.a,*b=src.p+src.x*t.b,*c=src.p+src.x*t.c,*d=src.p+src.x*t.d;
    return splineSum(splineSum(a[s.a],a[s.b],a[s.c],a[s.d],s),
                     splineSum(b[s.a],b[s.b],b[s.c],b[s.d],s),
                     splineSum(c[s.a],c[s.b],c[s.c],c[s.d],s),
                     splineSum(d[s.a],d[s.b],d[s.c],d[s.d],s),t);
}
/* At high-contrast silhouettes the focus pyramid can carry the same
   staircase as the glow. Match its second moment to the original blur
   when selecting between the smoothly reconstructed scales. */
static inline V roundFocus(V center,int x,int y,int k,float t){
    float squareScale=1<<(2*k);
    float variance=k ? .25f*squareScale*(1.f+3.f*t)-1.f/12.f : t*11.f/12.f;
    if(variance<25.f/12.f)
        return lerp(center,cubicAt(plane[1],1,x,y),variance*(12.f/25.f));
    float loVar=7.f/12.f*squareScale;
    if(variance+.25f<loVar){loVar*=.25f;k--;}
    float alpha=(variance+.25f-loVar)/(3.f*loVar);
    return lerp(cubicAt(plane[k],k,x,y),cubicAt(plane[k+1],k+1,x,y),sat(alpha));
}
static inline uint32_t scramble(uint32_t x){
    x^=x>>16; x*=0x7feb352dU; x^=x>>15; x*=0x846ca68bU; x^=x>>16; return x;
}
static inline unsigned char encode(float z,float j,double *lut,int n) {
    z=fmaxf(0,z);
    float x=(n-1)*z/(1+z);
    int k=fminf(x,n-2);
    return lo(lut[k]+(x-k)*(lut[k+1]-lut[k])+j,255);
}
/* Straight alpha is the intersection of inward half-planes from the caller.
   Widths are measured inward, so the partially covered pixels lie inside. */
SEXP blankR(SEXP arg) {
    int n=asInteger(arg); unsigned char *row=calloc(1,n);
    if(!row||fwrite(row,1,n,stdout)!=(size_t)n)error("Blank frame failed");
    free(row); fflush(stdout);return R_NilValue;
}
SEXP printR(SEXP cfg,SEXP curve,SEXP matte) {
    int sides=length(matte)/3;
    double *planes=REAL(matte);
    double *b=REAL(cfg),*lut=REAL(curve); int n=length(curve)/3;
    float foc=b[0],aperture=b[1]*h,near=b[2],far=b[3],fog=b[4];
    V mist=get3(b+5);
    float ao=b[8],rad=H*b[9],bloom=b[10],cut=b[11],vig=b[12],exposure=b[13],grain=b[14]; uint32_t seed=b[15];
    int L=0; while(L<6&&((h-1)>>(L+1))>=1&&((w-1)>>(L+1))>=1)L++;
    resize(plane,w,h);
    int ox[16],oy[16]; float oz[16];
    for(int k=0;k<16;k++){
        float a=k*2.39996323f,s=(k+.8f)/16.f,r=rad*(.08f+.92f*s*s);
        ox[k]=roundf(cosf(a)*r);oy[k]=roundf(sinf(a)*r);oz[k]=r/f;
    }
    for(int y=0;y<h;y++)for(int x=0;x<w;x++){
        int a=x*S,d=y*S;
        P *p=buf+W*d+a;
        V c=p->c;
        if(S==2)c=scale(plus(plus(p[0].c,p[1].c),plus(p[W].c,p[W+1].c)),.25f);
        float z=p->z;
        if(z<1e7f){
            if(power>0)c=scale(c,1.f-lookupShadow(a+.5f,d+.5f,z));
            if(ao>0){
                float occ=0;
                for(int k=0;k<16;k++){
                    int i=a+ox[k],j=d+oy[k];
                    if((unsigned)i>=W||(unsigned)j>=H)continue;
                    float dz=z-buf[W*j+i].z,t=oz[k]*z;
                    occ+=sat((dz-t*.42f)/(t*1.4f))*sat(1.f-dz/(rad*3.5f*z/f));
                }
                c=scale(c,fmaxf(.1f,1.f-(ao/16.f)*occ));
            }
            if(fog>0)c=lerp(c,mist,fog*sat((z-near)/(far-near)));
        }
        plane[0].p[x+y*w]=c;
    }
    int smoothGlow=length(cfg)>16&&b[16]>0&&bloom>0&&L>0;
    if(aperture>0)for(int i=1;i<=L;i++){
        if(smoothGlow)filteredReduce(plane[i-1],plane+i);
        else reduced(plane[i-1],plane+i,0);
    }
    int rings[3]={1,lo(L-1,3),L-1};
    if(L<2)rings[1]=rings[2]=1;
    V *scratch=NULL;
    if(smoothGlow){
        reduced(plane[0],shine+1,cut);
        for(int i=2;i<L;i++)filteredReduce(shine[i-1],shine+i);
        for(int i=0;i<3;i++)if(!i||rings[i]!=rings[i-1])
            softened(shine[rings[i]],luminous+rings[i]);
        scratch=malloc(2*w*sizeof(V));
        if(!scratch)error("No glow row");
    }
    if(!smoothGlow&&bloom>0)for(int i=1;i<=L;i++)reduced(i==1?plane[0]:shine[i-1],shine+i,i==1?cut:0);
    unsigned char *row=malloc(4*w);
    for(int y=0;y<h;y++){
        if(smoothGlow){
            for(int x=0;x<w;x++)scratch[x]=v(0,0,0);
            float gain[3]={.40f,.35f,.25f};
            for(int i=0;i<3;i++)
                addGlowRow(luminous[rings[i]],rings[i],y,gain[i],scratch+w,scratch);
        }
        for(int x=0;x<w;x++){
            int i=x+w*y;
            V c=plane->p[i];
            if(aperture>0&&L>0){
                float depth=buf[S*(x+W*y)].z;
                float coc=aperture*fabsf(1.f-foc/depth);
                if(coc>.38f){
                    float r=fminf(log2f(coc+.68f),L-.001f);
                    int k=r;
                    if(smoothGlow)c=roundFocus(c,x,y,k,sat(r-k));
                    else c=lerp(k==0?c:at(plane,k,x,y),at(plane,k+1,x,y),sat(r-k));
                }
            }
            if(smoothGlow)c=plus(c,scale(scratch[x],bloom));
            else if(bloom>0&&L>0){
                V halo=plus(plus(scale(at(shine,L<2?L:2,x,y),.4f),scale(at(shine,L<4?L:4,x,y),.35f)),scale(at(shine,L,x,y),.25f));
                c=plus(c,scale(halo,bloom));
            }
            float r2=sq((x+.5f)/w-.5f)+sq((y+.5f)/h-.5f);
            c=scale(c,exposure*fmaxf(.12f,1-vig*r2));
            uint32_t rnd=scramble(i+seed);
            float j=.5f+grain*((int)(rnd&255)+(int)(rnd>>24)-255.f)/255.f;
            row[4*x]=encode(c.x,j,lut,n); row[4*x+1]=encode(c.y,j,lut+n,n); row[4*x+2]=encode(c.z,j,lut+2*n,n);
            float alpha=1.f;
            if(sides){
                float inside=1.f;
                for(int a=0;a<sides;a++){
                    const double *l=planes+3*a;
                    inside=fminf(inside,(float)(l[0]*(x+.5)+l[1]*(y+.5)+l[2]));
                    if(inside<=0)break;
                }
                alpha=1.f-sat(inside)*b[17];
            }
            row[4*x+3]=(unsigned char)(255*alpha+.5f);
        }
        if(fwrite(row,1,4*w,stdout)!=(size_t)(4*w))error("RGBA write failed");
    }
    free(scratch); free(row); fflush(stdout);
    return R_NilValue;
}
