// Rust Wind | A dust devil parts the shadow of a Martian escarpment.
#define GLOW .109f
#define EDGE .347f
#define EXPOSURE 1.04f
#define COLOR 1.071f
#define SUN12 normalize(float3(.018f,.294f,-1.f))
constant float2 span12=float2(23.86f,11.93f);
constant float2 off12=float2(.0f,-1.14f);
inline float mesa12(float2 p,float2 at,float2 rad,float angle,float h,float wear,float rib){
    float2 r=turn(p-at,angle)/rad;
    float d=powr(powr(abs(r.x),2.89f)+powr(abs(r.y),2.89f),.346f);
    d+=wear+.143f*rib;
    float tall=.74f*ramp(1.13f,.857f,d)+.185f*ramp(1.55f,.98f,d)+.075f*ramp(1.89f,1.02f,d);
    return h*(tall+.043f*wear);
}
TABLE_INIT{
    float2 p=((float2(xy)+.5f)/float2(2048,1024)-.5f)*span12+off12;
    float3 q=float3(p,25.19f);
    float3 wind=vectorF(tex,q*1.171f,5,.462f);
    float wear=.217f*smoothF(tex,q*2.819f,6,.512f);
    float rib=ridgeF(tex,q*4.713f+.702f*wind,4,.631f)-.648f;
    float h=.0f;
    h=max(h,mesa12(p,float2(-4.74f,-.25f),float2(1.873f,1.135f),.437f,1.654f,wear,rib));
    h=max(h,mesa12(p,float2(-3.314f,.371f),float2(.371f,.451f),.451f,1.256f,wear,rib));
    h=max(h,mesa12(p,float2(-2.927f,.496f),float2(.214f,.343f),.421f,.774f,wear,rib));
    h=max(h,mesa12(p,float2(3.341f,-.413f),float2(.954f,1.257f),-.341f,1.836f,wear,rib));
    h=max(h,mesa12(p,float2(2.353f,-.377f),float2(.286f,.718f),.27f,1.183f,wear,rib));
    h=max(h,mesa12(p,float2(2.018f,-.152f),float2(.211f,.181f),.774f,.848f,wear,rib));
    h=max(h,mesa12(p,float2(5.11f,1.71f),float2(2.51f,1.313f),-.81f,.947f,wear,rib));
    h=max(h,mesa12(p,float2(-3.73f,-3.51f),float2(1.731f,.974f),-.311f,1.61f,wear,rib));
    h=max(h,mesa12(p,float2(-1.317f,-3.717f),float2(.617f,1.121f),.291f,1.153f,wear,rib));
    h=max(h,mesa12(p,float2(1.316f,-4.331f),float2(.732f,1.273f),.218f,1.264f,wear,rib));
    h=max(h,mesa12(p,float2(3.819f,-4.219f),float2(1.48f,1.761f),.35f,2.17f,wear,rib));
    h=max(h,mesa12(p,float2(-2.471f,2.696f),float2(.374f,.461f),-.8f,.317f,wear,rib));
    h=max(h,mesa12(p,float2(.711f,1.794f),float2(.347f,.221f),-.8f,.191f,wear,rib));
    h=max(h,mesa12(p,float2(-1.316f,1.31f),float2(.152f,.311f),.23f,.114f,wear,rib));
    h=max(h,mesa12(p,float2(.031f,-6.24f),float2(1.57f,.417f),.091f,.53f,wear,rib));
    float cap=saturate(h*3.86f);
    h*=1.f+.114f*wind.r+.121f*wear;
    h+=.122f*cap*(ridgeF(tex,q*3.51f,5,.524f)-.774f);
    h+=cap*.012f*sin(h*41.31f);
    float2 st=turn(p,-.412f)+wind.xz*.071f;
    float ridge=sin(11.12f*st.y+.71f*st.x+.936f*wind.g);
    float sand=.054f*wind.g+.031f*wind.x+.021f*wind.b;
    sand+=.117f*powr(.5f+.5f*ridge,1.974f)*ramp(-.616f,.384f,wind.x+.214f);
    sand+=.016f*smoothF(tex,q*4.81f,6,.513f);
    float rubble=ramp(.317f,.689f,signedN(tex,q*3.111f)+.19f*wind.b);
    float grit=ramp(.07f,.697f,signedN(tex,q*26.171f)+.19f*wind.g);
    float rock=.019f*rubble*grit;
    float top=h+sand*(1.f-cap)+rock;
    m.write(float4(top,cap,rubble*grit,wear),xy);
}
inline float4 land12(Table lut,float2 p){
    return lut.sample(linearClamp,(p-off12)/span12+.5f);
}
inline float surface12(Table lut,float3 o,float3 d){
    float2 sides=slab(o-float3(0,1.f,off12.y),d,float3(span12.x*.498f,1.35f,span12.y*.498f));
    float dist=.004f;
    if(sides.y<0)return BIG;
    float end=min(sides.y,13.f);
    float previous=dist;
    for(int i=0;i<357&&dist<end;i++){
        float3 p=o+d*dist;
        float4 map=land12(lut,p.xz);
        float h=p.y-map.x;
        if(h<.0f){
            for(int j=0;j<8;j++){
                float mid=.5f*(previous+dist);
                float3 q=o+d*mid;
                if(q.y>land12(lut,q.xz).x)previous=mid;
                else dist=mid;
            }
            return dist;
        }
        previous=dist;
        float step=min(.062f,.011f+dist*.016f);
        dist+=min(step,max(.0069f+.00179f*dist,h/(1.f+6.79f*map.y+abs(d.y))));
    }
    return BIG;
}
inline float3 horizon12(Lattice tex,float3 d,float t){
    float3 key=SUN12;
    float angle=length(d-key);
    float alt=saturate(d.y);
    float3 high=float3(.014f,.047f,.097f);
    float3 mid=float3(.313f,.23f,.214f);
    float3 low=float3(.867f,.353f,.143f);
    float3 sky=mix(high,mid,exp(-alt*6.53f));
    sky=mix(sky,low,exp(-alt*13.3f));
    float3 air=float3(d.xz/max(.05f,alt),.317f);
    air.x+=.344f*t;
    float3 wisps=vectorF(tex,air*float3(.621f,1.761f,1.f),5,.651f);
    float cloud=fbm(tex,air*float3(.651f,3.941f,1.73f)+.411f*wisps,6,.64f);
    sky+=float3(.346f,.231f,.136f)*ramp(.042f,.47f,alt)*ramp(.16f,.926f,cloud);
    // Far eroded ridges in the suspended dust.
    for(int layer=0;layer<4;layer++){
        float k=float(layer);
        float3 q=float3(7.47f*d.x,4.17f*d.z,3.16f*k+43.f);
        float hills=.094f-.032f*k+.027f*fbm(tex,q,6,.583f)+.039f*ridgeF(tex,2.12f*q,5,.561f);
        float mask=ramp(hills+.003f,hills-.001f,d.y);
        float3 rock=mix(float3(.922f,.47f,.227f),float3(.514f,.201f,.084f),k*.291f);
        sky=mix(sky,rock,mask*.54f);
    }
    sky+=float3(1.174f,.664f,.291f)*(.018f/(.012f+angle*angle)+.946f*exp(-angle*6.57f));
    sky+=float3(62.f,50.f,34.f)*ramp(.023f,.0197f,angle);
    return sky;
}
inline float2 foot12(float t){
    return float2(.997f-2.023f*t+.063f*sin(8.23f*t),.073f+.517f*t+.132f*cos(t*8.f));
}
inline float2 center12(float h,float t){
    h=max(.0f,h);
    float drift=-.331f*h+.189f*sin(h*2.74f-3.91f*t)*h;
    float across=.111f*h*sin(5.26f*h+4.731f*t);
    return foot12(t)+float2(drift+.046f*sin(9.773f*h-5.71f*t),across);
}
inline float radius12(float h,float t){
    return .097f+.13f*max(h,.0f)+.021f*sin(7.61f*h-4.37f*t)+.031f*bell(h,.177f,.103f);
}
inline float dustShadow12(float3 p,float t){
    float tau=0.f;
    float3 sun=SUN12;
    float s=.013f;
    for(int i=0;i<19;i++){
        float3 q=p+sun*s;
        float r=radius12(q.y,t);
        float2 v=q.xz-center12(q.y,t);
        float inc=.075f+.099f*s;
        tau+=inc*exp(-sum2(v)/sq(r*1.31f))*ramp(2.53f,.371f,q.y);
        s+=inc;
    }
    return exp(-6.9f*tau);
}
inline float3 dust12(Lattice tex,Table lut,float3 o,float3 d,float dist,float3 behind,float t,float jitter){
    float2 origin=foot12(t);
    float2 sides=slab(o-float3(origin.x-.63f,1.119f,origin.y),d,float3(2.371f,1.431f,1.71f));
    float a=max(.0f,sides.x);
    float b=min(sides.y,dist);
    if(a>b)return behind;
    const int slices=157;
    float step=(b-a)/float(slices);
    float3 sum=0;
    float trans=1.f;
    float3 sun=SUN12;
    float phase=length(d-sun);
    float forward=1.f+3.61f*exp(-phase*4.81f);
    for(int i=0;i<slices;i++){
        float3 p=o+d*(a+(float(i)+jitter)*step);
        float h=p.y;
        float2 v=p.xz-center12(h,t);
        float r=radius12(h,t);
        float l=length(v);
        float u=l/r;
        float2 wind=p.xz-origin;
        float sand=exp(-sum2(wind*float2(.871f,1.39f))/.547f)*ramp(.311f,.0f,h);
        if(u>3.71f&&sand<.0031f)continue;
        float2 q=turn(v/r,-8.214f*t+3.1631f*h+.781f*u);
        float3 uv=float3(q.x,(h-t*.814f)*4.51f,q.y);
        float3 streak=vectorF(tex,uv*1.237f,4,.631f);
        float3 strings=float3(q.x*3.113f,(h-.541f*t)*2.78f,q.y*3.031f);
        float details=fbm(tex,strings+.714f*streak,4,.732f);
        float2 spiral=turn(v,-6.741f*t+1.271f*h+.314f*u);
        float3 airy=float3(spiral*6.12f,4.73f*(h-t*.866f));
        float3 mist=vectorF(tex,airy+.184f*streak,5,.679f);
        float r2=u+.371f*streak.x+.183f*details+.481f*mist.r;
        float core=bell(r2,.77f,.413f)+.121f*gauss(r2*.78f);
        float gauze=bell(r2,1.61f,.924f)*.213f*ramp(-.21f,.351f,details+.736f*streak.g);
        float top=ramp(2.381f,.812f,h-.197f*streak.y);
        float density=(core+gauze)*top*(.251f+1.26f*ramp(-.51f,.61f,details+.851f*mist.b));
        density*=ramp(3.71f,2.86f,u);
        float3 salt=float3((p.x+t*1.4f)*5.79f,h*13.f-1.774f*t,p.z*6.441f);
        float ground=land12(lut,p.xz).x;
        float raised=exp(-max(0.f,h-ground)*12.147f);
        float blast=fbm(tex,salt+.416f*streak,4,.66f);
        float foot=sand*(.436f+.52f*raised)*ramp(-.511f,.761f,blast);
        float optical=density*8.43f+7.27f*foot;
        if(optical<.004f)continue;
        float alpha=1.f-exp(-step*optical);
        float tau=0.f,inc=.028f;
        for(int k=0;k<7;k++){
            float3 s=p+sun*inc;
            float radius=radius12(s.y,t);
            float2 w=s.xz-center12(s.y,t);
            float uu=dot(w,w)/sq(radius);
            tau+=inc*exp(-.631f*uu)*ramp(2.361f,.91f,s.y);
            inc*=1.684f;
        }
        float shadow=exp(-5.711f*tau*max(.31f,1.f+.491f*mist.g+.174f*details));
        float3 direct=float3(1.091f,.391f,.103f)*forward*shadow;
        float3 ambient=float3(.121f,.028f,.009f)+float3(.018f,.016f,.026f)*ramp(.0f,.74f,h);
        float3 lit=(direct+ambient)*(.868f+.086f*details+.19f*streak.z);
        sum+=trans*alpha*lit;
        trans*=1.f-alpha;
        if(trans<.002f)break;
    }
    return sum+trans*behind;
}

