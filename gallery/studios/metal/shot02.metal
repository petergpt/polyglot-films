// Crown Fire | Prominence seen through a long solar telescope.
#define GLOW .155f
#define EDGE .26f
#define SHOULDER .934f
constant float solarR=2.34f;
inline float3 incand(float e){
    float f=max(e,.00004f);
    return f*float3(1.57f,.204f*powr(f,.65f),.025f*powr(f,1.22f));
}
inline float granule(float2 p,float t){
    int2 i=int2(floor(p));float2 f=fract(p);
    float d=10.f,e=20.f;float bright=.6f;
    for(int x=-1;x<=1;++x)for(int y=-1;y<=1;++y){
        int2 k=int2(x,y);float3 rv=rand3(seed2(i+k));
        float2 cen=.14f+.67f*rv.xy+.134f*sin(3.f*rv.xy+rv.z*TAU+t*6.f);
        float r2=sum2(f-float2(k)-cen);
        if(r2<d){e=d;d=r2;bright=rv.z;} else e=min(e,r2);
    }
    return (.71f+bright*.48f)*ramp(.005f,.264f,e-d);
}
float3 photosphere(Lattice tex,float3 p,float t){
    float3 n=normalize(p);
    float3 q=rotY(n,-.162f*t);
    float2 s=float2(atan2(q.x,q.y),asin(q.z));
    float r=length(s-float2(-.18f,.26f));
    float r2=length((s-float2(.086f,.349f))*float2(.79f,1.34f));
    float3 drift=vectorF(tex,53.f*q,4)*.004f;
    drift+=.00153f*vectorF(tex,q*327.f,3);
    float2 active=s-float2(-.18f,.26f);
    float angle=atan2(active.y,active.x);
    float lines=signedN(tex,float3(angle*21.f,length(active)*51.f,t*.71f));
    float radial=.27f*lines*gauss((r-.022f)*55.f);
    float rays=abs(signedN(tex,float3(angle*5.f,length(active)*44.f,t*1.24f)));

    float spots=(ramp(.032f,.008f,r+drift.x)+ramp(.023f,.003f,r2+drift.y));
    float cloud=fbm(tex,q*33.f+float3(0,0,t*.68f),6,.67f);
    float cell=granule((s+.44f*drift.xy)*265.f,t);
    float fine=fbm(tex,q*421.f+float3(0,0,t*2.f),3,.82f);
    float limb=saturate(.28f+1.1f*n.z);
    float v=(.41f+.37f*cell+.216f*cloud+.14f*fine+radial)*(1.f-.83f*spots)+.52f*powr(ramp(.25f,.93f,cloud+fine*.18f),2.f)+.36f*rays*bell(r,.034f,.008f);
    return incand(max(.018f,v)*limb+.46f*exp(-42.f*n.z));
}
// x = radiant fluence. y = core of the magnetic tube.
inline float2 strand(Lattice tex,float3 p,float width,float height,float phase,float time,float surge,float seed){
    float2 local=p.xy/float2(width,height);
    float rho=length(local);
    float a=(rho-1.f)*width;
    if(abs(a)>.192f || p.y<-.01f)return 0.f;
    float phi=atan2(local.y,-local.x)/PI;
    float b=p.z-.063f*sin(phi*5.6f+phase);
    float2 c=float2(a,b);
    float thickness=.025f+.041f*sin(PI*phi)+.009f*sin(seed+3.f*phase+8.f*phi);
    if(sum2(c)>sq(3.05f*thickness))return 0.f;
    float v=phi-.41f*time;
    float3 warp=float3(c*24.f+seed,v*6.f);
    float2 drift=softN(tex,warp).xy-.5f;
    drift+=.42f*(softN(tex,warp*2.39f).xy-.5f);
    float2 rel=turn(c+.031f*drift,.47f*sin(9.f*phi-time*2.f)+phi*4.5f+phase);
    float r2=dot(rel,rel)/sq(thickness);
    float pulse=1.8f*bell(phi,surge,.084f)*ramp(.1f,.38f,time);
    float3 base=float3(rel*76.f+seed,v*6.f);
    float3 sh=medium(tex,base).rgb-.5f;
    float3 fiber=float3(rel*372.f+seed+sh.xy*1.4f,phi*9.f-time*(4.22f+sh.z));
    float tube=medium(tex,fiber).x;
    tube*=.74f+.38f*signedN(tex,fiber*1.713f);
    float heat=.87f+signedN(tex,base*float3(2.1f,1.7f,.48f));
    heat+=.48f*medium(tex,float3(15.f*a,41.f*b,8.f*phi-phase)).r;
    float threadDensity=.138f+4.86f*powr(tube,5.f);
    float center=exp(-r2)*(heat*heat)*threadDensity;
    float hot=exp(-r2*2.2f)*(1.07f+.9f*sh.z)*sq(heat);
    float sheath=exp(-r2*.41f)*(.117f+.016f*heat);
    return float2((center+sheath)*(.78f+pulse),hot*pulse);
}
float3 exposeCorona(Lattice tex,float2 screen,float t,float jitter){
    float2 p=turn(screen*(1.09f+.10f*t),.157f-.262f*t)+float2(.02f*t,solarR+.138f+.126f*t);
    float tangent=length(p)-solarR;
    float zmax=sqrt(max(0.f,solarR*solarR-dot(p,p)));
    float3 sun=tangent<0.f ? photosphere(tex,float3(p,zmax),t) : float3(.0007f,.00003f,.00007f);
    float lift=ramp(.038f,.84f,t);
    float flare=bell(t,.646f,.092f);
    float arcH=.226f+.339f*lift+.1f*ramp(.65f,1.f,t);
    float progress=1.51f*ramp(.042f,.778f,t)-.12f;
    float3 sp=float3(atan2(p.x,p.y)*84.f,tangent*5.f-t*.63f,10.f);
    sp.x+=1.14f*fbm(tex,float3(p*11.f,t),3);
    sp.z+=.72f*signedN(tex,float3(p*38.f,t*1.32f));
    float w=fbm(tex,sp+float3(0.f,0.f,t*.33f),5,.66f);
    float corona=exp(-max(0.f,tangent)*(7.5f+w*2.12f));
    if(tangent>0.f)sun+=float3(.52f,.025f,.0022f)*corona*(.56f+.24f*w);
    float prom=0.f,glint=0.f;
    const int count=128;
    float a=.516f/count;
    float z=.376f-a*jitter;
    
    float spicules=0.f;
    for(int i=0;i<count && z>(tangent<0.f?zmax-.001f:-.14f);i++,z-=a){
        float h=length(float3(p,z))-solarR;

        float x=p.x+.034f-.209f*h;
        float bend=.041f*sin(h*10.f+3.f*t)+.016f*sin(h*21.f+5.f*t);
        bend+=.014f*signedN(tex,float3(z*9.f,h*15.f,t*2.46f));
        float3 knot=float3(x+bend*lift,h,z-.116f);
        float2 large=strand(tex,knot,.362f,arcH,1.19f*t,t,progress,42.f);
        float2 back=strand(tex,float3(x-.093f+.383f*h,h,z-.034f),.381f,.267f+.11f*sin(3.f*t+.13f),3.1f-t*1.7f,t,progress-.14f,63.f);
        float2 small=strand(tex,float3(p.x-.407f+.2f*h,h,z-.221f),.143f,.12f+.097f*lift,4.1f+t*1.26f,t,progress-.26f,84.f);
        float fade=1.f-.864f*ramp(.685f,1.f,t)*ramp(.31f,.61f,h);
        float2 farArc=strand(tex,float3(p.x+.434f-.18f*h,h,z-.201f),.172f,.174f+.051f*sin(t*7.f),1.81f+t*2.56f,t,progress+.23f,22.f);
        float2 total=large*fade+back*.543f+small*.844f+farArc*.26f;
        float k=bell(x,-.351f,.072f)*bell(t,.205f,.095f)+bell(x,.319f,.067f)*flare;
        prom+=a*(total.x+1.5f*gauss(h/.057f)*k);
        glint+=a*total.y;
        if(h<.066f){
            float3 q=float3(p.x+z*.066f+h*.27f,z,h*.134f-t*.0043f);
            float3 rv=medium(tex,q*313.f).rgb;
            float plumes=powr(rv.x,5.f)*(.15f+1.17f*rv.y);
            spicules+=a*plumes*exp(-h*93.f);
        }
    }
    float axis=atan2(p.x,p.y);
    float foot=bell(axis,-.158f,.025f)*(1.f+4.f*bell(t,.205f,.076f))+bell(axis,.141f,.024f)*(1.f+13.f*flare);
    float shockR=(t-.593f)*1.63f;
    float shock=bell(length(float2(p.x-.323f,tangent)),shockR,.009f)*flare;
    // A twisted sheet of cooler gas is suspended against the hotter loop.
    float h=tangent+.004f;
    float x=p.x+.034f-.209f*h;
    float bend=.041f*sin(h*10.f+3.f*t)+.016f*sin(h*21.f+5.f*t);
    float2 arch=float2((x+bend*lift)/.362f,h/arcH);
    float phi=atan2(max(arch.y,.001f),-arch.x)/PI;
    float d=(length(arch)-1.f)*.362f;
    float3 q=float3(d*36.f,phi*11.f,t*1.37f);
    float ripple=.017f*fbm(tex,q*float3(.62f,1.f,1.f),4,.61f);
    float lane=d+ripple+.041f*sin(phi*19.f-6.7f*t)*sin(phi*PI);
    float tear=smoothF(tex,float3(lane*87.f,phi*13.f-t*4.27f,t*1.57f),4,.55f);
    float3 f=float3(lane*319.f,phi*14.f-2.89f*t,.53f*tear+t*2.f);
    float detail=fbm(tex,f,3,.81f);
    float cool=ramp(.11f,1.27f,tear+.39f*detail)*bell(lane,0.f,.148f);
    float oblique=fbm(tex,float3((p.x-.5f*h+.073f*sin(h*7.f-3.f*t))*42.f,h*9.f-8.f*t,1.f),6,.61f);
    float trails=powr(ramp(-.61f,1.13f,oblique),3.f);
    float flutter=bell(d,0.f,.101f)*(.64f+1.31f*trails);
    float wisps=powr(ramp(.27f,1.71f,detail+.4f*tear),2.f)*flutter;
    float emiss=prom*16.8f+glint*4.6f;
    if(tangent>-.014f){
        float root=ramp(-.014f,.012f,tangent);
        float broken=.177f+1.33f*bell(phi,.258f,.131f)+1.26f*bell(phi,.749f,.112f);
        emiss*=1.f-.61f*root*cool;
        emiss+=.74f*root*wisps*(1.f-.75f*ramp(.74f,1.f,t));
        emiss+=root*trails*broken*bell(d,.081f,.113f)*.317f;
        float jet=.323f+.71f*h-.741f*h*h;
        float jetNoise=fbm(tex,float3((p.x-jet)*124.f,h*11.f-t*7.f,31.f),5,.68f);
        float jetRise=saturate(.03f+1.71f*(t-.51f)); 
        float ejecta=gauss((p.x-jet)/(.031f+.32f*abs(h)))*bell(h,.029f+.55f*jetRise,.071f+jetRise*.34f);
        emiss+=ejecta*(.25f+1.51f*trails)*(.45f+max(.0f,jetNoise))*ramp(.50f,.653f,t)*(1.f-ramp(.763f,1.126f,t));
    }
    sun+=incand(.323f*foot*exp(-abs(tangent)*24.f)+spicules*67.f+emiss);
    sun+=float3(1.11f,.213f,.015f)*(.33f*fall(tangent,71.f)+.16f*shock);
    if(tangent<0.f && zmax>.376f)sun+=float3(.301f,.018f,.005f)*ramp(.491f,.376f,zmax)*w*.07f;
    return max(sun,0.f);
}
SHOT{
    float3 sum=0.f;
    for(int i=0;i<5;i++){
        float a=(float(i)+.5f)*.2f;
        float t=saturate(u.phase+(a-.5f)*min(.007f,u.dt)*.346f);
        float2 sub=fract(float2(a*2.f,a*3.f+.45f))-.5f;
        sum+=exposeCorona(tex,film(float2(xy)+sub,u),t,fract(a+dither(xy)));
    }
    hdr.write(float4(sum*.2f,1.f),xy);
}
