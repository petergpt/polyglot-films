// Flyby | 8,388,608 test particles in a restricted three-body encounter.
// The two plummer-softened potentials follow a parabolic orbit. The tracer
// disks shear, fold and throw tidal streams under their combined attraction.
#define GLOW .287f
#define EDGE .244f
#define EXPOSURE 1.05f
#define COLOR 1.21f
constant float peri=.728f;
constant float totalMass=2.142f;
constant float primary=1.17f;
constant float secondary=totalMass-primary;
constant float time0=-3.84f;
constant float duration=7.68f;
constant int intervals=147;
inline float3 orbit7(float time){
    float M=time*sqrt(totalMass/(2.f*peri*peri*peri));
    float D=2.f*sinh(asinh(1.5f*M)/3.f);
    float3 nearaxis=normalize(float3(.121f,.413f,.893f));
    float3 flow=normalize(cross(float3(.11f,1.f,0.f),nearaxis));
    return peri*((1.f-D*D)*nearaxis+2.f*D*flow);
}
inline float3 center7(float3 delta,bool main){
    return delta*(main ? secondary/totalMass : -primary/totalMass);
}
TABLE_FRAME{
    if(xy.y!=0||xy.x>uint(intervals))return;
    float tick=time0+duration*float(xy.x)/float(intervals);
    m.write(float4(orbit7(tick),0.f),xy);
}
inline float3 gravity7(float3 x,float core){
    float f=rsqrt(dot(x,x)+core*core);
    return x*f*f*f;
}
inline float3 acceleration7(float3 x,float3 rel,bool main){
    return -(main?primary:secondary)*gravity7(x,.312f)+(main?secondary:primary)*(gravity7(rel-x,.292f)-gravity7(rel,.292f));
}
inline float3 orient7(float3 p,bool main){
    return main ? rotZ(rotX(p,.593f),-.491f):rotZ(rotX(p,-.981f),.649f);
}
inline float2 project7(float3 p,float t){
    float3 v=rotY(rotZ(p,.109f+.23f*t),-.212f+.427f*t);
    float distance=8.06f-2.73f*sq(sin(t*PI));
    return v.xy*(1.782f/(distance-v.z));
}
inline void photon(device atomic_uint *bins,uint stride,uint2 xy,float4 add){
    uint idx=4u*(xy.y*stride+xy.x);
    uint4 value=uint4(saturate(add/256.f)*16777216.f+.5f);
    atomic_fetch_add_explicit(bins+idx,value.x,memory_order_relaxed);
    atomic_fetch_add_explicit(bins+idx+1,value.y,memory_order_relaxed);
    atomic_fetch_add_explicit(bins+idx+2,value.z,memory_order_relaxed);
    atomic_fetch_add_explicit(bins+idx+3,value.w,memory_order_relaxed);
}
kernel void particles(constant Time& u [[buffer(0)]],Lattice tex [[texture(0)]],Table lut [[texture(1)]],device atomic_uint *bins [[buffer(2)]],uint2 xy [[thread_position_in_grid]]){
    uint id=xy.y*4096u+xy.x;
    bool main=(id&1u)==0;
    float4 a=rand4(id*0x73d6de85u),b=rand4(id*0x37b31ad1u+1751u);
    float3 c=rand3(id*0xa561113u+543u);
    // A colder disk, a warm bulge and a displaced dust component.
    bool core=a.w<.191f;
    bool dust=a.w>.782f;
    float radius=(core?.389f:1.783f)*(1.f-sqrt(1.f-a.x))*(main?1.f:.87f)+.018f;
    float omega=sqrt(main?primary:secondary)*powr(sq(radius)+sq(.312f),-.75f);
    float branch=floor(a.y*2.f)*PI;
    float arm=2.67f*log(radius+.133f)+branch-.11f*omega;
    float spread=dust?.30f:.413f;
    float angle=arm+(b.x+b.y+b.z-1.5f)*spread+(dust?.219f:0.f);
    angle+=.143f*signedN(tex,float3(radius*12.3f,branch,21.2f));
    if(a.w>.616f && a.w<.729f)angle+=.367f;
    if(a.w<.371f)angle=TAU*b.x;
    float2 plane=radius*float2(cos(angle),sin(angle));
    float knot=smoothF(tex,float3(plane*13.86f,main?31.f:21.f),4,.719f);
    float height=(a.z+c.x+c.y-1.5f)*(core?.185f:.032f)*(1.f+.44f*radius);
    float3 pos=orient7(float3(plane,height),main);
    float3 vel=orient7(float3(-plane.y,plane.x,-.062f*height),main)*omega;
    vel+=.041f*(c-.5f);
    vel+=.027f*orient7(vectorF(tex,float3(plane*3.27f,15.f),4,.74f),main);
    float t=clamp(u.phase+.003f*(rand1(id^0x93c6519bu)-.5f),0.f,1.f);
    float remain=t*float(intervals);
    int steps=min(intervals,int(ceil(remain)));
    float3 delta=lut.read(uint2(0u,0u)).xyz;
    float sign=main?-1.f:1.f;
    float3 acc=acceleration7(pos,sign*delta,main);
    for(int i=0;i<steps;i++){
        float frac=saturate(remain-float(i));
        float dt=frac*(duration/float(intervals));
        vel+=.5f*dt*acc;
        pos+=dt*vel;
        delta=mix(delta,lut.read(uint2(uint(i+1),0u)).xyz,frac);
        acc=acceleration7(pos,sign*delta,main);
        vel+=.5f*dt*acc;
    }
    float3 p=pos+center7(delta,main);
    float2 f=project7(p,t);
    float2 screen=f*float2(u.h,-float(u.h))+.5f*float2(u.w,u.h)-.5f;
    if(any(screen<0.f)||any(screen>=float2(u.w-1,u.h-1)))return;
    float3 aura=main?float3(.234f,.696f,1.48f):float3(.516f,.447f,1.173f);
    float3 warm=float3(1.321f,.791f,.337f);
    float3 hue=mix(warm,aura,ramp(.04f,.503f,radius));
    float3 dustCoordinates=rotZ(pos,-t*3.44f);
    float cloud=smoothF(tex,dustCoordinates*14.61f+float3(14.f,2.f,.71f*t),5,.722f);
    float nebula=ramp(.354f,1.22f,.712f*knot+.81f*cloud);
    hue+=float3(1.961f,.227f,.289f)*nebula;
    float dustDepth=0.f;
    float blue=length(pos)/(radius+.01f);
    float compression=ramp(.986f,.327f,blue)*ramp(.412f,.603f,t);
    hue+=float3(.314f,.566f,.873f)*compression;
    float energy=.01397f*(.34f+.57f*b.w+27.f*powr(b.w,121.f));
    energy*=exp(clamp(.374f*knot+.961f*cloud,-1.51f,1.41f))*(.741f+.411f*radius);
    if(core)energy*=.662f;
    if(dust){dustDepth=.127f*ramp(.068f,.363f,radius)*exp(clamp(.78f*knot-.42f*cloud,-1.1f,1.39f));energy=0.f;}
    float4 light=max(0.f,float4(hue*energy,dustDepth))*sq(float(u.h)/1080.f);
    uint2 pi=uint2(screen);
    float2 z=fract(screen);
    photon(bins,u.w,pi,light*(1.f-z.x)*(1.f-z.y));
    photon(bins,u.w,pi+uint2(1,0),light*z.x*(1.f-z.y));
    photon(bins,u.w,pi+uint2(0,1),light*(1.f-z.x)*z.y);
    photon(bins,u.w,pi+uint2(1,1),light*z.x*z.y);
}
inline float4 density7(device const uint4 *bins,int2 p,constant Time& u){
    p=clamp(p,int2(0),int2(u.w-1,u.h-1));
    return float4(bins[uint(p.y)*u.w+uint(p.x)])/65536.f;
}
kernel void camera(constant Time& u [[buffer(0)]],Lattice tex [[texture(0)]],Table lut [[texture(1)]],Output hdr [[texture(2)]],device const uint4 *bins [[buffer(2)]],uint2 xy [[thread_position_in_grid]]){
    float4 center=density7(bins,int2(xy),u);
    float4 avg=0.f;float norm=0.f;
    for(int x=-3;x<=3;x++)for(int y=-3;y<=3;y++){
        float w=exp(-.21f*(x*x+y*y));
        avg+=w*density7(bins,int2(xy)+int2(x,y),u);norm+=w;
    }
    avg/=norm;
    float4 cloud=mix(avg,center,.337f);
    float3 dust=exp(-cloud.w*float3(.94f,1.35f,1.96f));
    float t=u.phase;
    float2 f=film(xy,u);
    float3 d=normalize(float3(turn(f,-.15f),-1.433f));
    float3 color=.291f*backdrop(tex,d,u.pixelScale);
    for(int j=0;j<11;j++){
        float3 rv=rand3(3198u+uint(j)*8713u);
        float2 pt=f-(rv.xy-.5f)*float2(1.76f,.998f);
        float glow=rv.z*exp(-length(pt)*158.f);
        float spike=rv.z*exp(-min(abs(pt.x),abs(pt.y))*1291.f-length(pt)*53.f);
        color+=starHue(fract(4.17f*rv.z))*(.715f*glow+.176f*spike+1.973f*rv.z*gauss(length(pt)*746.f));
    }
    float3 delta=orbit7(time0+t*duration);
    float r1=length(f-project7(center7(delta,true),t)),r2=length(f-project7(center7(delta,false),t));
    float cores=gauss(r1/.0581f)+gauss(r2/.0597f);
    color+=cloud.rgb*(.116f+.884f*dust);
    float3 shock=float3(.27f,.396f,.617f)*min(1.67f,lum(avg.rgb))*bell(t,.546f,.12f);
    color+=shock;
    color+=float3(.173f,.061f,.013f)*cores;
    hdr.write(float4(color,1.f),xy);
}
