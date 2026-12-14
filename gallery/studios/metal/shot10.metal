// The Lighthouse | Radiation on closed dipole lines and open polar jets.
#define GLOW .347f
#define EXPOSURE 1.061f
#define EDGE .31f
#define COLOR 1.156f
constant float star10=.453f;
inline float3 magnetic(float3 p,float t){
    p=rotY(p,-.711f+1.814f*t);
    p=rotX(p,.218f+2.76f*t);
    return rotZ(p,-1.131f+1.519f*t);
}
inline float3 inverse10(float3 p,float t){
    p=rotZ(p,1.131f-1.519f*t);
    p=rotX(p,-.218f-2.76f*t);
    return rotY(p,.711f-1.814f*t);
}
inline float distance10(float t){return 5.93f-1.67f*sin(t*PI);}
inline float2 offset10(float t){return float2(.199f*sin((t-.496f)*PI),.054f*cos(t*PI));}
inline void bin10(device atomic_uint *bins,uint stride,uint2 xy,float3 flux){
    uint idx=(xy.y*stride+xy.x)*4u;
    uint3 t=uint3(clamp(flux*65536.f,.0f,1048576.f)+.5f);
    atomic_fetch_add_explicit(bins+idx,t.x,memory_order_relaxed);
    atomic_fetch_add_explicit(bins+idx+1,t.y,memory_order_relaxed);
    atomic_fetch_add_explicit(bins+idx+2,t.z,memory_order_relaxed);
}
kernel void particles(constant Time& u [[buffer(0)]],Lattice tex [[texture(0)]],Table lut [[texture(1)]],device atomic_uint *bins [[buffer(2)]],uint2 xy [[thread_position_in_grid]]){
    uint id=xy.x+4096u*xy.y;
    float4 rv=rand4(id*24717u),fiber=rand4(xy.y*35209u+117u);
    float t=saturate(u.phase+(rv.w-.5f)*.0027f);
    float3 p,flux;
    float speed=1.f+.24f*fiber.z;
    float v=(float(xy.x)+rv.x)/4096.f;
    float strength=bell(t,.501f,.193f);
    if(xy.y<1412u){
        // r = L sin² theta, truncated where the field line enters the crust.
        uint bundle=xy.y%39u;
        float4 h=rand4(bundle*3215u+1707u);
        float L=.637f+1.692f*h.x*h.x+.227f*(fiber.y-.5f)+.041f*sin(t*6.13f+h.w*TAU);
        float start=asin(sqrt(star10/L));
        float theta=mix(start,PI-start,v);
        float r=L*sq(sin(theta));
        float a=TAU*h.y+.25f*(fiber.x-.5f);
        a+=.23f*sin(4.31f*theta+6.24f*t+h.x*TAU)*sin(theta);
        a+=.183f*(r-.5f)*sin(4.711f*t-h.z*4.f)+.147f*strength*cos(PI*v);
        float2 side=float2(cos(a),sin(a));
        float3 loc=float3(side.x*sin(theta),cos(theta),side.y*sin(theta));
        float3 twist=vectorF(tex,loc*3.41f+float3(0,1.3f*t,11.71f),4,.611f);
        loc+=.024f*twist*(r-.41f);
        p=magnetic(loc*r,t);
        float flow=v-speed*t*1.51f-.314f*h.w;
        float packet=powr(.5f+.5f*sin(flow*TAU*2.f),8.f);
        float sparks=powr(rv.y,23.f);
        float bright=(.0191f+.1091f*packet+.087f*sparks)*(.146f+.944f*sq(fiber.z));
        float3 tint=mix(float3(.311f,.149f,1.231f),float3(.011f,.836f,1.174f),h.z);
        if(h.w<.174f)tint=float3(1.178f,.023f,.203f);
        flux=tint*bright*powr(L,.841f);
    }else if(xy.y<1886u){
        float pole=(xy.y&1u)?1.f:-1.f;
        float h=.4f+5.36f*v;
        float turnPhase=fiber.z*TAU+v*7.38f-7.11f*t;
        float width=.047f+.147f*(h-.37f);
        float rr=width*(.136f+.962f*fiber.x+.149f*sin(h*8.96f-13.f*t));
        if(fiber.x<.273f)rr*=.292f;
        rr+=.023f*(rv.z-.5f);
        float2 side=float2(sin(turnPhase),cos(turnPhase))*rr;
        p=magnetic(float3(side.x,pole*h,side.y),t-.049f*(h-.43f));
        float blast=gauss((fract(h/5.83f-t*1.62f+.087f)-.5f)*12.379f);
        float3 jet=mix(float3(.191f,.433f,1.687f),float3(.321f,.827f,1.473f),fiber.z);
        flux=jet*(.092f+.314f*blast)*exp(-.294f*h)*(.17f+fiber.y)*ramp(1.f,.733f,v);
        if(fiber.x<.273f)flux*=float3(2.891f,1.83f,1.363f);
    }else{
        float phi=v*TAU;
        float r=.892f+2.156f*t;
        r*=.722f+.477f*fiber.x+.021f*rv.x;
        float y=(fiber.z-.5f)*.414f+.081f*sin(4.f*phi+7.f*t)+.046f*(rv.z-.5f);
        p=magnetic(float3(cos(phi)*r,y,sin(phi)*r),t-.061f*r);
        flux=float3(.252f,.241f,.871f)*(.027f+.126f*strength)*fiber.y;
    }
    float distance=distance10(t);
    float z=distance-p.z;
    if(z<.16f)return;
    float2 screen=p.xy*(1.373f/z);
    float shadow=length(screen)*distance/sqrt(1.373f*1.373f+sum2(screen));
    if(shadow<star10 && p.z<sqrt(max(.0f,star10*star10-shadow*shadow)))return;
    float2 loc=(screen+offset10(t))*float2(u.h,-float(u.h))+.5f*float2(u.w,u.h)-.5f;
    if(any(loc<0.f)||any(loc>=float2(u.w-1,u.h-1)))return;
    uint2 at=uint2(loc);float2 q=fract(loc);
    flux*=sq(float(u.h)/1080.f)*clamp(16.f/(z*z),.341f,2.91f);
    bin10(bins,u.w,at,flux*(1.f-q.x)*(1.f-q.y));
    bin10(bins,u.w,at+uint2(1,0),flux*q.x*(1.f-q.y));
    bin10(bins,u.w,at+uint2(0,1),flux*(1.f-q.x)*q.y);
    bin10(bins,u.w,at+uint2(1,1),flux*q.x*q.y);
}
inline float3 flux10(device const uint4* bins,int2 q,constant Time& u){
    q=clamp(q,int2(0),int2(u.w-1,u.h-1));
    return float3(bins[uint(q.y)*u.w+uint(q.x)].xyz)/65536.f;
}
kernel void camera(constant Time& u [[buffer(0)]],Lattice tex [[texture(0)]],Table lut [[texture(1)]],Output hdr [[texture(2)]],device const uint4* bins [[buffer(2)]],uint2 xy [[thread_position_in_grid]]){
    float t=u.phase;
    float2 p=film(xy,u)-offset10(t);
    float3 o=float3(0,0,distance10(t));
    float3 base=0.f;
    for(int j=0;j<5;j++){
        float a=(float(j)+.5f)/5.f;
        float2 sub=(fract(float2(a*2.f,a+.5f))-.5f)*u.pixelScale;
        float2 pos=p+sub;
    float3 d=normalize(float3(pos,-1.373f));
    float3 c=backdrop(tex,rotZ(d,.221f*t),u.pixelScale)*.19f;
    float3 mist=galaxy(tex,rotZ(rotX(d,-.127f),1.13f));
    c+=mist*float3(.167f,.053f,.339f);
    float2 hit=sphere(o,d,star10);
    float r=length(cross(o,d));
    if(hit.y>.0f){
        float3 n=normalize(o+hit.x*d);
        float3 local=inverse10(n,t);
        float3 shell=rotY(local,1.671f*t);
        float3 warp=vectorF(tex,shell*3.41f+float3(2.f,t*.721f,.14f),5,.57f);
        float plume=fbm(tex,shell*5.11f+.581f*warp,6,.741f);
        float strand=abs(fbm(tex,shell*6.413f+warp*.73f,4,.584f));
        float charge=exp(-6.714f*strand);
        float limb=powr(1.f-saturate(-dot(n,d)),2.82f);
        float hot=powr(abs(local.y),21.4f);
        float cloud=max(.0f,.417f+plume*.37f);
        float3 outer=float3(.026f,.071f,.243f)*(.19f+1.21f*cloud);
        c=outer+float3(.316f,.879f,1.68f)*(1.91f*limb+.286f*charge*cloud+1.987f*hot);
    }
    c+=float3(.059f,.387f,1.083f)*fall(r-star10,33.f);
        base+=c;
    }
    float3 c=.2f*base;
    float r=length(cross(o,normalize(float3(p,-1.373f))));
    float3 lines=.0f;float norm=.0f;
    for(int x=-2;x<=2;x++)for(int y=-2;y<=2;y++){
        float weight=exp(-.411f*(x*x+y*y));
        lines+=weight*flux10(bins,int2(xy)+int2(x,y),u);
        norm+=weight;
    }
    c+=mix(lines/norm,flux10(bins,int2(xy),u),.37f);
    float signal=bell(t,.488f,.048f);
    c+=signal*starGlow(p,.092f,float3(.516f,.764f,1.43f));
    float shock=.71f*sin(2.14f*r-9.4f*t);
    c+=float3(.014f,.066f,.136f)*fall(r-star10,2.12f)*(.41f+shock*.24f);
    hdr.write(float4(c,1.f),xy);
}
