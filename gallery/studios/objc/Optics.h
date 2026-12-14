// Herbarium. A tiny single-threaded, floating point camera for moving botanical studies.
#pragma once
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <math.h>
#include <simd/simd.h>
#include <stdbool.h>
#include <string.h>

#define INL static inline __attribute__((always_inline))
typedef simd_float2 U;
typedef simd_float3 V;
typedef simd_float4 Q;
typedef uint32_t RNG;
static const float Pi = 3.141592653589793f, Tau = 6.283185307179586f;
static const V X={1,0,0}, Y={0,1,0}, Z={0,0,1}, B={0,0,0}, W={1,1,1};
INL V v(float x,float y,float z){return (V){x,y,z};}
INL U uv(float x,float y){return (U){x,y};}
INL Q q(V a,float b){return (Q){a.x,a.y,a.z,b};}
INL float lo(float a,float b){return fminf(a,b);}
INL float hi(float a,float b){return fmaxf(a,b);}
INL float clampf(float v,float a,float b){return hi(a,lo(v,b));}
INL float sat(float a){return clampf(a,0,1);}
INL float mix(float a,float b,float t){return a+(b-a)*t;}
INL V blend(V a,V b,float t){return a+(b-a)*t;}
INL float sq(float a){return a*a;}
INL float pow4(float a){return sq(sq(a));}
INL float pow8(float a){return sq(pow4(a));}
INL float fract(float a){return a-floorf(a);}
INL float smooth(float t){t=sat(t);return t*t*(3-2*t);}
INL float cubic(float t){t=sat(t);return t*t*t;}
INL float curve(float a,float b,float t){return smooth((t-a)/(b-a));}
INL float bump(float a,float width,float t){return pow4(hi(0,1-sq((t-a)/width)));}
INL float dp(V a,V b){return simd_dot(a,b);}
INL V cross(V a,V b){return simd_cross(a,b);}
INL float len(V a){return sqrtf(dp(a,a));}
INL V unit(V a){return a*(1.f/sqrtf(hi(1.e-17f,dp(a,a))));}
INL V polar(float a){return v(cosf(a),0,sinf(a));}
INL V polar2(float a){return v(cosf(a),sinf(a),0);}
INL V turn(V a,V axis,float rad){float c=cosf(rad),s=sinf(rad);return a*c+cross(axis,a)*s+axis*(dp(axis,a)*(1-c));}
INL V rgb(unsigned h){V a=v(h>>16,(h>>8)&255,h&255)*(1.f/255.f);return a*a;}
INL float gray(V c){return .25f*c.x+.62f*c.y+.13f*c.z;}
INL RNG hashbits(RNG x){x^=x>>16;x*=0x7feb352d;x^=x>>15;x*=0x846ca68b;x^=x>>16;return x;}
INL float dice(RNG x){return (hashbits(x)>>8)*(1.f/16777216.f);}
INL float randf(RNG *s){return dice((*s)++);}
INL float range(RNG *s,float a,float b){return mix(a,b,randf(s));}
INL float bilateral(RNG *s){return range(s,-1,1);}
INL float noise(float x,float y){
    int i=floorf(x),j=floorf(y);float u=smooth(x-i),w=smooth(y-j);
    RNG a=(RNG)i+(RNG)j*19791u;
    return mix(mix(dice(a),dice(a+1),u),mix(dice(a+19791u),dice(a+19792u),u),w);
}
INL float fbm(float x,float y){return noise(x,y)*.54f+noise(2.09f*y,2.03f*x)*.26f+noise(4.31f*x,4.06f*y)*.13f+noise(8.6f*y,8.33f*x)*.07f;}
INL V bez(V a,V b,V c,V d,float t){float k=1-t;return a*(k*k*k)+b*(3*k*k*t)+c*(3*k*t*t)+d*(t*t*t);}
INL V bez2(V a,V b,V c,float t){float k=1-t;return a*(k*k)+b*(2*k*t)+c*(t*t);}

