// The Eyewall | A descending traverse of a rotating hydrogen storm.
#define GLOW .163f
#define EDGE .514f
#define EXPOSURE .991f
#define COLOR 1.128f
constant float2 extent11=float2(14.f,10.83f);
inline float2 eddy11(float2 p,float2 origin,float radius,float twist){
    float2 q=p-origin;
    return origin+turn(q,twist*exp(-dot(q,q)/sq(radius)));
}
TABLE_FRAME{
    float2 p=((float2(xy)+.5f)/float2(2048,1024)-.5f)*extent11;
    float t=u.phase;
    float2 v=p*float2(.88f,1.167f);
    float r=length(v);
    float rate=3.614f/(.728f+1.26f*r);
    float2 w=turn(v,-rate*t);
    float2 q=turn(w,.51f+2.631f*log(r+.46f));
    q=eddy11(q,float2(1.831f,.487f),.618f,3.042f-1.27f*t);
    q=eddy11(q,float2(-.386f,1.271f),.464f,-3.443f+1.774f*t);
    q=eddy11(q,float2(-1.873f,.04f),.466f,3.643f-1.09f*t);
    float3 warp=vectorF(tex,float3(q*1.67f,11.63f+.14f*t),4,.632f);
    float2 s=q+.116f*warp.xz;
    float3 scroll=float3(s*2.43f,t*.116f);
    float field=smoothF(tex,scroll,6,.623f);
    float ridge=ridgeF(tex,scroll*1.719f+.91f*warp,5,.571f);
    float angle=atan2(s.y,s.x);
    float strength=.5f+.5f*sin(4.f*angle+.31f*field);
    float curve=length(s*float2(.957f,1.05f));
    float iris=mix(r,curve,.321f);
    float rise=.437f*bell(iris,.779f,.316f);
    float voidHeight=1.71f*ramp(.784f,.483f,iris);
    float belt=sin(14.81f*r+2.84f*field+2.f*angle);
    float bands=.21f*sin(2.38f*q.y+.331f*field)+.23f*belt;
    float towers=.233f*field+.123f*ridge+.184f*strength+.111f*bands;
    float2 filaments=turn(w,.684f*log(r+.43f));
    float3 curds=float3(filaments*3.17f,4.63f-t*.0713f);
    float tower2=.18f*smoothF(tex,curds,4,.643f)-.171f*ridgeF(tex,curds*1.471f,4,.624f);
    float top=towers*.79f+(.102f+tower2)*ramp(3.7f,.58f,r)-.23f+rise-voidHeight;
    top=max(top,-1.201f+.154f*field+.16f*tower2);
    float cold=.36f+.139f*field+.14f*ridge+.33f*bands+.11f*belt;
    m.write(float4(top,cold,filaments),xy);
}
inline float4 weather(Table lut,float2 p){return lut.sample(linearClamp,p/extent11+.5f);}
inline float lightning11(float t,int index){
    if(index==0)return .963f*bell(t,.263f,.022f)+.516f*bell(t,.302f,.017f);
    if(index==1)return 1.43f*bell(t,.618f,.021f)+.46f*bell(t,.662f,.019f);
    // A slow decay in the unresolvable glow, separate from the leader itself.
    return .86f*bell(t,.874f,.017f)+.381f*bell(t,.904f,.049f);
}
inline float3 hydro11(Lattice tex,Table lut,float3 o,float3 d,float t,float jitter,float delta){
    float3 sun=normalize(float3(-.736f,.325f,-.312f));
    float a=(1.118f-o.y)/d.y;
    float b=(-1.891f-o.y)/d.y;
    float3 col=.0f;
    float trans=1.f;
    float3 lights=float3(lightning11(t,0),lightning11(t,1),lightning11(t,2));
    float2 strikes[3]={turn(float2(.891f,.237f),t*1.433f),turn(float2(-.667f,.598f),t*.771f),turn(float2(-.847f,.267f),-t*.417f)};
    const int slices=195;
    float step=(b-a)/float(slices);
    float boltPaths[3]={.659f,.779f,.291f};
    float flashes=0.f;
    float flashDist=BIG;
    float3 air=.0f;
    for(int j=0;j<3;j++){
        float strength=lights[j]*ramp(.012f,.089f,lights[j]);
        float residual=.0f;
        if(j==2){
            // A short, asymmetric line discharge and a dimmer, displaced echo.
            strength=.97f*bell(t,.8736f,t<.8736f?.00586f:.00741f);
            residual=ramp(.881f,.896f,t);
            strength+=.0083f*bell(t,.899f,.0073f);
        }
        if(strength<.00067f)continue;
        float3 tip=float3(strikes[j].x,-.096f,strikes[j].y);
        float2 end=turn(-strikes[j],boltPaths[j]+.179f*residual)-strikes[j];
        float3 seg=float3(end.x,-.14f,end.y);
        // Screen-space distance to a continuous branching leader in 3D.
        // The ray also keeps its depth to allow cloud cells to hide the path.
        if(length(cross(d,tip+.5f*seg-o))>1.394f)continue;
        float3 root=float3(6.7f,float(j)*11.f,t*.61f+.473f*residual);
        for(int twig=0;twig<10;twig++){
            float3 chance=rand3(uint(83*j+twig));
            float origin=floor((.092f*float(twig)+.038f*chance.z)*104.f)/104.f;
            float3 os=tip+origin*seg;
            float3 dir=seg;
            float3 seed=root;
            float fuzz=.058f;
            int steps=104;
            if(twig>0){
                os+=fuzz*vectorF(tex,root+float3(origin*7.53f,0,0),6,.71f);
                dir=rotY(seg,(twig%2==0?.83f:-.66f)+.612f*(chance.y-.5f))*(.127f+.373f*sq(chance.x));
                dir.y+=.113f*sin(1.21f*float(twig));
                seed.y+=float(twig)*4.f;
                fuzz=.0164f+.014f*chance.x;
                steps=31;
            }
            if(length(cross(d,os+.5f*dir-o))>.5f*length(dir)+.221f)continue;
            float3 prev=0.f;
            float dist=BIG;
            float depth=BIG;
            float along=0.f;
            for(int k=0;k<=steps;k++){
                float s=float(k)/float(steps);
                float3 q=os+s*dir+fuzz*vectorF(tex,seed+float3(s*7.53f,0,0),6,.71f)*(twig==0?1.f:ramp(0.f,.21f,s));
                float3 a=cross(d,prev-o),w=cross(d,q-prev);
                float x=saturate(-dot(a,w)/max(1e-9f,sum2(w)));
                float r2=sum2(a+x*w);
                if(k>0&&r2<dist){
                    dist=r2;
                    depth=dot(mix(prev,q,x)-o,d);
                    along=s;
                }
                prev=q;
            }
            float intensity=strength*(twig==0?1.f:ramp(1.f,.0f,along)*.21f);
            float z=dist*(twig==0?1.f:2.1f);
            float local=intensity*(39.f*exp(-z/sq(.0021f))+1.81f*exp(-z/sq(.013f))+.251f*exp(-z/sq(.06f)));
            if(local>flashes){flashes=local;flashDist=depth;}
            air+=intensity*.117f*exp(-z/sq(.27f))*float3(.171f,.379f,.971f);
        }
    }
    for(int i=0;i<slices;i++){
        float dist=a+step*(float(i)+jitter);
        float3 p=o+d*dist;
        float2 anisotropy=float2(.88f,1.167f);
        float rate=3.614f/(.728f+1.26f*length(p.xz*anisotropy));
        p.xz=turn(p.xz*anisotropy,-rate*delta)/anisotropy;
        float4 map=weather(lut,p.xz);
        if(dist>flashDist){
            col+=trans*(flashes*float3(.29f,.62f,1.18f)+air);
            flashDist=BIG;
        }
        if(p.y>map.x+.311f)continue;
        float3 uv=float3(map.zw,p.y*.713f-.047f*t);
        float3 foam=vectorF(tex,uv*11.486f,4,.675f);
        float wisps=fbm(tex,uv*40.17f+.431f*foam,3,.732f);
        float fill=map.x-p.y+.124f*foam.r+.051f*wisps;
        float density=ramp(-.129f,.137f,fill);
        if(density<.001f)continue;
        float extinction=17.37f*density;
        float opacity=1.f-exp(-step*extinction);
        float r=length(p.xz*float2(.88f,1.167f));
        float shadow=0.f;
        float inc=.041f;
        for(int j=0;j<5;j++,inc*=2.41f){
            float3 q=p+sun*inc;
            float h=weather(lut,q.xz).x-q.y;
            shadow+=ramp(-.186f,.211f,h)*(.81f+inc);
        }
        float3 sunlit=exp(-shadow*float3(.916f,1.217f,1.361f));
        float direct=ramp(-.133f,.179f,p.y-weather(lut,p.xz+sun.xz*.063f).x+.102f*foam.x);
        float height=ramp(-.776f,.44f,p.y);
        float cold=ramp(.081f,.893f,map.y+.121f*foam.z+.093f*wisps);
        float3 dust=mix(float3(.91f,.28f,.048f),float3(1.071f,.961f,.841f),cold);
        float3 sky=mix(float3(.017f,.027f,.074f),float3(.048f,.073f,.126f),cold);
        float3 sample=sky*(.24f+.729f*height)+dust*sunlit*(.236f+1.39f*direct);
        sample*=.31f+.691f*ramp(.371f,.86f,r);
        sample+=float3(.012f,.023f,.065f)*ramp(.631f,.0f,r)*(.539f+.331f*foam.r+.174f*wisps);
        float bolt=.0f;
        for(int j=0;j<3;j++){
            float3 v=p-float3(strikes[j].x,-.192f,strikes[j].y);
            float d2=dot(v,v);
            bolt+=lights[j]*(.084f/(.017f+d2)+2.419f*exp(-d2*14.31f));
        }
        sample+=bolt*float3(.211f,.548f,1.091f);
        float3 glowVolume=p-float3(-.106f,-.279f,.181f);
        sample+=lights.z*float3(.077f,.213f,.627f)*exp(-sum2(glowVolume)*1.72f);
        sample*=.862f+.216f*wisps+.073f*foam.g;
        col+=trans*opacity*sample;
        trans*=1.f-opacity;
        if(trans<.004f)break;
    }
    col+=trans*float3(.007f,.012f,.026f);
    return col;
}
SHOT{
    float3 result=0.f;
    const int samples=4;
    for(int k=0;k<samples;k++){
        float jitter=fract(rand1(seed2(int2(xy)))+.381966f*float(k));
        float delta=(float(k)+jitter-2.f)*.121f*min(u.dt,.0071f);
        float t=u.phase+delta;
        float3 eye=rotY(float3(.0f,6.914f-3.857f*t-1.213f*t*t,3.12f-1.944f*t),1.18f*t-.63f);
        float3 target=float3(-.756f+.872f*t,-.246f,.05f);
        float3 d=lookAt(eye,target,film(float2(xy)+fract(float(k)*float2(.75f,.5f)+.16f)-.5f,u),1.38f,.137f-.427f*t);
        result+=hydro11(tex,lut,eye,d,t,jitter,delta);
    }
    hdr.write(float4(result/float(samples),1.f),xy);
}
