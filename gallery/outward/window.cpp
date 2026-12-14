// A moving, fully animated image fits inside a second one. RGBA in, RGB out.
// Linear-light blending and a trilinear filter keep fine wires from sparkling
// as a world recedes. Each source is sampled from its native frame once.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <vector>
using namespace std;
using Byte=uint8_t;

namespace {
struct Triplet {
    float r,g,b;
    Triplet operator+(const Triplet &d) const {return {r+d.r,g+d.g,b+d.b};}
    Triplet operator-(const Triplet &d) const {return {r-d.r,g-d.g,b-d.b};}
    Triplet operator*(float t) const {return {r*t,g*t,b*t};}
};
static inline Triplet mix(Triplet a,Triplet b,float t){return a+(b-a)*t;}
struct Transfer {
    float linear[256];
    Byte code[65536];
    Transfer(){
        for(int i=0;i<256;++i){
            double a=i/255.;
            linear[i]=float(a<.04045?a/12.92:pow((a+.055)/1.055,2.4));
        }
        for(int i=0;i<65536;++i){
            double a=i/65535.;
            code[i]=Byte(lround(255*(a<.0031308?a*12.92:1.055*pow(a,1/2.4)-.055)));
        }
    }
    Triplet decode(const Byte *p) const {return {linear[p[0]],linear[p[1]],linear[p[2]]};}
    Byte encode(float a) const {return code[clamp(int(a*65535.f+.5f),0,65535)];}
};
const Transfer light;
struct Plane {
    int w,h;
    vector<Triplet> grid;
    Plane(int w,int h):w(w),h(h),grid(w*h){}
    void from(const Byte *rgba){
        for(int i=0;i<w*h;++i)grid[i]=light.decode(rgba+i*4);
    }
    void half(const Plane &s){
        for(int j=0;j<h;++j){
            const Triplet *u=s.grid.data()+2*j*s.w,*v=u+(2*j+1<s.h?s.w:0);
            for(int i=0;i<w;++i){
                int a=i+i,b=min(a+1,s.w-1);
                grid[j*w+i]=(u[a]+u[b]+v[a]+v[b])*.25f;
            }
        }
    }
    Triplet at(double x,double y)const{
        x=clamp(x-.5,0.,double(w-1));y=clamp(y-.5,0.,double(h-1));
        int i=int(x),j=int(y),r=min(i+1,w-1),b=min(j+1,h-1);
        const Triplet *u=grid.data()+j*w,*v=grid.data()+b*w;
        return mix(mix(u[i],u[r],x-i),mix(v[i],v[r],x-i),y-j);
    }
};
}
extern "C" int window_rgba(const Byte *back,const Byte *front,Byte *out,int w,int h,const double *pose,double *stats) {
    const double cx=pose[0]*w,cy=pose[1]*h,s=pose[2],theta=pose[3]*(3.141592653589793/180.);
    if(!(s>0&&isfinite(s)&&isfinite(cx)&&isfinite(cy)&&isfinite(theta)))return -1;
    const double co=cos(theta)/s,si=sin(theta)/s;
    const bool identity=(pose[0]==.5&&pose[1]==.5&&s==1&&theta==0);
    const double lod=clamp(-log2(s),0.,floor(log2(min(w,h))));
    int k=int(lod);float t=lod-k;
    int high=k+(t>1e-5f);
    const double unit=ldexp(1.,-k);
    int n=0;
    if(back)for(int i=0;i<w*h;++i){
        if(back[i*4+3]!=255)return -2;
        n+=(front[i*4+3]!=255);
    }
    vector<Plane> levels;
    if(n&&!identity) {
        levels.reserve(1+high);
        levels.emplace_back(w,h);levels[0].from(back);
        for(int i=1;i<=high;++i) {
            levels.emplace_back((levels.back().w+1)/2,(levels.back().h+1)/2);
            levels[i].half(levels[i-1]);
        }
    }
    double area=0,maxErr=0,errWeight=0;
    int miss=0;
    for(int j=0;j<h;++j)for(int i=0;i<w;++i) {
        int z=j*w+i;
        const Byte *f=front+4*z;
        Byte *dst=out+3*z;
        if(f[3]==255){dst[0]=f[0];dst[1]=f[1];dst[2]=f[2];continue;}
        if(!back)return -3;
        const double dx=i+.5-cx,dy=j+.5-cy;
        double x=dx*co+dy*si+w*.5,y=dy*co-dx*si+h*.5;
        double missBy=max(max(-x,x-w),max(-y,y-h));
        if(missBy>1.e-6) {
            maxErr=max(maxErr,missBy);++miss;errWeight+=(255-f[3])/255.;
        }
        area+=255-f[3];
        Triplet c;
        if(identity) {
            if(!f[3]){
                dst[0]=back[4*z];dst[1]=back[4*z+1];dst[2]=back[4*z+2];continue;
            }
            c=light.decode(back+4*z);
        } else {
            x*=unit;y*=unit;
            c=levels[k].at(x,y);
            if(high>k)c=mix(c,levels[high].at(x*.5,y*.5),t);
        }
        if(f[3])c=mix(c,light.decode(f),f[3]/255.f);
        dst[0]=light.encode(c.r);dst[1]=light.encode(c.g);dst[2]=light.encode(c.b);
    }
    stats[0]=area/(255.*w*h);stats[1]=miss;stats[2]=maxErr;stats[3]=errWeight;
    return 0;
}