typedef struct {
    int w,h;
    Q *image,*scratch;
    V eye,front,side,up,sun;
    float f,cx,cy; // Perspective focal length in pixels
    float focus,iris,maxBlur,bloom,exposure,vignette,grain,saturation;
    V gain;
    float time;
} Film;

INL void aim(Film *f,V eye,V target,float verticalFov,float focus,float iris){
    f->eye=eye;
    f->front=unit(target-eye);
    f->side=unit(cross(f->front,Y));
    f->up=cross(f->side,f->front);
    f->cx=.5f*f->w;
    f->cy=.5f*f->h;
    f->f=.5f*f->h/tanf(verticalFov*(Pi/360));
    f->focus=focus>0?focus:len(target-eye);
    f->iris=iris*f->h;
}
INL void roll(Film *f,float r){V side=f->side; f->side=side*cosf(r)-f->up*sinf(r);f->up=f->up*cosf(r)+side*sinf(r);}
INL V project(Film *f,V a){
    V d=a-f->eye; float z=dp(d,f->front);float k=f->f/hi(.00001f,z);
    return v(f->cx+dp(f->side,d)*k,f->cy-dp(f->up,d)*k,z);
}
INL V ray(Film *f,float x,float y){return f->front+(f->side*(x-f->cx)+f->up*(f->cy-y))/f->f;}
INL V world(Film *f,float x,float y,float depth){return f->eye+ray(f,x,y)*depth;}
INL bool visible(Film *f,V p,float r){
    return p.z>.0001f&&p.x+r>0&&p.x-r<f->w&&p.y+r>0&&p.y-r<f->h;
}
INL void fill(Film *f,V c){
    Q px=q(c,10000);
    for (int i=0;i<f->h*f->w;i++)f->image[i]=px;
}
INL float coc(Film *f,float z){return clampf(f->iris*(1.f-f->focus/hi(.0001f,z)),-f->maxBlur,f->maxBlur);}
INL void over(Q *d, V col, float a){d->xyz+=(col-d->xyz)*a;}
INL void place(Q *d, float z,V col,float a){if(z<d->w){over(d,col,a);if(a>.46f)d->w=z;}}

// Perspective-projected, shaded two-sided meshes. Texture channels are light multipliers.
typedef struct { int w,h; V *data; } Texture;
typedef struct { V p,c; U st; } Vertex;
INL Vertex vertex(Film*f,V p,V c){return (Vertex){project(f,p),c,{0,0}};}
INL Vertex textured(Film*f,V p,V c,float s,float t){return (Vertex){project(f,p),c,{s,t}};}
INL V sample(Texture *tex,U st){
    float u=sat(st.x)*(tex->w-1.001f),w=sat(st.y)*(tex->h-1.001f);
    int i=u,j=w;V* p=tex->data+j*tex->w+i;
    return blend(blend(p[0],p[1],u-i),blend(p[tex->w],p[tex->w+1],u-i),w-j);
}

