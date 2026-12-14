// Generic RGB compositor for Ghostscript. Each command is supplied by the
// PostScript interpreter. All sampling geometry and controls are external.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
typedef unsigned char byte;
static int W,H,N;
static byte *layer[9];
static byte *L(int id) {
    if(id<0||id>=9) abort();
    if(!layer[id]) layer[id]=calloc(N,1);
    return layer[id];
}
static inline byte pack(float v){return v<0?0:v>255?255:(byte)(v+.5f);}
static inline int clip(int i,int lim){return i<0?0:i>=lim?lim-1:i;}
static inline float mix(float a,float b,float u){return a+u*(b-a);}
// Separable moving averages. Edge samples are replicated.
static void box(const byte *s, byte *t,int r, int count,int len, int major,int minor){
    float gain=1.f/(2*r+1);
    for(int j=0;j<count;j++){
        const byte *p=s+j*major;
        byte *q=t+j*major;
        int a=0,b=0,c=0;
        for(int i=-r;i<=r;i++){
            int k=minor*clip(i,len); a+=p[k]; b+=p[k+1]; c+=p[k+2];
        }
        for(int i=0;i<len;i++){
            q[minor*i]=a*gain+.5f; q[minor*i+1]=b*gain+.5f; q[minor*i+2]=c*gain+.5f;
            int k=minor*clip(i-r,len), h=minor*clip(i+r+1,len);
            a+=p[h]-p[k]; b+=p[h+1]-p[k+1]; c+=p[h+2]-p[k+2];
        }
    }
}
static void blur(byte *s,byte *d,int r,int repeat){
    if(!r || !repeat){if(s!=d)memcpy(d,s,N); return;}
    byte *temp=malloc(N);
    while(repeat--){
        box(s,temp,r,H,W,3*W,3);
        box(temp,d,r,W,H,3,3*W);
        s=d;
    }
    free(temp);
}
// Interpolate regular grid vertices carrying source UV, gain, RGB bias, opacity.
// The grid is evaluated in output pixel coordinates.
static void warp(byte *s, byte *d, float x,float y,float w,float h,int nx,int ny) {
    size_t row=(nx+1)*7;
    float *data=malloc(row*(ny+1)*sizeof(float));
    char line[512];
    for(int j=0;j<=ny;j++)for(int i=0;i<=nx;i++){
        if(!fgets(line,sizeof(line),stdin))abort();
        char *q=line;
        float *p=data+j*row+i*7;
        for(int k=0;k<7;k++) p[k]=strtof(q,&q);
    }
    int x0=clip((int)ceilf(x-.5f),W+1), x1=clip((int)ceilf(x+w-.5f),W+1);
    int y0=clip((int)ceilf(y-.5f),H+1), y1=clip((int)ceilf(y+h-.5f),H+1);
    for(int j=y0;j<y1;j++){
        float v=(j+.5f-y)*ny/h; int J=clip((int)v,ny); v-=J;
        for(int i=x0;i<x1;i++){
            float u=(i+.5f-x)*nx/w; int I=clip((int)u,nx); u-=I;
            float *p=data+J*row+I*7, a[7];
            for(int k=0;k<7;k++) a[k]=mix(mix(p[k],p[k+7],u),mix(p[k+row],p[k+7+row],u),v);
            if(a[6]<=0)continue;
            float fx=fminf(fmaxf(a[0]-.5f,0),W-1),fy=fminf(fmaxf(a[1]-.5f,0),H-1);
            int X=(int)fx,Y=(int)fy,U=clip(X+1,W),V=clip(Y+1,H);
            fx-=X; fy-=Y;
            for(int k=0;k<3;k++){
                float val=mix(mix(s[(Y*W+X)*3+k],s[(Y*W+U)*3+k],fx),
                              mix(s[(V*W+X)*3+k],s[(V*W+U)*3+k],fx),fy);
                int z=(j*W+i)*3+k;
                d[z]=pack(mix(d[z],val*a[2]+a[3+k],a[6]));
            }
        }
    }
    free(data);
}
int main(int argc,char **argv){
    if(argc!=4)return 1;
    W=atoi(argv[1]);H=atoi(argv[2]); N=3*W*H;
    int count=atoi(argv[3]);
    char line[512];
    while(fgets(line,sizeof(line),stdin)){
        int i,j,a,b,nx,ny; float x,y,w,h;
        if(!strcmp(line,"P6\n")){
            do {if(!fgets(line,sizeof(line),stdin)) return 2;}while(line[0]=='#');
            if(sscanf(line,"%d %d",&a,&b)!=2 || a!=W || b!=H ||
               !fgets(line,sizeof(line),stdin) || atoi(line)!=255 || fread(L(0),1,N,stdin)!=(size_t)N) return 3;
        }else if(sscanf(line,"copy %d %d",&i,&j)==2) memcpy(L(j),L(i),N);
        else if(sscanf(line,"blur %d %d %d %d",&i,&j,&a,&b)==4) blur(L(i),L(j),a,b);
        else if(sscanf(line,"add %d %d %f %f",&i,&j,&x,&y)==4){
            byte *p=L(i),*q=L(j);
            for(int k=0;k<N;k++)q[k]=pack(q[k]*y+p[k]*x);
        }else if(sscanf(line,"cut %d %d %f",&i,&j,&x)==3){
            byte *p=L(i),*q=L(j);
            for(int k=0;k<N;k+=3){
                float lum=fmaxf(fmaxf(p[k],p[k+1]),p[k+2]);
                float f=lum>x?(lum-x)/lum:0;
                for(int c=0;c<3;c++) q[k+c]=pack(f*p[k+c]);
            }
        }else if(sscanf(line,"warp %d %d %f %f %f %f %d %d",&i,&j,&x,&y,&w,&h,&nx,&ny)==8) warp(L(i),L(j),x,y,w,h,nx,ny);
        else if(sscanf(line,"end %d",&i)==1){if(fwrite(L(i),1,N,stdout)!=(size_t)N)return 4;count--;}
        else {do fputs(line,stderr);while(fgets(line,sizeof(line),stdin));return 5;}
    }
    return count==0?0:6;
}
