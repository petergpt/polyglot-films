// First Light | An ionisation front passes through a stellar nursery.
#define GLOW .161f
#define EXPOSURE 1.07f
#define COLOR 1.18f
#define EDGE .31f
constant float3 cradle=float3(.464f,.612f,.291f);
inline float unionCloud(float a,float b,float k){float h=max(0.f,k-abs(a-b));return min(a,b)-.25f*h*h/k;}
inline float finger(float3 p,float3 a,float3 b,float root,float tip){
    float3 v=b-a;
    float u=saturate(dot(p-a,v)/dot(v,v));
    return length(p-a-u*v)-mix(root,tip,u);
}
inline float trunks(float3 p){
    float left=finger(p,float3(-3.f,-2.4f,-.56f),float3(-1.28f,1.64f,-.57f),.98f,.197f);
    left=unionCloud(left,finger(p,float3(-2.22f,-1.13f,-.71f),float3(-1.99f,.65f,-.14f),.731f,.274f),.61f);
    float right=finger(p,float3(2.07f,-2.61f,.41f),float3(2.04f,-.41f,.16f),1.37f,.247f);
    right=unionCloud(right,finger(p,float3(2.31f,-1.19f,.49f),float3(4.1f,.951f,-.39f),.916f,.23f),.48f);
    float core=finger(p,float3(-.95f,-3.11f,.58f),float3(.428f,.551f,.12f),.932f,.372f);
    core=unionCloud(core,finger(p,float3(-.36f,-1.17f,.24f),float3(-.251f,-.036f,.622f),.47f,.19f),.261f);
    float near=finger(p,float3(-1.98f,-2.22f,1.66f),float3(-.911f,-.681f,1.46f),.81f,.167f);
    float fog=finger(p,float3(.86f,-2.71f,-1.86f),float3(2.44f,.48f,-1.4f),.601f,.22f);
    float v=unionCloud(unionCloud(left,right,.43f),core,.83f);
    float claw=finger(p,float3(-1.69f,.91f,-.54f),float3(-.93f,1.82f,-.38f),.149f,.065f);
    float wisp=finger(p,float3(.78f,-2.41f,.61f),float3(1.39f,-.375f,1.21f),.612f,.091f);
    float wisp2=finger(p,float3(.99f,-1.12f,.63f),float3(1.36f,.14f,.71f),.25f,.071f);
    return min(min(v,min(near,fog)),min(claw,min(wisp,wisp2)));
}
inline float cloudField(Lattice tex,float3 p,float t,float radius,int octaves){
    float3 disp=p-cradle;
    float d=length(disp);
    float falloff=ramp(2.1f,.01f,d);
    float3 shift=disp*(.092f*radius*falloff/max(.02f,d));
    float3 a=p-shift+float3(-.034f*t,-.076f*t,.037f*t);
    float3 g=vectorF(tex,a*1.781f+18.54f,octaves,.648f);
    float f=trunks(p+g*.328f);
    float crest=radius-d+.153f*g.y;
    return -unionCloud(-f,-crest,.172f);
}
inline float3 fadeLight(Lattice tex,float3 p,float t,float radius,float3 d){
    float a=cloudField(tex,p+.138f*d,t,radius,3);
    float b=cloudField(tex,p+.43f*d,t,radius,3);
    float c=cloudField(tex,p+.91f*d,t,radius,2);
    float depth=1.25f*ramp(.13f,-.163f,a)+3.71f*ramp(.16f,-.23f,b)+4.85f*ramp(.21f,-.36f,c);
    return exp(-depth*float3(1.27f,1.71f,1.899f));
}
inline float3 youngStar(float2 f,float power,float hue){
    float d=length(f);
    float energy=power*(.000218f/(.000013f+d*d)+.095f*exp(-11.f*d));
    float2 axes=abs(f);
    float spike=exp(-min(axes.x,axes.y)*843.f-9.f*d);
    float2 other=abs(turn(f,.783f));
    spike+=.42f*exp(-min(other.x,other.y)*924.f-14.f*d);
    return starHue(hue)*(energy+.48f*power*spike);
}
float3 beyond(Lattice tex,float3 d,float px){
    float3 p=d*3.f;
    float3 warp=vectorF(tex,p*2.2f,4,.61f);
    float smoke=fbm(tex,p*3.7f+.564f*warp,7,.63f);
    float ridge=ridgeF(tex,p*6.f+1.1f*warp,7,.711f);
    float depth=exp(min(2.41f,smoke*.89f-.44f*ridge));
    float hue=.38f+.39f*warp.y+.35f*smoke;
    float3 gas=mix(float3(.005f,.045f,.074f),float3(.079f,.191f,.293f),saturate(hue));
    gas=gas*depth+float3(.005f,.009f,.022f);
    float3 farStars=stars(d,px)*(.79f+.25f*depth);
    float3 spears=0.f;
    for(int i=0;i<9;i++){
        float3 rv=rand3(1031u+uint(i)*37u);
        float2 where=(rv.xy-.5f)*float2(1.66f,.818f);
        spears+=youngStar(d.xy+where,.058f+rv.z*.037f,rv.x);
    }
    return gas+farStars+spears;
}
inline float3 nursery(Lattice tex,float3 o,float3 d,float t,float jitter,float px){
    float3 infant=cradle-o;
    float along=dot(infant,d);

    float3 sun=normalize(float3(.491f,.861f,-.74f));
    float flash=bell(t,.446f,.091f);
    float ion=ramp(.16f,.45f,t);
    float intensity=1.82f*ion+2.28f*flash;
    float radius=.027f+.857f*powr(ramp(.17f,1.13f,t),.83f);
    float3 col=0.f,throughput=1.f;
    float3 starlight=youngStar((d.xy-normalize(infant).xy),intensity*.336f,.844f);
    float2 lim=slab(o,d,float3(5.7f,4.41f,2.48f));
    const int count=342;
    float step=(lim.y-max(lim.x,.1f))/count;
    float nearT=max(lim.x,.1f);
    float v=nearT+step*jitter;
    for(int i=0;i<count;++i,v+=step){
        float3 p=o+v*d;
        float r=distance(p,cradle);
        float f=cloudField(tex,p,t,radius,6);
        float3 starDir=(cradle-p)/max(r,.003f);
        float g=0.f,details=0.f;
        if(f<.456f){
        g=fbm(tex,p*32.1f+.228f*t,4,.688f);
        float3 ragged=float3(p.x-.42f*p.y,p.y*.51f,p.z);
        details=fbm(tex,ragged*18.61f+.41f*float3(g,0.f,0.f),5,.76f);
        f+=.021f*g+.047f*details;
        }
        float thick=ramp(.067f,-.085f,f);
        float fray=exp(-sq((f-.068f)*14.79f));
        float density=thick*max(0.f,21.73f+8.56f*details)+fray*.094f;
        float3 ext=step*density*float3(.879f,1.17f,1.21f);
        float3 tr=exp(-ext);
        if(f<.235f){
            float3 sunShadow=fadeLight(tex,p,t,radius,sun);
            float3 starShadow=fadeLight(tex,p,t,radius,starDir);
            float direct=ramp(-.154f,.28f,cloudField(tex,p+.1f*sun,t,radius,4)-f);
            float secondary=ramp(-.156f,.158f,cloudField(tex,p+.121f*starDir,t,radius,4)-f);
            float tint=ramp(-.18f,.28f,f+details*.15f);
            float3 iron=mix(float3(.67f,.188f,.035f),float3(1.21f,.571f,.236f),tint);
            float3 light=sunShadow*(.028f+1.56f*direct)*iron;
            light*=clamp(.97f+details*.637f+g*.23f,.09f,2.9f);
            float falloff=intensity*.084f/(.184f+r*r);
            float3 blue=float3(.398f,.783f,1.28f)*(.122f+1.33f*secondary);
            light+=starShadow*falloff*blue;
            light+=float3(.009f,.0033f,.009f)*(1.f+.51f*g);
            float3 edge=(.161f+g*.069f)*fray*(sunShadow*float3(.57f,.141f,.028f)+starShadow*falloff*float3(.51f,.811f,1.22f));
            col+=throughput*(light*(1.f-tr)+step*edge);
        }
        if((p.z>=1.37f && p.z+d.z*step<1.37f) || (p.z>=.586f && p.z+d.z*step<.586f)){
            float plane=p.z>1.f?1.37f:.586f;
            float2 where=(o.xy+d.xy*((plane-o.z)/d.z))/(4.5f-plane);
            float3 sparks=speckle(where,72.f,px,5161u+uint(plane),.469f);
            col+=throughput*sparks*ramp(.761f,.03f,f);
        }
        float glow=exp(-sq((r-radius)*13.f))*ramp(.08f,.21f,radius);
        float scatter=.0018f+.01f*gauss(r*4.1f);
        col+=throughput*step*(scatter+.022f*glow)*(intensity*float3(.086f,.166f,.341f))/(.125f+r*r);
        if(v<=along && v+step>along)col+=throughput*starlight;
        throughput*=tr;
        if(max3(throughput)<.004f)break;
    }
    return col+throughput*beyond(tex,d,px);
}
SHOT{
    float t=u.phase;
    float3 eye=float3(-1.39f+2.74f*t,-.27f+.683f*t,5.171f-1.001f*t);
    float3 target=float3(.094f,.321f+.118f*t,0.f);
    float3 ray=lookAt(eye,target,film(xy,u),1.21f,.143f-.291f*t);
    float3 result=nursery(tex,eye,ray,t,rand1(seed2(int2(xy))),u.pixelScale/1.21f);
    hdr.write(float4(result,1.f),xy);
}