INL void raster(Film *f, Vertex a,Vertex b,Vertex c,Texture *tex){
    if(a.p.z<.001f||b.p.z<.001f||c.p.z<.001f)return;
    int x0=hi(0,ceilf(lo(a.p.x,lo(b.p.x,c.p.x))-.5f));
    int x1=lo(f->w-1,floorf(hi(a.p.x,hi(b.p.x,c.p.x))-.5f));
    int y0=hi(0,ceilf(lo(a.p.y,lo(b.p.y,c.p.y))-.5f));
    int y1=lo(f->h-1,floorf(hi(a.p.y,hi(b.p.y,c.p.y))-.5f));
    if(x0>x1||y0>y1)return;
    V u=b.p-a.p,w=c.p-a.p;
    float det=u.x*w.y-u.y*w.x;
    if(fabsf(det)<1.e-6f)return;
    float du=w.y/det,dv=-u.y/det;
    V dc1=b.c-a.c,dc2=c.c-a.c;
    float u0=x0+.5f-a.p.x;
    for(int y=y0;y<=y1;y++){
        float v0=y+.5f-a.p.y;
        float p=u0*du-w.x/det*v0;
        float s=u0*dv+u.x/det*v0;
        Q *out=f->image+y*f->w+x0;
        for(int x=x0;x<=x1;x++,p+=du,s+=dv,out++){
            if(p<-.00002f||s<-.00002f||p+s>1.00002f) continue;
            float z=a.p.z+u.z*p+w.z*s;
            if(z>=out->w)continue;
            V col=a.c+p*dc1+s*dc2;
            if(tex)col*=sample(tex,a.st+(b.st-a.st)*p+(c.st-a.st)*s);
            *out=q(col,z);
        }
    }
}
static void tri(Film*f,Vertex a,Vertex b,Vertex c){raster(f,a,b,c,NULL);}
static void ttri(Film*f,Vertex a,Vertex b,Vertex c,Texture *tex){raster(f,a,b,c,tex);}
INL void quad(Film*f,Vertex a,Vertex b,Vertex c,Vertex d){tri(f,a,b,c);tri(f,a,c,d);}
static void grid(Film *f,Vertex* mesh,int nx,int ny,Texture* tex){
    int stride=nx+1;
    for(int y=0;y<ny;y++)for(int x=0;x<nx;x++){
        Vertex *a=&mesh[x+stride*y],*b=a+stride;
        if(tex){ttri(f,a[0],a[1],b[0],tex);ttri(f,b[0],a[1],b[1],tex);}
        else quad(f,a[0],a[1],b[1],b[0]);
    }
}

INL V meshNormal(V *mesh,int nx,int ny,int x,int y){
    int stride=nx+1;V*p=&mesh[y*stride+x];
    V a=p[x<nx]-p[-(x>0)],b=p[(y<ny)*stride]-p[-(y>0)*stride];
    return unit(cross(a,b));
}

// Smooth, tapered, depth-tested filament in image space. Radius can be sub-pixel.
static void strand(Film*f,V a,V b,float ra,float rb,V ca,V cb,float alpha){
    if(a.z<.001f||b.z<.001f)return;
    float r=hi(ra,rb)+1;
    int y0=hi(0,lo(a.y,b.y)-r),y1=lo(f->h-1,hi(a.y,b.y)+r);
    int x0=hi(0,lo(a.x,b.x)-r),x1=lo(f->w-1,hi(a.x,b.x)+r);
    if(x1<x0||y1<y0)return;
    V d=b-a,dc=cb-ca;float il=1/hi(.00001f,sq(d.x)+sq(d.y));
    float dy=fabsf(d.y)>.0001f?d.x/d.y:0,rw=r*sqrtf(1+sq(dy));
    for(int y=y0;y<=y1;y++){
        float py=y+.5f-a.y;int xs=x0,xe=x1;
        if(fabsf(d.y)>3*r){float xc=a.x+py*dy;xs=hi(x0,xc-rw);xe=lo(x1,xc+rw);}
        Q*out=f->image+y*f->w+xs;
        for(int x=xs;x<=xe;x++,out++){
            float px=x+.5f-a.x;
            float t=sat((px*d.x+py*d.y)*il);
            float z=a.z+d.z*t;
            if(z>=out->w)continue;
            float R=mix(ra,rb,t);
            float D=sqrtf(sq(px-t*d.x)+sq(py-t*d.y));
            float cover=sat(.5f+R-D)*sat(2*R/(R+.5f))*alpha;
            if(cover<=0)continue;
            over(out,ca+dc*t,cover);
            if(cover>.45f)out->w=z;
        }
    }
}
INL void rod(Film*f,V a,V b,float ra,float rb,V ca,V cb){
    V p=project(f,a),t=project(f,b);strand(f,p,t,f->f*ra/p.z,f->f*rb/t.z,ca,cb,1);
}
INL void line(Film*f,V a,V b,float r,V c){rod(f,a,b,r,r,c,c);}

