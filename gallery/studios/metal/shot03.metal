// Second Image | A pass above a Schwarzschild accretion disk.
// Units are Schwarzschild radii. Each column contains a single null ray in
// its orbital plane, sampled by swept angle. Accumulate finite differences
// at fourth order and store escape angles for the background star field.
#define EXPOSURE 1.06f
#define GLOW .168f
#define COLOR 1.07f
constant float span=11.18f;
inline float orbit(float t){return 15.7f-6.61f*t+.12f*sin(TAU*t);}
inline float critical(float inv){return asin(2.59807621f*inv*sqrt(1.f-inv));}
inline float2 slope(float2 s){return float2(s.y,s.x*(1.5f*s.x-1.f));}
TABLE_FRAME{
    if(xy.y>0)return;
    float inv=1.f/orbit(u.phase),theta=critical(inv);
    float q=(float(xy.x)+.5f)/2048.f-.36f;
    float a=max(theta+q*abs(q)*2.46f,.00003f);
    float2 s=float2(inv,inv*sqrt(1.f-inv)/tan(a));
    float phi=0.f,stop=span;
    float step=span/1023.f,escape=0.f;
    for(uint j=0;j<1024;j++){
        m.write(float4(s,stop,escape),uint2(xy.x,j));
        if(escape!=0.f)continue;
        float2 d1=slope(s),d2=slope(s+.5f*step*d1);
        float2 d3=slope(s+.5f*step*d2),d4=slope(s+step*d3);
        float2 old=s;
        s+=step*(d1+2.f*d2+2.f*d3+d4)*(1.f/6.f);
        if(s.x<=0.f || s.x>=1.f){
            escape=s.x<=0.f?1.f:-1.f;
            stop=phi+step*abs((old.x-saturate(s.x))/(old.x-s.x));s.x=saturate(s.x);
        }
        phi+=step;
    }
}
inline float3 spectrum(float k){
    float3 red=float3(1.61f,.201f,.044f);
    float3 amber=float3(1.38f,.67f,.283f);
    float3 white=float3(1.195f,1.094f,.881f);
    float3 ice=float3(.328f,.596f,1.47f);
    float3 v=mix(red,amber,ramp(.36f,.883f,k));
    v=mix(v,white,ramp(.82f,1.33f,k));
    return mix(v,ice,ramp(1.28f,2.4f,k));
}
inline float4 disk(Lattice tex,float3 p,float radius,float angMom,float invR,float t,float step,float band){
    float rInv=1.f/radius;
    float omega=sqrt(.5f*rInv*rInv*rInv);
    float hue=sqrt(max(.001f,1.f-1.5f*rInv)/(1.f-invR))/(1.f-omega*angMom);
    float speedT=18.f*t;
    float logR=log(radius);
    float haze=exp(-.12f*max(0.f,radius-4.f));
    float angle=atan2(p.z,p.x)+speedT*omega-.52f*logR;
    float2 around=float2(cos(angle),sin(angle));
    float3 q=float3(around*2.91f,logR*19.73f-.56f*t);
    float3 distort=vectorF(tex,q*float3(1.f,1.f,.41f),4,.52f);
    float3 f=q+.29f*distort;
    float ribbons=smoothF(tex,f,5,.674f);
    float thin=fbm(tex,float3(f.xy*3.43f,f.z*4.82f+band*1.13f),4,.715f);
    float inner=ramp(2.89f,3.47f,radius);
    float field=exp(clamp(1.11f*ribbons+.719f*thin,-4.f,2.62f));
    float iso=oneNoise(tex,143.f*logR+distort.y);
    float cloud=.165f+.72f*field;
    float line=.098f+.78f*sq(.61f+.4f*iso);
    // A dense knot at the inner rim leaves a trailing spiral wake.
    float orbitA=atan2(p.z,p.x)+t*3.15f-3.26f;
    float plungeR=5.24f-1.98f*t;
    float offset=(radius-plungeR-.33f*sin(orbitA));
    float jet=exp((-1.f+cos(orbitA))*24.f)*bell(offset,0.f,.392f);
    float outer=ramp(14.1f,8.f,radius);
    float density=(.82f*cloud*line+.033f+jet*.49f)*outer*inner;
    float depth=density*step;
    float hot=hue*(1.13f+.18f*thin+.21f*iso+.38f*jet)*powr(4.23f*rInv,.67f);
    float energy=powr(hue,2.87f)*haze*powr(4.42f*rInv,2.27f);
    float3 color=spectrum(hot)*energy*(1.f+3.84f*jet);
    return float4(color*(1.f-exp(-depth))*(.71f+.52f*cloud),exp(-depth*.761f));
}
float3 trace(Table lut,Lattice tex,float2 uv,float t,float px,float zslice){
    float R=orbit(t),invR=1.f/R;
    float elevation=.273f-.213f*sin(3.121f*t);
    float tilt=-.246f+.583f*t;
    float3 radial=float3(0.f,sin(elevation),cos(elevation));
    float3 side=float3(1,0,0),up=cross(radial,side);
    float lens=1.15f+.052f*t;
    float2 f=turn(uv+float2(.12f-.202f*t,.018f+.019f*t),tilt);
    float3 tangent=normalize(f.x*side+f.y*up+float3(1e-7f,0,0));
    float a=atan2(length(f),lens);
    float b=R*sin(a)/sqrt(1.f-invR);
    float h=a-critical(invR);
    float lookup=.36f+sign(h)*sqrt(abs(h)/2.46f);
    float4 exit=lut.sample(linearClamp,float2(lookup,1.f));
    float3 color=0.f;
    float trans=1.f;
    float phi0=atan2(radial.y,-tangent.y);
    float tiltAxis=length(float2(radial.y,tangent.y));
    float angMom=b*cross(radial,tangent).y;
    // Each disk transit has finite angular thickness. A second and third
    // transit can be seen before a ray escapes or reaches the horizon.
    for(int j=0;j<3 && trans>.003f;j++){
        float phi=phi0+PI*float(j);
        float ell=.00714f/tiltAxis;
        if(phi-ell>exit.z)break;
        for(int k=0;k<9;k++){
            float band=(float(k)-4.f+zslice)*.236f;
            float theta=phi+ell*band;
            float4 s=lut.sample(linearClamp,float2(lookup,(theta*(1023.f/span)+.5f)/1024.f));
            if(s.x>.069f && s.x<.348f){
                float3 pos=radial*cos(theta)+tangent*sin(theta);
                float spanLen=.276f*exp(-sq(band*2.1f))*(.34f+1.43f/(tiltAxis+.13f));
                float4 gas=disk(tex,pos,1.f/s.x,angMom,invR,t,spanLen,band);
                color+=trans*gas.rgb;
                trans*=gas.w;
            }
        }
    }
    if(exit.w>0.f && trans>.003f){
        float3 infinity=radial*cos(exit.z)+tangent*sin(exit.z);
        infinity=rotY(infinity,.413f);
        float3 sky=float3(.00093f,.0013f,.0031f)+.44f*galaxy(tex,infinity)*float3(.53f,.86f,1.26f);
        sky+=stars(infinity,px*(1.f+.025f/max(.001f,abs(h))))*.244f;
        color+=trans*sky;
    }
    color+=spectrum(1.12f+.16f*angMom)*trans*(.16f*fall(b-2.5980762f,58.f)+.43f*fall(b-2.5980762f,175.f));
    return color;
}
SHOT{
    float3 c=0.f;
    float dithered=dither(xy)-.5f;
    for(int i=0;i<6;i++){
        float v=(float(i)+.5f)/6.f;
        float2 jitter=float2(v,fract(float(i)*.6181f+.13f))-.5f;
        c+=trace(lut,tex,film(float2(xy)+jitter,u),u.phase,u.pixelScale,fract(v*5.f+dithered*.14f)-.5f);
    }
    hdr.write(float4(min(c/6.f,500.f),1.f),xy);
}
