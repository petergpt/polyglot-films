// Aftershock | The near side of an old torus sees the expanding shock first.
#define EDGE .327f
#define GLOW .133f
#define EXPOSURE 1.03f
#define COLOR 1.146f
#define SHOULDER .828f
inline float3 polar13(float2 st){
    float theta=(st.x-.5f)*TAU;
    float phi=(st.y-.5f)*PI;
    return float3(sin(theta)*cos(phi),sin(phi),cos(theta)*cos(phi));
}
inline float4 skin13(Table lut,float3 dir){
    return lut.sample(longLat,float2(atan2(dir.x,dir.z)/TAU,asin(clamp(dir.y,-1.f,1.f))/PI)+.5f);
}
// A shell of stellar material is advected along spherical lines of flight.
// Store corrugation and two emission channels on that shell.
TABLE_INIT{
    float3 n=polar13((float2(xy)+.5f)/float2(2048,1024));
    float3 base=n*2.713f+13.231f;
    float3 warp=vectorF(tex,base,5,.634f);
    float3 field=base*2.971f+1.31f*warp;
    float curl=smoothF(tex,field,6,.671f);
    float knotted=fbm(tex,field*5.316f+1.71f*warp,5,.691f);
    float filament=abs(fbm(tex,field*1.93f+1.14f*warp,6,.593f));
    float fire=.073f*warp.g+.046f*curl+.023f*knotted;
    float radius=.939f+.446f*n.y*n.y+.671f*fire;
    float3 jets=vectorF(tex,n*1.713f,3,.549f);
    radius+=.125f*jets.r+.091f*jets.z;
    radius+=.287f*powr(saturate(dot(n,normalize(float3(-1.f,.917f,.231f)))),12.f);
    float second=powr(saturate(dot(n,normalize(float3(.741f,-.811f,.36f)))),9.f);
    radius+=.317f*second;
    float strength=.164f+.717f*ramp(-.61f,.581f,curl)+1.217f*exp(-5.37f*filament);
    strength*=.246f+1.351f*ramp(-.61f,.461f,jets.b+.747f*jets.g);
    m.write(float4(radius,strength+.518f*second,knotted,warp.r),xy);
}
inline float3 pose13(float3 p,float t){
    p=rotZ(p,-.586f+.123f*t);
    p=rotX(p,-.479f-.103f*t);
    p=rotY(p,.173f*t);
    return p;
}
inline float front13(float t){
    return 1.68f*powr(max(.0f,t-.163f),.672f);
}
inline float3 pulse13(float2 p,float t){
    float flash=bell(t,.198f,.063f);
    float radius=mix(.0131f,.0053f,ramp(.171f,.612f,t))+.016f*flash;
    float gain=1.19f+6.93f*flash;
    float3 tint=mix(float3(1.141f,.414f,.079f),float3(.397f,.651f,1.294f),ramp(.09f,.214f,t));
    float2 q=p/radius;
    float dist=length(q);
    float angle=atan2(q.y,q.x);
    float core=.371f*exp(-dist*.811f)+2.931f/(1.f+dist*dist)+13.f*ramp(.76f,.433f,dist);
    float limb=.17f*exp(-dist*.263f);
    float spokes=0.f;
    for(int k=0;k<4;k++){
        float2 w=turn(q,PI*.25f*float(k)-.18f);
        spokes+=.718f*exp(-abs(w.y)*7.13f-abs(w.x)*.173f);
    }
    float rays=powr(.5f+.5f*sin(29.f*angle+1.31f*sin(angle*11.f)),5.61f);
    rays*=exp(-dist*(.24f+.059f*sin(angle*17.f)));
    float3 light=tint*gain*(core+limb+spokes+.076f*rays);
    light+=flash*starGlow(p,.029f,float3(.541f,.771f,1.161f));
    return light;
}
inline float3 relic13(Lattice tex,float3 p,float r,float shock,float t){
    float theta=atan2(p.x,p.z);
    float ring=1.201f+.081f*cos(2.f*theta+.82f)+.039f*sin(5.f*theta-.171f);
    float bend=.081f*sin(3.f*theta+.471f)+.041f*sin(7.f*theta+.131f);
    float xz=length(p.xz);
    float hit=shock-ring;
    float pushed=(.246f+.063f*cos(theta*21.f))*max(.0f,hit);
    float2 delta=float2(xz-ring-pushed,p.y-bend);
    float d=length(delta);
    if(d>.381f)return 0;
    float3 axis=normalize(float3(p.x,.01f,p.z));
    float3 roll=vectorF(tex,p*12.417f-1.73f*pushed,4,.691f);
    float3 surface=float3(axis.x,axis.z,p.y*.417f)*17.97f+.81f*roll;
    float granules=fbm(tex,surface,5,.681f);
    float sparks=smoothF(tex,axis*11.153f,3,.613f);
    float glow=smoothF(tex,axis*21.173f,3,.521f);
    float hotspot=sq(ramp(.121f,.714f,glow+.691f*sparks));
    float2 w=delta+.027f*roll.xz;
    float knots=exp(-sum2(w)/sq(.017f))*(.163f+6.74f*hotspot);
    float gas=exp(-sum2(w)/sq(.092f))*(.39f+.871f*ramp(-.34f,.681f,granules));
    float rim=bell(length(w),.079f,.023f)*ramp(-.18f,.716f,roll.b+.716f*granules);
    float lace=bell(length(w),.173f,.026f)*ramp(.11f,.719f,roll.g+granules);
    float light=.219f+.517f*bell(t,.369f,.131f);
    float diffuse=.036f*bell(length(w),.223f,.071f)*(.61f+.56f*ramp(-.41f,.731f,granules));
    float3 dim=float3(.719f,.019f,.311f)*(.17f*lace+diffuse+.09f*rim)*ramp(.611f,.136f,t);
    float strike=bell(hit,.027f,.123f);
    float hot=ramp(-.13f,.083f,hit);
    float3 cold=float3(.49f,.028f,.106f);
    float3 heat=float3(.859f,.247f,.061f);
    float3 blaze=float3(2.13f,1.151f,.271f);
    float3 color=cold*light+hot*heat*(.417f+1.17f*hotspot)+.574f*strike*blaze*(.47f+1.47f*hotspot);
    return dim+color*(knots*19.14f+gas*1.637f+rim*1.431f+.947f*lace)*(.917f+.214f*roll.x+.164f*granules);
}
inline float3 shock13(Lattice tex,Table lut,float3 p,float r,float shock,float t){
    if(shock<.013f||r>shock*1.941f||r<.019f)return 0.f;
    float3 n=p/r;
    float4 skin=skin13(lut,n);
    float x=r/(shock*skin.x);
    if(x>1.341f||x<.251f)return 0.f;
    float3 q=n*2.311f + p/shock*4.941f;
    float3 flow=vectorF(tex,p/shock*2.127f,4,.591f);
    q+=.733f*flow;
    float3 billow=vectorF(tex,q+7.134f,4,.683f);
    float curls=fbm(tex,q*3.73f+1.971f*billow,4,.684f);
    float sheets=fbm(tex,q*1.536f+1.161f*billow+1.86f*float3(x,.0f,t*.131f),4,.671f);
    float v=x+.046f*billow.y+.012f*curls+.069f*flow.g;
    float edge=bell(v,1.017f,.0271f);
    float middle=bell(v,.856f,.087f);
    float wave=bell(v,.643f,.091f);
    float rib=exp(-6.71f*abs(sheets-.371f*skin.z+.161f*billow.r));
    float fingers=ramp(.019f,.71f,skin.z+.811f*billow.g);
    float3 leading=mix(float3(.11f,.437f,1.087f),float3(.027f,1.013f,.851f),ramp(-.461f,.611f,skin.w));
    float3 inner=mix(float3(.948f,.036f,.121f),float3(.93f,.371f,.123f),ramp(.0f,.871f,curls));
    float3 back=float3(.337f,.09f,.839f);
    float3 gas=leading*edge*(.513f+4.86f*rib)+inner*middle*(.114f+3.41f*rib+.413f*fingers)+back*wave*(.078f+.877f*fingers);
    float bow=bell(x+.041f*flow.x+.026f*billow.z,1.137f,.0121f);
    float nimbus=bell(x+.031f*flow.r,1.231f,.0291f);
    float rake=powr(ramp(-.04f,.84f,sheets+.51f*flow.x),3.17f);
    gas+=leading*bow*(.161f+4.86f*rake+.991f*rib);
    gas+=float3(.273f,.271f,1.131f)*nimbus*(.069f+.541f*rake);
    float contact=bell(v,.872f,.019f)*bell(sheets,-.036f,.184f);
    gas+=float3(1.137f,.341f,.19f)*contact*(.389f+6.411f*fingers);
    float hollow=ramp(-.031f,.727f,billow.z+.61f*skin.w+.346f*skin.z);
    gas*=.163f+1.511f*hollow;
    float jet=ramp(.246f,.879f,skin.w+.631f*flow.r);
    gas+=float3(.09f,.376f,.91f)*bell(v,.517f,.183f)*jet*(.086f+1.37f*rib);
    gas+=float3(1.f,.317f,.064f)*bell(v,.731f,.147f)*rib*jet*.911f;
    gas+=float3(.217f,.053f,.417f)*bell(v,1.05f,.147f)*(.071f+.079f*billow.x);
    return gas*skin.y*max(.0f,1.f+.271f*curls+.331f*billow.x)*.391f/max(.163f,shock);
}
inline float3 echo13(Lattice tex,Table lut,float3 eye,float3 dir,float t,float jitter,float3 back){
    float2 range=sphere(eye,dir,min(3.34f,max(1.841f,front13(t+.311f)*2.116f)));
    if(range.y<0)return back;
    const int steps=493;
    float inc=(range.y-range.x)/float(steps);
    float3 color=0.f;
    float trans=1.f;
    for(int k=0;k<steps;k++){
        float3 world=eye+dir*(range.x+(float(k)+.77f*jitter+.23f*fract(jitter+.38196601f*float(k)))*inc);
        float3 p=pose13(world,t);
        float r=length(p);
        float time=t+.094f*world.z+.00141f*(fract(.171f*float(k)+jitter)-.5f);
        float shock=front13(time);
        float3 source=0.f;
        if(r>.713f&&r<1.818f&&abs(p.y)<.551f)source+=relic13(tex,p,r,shock,time);
        source+=shock13(tex,lut,p,r,shock,time);
        float absorption=.061f*lum(source);
        color+=source*inc*trans;
        trans*=exp(-inc*absorption);
    }
    return color+back*trans;
}
SHOT{
    float t=u.phase;
    float2 uv=film(xy,u);
    float2 offset=float2(-.067f+.157f*t,.041f-.062f*t);
    float3 o=float3(0,0,3.461f+2.014f*t);
    float3 d=normalize(float3(uv-offset,-1.417f));
    float3 sky=backdrop(tex,d,u.pixelScale)*.771f;
    sky+=float3(.0032f,.0021f,.009f)*exp(.861f*fbm(tex,d*6.71f,5,.791f));
    float3 col=echo13(tex,lut,o,d,t,rand1(seed2(int2(xy))),sky+pulse13(uv-offset,t));
    hdr.write(float4(col,1.f),xy);
}