static void speck(Film*f,V p,float r,V c,float alpha){
    if(!visible(f,p,r+1))return;
    int y0=hi(0,p.y-r-1),y1=lo(f->h-1,p.y+r+1);
    int x0=hi(0,p.x-r-1),x1=lo(f->w-1,p.x+r+1);
    float scale=sat(r*r*2)*alpha;
    for(int y=y0;y<=y1;y++){
        float d=sq(y+.5f-p.y);
        for(int x=x0;x<=x1;x++){
            float k=sat(.5f+r-sqrtf(sq(x+.5f-p.x)+d))*scale;
            if(k>0)place(f->image+y*f->w+x,p.z,c,k);
        }
    }
}
INL void dot3(Film*f,V P,float R,V c,float opacity){V p=project(f,P);speck(f,p,f->f*R/p.z,c,opacity);}

// Additive light circle. Varying profile distinguishes optical blur from diffraction.
static void shine(Film*f,V p,float radius,V c,float softness){
    if(radius<.03f||!visible(f,p,radius+1))return;
    int y0=hi(0,p.y-radius-1),y1=lo(f->h-1,p.y+radius+1);
    int x0=hi(0,p.x-radius-1),x1=lo(f->w-1,p.x+radius+1);
    float invR=1.f/radius;
    float edge=hi(1.2f*invR,softness);
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
        Q*d=f->image+y*f->w+x;
        if(p.z>d->w)continue;
        float d2=(sq(y+.5f-p.y)+sq(x+.5f-p.x))*sq(invR);
        float k=smooth((1-d2)/edge);
        d->xyz+=c*(k*(1+sq(d2)*.18f));
    }
}
INL void glint(Film*f,V p,float r,V c){
    V s=project(f,p);
    float R=f->f*r/s.z;
    float a=sqrtf(sq(R)+sq(coc(f,s.z))+.4f);
    shine(f,s,a,c*sq(R/a),.16f);
}

static void bead(Film*f,V P,float R,V c,float mirror){
    V p=project(f,P);if(p.z<=R)return;
    float radius=f->f*R/p.z;
    if(radius<1.7f){speck(f,p,radius,c,1);return;}
    if(!visible(f,p,radius+1))return;
    int y0=hi(0,p.y-radius-1),y1=lo(f->h-1,p.y+radius+1);
    int x0=hi(0,p.x-radius-1),x1=lo(f->w-1,p.x+radius+1);
    V h=unit(f->sun+unit(f->eye-P));
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
        float u=(x+.5f-p.x)/radius,w=(p.y-y-.5f)/radius;
        float m=1-u*u-w*w;
        if(m<=0)continue;
        float l=sqrtf(m);Q*d=f->image+y*f->w+x;
        float z=p.z-R*l;
        if(d->w<z)continue;
        V n=f->side*u+f->up*w-f->front*l;
        float light=dp(n,f->sun), spec=sq(pow8(sat(dp(h,n))));
        V col=c*(.29f+.80f*sat(light*.83f+.17f)+.31f*pow4(1-l))+W*(sq(spec)*mirror);
        place(d,z,col,sat(m*radius*.55f));
    }
}

// Predictable screen-space shear for flower stalks, roots and fine branches.
static void stalk(Film*f,V a,V b,float ra,float rb,V ca,V cb,int sides){
    V dir=unit(b-a),t=unit(cross(dir,f->front));
    if(len(t)<.1f){rod(f,a,b,ra,rb,ca,cb);return;}
    V w=cross(dir,t);
    Vertex aa={0},bb={0};
    for(int j=0;j<=sides;j++){
        float ang=Tau*j/sides;
        V n=t*cosf(ang)+w*sinf(ang);
        float lum=.27f+.8f*sat(.32f+dp(n,f->sun)*.75f);
        Vertex av=vertex(f,a+n*ra,ca*lum),bv=vertex(f,b+n*rb,cb*lum);
        if(j)quad(f,aa,bb,bv,av);
        aa=av;bb=bv;
    }
}
static void twig(Film*f,V a,V b,V c,V d,float ra,float rb,V ca,V cb,int sections){
    V p=a;
    for(int i=1;i<=sections;i++){
        float t=(float)i/sections,u=(float)(i-1)/sections;
        V now=bez(a,b,c,d,t);
        float r1=mix(ra,rb,u),r2=mix(ra,rb,t);
        V from=blend(ca,cb,u),to=blend(ca,cb,t);
        if(r1*f->f/hi(.01f,project(f,p).z)>2)stalk(f,p,now,r1,r2,from,to,9);
        else rod(f,p,now,r1,r2,from,to);
        p=now;
    }
}

