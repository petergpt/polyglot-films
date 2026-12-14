#define GLOW .118f
#define EXPOSURE .937f
#define EDGE .241f
#define GRAIN .737f
inline float3 specStar(float2 c,float energy){
    float r=length(c);
    float2 q=abs(turn(c,.227f));
    float2 v=abs(turn(c,.994f));
    float streak=exp(-r*17.f)*(exp(-min(q.x,q.y)*780.f)+.55f*exp(-min(v.x,v.y)*1141.f));
    return energy*(float3(1.f,.743f,.397f)*(2.31f*streak+.843f*exp(-34.f*r))
                  +float3(1.f,.877f,.583f)*17.f*exp(-109.f*r));
}
// Fine sweeping abrasions on the replaceable outer sun shield. Coordinates
// are fixed to the helmet, while the light being scattered moves over it.
inline float coating(Lattice tex,float3 v,float px){
    float2 q=v.xy;
    float3 warp=vectorF(tex,v*5.1f,3);
    float distance=length(q+float2(.31f,-.684f));
    float2 a=turn(q,.619f);
    float2 b=turn(q,-1.074f);
    float width=.00062f+.28f*px;
    float density=.0011f/width;
    float scratch=bell(distance+.001f*warp.x,.896f,width)*bell(q.x,-.511f,.093f);
    scratch+=.647f*bell(distance+.00071f*warp.x,.899f,width)*bell(q.x,-.481f,.114f);
    scratch+=.611f*bell(a.y+.019f*sq(a.x),-.171f,width)*bell(a.x,.491f,.069f);
    scratch+=.391f*bell(b.y-.059f*sq(b.x),.434f,width)*bell(b.x,.093f,.123f);
    float grind=noise(tex,float3(41.f*a.x,617.f*a.y,v.z*14.f));
    grind=max(0.f,grind-.73f)*ramp(.009f,.001f,px);
    float dust=max(0.f,(noise(tex,v*269.f)-.811f)*4.71f);
    return scratch*.171f*density+grind*.33f+dust*.411f;
}
inline float3 gild(Lattice tex,Table height,Flight m,float3 p,float3 d,float px){
    float3 n=normalize(p-m.head);
    float3 v=transpose(m.turnHead)*n;
    float a=aperture(v);
    float mu=saturate(-dot(d,n));
    float3 r=reflect(d,n);
    // Two slightly different meridional curvatures of the safety cover.
    r=normalize(r+float3(.061f*r.y*r.x,.117f*sq(r.x)-.027f*sq(r.z),0.f));
    float3 terrain=regolith(tex,height,p,r,px,true);
    float3 reflection;
    float edge=ramp(.887f,.959f,a);
    float sunlight=saturate(dot(r,key));
    float warm=.019f+.103f*powr(sunlight,3.f);
    float3 gold=float3(.976f,.434f,.071f);
    float skydome=.003f+.129f*exp(-sq((r.y-.036f)*3.77f));
    if(terrain.x<0.f){
        reflection=gold*skydome*(.364f+.873f*sunlight);
        reflection+=float3(.063f,.023f,.013f)*shin(sunlight,5.f);
    }else{
        reflection=terrain*gold*3.61f;
        float falloff=1.f-ramp(-.161f,-.931f,r.y)*.649f;
        reflection*=falloff;
    }
    float lobe=.346f+.479f*saturate(-.37f*r.x+r.y);
    reflection+=gold*(warm*lobe+.0083f+.042f*(1.f-mu));
    reflection+=gold*.283f*bell(r.y,.041f,.048f)*ramp(.4f,-.42f,r.x);
    float3 lander=tender(tex,p*.189f+float3(0,1.641f,0),normalize(r+float3(0,.011f,0)),false);
    if(lander.x>=-.31f)reflection=gold*(.0117f+1.173f*max(0.f,lander));
    float2 sheet;
    float letter=paperHit(m,p,r,sheet);
    float sh=paperHit(m,p,key,sheet);
    if(sh<BIG)reflection*=.623f+.24f*ramp(0.f,.078f,sh);
    if(letter<BIG){
        paperHit(m,p,r,sheet);
        reflection=mix(reflection,gold*paper(tex,m,sheet,r,2.f*px)*.921f,.849f*ramp(41.f,54.f,m.f));
    }
    float grime=fbm(tex,v*39.f,4,.711f);
    float chips=signedN(tex,v*527.f);
    reflection*=.993f+.029f*grime+.012f*chips;
    reflection*=1.f-.736f*edge;
    float scuff=coating(tex,v,px);
    float halo=.163f+.563f*shin(sunlight,4.f);
    reflection+=float3(1.f,.681f,.317f)*scuff*halo;
    reflection+=float3(.034f,.061f,.161f)*bell(a,.881f,.071f)*ramp(-.61f,.71f,v.x);
    reflection+=float3(.063f,.416f,.564f)*bell(a,.937f,.004f)*ramp(.367f,.871f,v.x);
    reflection+=float3(.071f,.11f,.195f)*pow4(1.f-mu)*2.f;
    reflection+=float3(.051f,.034f,.017f)*bell(a,.916f,.0077f);
    float glint=ramp(32.f,45.f,m.f);
    reflection+=(gold*1.21f*shin(sunlight,71.f)+float3(1.f,.877f,.697f)*7.f*shin(sunlight,1831.f))*glint;
    return reflection;
}
// An independent, dense shutter for the much faster letter. The sheet can
// cross an entire row of pixels while the helmet barely moves.
inline float3 mailPass(Lattice tex,Flight m,float3 d,float3 scene,float depth,float aa,float shutter,int samples){
    if(m.f<49.f)return scene;
    float distance=m.eye.z-m.mail.z;
    float2 centre=lens*(m.mail.xy-m.eye.xy)/max(.003f,distance);
    float reach=.812f*lens/max(.003f,distance-.68f);
    if(distance<0.f||length(lens*d.xy/(-d.z)-centre)>reach)return scene;
    float3 color=0.f;
    float hits=0.f;
    for(int i=0;i<samples;i++){
        float sub=(float(i)+.5f)/float(samples)-.5f;
        Flight x=animate(m.f+sub*shutter);
        float2 uv;
        float t=paperHit(x,x.eye,d,uv);
        if(t<depth){
            color+=paper(tex,x,uv,d,aa*t*.617f);
            hits+=1.f;
        }
    }
    return (color+scene*(float(samples)-hits))/float(samples);
}
inline float4 ray(Lattice tex,Table height,constant Time& u,float2 uv,float f,float duration,float2 aperture,int substeps){
    Flight m=animate(f);
    float3 eye=m.eye,d=normalize(float3(uv,-lens));
    float aa=u.pixelScale/lens;
    float2 hit=trace(m,eye,d,aa);
    float alpha=1.f;
    float3 color;
    if(hit.x>=BIG){
        float3 farD=normalize(d+float3(aperture*.00081f,0.f));
        color=moon(tex,height,eye,farD,aa);
    }
    else{
        float3 p=eye+hit.x*d;
        if(hit.y==1.f){
            color=gild(tex,height,m,p,d,aa*hit.x);
            if(u.frame<47u){
                float2 center=(u.path.xy-.5f)*float2(float(u.w)/float(u.h),-1.f);
                float2 q=turn(uv-center,u.path.w*(PI/180.f));
                float r=.484f*u.path.z+.781f*ramp(7.f,0.f,float(u.frame));
                float radius=length(q*float2(.683f,1.f))/r;
                float visible=ramp(.997f,.562f,radius)*ramp(46.71f,37.5f,f);
                float coverage=(1.f-.266f*radius*radius-.218f*ramp(4.f,39.f,f))*visible;
                alpha=1.f-saturate(coverage*ramp(0.f,5.f,f)+(1.f-ramp(0.f,5.f,f)));
                color=mix(color,float3(.517f,.241f,.041f),.137f*visible);
            }
        }else{
            float3 n=normalOf(m,p,max(.00053f,aa*hit.x*.391f));
            color=illuminate(tex,m,p,d,n,int(hit.y),aa*hit.x);
        }
    }
    color=mailPass(tex,m,d,color,hit.x,aa,duration,substeps);
    float3 spec=m.head+normalize(normalize(eye-m.head)+key)*R;
    for(int k=0;k<3;k++)spec=m.head+normalize(normalize(eye-spec)+key)*R;
    float2 flare=lens*(spec.xy-eye.xy)/(eye.z-spec.z);
    if(u.frame<47u){
        float2 incoming=(u.path.xy-.5f)*float2(float(u.w)/float(u.h),-1.f);
        flare=mix(incoming,flare,ramp(39.f,47.f,f));
    }
    color+=specStar(uv-flare,ramp(34.f,44.f,f)*(.417f+1.67f*bell(f,43.f,4.83f)));
    return float4(color*alpha,alpha);
}
inline float3 staticDust(Flight m,float2 uv,float aa){
    float3 scatter=0.f;
    float f=m.f-contact;
    float2 paper;
    float cover=paperHit(m,m.eye,normalize(float3(uv,-lens)),paper);
    if(cover<BIG)return 0.f;
    float3 normal=normalize(float3(.398f,.109f,.951f));
    float3 axis=normalize(cross(float3(0,1,0),normal));
    float3 top=cross(normal,axis);
    for(uint i=0;i<83;i++){
        uint h=7111u+i*23479u;
        float4 g=rand4(h);
        float3 roll=rand3(h+194517u);
        float age=f-g.x*2.3f;
        if(age<=0.f||age>34.f)continue;
        float side=g.w<.63f?-1.f:1.f;
        float slope=(roll.x-.263f)*1.723f;
        float3 along=normalize(side*axis*cos(slope)+top*sin(slope));
        float3 speed=(.026f+.071f*g.z)*along+(.009f+.021f*roll.y)*normal;
        float3 p=normal*(R-.007f)+along*(.217f+.173f*roll.z)+speed*age;
        p.y-=.00747f*age*age;
        float3 q=p-m.eye;
        if(q.z>-.41f)continue;
        float2 pixel=lens*q.xy/(-q.z);
        float3 velocity=speed-float3(0,.01494f*age,0);
        float2 blur=(lens*velocity.xy+pixel*velocity.z)/(-q.z)*.173f;
        float radius=(.001f+.0043f*pow4(g.y))*lens/(-q.z);
        float sz=sqrt(radius*radius+.381f*aa*aa);
        float2 delta=uv-pixel;
        if(max(abs(delta.x),abs(delta.y))>max(abs(blur.x),abs(blur.y))+sz*3.f)continue;
        float d=segment2(delta,-blur,blur);
        float life=ramp(.121f,2.771f,age)*ramp(27.f,10.f,age);
        float br=life*gauss(d/sz)*radius*radius/(sz*(sz+length(blur)*1.17f));
        scatter+=mix(float3(1.13f,.847f,.477f),float3(.617f,.884f,1.141f),roll.z)*br*(.39f+1.83f*roll.y);
    }
    return scatter;
}
SHOT{
    if(u.frame==0u){hdr.write(float4(0.f),xy);return;}
    float4 accum=0.f;
    int samples=u.h<400u?5:(u.h<=720u?8:(u.h<=1200u?11:17));
    if((u.frame>=8u&&u.frame<36u)||(u.frame>=48u&&u.frame<=92u))samples+=int(ceil(.0051f*float(u.h)));
    if(u.frame>=73u&&u.frame<=84u)samples+=int(ceil(.0041f*float(u.h)));
    int speed=u.frame>=52u&&u.frame<=73u?104:(u.frame<=85u?49:19);
    int substeps=max(1,int(ceil(float(speed)*float(u.h)/(1080.f*float(samples)))));
    float shutter=.307f;
    float orientation=dither(xy);
    for(int i=0;i<samples;i++){
        float xi=(float(i)+.5f)/float(samples);
        float2 jitter=float2(fract(.5f+(float(i)-.5f*float(samples-1))*.618033989f),xi)-.5f;
        float2 p=float2(xy)+jitter;
        float2 aperture=turn(float2(sqrt(xi),0.f),float(i)*2.39996323f+TAU*orientation);
        float f=float(u.frame)+(xi-.5f)*shutter;
        accum+=ray(tex,height,u,film(p,u),f,shutter/float(samples),aperture,substeps);
    }
    accum/=float(samples);
    if(u.frame>=74u&&u.frame<107u)accum.rgb+=staticDust(animate(float(u.frame)),film(xy,u),u.pixelScale);
    // Only the film plane centre can be provided by the previous camera.
    // Exclude a subpixel of fringe where a shutter sample grazes the crop.
    if(u.frame>6u&&u.frame<47u){
        float aspect=float(u.w)/float(u.h);
        float2 center=(u.path.xy-.5f)*float2(aspect,-1.f);
        float2 p=abs(turn(film(xy,u)-center,u.path.w*(PI/180.f)));
        if(max(p.x/aspect,p.y)>.494f*u.path.z){
            accum.rgb/=max(.00001f,accum.a);
            accum.a=1.f;
        }
    }
    hdr.write(accum,xy);
}
