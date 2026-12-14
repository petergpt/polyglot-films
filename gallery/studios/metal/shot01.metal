// The Shepherd | A low run across the equatorial plane.
#define GLOW .12f
#define EXPOSURE 1.08f
constant float flatScale=1.082f;
#define key normalize(float3(.97f,.326f,-.31f))
inline float3 shepherd(float t){
    float a=.29f+1.187f*t;
    return float3(cos(a)*1.724f,.08f+.053f*cos(a),sin(a)*1.724f);
}
// Keplerian lanes from an optical-depth profile. The main clearing belongs to the moon.
float3 dust(Lattice tex,float r,float theta,float time){
    if(r<1.105f || r>2.56f)return 0.f;
    float x=r*1.47f;
    float coarse=oneNoise(tex,22.5f*x)+.4f*oneNoise(tex,85.f*x);
    float fine=oneNoise(tex,227.f*x)+.69f*oneNoise(tex,642.f*x)+.42f*oneNoise(tex,1467.f*x);
    float optical=.21f*ramp(1.132f,1.272f,r)+1.14f*ramp(1.34f,1.36f,r);
    optical*=1.f-.99f*ramp(.131f,.119f,abs(r-1.724f));
    optical*=1.f-.79f*ramp(1.89f,2.16f,r);
    optical*=1.f-ramp(2.18f,2.24f,r);
    optical+=.25f*bell(r,2.312f,.013f)+.098f*bell(r,2.281f,.043f)+.17f*bell(r,2.428f,.002f);
    optical*=1.f-.68f*bell(r,1.486f,.007f)-.82f*bell(r,2.041f,.011f);
    float grain=signedN(tex, float3(r*803.f,(theta-.942f*time*powr(r/1.722f,-1.5f))*115.f,26.f));
    float tone=.3f+.28f*coarse+.1f*fine;
    return float3(optical*(.77f+.38f*coarse+.37f*fine+.093f*grain),tone,1.f+.167f*fine+.158f*grain+.372f*coarse);
}
float3 giant(Lattice tex,float3 p,float3 d,float t,float3 moon){
    float3 n=normalize(p*float3(1,flatScale*flatScale,1));
    float mu=saturate(-dot(n,d)),sun=dot(n,key);
    float y=p.y*flatScale;
    float3 a=rotY(p,-.35f*t-.026f*t*sin(y*44.f));
    float3 q=a*float3(5.f,19.f,5.f);
    float3 warp=vectorF(tex,q*1.7f,4,.69f);
    float cyclone=exp(-8.f*(sq(q.x-1.1f)+sq(.32f*q.y-1.51f)));
    q.xy=turn(q.xy-float2(1.1f,4.71f),cyclone*3.1f)+float2(1.1f,4.71f);
    float cirrus=fbm(tex,q*1.86f+warp,7,.65f);
    float jets=q.y+.109f*warp.y+.098f*cirrus;
    float dye=.54f+.22f*sin(2.76f*jets)+.13f*sin(jets*6.71f)+.33f*oneNoise(tex,jets*1.82f)+.18f*cirrus;
    float3 base=mix(float3(.27f,.119f,.045f),float3(1.21f,.97f,.58f),saturate(dye));
    base=mix(base,float3(.105f,.253f,.318f)*(.88f+.22f*cirrus),ramp(.12f,.95f,abs(y)+.22f*oneNoise(tex,jets*1.02f)+.11f*dye));
    base*=1.f+.122f*oneNoise(tex,17.1f*jets)+.035f*cirrus;
    float shadow=1.f;
    if(p.y<0.f){
        float3 band=p-key*(p.y/key.y);
        float r=length(band.xz);
        float depth=dust(tex,r,0.f,t).x;
        shadow=.059f+.941f*exp(-3.51f*max(0.f,depth));
    }
    float3 rel=moon-p;
    float dist=length(cross(rel,key));
    if(dot(rel,key)>0.f)shadow*=ramp(.084f,.124f,dist);
    float limb=powr(1.f-mu,3.f);
    float diff=powr(saturate(.113f+.887f*sun),.79f);
    float twilight=ramp(-.41f,.14f,sun);
    float3 haze=float3(.22f,.47f,.71f)*(.049f+.47f*limb)*twilight*(.35f+.65f*shadow);
    float interlight=.019f*powr(1.f-abs(y),3.f);
    float3 indirect=float3(.004f,.006f,.011f)+float3(.72f,.7f,.59f)*interlight;
    float3 c=base*(1.26f*shadow*diff*float3(1.f,.79f,.55f)+indirect)+haze;
    return c;
}
float3 observe(Lattice tex,float3 o,float3 d,float t,float px,thread bool &touchesMoon){
    float3 moon=shepherd(t);
    float3 scale=float3(1.f,flatScale,1.f);
    float2 hit=sphere(o*scale,normalize(d*scale),1.f)/length(d*scale);
    float2 mr=sphere(o-moon,d,.104f);
    float3 c;
    float rt=-o.y/d.y;
    float3 plane=o+rt*d;
    float r=length(plane.xz);
    float nearT=min(mr.x,hit.x);
    if(mr.y>0.f && mr.x<hit.x){
        touchesMoon=true;
        float3 mp=o+mr.x*d;
        float3 m=normalize(mp-moon);
        float ang=-t*.94f;
        c=lunar(tex,rotY(m,ang),rotY(-d,ang),rotY(key,ang),rotY(normalize(-moon),ang),float3(.147f,.106f,.074f));
    }else if(hit.y>0.f){
        c=giant(tex,o+hit.x*d,d,t,moon);
    }else{
        c=backdrop(tex,d,px)*.175f;
        float3 limb=scale*o+normalize(scale*d)*(-dot(o*scale,normalize(scale*d)));
        float height=length(limb)-1.f;
        float sunlight=saturate(.38f+dot(limb,key));
        c+=float3(.28f,.54f,.86f)*sunlight*(.064f*exp(-height*31.f)+.66f*exp(-height*184.f));
    }
    if(rt>0.f && rt<nearT && r<2.56f && r>1.1f){
        float3 rings=dust(tex,r,atan2(plane.x,plane.z),t);
        float tr=1.f-exp(-max(0.f,rings.x)*.82f/max(.081f,abs(d.y)));
        float sh=dot(plane,key)<0.f?ramp(.971f,1.031f,length(cross(plane*scale,normalize(key*scale)))):1.f;
        float3 v=moon-plane;
        if(dot(v,key)>0.f)sh*=ramp(.073f,.11f,length(cross(v,key)));
        float3 ice=mix(float3(.38f,.355f,.325f),float3(1.06f,.922f,.716f),saturate(rings.y));
        float3 spill=float3(.027f,.039f,.055f)+float3(.125f,.073f,.039f)*gauss((r-1.2f)*2.2f);
        float3 scatter=ice*rings.z*(spill+sh*float3(.73f,.681f,.612f));
        c=mix(c,scatter,tr);
    }
    return c;
}