// Defocus. A finite source footprint scatters its energy over a line.
// Prefix sums make the cost independent of the blur diameter.
static void diffusion(Film*f,bool vertical,float radius){
    int n=vertical?f->h:f->w;
    int rows=vertical?f->w:f->h;
    int step=vertical?f->w:1;
    Q *delta=calloc(n+3,sizeof(Q));
    for(int j=0;j<rows;j++){
        int off=vertical?j:j*f->w;
        Q*src=f->image+off;
        memset(delta,0,sizeof(Q)*(n+3));
        for (int i=0;i<n;i++){
            Q s=src[i*step];
            float r=radius*fabsf(s.w);
            int k=(int)r;
            float t=r-k;
            float weight=(1.f+2.55f*sat(-s.w*.086f))/((2*r+1.f)*(1.f+.020f*sq(hi(0,s.w))));
            Q value=q(s.xyz,1)*weight;
            int a=i-k,b=i+k+1;
            if(a>=1){delta[a-1]+=value*t;delta[a]+=value*(1-t);}
            else delta[0]+=value;
            if(b<n){delta[b]-=value*(1-t);delta[b+1]-=value*t;}
        }
        Q acc={0};
        for(int i=0;i<n;i++){
            acc+=delta[i];
            Q *s=&src[i*step];V c=acc.xyz/hi(.001f,acc.w);
            float t=sat(fabsf(s->w)*.84f);
            // The focal subject blocks light from distant, out-of-focus sources.
            s->xyz=blend(s->xyz,c,t);
        }
    }
    free(delta);
}

// Film halation across two spatial frequencies. All operations are in linear light.
static void glow(Film*f,float amount){
    int k=f->h>600?5:3;
    int w=(f->w+k-1)/k,h=(f->h+k-1)/k;
    V *lores=calloc(w*h,sizeof(V)),*temp=malloc(w*h*sizeof(V));
    for(int y=0;y<f->h;y++)
        for(int x=0;x<f->w;x++){
            V c=f->image[y*f->w+x].xyz;
            lores[y/k*w+x/k]+=simd_min(c,W*9.f)*(sat(gray(c)*2.3f-.24f)/(k*k));
        }
    for(int pass=0;pass<4;pass++){
        int r=hi(1,(pass<2?.011f:.044f)*h);
        for(int y=0;y<h;y++){
            V a=B;V*p=&lores[y*w];
            for(int x=0;x<r;x++)a+=p[x];
            for(int x=0;x<w;x++){
                if(x+r<w)a+=p[x+r];
                if(x>r)a-=p[x-r-1];
                temp[y*w+x]=a/(lo(w-1,x+r)-hi(0,x-r)+1.f);
            }
        }
        for(int x=0;x<w;x++){
            V a=B;
            for(int y=0;y<r;y++)a+=temp[y*w+x];
            for(int y=0;y<h;y++){
                if(y+r<h)a+=temp[(y+r)*w+x];
                if(y>r)a-=temp[(y-r-1)*w+x];
                lores[y*w+x]=a/(lo(h-1,y+r)-hi(0,y-r)+1.f);
            }
        }
        if(pass%2){
            for(int y=0;y<f->h;y++){
                float y0=clampf((y+.5f)/k-.5f,0,h-1.001f);int j=y0;float v=y0-j;
                for(int x=0;x<f->w;x++){
                    float x0=clampf((x+.5f)/k-.5f,0,w-1.001f);int i=x0;float u=x0-i;
                    V*p=&lores[j*w+i];
                    V bloom=blend(blend(p[0],p[1],u),blend(p[w],p[w+1],u),v);
                    f->image[y*f->w+x].xyz+=bloom*((pass==1?.57f:.43f)*amount);
                }
            }
        }
    }
    free(lores);free(temp);
}

