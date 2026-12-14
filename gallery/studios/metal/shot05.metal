// The Sea Below | A flyover of a fault in a frozen moon.
#define GLOW .136f
#define EXPOSURE 1.14f
#define COLOR 1.09f
#define EDGE .18f
#define KEY5 normalize(float3(-.735f,.233f,-.792f))
inline float vent(float z){return .339f*sin(z*.883f)+.179f*sin(z*2.067f)+.05f*sin(4.572f*z);}
inline float fault(float2 p){return abs(p.x-vent(p.y));}
inline float shelf(Lattice tex,float2 p,int lod){
    float x=fault(p);
    float wide=ramp(2.1f,10.f,x)*ramp(11.6f,-1.f,p.y);
    float2 v=float2(p.x+.13f*p.y,p.y);
    float3 u=float3(v*.342f,31.42f);
    float hills=ridgeF(tex,u,4,.451f);
    float plains=fbm(tex,float3(v.x*2.76f,v.y*1.022f,48.1f),lod,.51f);
    float band=oneNoise(tex,p.y*5.12f);
    float lip=.211f*gauss((x-.383f-.086f*band)/.261f);
    float fissure=.373f*ramp(.298f,.019f,x+.064f*plains);
    float ice=.118f*plains+.179f*hills;
    float walls=wide*(.32f+2.04f*hills+.14f*plains);
    float peaks=1.62f*ramp(-5.f,-16.f,p.y)*ramp(-31.f,-14.f,p.y);
    return ice+walls+peaks*(.1f+hills)-fissure+lip-.167f;
}
inline float2 fragments(float2 p){
    float2 b=floor(p),f=fract(p);float a=10.f,k=11.f,albedo=0.f;
    for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){
        float2 o=float2(i,j);float3 h=rand3(seed2(int2(b+o)));
        float d=sum2(o+.138f+.73f*h.xy-f);
        if(d<a){k=a;a=d;albedo=h.z;}else k=min(k,d);
    }
    return float2(sqrt(k)-sqrt(a),albedo);
}
inline float heightRay(Lattice tex,float3 o,float3 d){
    float t=0.f,prev=0.f;
    for(int j=0;j<358;j++){
        float3 p=o+d*t;
        if(t>43.f || p.y>5.21f)return BIG;
        float h=p.y-shelf(tex,p.xz,5);
        if(h<.001f+.00027f*t){
            if(h<0.f){
                for(int k=0;k<6;k++){
                    float m=.5f*(prev+t);
                    float3 q=o+d*m;
                    if(q.y<shelf(tex,q.xz,5))t=m;else prev=m;
                }
            }
            return t;
        }
        prev=t;
        t+=max(.006f,h*.343f);
    }
    return t;
}
inline float iceShadow(Lattice tex,float3 o,float3 d){
    float s=.027f,light=1.f;
    for(int j=0;j<33;j++){
        float3 q=o+s*d;
        float delta=q.y-shelf(tex,q.xz,4);
        light=min(light,ramp(-.009f,.142f,delta/s));
        if(light<.02f || s>12.f)break;
        s+=max(.023f,delta*.63f);
    }
    return light;
}
inline float3 illuminate(Lattice tex,float3 p,float3 d,float t,float dist){
    float eps=.0018f+.00041f*dist;
    float2 dx=float2(eps,0.f),dz=dx.yx;
    float hx=shelf(tex,p.xz+dx,7)-shelf(tex,p.xz-dx,7);
    float hz=shelf(tex,p.xz+dz,7)-shelf(tex,p.xz-dz,7);
    float3 n=normalize(float3(-hx,2.f*eps,-hz));
    float3 micro=vectorF(tex,p*66.7f,3,.643f);
    float2 q=p.xz+.058f*vectorF(tex,p*2.91f,4,.662f).xy+.009f*micro.xy;
    float2 cracks=fragments(q*1.73f);
    float x=fault(q);
    float crack=exp(-cracks.x*31.6f);
    float ice=ramp(.133f,1.06f,x+p.y*.21f);
    float snow=saturate(.172f+.9f*ice+.26f*signedN(tex,p*5.1f)-.52f*(1.f-n.y));
    float3 normal=normalize(n+.152f*micro+.14f*crack*float3(.2f,.34f,-.53f));
    float sky=saturate(.25f+.75f*normal.y);
    float sun=iceShadow(tex,p+.02f*n,KEY5);
    float diffuse=saturate(dot(normal,KEY5));
    float gloss=powr(saturate(dot(normal,normalize(KEY5-d))),34.f);
    float fresnel=powr(saturate(1.f+dot(normal,d)),3.f);
    float3 albedo=mix(float3(.163f,.49f,.641f),float3(.976f,.99f,1.f),snow)*(.782f+.36f*cracks.y);
    albedo*=1.f-crack*(.756f-.43f*snow);
    float3 ambient=float3(.026f,.062f,.137f)*(.083f+.817f*sky);
    float3 lamp=float3(1.16f,1.03f,.832f)*sun;
    float3 c=albedo*(ambient+lamp*diffuse*1.91f);
    c+=float3(.007f,.071f,.122f)*(1.f-snow)*(.31f+sun);
    float glow=(1.f-ice)*exp(-max(0.f,p.y+.2f)*3.f);
    glow*=.78f+.23f*fbm(tex,p*13.17f,4,.72f)+.28f*cracks.y;
    c+=float3(.009f,.151f,.278f)*glow*(.753f+.399f*sin(t*5.3f+2.21f*p.z));
    c+=lamp*gloss*(.6f+4.8f*(1.f-snow))+.171f*fresnel*float3(.36f,.7f,1.f);
    float glints=ramp(.927f,.988f,noise(tex,p*128.f));
    c+=glints*glints*lamp*6.f;
    float haze=exp(-.034f*dist);
    return mix(float3(.031f,.074f,.133f),c,haze);
}
inline float3 polarSky(Lattice tex,float3 d,float px){
    float3 giant=normalize(float3(.638f,.201f,-1.f));
    float3 c=backdrop(tex,d,px)*.231f;
    float2 moon=sphere(-giant*5.38f,d,1.f);
    if(moon.y>0.f){
        float3 n=normalize(moon.x*d-giant*5.38f);
        float shade=saturate(dot(n,KEY5));
        float belt=fbm(tex,rotZ(n,.67f)*float3(3.f,32.f,2.f),5,.52f);
        c=float3(.009f,.018f,.031f)+float3(.412f,.321f,.239f)*powr(shade,.67f)*(.71f+.163f*belt);
        c+=float3(.11f,.246f,.332f)*powr(saturate(1.f+dot(n,d)),4.f)*(.29f+.7f*shade);
    }
    float3 horizon=float3(.057f,.132f,.209f)*exp(-abs(d.y)*17.f);
    float3 scatter=float3(.283f,.191f,.104f)*powr(saturate(dot(KEY5,d)),318.f);
    float angle=length(KEY5-d);
    float3 sun=float3(1.f,.83f,.591f)*(.000246f/(.000003f+angle*angle)+12.f*ramp(.013f,.01f,angle));
    float streak=exp(-abs(d.y-KEY5.y)*270.f-angle*7.92f);
    return c+horizon+scatter+sun+float3(.174f,.133f,.078f)*streak;
}
inline float4 jet(Lattice tex,float3 o,float3 d,float hit,float t,float where,float seed,float j,float size){
    float3 base=float3(vent(where),-.133f,where);
    float3 local=o-base;
    float rise=saturate((t-.067f)/.58f);
    float age=1.f-sq(1.f-rise);
    float top=size*(.396f+2.23f*age-.714f*ramp(.642f,1.f,t));
    // Shear the integration bounds along the average wind. Even at the
    // maximum height, the bent axis is within .36 vent units of this line.
    // Include the entire turbulent skirt before culling a ray.
    float cap=top/size+1.f;
    float radius=.39f+2.74f*(.114f+.078f*cap+.041f*cap*cap);
    float3 shear=float3(.19f,0,-.071f);
    float3 start=local-shear*local.y-float3(0,.5f*cap*size,0);
    float3 ray=d-shear*d.y;
    float2 interval=slab(start,ray,float3(radius,.5f*cap,radius)*size);
    float a=max(0.f,interval.x),b=min(hit,interval.y);
    if(a>=b)return float4(0,0,0,1);
    float through=1.f;float3 light=0.f;
    // Keep the sampling pitch independent of the expanded integration box.
    int count=max(1,int(ceil((b-a)/(.0124f*size))));
    float step=(b-a)/float(count);
    for(int k=0;k<count;k++){
        float v=a+(float(k)+j)*step;
        float3 p=(local+d*v)/size;
        float h=p.y;
        float2 wind=float2(.019f*h+.061f*h*h,-.071f*h);
        wind+=.041f*h*float2(sin(h*4.f-12.f*t+seed),sin(5.f*h-8.f*t));
        float2 q=p.xz-wind;
        float width=.05f+.078f*h+.041f*h*h+.064f*bell(h,top/size-.3f,.44f);
        float f=length(q);
        if(f>width*2.74f){
            // Bound the rate of change of the wind and radial spread along
            // the ray so empty space between the box and skirt is cheap.
            k+=int(min(float(count-k),(f-2.74f*width)*size/(4.31f*step)));
            continue;
        }
        float speed=3.7f*t;
        float3 uv=float3(q/width*1.742f,1.78f*(h-speed))+seed;
        uv+=.77f*vectorF(tex,float3(p*3.38f-float3(0,speed,0)),3);
        float noisy=fbm(tex,uv,4,.614f);
        float stream=fbm(tex,float3(q/width*10.f,(h-speed)*3.1f),3,.61f);
        float cone=f/width+.461f*noisy+.29f*stream;
        float shell=exp(-sq(cone*1.21f));
        float breakup=ramp(top/size+.53f,top/size-.511f,h+.216f*noisy);
        float halo=ramp(1.34f,.53f,cone-.336f*noisy);
        float lane=abs(fbm(tex,float3(q/width*4.14f,h*.86f-speed),4,.731f));
        float jetDensity=ramp(1.19f,.021f,lane);
        float density=(2.29f*shell+.31f*halo)*breakup*(.41f+.71f*noisy+.56f*stream)/(.039f+.316f*h*h);
        density*=.126f+2.21f*jetDensity;
        float fringe=bell(h,top/size-.129f,.466f)*ramp(2.287f,.366f,cone)*ramp(-.031f,.912f,noisy+.24f*stream);
        density+=fringe*.71f;
        float sweep=bell(length(q-float2(.13f,.032f)),.177f+.06f*h,.161f)*ramp(.74f,.2f,h);
        density+=sweep*(.443f+.54f*stream);
        // Apply the edge falloff to the shell, curling fringe and spray
        // together. Their density and slope vanish inside the ray bounds.
        density*=ramp(2.71f,2.063f,f/width)*ramp(cap-.013f,cap-.512f,h);
        float diffuse=.147f+.76f*saturate(.37f-q.x/width)+.321f*noisy;
        float bright=powr(saturate(noise(tex,uv*4.28f)),17.f)*17.f;
        float tr=exp(-max(0.f,density)*step);
        float3 self=mix(float3(.086f,.289f,.543f),float3(.841f,.923f,1.f),saturate(h*1.41f));
        light+=through*(1.f-tr)*self*(max(.041f,diffuse)*1.54f+bright);
        through*=tr;
    }
    return float4(light,through);
}