inline float3 sampleShepherd(Lattice tex,float t,float2 uv,float px,thread bool &moon){
    t+=.54f*t*sq(sq(t))*(1.f-t);
    float3 cam=float3(-.48f+.84f*t,.94f-.857f*t,3.89f-1.69f*t);
    float3 target=float3(.57f-.173f*t,-.012f+.07f*t,0.f);
    float angle=.325f-.581f*t;
    float lens=1.426f-.341f*t;
    float3 d=lookAt(cam,target,uv,lens,angle);
    return observe(tex,cam,d,t,px/lens,moon);
}
SHOT{
    // Preserve the planetary and ring exposure exactly. Only a pixel crossed
    // by the moon may need denser substeps in the near part of the pass.
    float3 result=0.f;
    bool touchesMoon=false;
    float shutter=min(1.f/143.f,u.dt)*.227f;
    for(int i=0;i<12;i++){
        float sampleTime=(float(i)+.5f)/12.f;
        float t=clamp(u.phase+shutter*(sampleTime-.5f),0.f,1.f);
        float2 a=float2(fract(.25f+sampleTime*5.f),fract(.1f+float(i)*.382f))-.5f;
        result+=sampleShepherd(tex,t,film(float2(xy)+a,u),u.pixelScale,touchesMoon);
    }
    result/=12.f;
    // The moving surface travels over 14 UHD pixels in a single shutter.
    // Bring in a denser shutter smoothly as the moon approaches. Keep its
    // sample positions fixed between frames to avoid flicker or grain.
    float approach=ramp(.581f,.748f,u.phase);
    int count=8*max(3,int(ceil(float(u.h)/120.f)));
    if(touchesMoon && approach>.0f){
        float3 nearMoon=0.f;
        float weight=0.f;
        for(int i=0;i<count;i++){
            float s=(float(i)+.5f)/float(count);
            float2 a;
            a.x=(fract(float(i)*.754877666f+.371f)-.5f)*.31f;
            a.y=(float((i*5)%8)+.5f)/8.f-.5f;
            // A smoothly opening shutter avoids imprinting the two extreme
            // crater positions. Keep the exposure symmetric on frame 143.
            float t=u.phase+shutter*(s-.5f);
            float w=gauss((s-.5f)/.311f)*ramp(.0f,.116f,min(s,1.f-s));
            nearMoon+=w*sampleShepherd(tex,t,film(float2(xy)+a,u),u.pixelScale,touchesMoon);
            weight+=w;
        }
        result=mix(result,nearMoon/weight,approach);
    }
    hdr.write(float4(result,1.f),xy);
}