static void lens(Film*f){
    if(f->iris<=0)return;
    for(int i=0;i<f->w*f->h;i++){
        Q *p=&f->image[i];
        p->w=coc(f,p->w);
    }
    diffusion(f,false,.7f);
    diffusion(f,true,.7f);
    diffusion(f,false,.46f);
    diffusion(f,true,.46f);
}
static void scan(Film*f,uint8_t *out){
    if(f->bloom>0)glow(f,f->bloom);
    for(int y=0;y<f->h;y++){
        for(int x=0;x<f->w;x++){
            int i=y*f->w+x;
            float R2=sq((x-f->cx)/f->w)+sq((y-f->cy)/f->h);
            V a=f->image[i].xyz*f->gain*(f->exposure*(1.f-R2*f->vignette));
            a=blend(W*gray(a),a,f->saturation);
            a=simd_max(a,B);
            // Smooth highlight rolloff, kept gently warm in the shoulder.
            V b=a*(a*2.08f+.20f)/(a*(a*2.0f+.82f)+.19f);
            V c=v(sqrtf(b.x),sqrtf(b.y),sqrtf(b.z));
            float grain=f->grain*((dice(i*17u)+dice(i*11u+29u))-.98f);
            c=c*255.f+grain+.5f;
            c=simd_min(W*255.f,simd_max(B,c));
            out[i*3]=(uint8_t)c.x;out[i*3+1]=(uint8_t)c.y;out[i*3+2]=(uint8_t)c.z;
        }
    }
}

// Translucent contact shadows. Project a second depth image from the key,
// then gather a dappled soft penumbra across a finite disk.
static void flutterShadow(Film*f,Film*source,float bias,float strength){
    static const U disk[]={{.19f,.13f},{-.39f,.21f},{.09f,-.27f},{.51f,-.09f},{-.19f,-.54f},{-.21f,.64f},{.62f,.4f},{.36f,-.68f},{-.74f,.11f},{-.83f,-.42f},{.08f,.88f},{-.42f,.52f}};
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        Q *d=f->image+y*f->w+x;
        if(d->w>9000)continue;
        V a=project(source,world(f,x+.5f,y+.5f,d->w));
        if(!visible(source,a,0))continue;
        float r=lo(source->h*.026f,hi(.7f,source->h*.003f));
        if(a.x<r||a.x>=source->w-r||a.y<r||a.y>=source->h-r)continue;
        float difference=a.z-source->image[(int)a.y*source->w+(int)a.x].w;
        r*=1.f+sat(difference*1.4f)*3;
        if(a.x<r||a.x>=source->w-r||a.y<r||a.y>=source->h-r)continue;
        float shadow=0;
        for(int i=0;i<12;i++){
            int X=a.x+disk[i].x*r,Y=a.y+disk[i].y*r;
            float delta=a.z-source->image[Y*source->w+X].w;
            shadow+=curve(bias,11*bias,delta)*(.59f+.40f*sat(delta*2.6f));
        }
        d->xyz*=W-v(.53f,.71f,.71f)*(shadow*(strength/12.f));
    }
}
// Local occlusion from neighbouring surfaces, sampled over projected world distances.
static void pocketLight(Film*f,float radius,float amount){
    U disk[12];
    for(int i=0;i<12;i++){
        float t=i*2.39996f;
        disk[i]=uv(cosf(t),sinf(t))*(.17f+i*.074f);
    }
    for(int y=0;y<f->h;y++)for(int x=0;x<f->w;x++){
        Q*d=&f->image[y*f->w+x];
        float r=f->f*radius/d->w;
        if(r<1)continue;
        float occlusion=0;
        for(int i=0;i<12;i++){
            U xy=disk[i]*r;
            int xx=x+xy.x+.5f,yy=y+xy.y+.5f;
            if(xx<0||xx>=f->w||yy<0||yy>=f->h)continue;
            float a=(d->w-f->image[xx+yy*f->w].w)/radius;
            occlusion+=sat((a-.045f)/(.13f+i*.023f))*sat(1.f-sq(a*.53f));
        }
        d->xyz*=1.f-amount*sat((occlusion/12-.09f)*1.54f);
    }
}

