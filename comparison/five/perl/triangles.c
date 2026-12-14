// Flat indexed triangle list. The supplied vertices are already lit, coloured
// and projected. Interpolate each colour channel with a 2x2 subpixel Z buffer.
#include <stdint.h>
#include <math.h>
#include <stdlib.h>
typedef uint32_t Pixel;
typedef struct {float x,y,z,r,g,b;} V;
static inline int cap(int a,int hi){return a<0?0:a>hi?hi:a;}
void shade(int w,int h,Pixel *screen,Pixel **tex,float *f,int n){
    int count=f[0],s=2;
    if(n<1+4*count)return;
    V *p=malloc(sizeof(V)*count);
    int ww=w*s,hh=h*s;
    float sx=ww/1920.f,sy=hh/1080.f;
    float ymin=hh,ymax=0,xmin=ww,xmax=0;
    for(int i=0;i<count;i++){
        float *a=f+1+4*i;int c=a[3];
        p[i]=(V){a[0]*sx-.5f,a[1]*sy-.5f,a[2],c>>16,(c>>8)&255,c&255};
        ymin=fminf(ymin,p[i].y);ymax=fmaxf(ymax,p[i].y);xmin=fminf(xmin,p[i].x);xmax=fmaxf(xmax,p[i].x);
    }
    int l=cap(floorf(xmin/s),w),r=cap(ceilf(xmax/s)+1,w);
    int t=cap(floorf(ymin/s),h),b=cap(ceilf(ymax/s)+1,h);
    if(l>=r||t>=b){free(p);return;}
    int stride=2*(r-l),len=(b-t)*stride*2;
    float *z=malloc(len*4);Pixel *color=calloc(len,4);
    for(int i=0;i<len;i++)z[i]=-1e8f;
    for(int j=1+4*count;j+2<n;j+=3){
        V a=p[(int)f[j]],u=p[(int)f[j+1]],v=p[(int)f[j+2]];
        int lo=cap(ceilf(fminf(a.x,fminf(u.x,v.x))),ww),hi=cap(floorf(fmaxf(a.x,fmaxf(u.x,v.x)))+1,ww);
        int top=cap(ceilf(fminf(a.y,fminf(u.y,v.y))),hh),bot=cap(floorf(fmaxf(a.y,fmaxf(u.y,v.y)))+1,hh);
        if(lo>=hi||top>=bot)continue;
        float dx1=u.x-a.x,dy1=u.y-a.y,dx2=v.x-a.x,dy2=v.y-a.y;
        float det=dx1*dy2-dx2*dy1;
        if(fabsf(det)<1e-7f)continue;
        float k=1.f/det;
        for(int y=top;y<bot;y++){
            int base=(y-2*t)*stride-2*l;
            for(int x=lo;x<hi;x++){
                float x1=x-a.x,y1=y-a.y;
                float m=(x1*dy2-y1*dx2)*k,o=(y1*dx1-x1*dy1)*k,q=1-m-o;
                if(m<-.00002f||o<-.00002f||q<-.00002f)continue;
                float zz=q*a.z+m*u.z+o*v.z;
                int i=base+x;
                if(zz<=z[i])continue;
                z[i]=zz;
                int red=q*a.r+m*u.r+o*v.r+.5f,green=q*a.g+m*u.g+o*v.g+.5f,blue=q*a.b+m*u.b+o*v.b+.5f;
                color[i]=(Pixel)(0xff000000u|(red<<16)|(green<<8)|blue);
            }
        }
    }
    for(int y=t;y<b;y++)for(int x=l;x<r;x++){
        int i=(y-t)*2*stride+2*(x-l),k=y*w+x;
        Pixel pixels[]={color[i],color[i+1],color[i+stride],color[i+stride+1]};
        Pixel sum=0,g=0;
        for(int j=0;j<4;j++){Pixel c=pixels[j]?pixels[j]:screen[k];sum+=(c&0xff00ff);g+=(c&0xff00);}
        screen[k]=0xff000000u|(((sum+0x20002)>>2)&0xff00ffu)|(((g+0x200)>>2)&0xff00u);
    }
    free(color);free(z);free(p);
}