inline float3 color12(Lattice tex,Table lut,float3 p,float3 d,float dist,float t){
    float3 sun=SUN12;
    float4 m=land12(lut,p.xz);
    float e=.0037f+.000691f*dist;
    float2 x=float2(e,0),z=float2(0,e);
    float sx=land12(lut,p.xz+x).x-land12(lut,p.xz-x).x;
    float sz=land12(lut,p.xz+z).x-land12(lut,p.xz-z).x;
    float3 n=normalize(float3(-sx,2.f*e,-sz));
    float st=p.y+.026f*smoothF(tex,p*1.91f,4);
    float layer=fbm(tex,float3(3.72f,st*52.649f,1.5f),4,.763f);
    float3 grit=vectorF(tex,p*79.34f,4,.723f);
    float3 face=vectorF(tex,p*float3(32.13f,9.76f,31.71f),4,.631f);
    float ripples=(p.x*.451f+p.z)*296.f+fbm(tex,p*14.17f,4)*2.71f;
    float dune=cos(ripples)*.193f*ramp(5.f,.413f,dist);
    float3 sandN=normalize(n+.071f*grit+float3(.42f,0,1)*dune);
    float3 rockN=normalize(n+.216f*face+.14f*grit+float3(0,layer*.173f,0));
    float rock=saturate(.89f*m.y+.63f*m.z+ramp(.83f,.414f,n.y));
    float3 normal=normalize(mix(sandN,rockN,rock));
    float3 sand=float3(.83f,.214f,.049f)*(.921f+.163f*grit.b+.447f*m.w);
    float3 wall=mix(float3(.113f,.029f,.019f),float3(.649f,.221f,.098f),ramp(-.61f,.65f,layer+.69f*m.w));
    wall*=.81f+.34f*face.x+.237f*grit.y;
    float fracture=abs(fbm(tex,p*float3(67.31f,29.18f,47.12f),4,.61f)+.296f*layer);
    wall*=.834f+.193f*ramp(.0f,.138f,fracture)+.061f*fbm(tex,p*281.74f,3,.713f);
    float3 color=mix(sand,wall,rock);
    float shadow=1.f,occlusion=0.f;
    float r=.016f;
    for(int i=0;i<52;i++){
        float3 q=p+sun*r;
        float4 sample=land12(lut,q.xz);
        float h=q.y-sample.x;
        shadow=min(shadow,ramp(-.064f*r,.061f*r,h+.004f));
        r+=.011f+.089f*r;
    }
    for(int i=0;i<8;i++){
        float a=float(i)*2.871f;
        float l=.021f*powr(1.59f,float(i));
        float h=land12(lut,p.xz+float2(cos(a),sin(a))*l).x-p.y;
        occlusion+=saturate(.873f*h/l);
    }
    float ambient=max(.24f,1.f-.19f*occlusion);
    float3 bounce=(.47f+.51f*normal.y)*float3(.191f,.238f,.327f)+float3(.061f,.029f,.02f);
    float diff=saturate(dot(normal,sun));
    shadow*=dustShadow12(p,t);
    float3 direct=shadow*diff*float3(3.71f,2.26f,1.31f);
    float glint=powr(saturate(dot(normal,normalize(sun-d))),61.f);
    float rim=powr(1.f-saturate(dot(-d,normal)),4.f)*saturate(normal.y+.421f);
    float3 lit=ambient*color*(direct+bounce)+rock*float3(.049f,.026f,.017f)*rim+shadow*glint*float3(.421f,.211f,.117f)*(.36f+.663f*rock);
    float angle=length(d-sun);
    float3 mist=float3(.513f,.174f,.071f)+float3(.31f,.211f,.163f)*exp(-angle*2.76f);
    float factor=1.f-exp(-dist*(.031f+.0471f*exp(-angle*3.17f))*exp(-.38f*max(.0f,p.y)));
    factor=mix(factor,.961f,ramp(4.77f,11.27f,dist)*ramp(1.18f,.04f,p.y));
    mist+=float3(.236f,.123f,.063f)*ramp(4.74f,9.13f,dist);
    return mix(lit,mist,factor);
}
inline float3 eye12(float t){return float3(-2.497f+2.676f*t,.37f-.096f*sin(t*3.116f),4.179f-1.419f*t);}
inline float3 target12(float t){return float3(-.873f+.521f*t,.816f+.061f*t,.021f);}
inline float roll12(float t){return -.012f+.019f*t;}
inline void grain12(device atomic_uint *bins,uint w,uint2 at,float3 grains,float coverage){
    uint slot=(at.y*w+at.x)*4u;
    uint3 fixed=uint3(max(0.f,grains*coverage)*16384.f+.5f);
    atomic_fetch_add_explicit(&bins[slot],fixed.x,memory_order_relaxed);
    atomic_fetch_add_explicit(&bins[slot+1],fixed.y,memory_order_relaxed);
    atomic_fetch_add_explicit(&bins[slot+2],fixed.z,memory_order_relaxed);
}
// Each sand grain follows a widening helix or one low ballistic hop.
// Bright and dark coverage are accumulated separately along the shutter.
kernel void particles(constant Time& u [[buffer(0)]],Lattice tex [[texture(0)]],Table lut [[texture(1)]],device atomic_uint *bins [[buffer(2)]],uint2 xy [[thread_position_in_grid]]){
    if(xy.y>=128u)return;
    uint id=xy.x+4096u*(xy.y/4u);
    float t=u.phase+(float(xy.y%4u)-1.5f)*.000621f;
    float4 rv=rand4(id+39814u),a=rand4(id*31577u);
    float3 p;
    float glitter=.0f;
    if(xy.y<104u){
        float s=fract(rv.x+t*(.471f+.492f*a.y));
        float h=1.831f*powr(s,1.621f);
        float r=radius12(h,t)*(.693f+2.19f*rv.z);
        float phi=rv.y*TAU+t*(6.41f+6.13f*a.z)-1.98f*h;
        float2 wp=center12(h,t)+float2(cos(phi),sin(phi))*r;
        p=float3(wp.x,h,wp.y);
        glitter=.381f*powr(a.w,6.81f)*ramp(1.f,.619f,s)*ramp(.0f,.114f,s);
    }else{
        float s=fract(rv.y+t*(1.614f+a.z));
        float2 wp=float2(-.81f+5.91f*(rv.x-.5f)-s*.617f,.26f+rv.z*3.873f);
        float h=land12(lut,wp).x+.411f*sq(a.y)*s*(1.f-s);
        p=float3(wp.x,h,wp.y);
        glitter=.246f*powr(a.w,5.117f)*sin(s*PI);
    }
    float3 o=eye12(t);
    float3 w=normalize(target12(t)-o),r=normalize(cross(w,float3(0,1,0))),v=cross(r,w);
    float3 q=p-o;
    float z=dot(w,q);
    if(z<.394f)return;
    float2 f=turn(float2(dot(r,q),dot(v,q))*1.197f/z,-roll12(t));
    float2 pix=f*float2(float(u.h),-float(u.h))+.5f*float2(u.w,u.h)-.5f;
    if(any(pix<.0f)||any(pix>=float2(u.w-1,u.h-1)))return;
    float energy=glitter*.25f*sq(float(u.h)/1080.f)*min(8.f,6.31f/(z*z));
    float facing=ramp(-.311f,.481f,cos(rv.w*TAU+7.86f*t+a.z));
    float3 grain=float3(energy,energy*(.026f+2.43f*facing),energy*length(q));
    uint2 at=uint2(pix);float2 wt=fract(pix);
    grain12(bins,u.w,at,grain,(1.f-wt.x)*(1.f-wt.y));
    grain12(bins,u.w,at+uint2(1,0),grain,wt.x*(1.f-wt.y));
    grain12(bins,u.w,at+uint2(0,1),grain,(1.f-wt.x)*wt.y);
    grain12(bins,u.w,at+uint2(1,1),grain,wt.x*wt.y);
}
kernel void camera(constant Time& u [[buffer(0)]],Lattice tex [[texture(0)]],Table lut [[texture(1)]],Output hdr [[texture(2)]],device const uint4* bins [[buffer(2)]],uint2 xy [[thread_position_in_grid]]){
    float3 rgb=0.f;
    float3 grain=float3(bins[xy.y*u.w+xy.x].xyz)/16384.f;
    const int samples=4;
    for(int k=0;k<samples;k++){
        float t=u.phase+min(.0071f,u.dt)*(float(k)-1.5f)*.109f;
        float3 eye=eye12(t);
        float2 offset=fract(float2(.375f,.125f)+float2(.75f,.5f)*float(k))-.5f;
        float3 d=lookAt(eye,target12(t),film(float2(xy)+offset,u),1.197f,roll12(t));
        float dist=surface12(lut,eye,d);
        float3 color=dist<BIG?color12(tex,lut,eye+d*dist,d,dist,t):horizon12(tex,d,t);
        color=dust12(tex,lut,eye,d,dist,color,t,fract(dither(xy)+.381966f*float(k)));
        if(grain.x>.00061f&&grain.z/grain.x<dist+.007f){
            color=color*exp(-grain.x)+grain.y*float3(1.f,.463f,.176f);
        }
        rgb+=color;
    }
    hdr.write(float4(rgb/float(samples),1.f),xy);
}