inline float3 flight(float t){return float3(-2.252f+4.181f*t,1.55f-.81f*t+.072f*sin(6.f*t),7.93f-4.481f*t);}
inline float3 track(float t){return float3(.183f-.142f*t,.746f+.491f*t,-.62f);}
inline float bank(float t){return .027f-.109f*sin(3.55f*t);}
// Bin airborne ice crystals spatially. Each strip of the scratch texture
// stores the particles potentially visible in one screen tile.
TABLE_FRAME{
    if(xy.x>0)return;
    uint2 tile=uint2(xy.y%32u,xy.y/32u);
    float t=u.phase;
    float3 o=flight(t),forward=normalize(track(t)-o);
    float next=t+.00213f;
    float3 o1=flight(next),fw1=normalize(track(next)-o1);
    float3 r1=normalize(cross(fw1,float3(0,1,0))),u1=cross(r1,fw1);
    float3 right=normalize(cross(forward,float3(0,1,0))),up=cross(right,forward);
    float aspect=float(u.w)/float(u.h);
    uint n=0;
    for(uint k=0;k<3072;k++){
        float4 a=rand4(k*4821u+1u),b=rand4(k*49211u+342u);
        float launch=.078f+.736f*a.w;
        float age=t-launch;
        if(age<=0.f || age>.89f)continue;
        float h=(3.06f+5.44f*a.x)*age-5.81f*age*age;
        if(h<.02f)continue;
        float spread=(.14f+1.97f*powr(a.y,.61f))*age;
        float2 side=spread*float2(cos(TAU*a.z),sin(TAU*a.z));
        float3 p=float3(side.x+.473f*age*age,h-.031f,side.y-.24f*age);
        float3 rel=p-o;
        float depth=dot(rel,forward);
        float2 screen=turn(float2(dot(rel,right),dot(rel,up)),-bank(t))*1.217f/depth;
        float2 center=(screen/float2(aspect,-1.f)+.5f)*32.f;
        if(any(abs(center-(float2(tile)+.5f))>.723f))continue;
        float radius=(.0011f+.0069f*powr(b.x,4.f))*1.217f/depth;
        float brightness=(.127f+8.1f*powr(b.y,4.f))*(.6f+.533f*sin(b.z*TAU+age*31.f))*ramp(.876f,.572f,age);
        if(n<1018u){
            m.write(float4(screen,radius,brightness),uint2(1u+2u*n,xy.y));
            float3 dp=float3(side.x/age+.946f*age,3.06f+5.44f*a.x-11.62f*age,side.y/age-.24f);
            float3 relNext=p+dp*(next-t)-o1;
            float2 end=turn(float2(dot(relNext,r1),dot(relNext,u1)),-bank(next))*1.217f/dot(relNext,fw1);
            m.write(float4(length(rel),end-screen,b.w),uint2(2u+2u*n,xy.y));
            n++;
        }
    }
    m.write(float4(float(n),0.f,0.f,0.f),uint2(0u,xy.y));
}
SHOT{
    float t=u.phase;
    float3 o=flight(t),target=track(t);
    float3 c=0.f;float hit=0.f;
    for(int sample=0;sample<9;sample++){
        float v=(float(sample)+.5f)/9.f;
        float2 sub=fract(float2(4.f*v,5.f*v+.401f))-.5f;
        float shutter=saturate(t+(v-.5f)*.286f*min(.007f,u.dt));
        float3 org=flight(shutter);
        float3 dir=lookAt(org,track(shutter),film(float2(xy)+sub,u),1.217f,bank(shutter));
        float distance=heightRay(tex,org,dir);
        c+=distance<BIG ? illuminate(tex,org+dir*distance,dir,shutter,distance) : polarSky(tex,dir,u.pixelScale);
        if(sample==4)hit=distance;
    }
    c/=9.f;
    float3 d=lookAt(o,target,film(xy,u),1.217f,bank(t));
    float j=rand1(seed2(int2(xy)));
    float4 back=jet(tex,o,d,hit,.51f+t*.44f,-7.29f,31.7f,j,.813f);
    c=c*back.a+back.rgb;
    float4 middle=jet(tex,o,d,hit,t*.97f+.19f,-3.32f,5.77f,j,.487f);
    c=c*middle.a+middle.rgb;
    float4 plume=jet(tex,o,d,hit,t,0.f,16.6f,j,1.f);
    c=c*plume.a+plume.rgb;
    uint2 tile=xy*32u/uint2(u.w,u.h);
    uint strip=tile.x+32u*tile.y;
    uint count=uint(lut.read(uint2(0u,strip)).x);
    float2 screen=film(xy,u);
    for(uint i=0;i<count;i++){
        float4 a=lut.read(uint2(1u+2u*i,strip));
        float4 b=lut.read(uint2(2u+2u*i,strip));
        float2 disp=b.yz;
        float lam=clamp(dot(screen-a.xy,disp)/max(1e-12f,sum2(disp)),-.5f,.5f);
        float r2=sum2(screen-a.xy-lam*disp);
        float sz=a.z*a.z+.36f*sq(u.pixelScale);
        if(r2>13.f*sz || b.x>hit)continue;
        float k=exp(-r2/sz)*min(1.f,sq(a.z*1.64f)/sz);
        k*=1.f/(1.f+.262f*length(disp)/sqrt(sz));
        float shade=mix(.11f,1.f,ramp(length(o)+.1f,length(o)-.4f,b.x));
        c+=k*shade*a.w*float3(.761f,.903f,1.f);
    }
    hdr.write(float4(c,1.f),xy);
}