// A lens of water. The background is sampled through an inverted image,
// with an internal reflection and a bright crescent on the side opposite the key.
static void dew(Film*f,V centre,float radius,V skylight,V lower){
    V p=project(f,centre);
    if(p.z<=0)return;
    float r=radius*f->f/p.z;
    if(!visible(f,p,r+1))return;
    if(r<1.4f){speck(f,p,r,skylight,.62f);return;}
    U key=uv(dp(f->side,f->sun),-dp(f->up,f->sun));
    key=key/sqrtf(hi(.01f,simd_dot(key,key)));
    int y0=hi(0,p.y-r-1),y1=lo(f->h-1,p.y+r+1);
    int x0=hi(0,p.x-r-1),x1=lo(f->w-1,p.x+r+1);
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
        U n=uv(x+.5f-p.x,y+.5f-p.y)/r;
        float rr=simd_dot(n,n);
        if(rr>=1)continue;
        float z=sqrtf(1-rr);
        Q*d=&f->image[y*f->w+x];
        float depth=p.z-radius*z;
        if(d->w<depth)continue;
        int xx=clampf(p.x-n.x*r*(3.5f-2.2f*z),0,f->w-1);
        int yy=clampf(p.y-n.y*r*(3.5f-2.2f*z),0,f->h-1);
        V col=f->scratch[xx+yy*f->w].xyz;
        float dot=simd_dot(n,key);
        float spec=(sq(n.x-.47f*key.x)+sq(n.y-.47f*key.y));
        float caustic=bump(.73f,.19f,rr)*pow4(sat(-dot*1.17f));
        V causticColor=lower*(.5f+.68f*curve(.5f,.9f,rr));
        col=blend(col*.75f,causticColor,sat(.38f-.54f*dot));
        col+=lower*(4.f*caustic);
        col+=skylight*(.31f*sat(dot+.11f)*sq(z)+.41f*pow4(rr)+3.f*pow4(sat(1-8*spec)));
        place(d,depth,col,sat((1-rr)*r*.62f));
    }
}

// Low-contrast edge filter for the last pixel of a silhouette.
static void antialias(Film*f) {
    memcpy(f->scratch,f->image,sizeof(Q)*f->w*f->h);
    for(int y=1;y<f->h-1;y++)for(int x=1;x<f->w-1;x++){
        int i=y*f->w+x;
        Q *s=f->scratch+i;
        float c=gray(s->xyz),a=gray(s[-1].xyz),b=gray(s[1].xyz);
        float l=gray(s[-f->w].xyz),r=gray(s[f->w].xyz);
        float low=lo(lo(a,b),lo(l,r)),top=hi(hi(a,b),hi(l,r));
        if(top-low<.14f*top+.027f)continue;
        float ux=fabsf(a-b),uy=fabsf(l-r);
        V horiz=(s[-1].xyz+s[1].xyz)*.5f,vert=(s[-f->w].xyz+s[f->w].xyz)*.5f;
        V avg=blend(horiz,vert,sat(.5f+(ux-uy)/(ux+uy+.003f)));
        float power=sat((top-low)/(.13f+.62f*c));
        f->image[i].xyz=blend(s->xyz,avg,.38f*power);
    }
}
