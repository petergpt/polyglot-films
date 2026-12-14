// The Narrows | Run a camera between spinning fragments in a backlit belt.
#define GLOW .127f
#define EDGE .297f
#define EXPOSURE 1.253f
#define COLOR 1.031f
#define SUN14 normalize(float3(-.337f,.191f,-1.f))
constant float lens14=1.233f;
struct Body14 {float3 c;float r;float3 twist;uint id;};
inline float2 dent14(float3 n,float3 site,float size,float depth){
    float d=length(n-normalize(site))/size;
    float inside=ramp(1.06f,.317f,d);
    float lip=bell(d,.961f,.097f);
    float peak=bell(d,.0f,.174f);
    float splash=bell(d,1.063f,.261f);
    return float2(size*depth*(-.736f*inside+.271f*lip+.217f*peak),.481f*splash-.461f*inside);
}
inline float2 pepper14(float3 n,float freq,uint id){
    float3 pos=n*freq;
    float3 cell=floor(pos),f=fract(pos);
    float2 result=.0f;
    for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++)for(int k=-1;k<=1;k++){
        float3 s=float3(i,j,k);
        float4 h=rand4(id+seed3(int3(cell+s)));
        float r=.086f+.367f*h.w*h.w;
        float3 v=f-s-h.xyz;
        if(dot(v,v)>sq(1.57f*r))continue;
        float dist=length(v-n*dot(v,n))/r;
        float w=gauss(dot(v,n)/(r*.711f));
        float inside=ramp(1.f,.17f,dist);
        float ridge=bell(dist,.933f,.18f);
        result+=w*float2(r*(.116f*ridge-.269f*inside)/freq,.271f*ridge-.194f*inside);
    }
    return result;
}
TABLE_INIT{
    float2 uv=(float2(xy)+.5f)/float2(2048,1024)-.5f;
    float theta=TAU*uv.x,phi=PI*uv.y;
    float3 n=float3(cos(phi)*sin(theta),sin(phi),cos(phi)*cos(theta));
    float3 loc=n*1.863f+21.37f;
    float3 warp=vectorF(tex,loc,5,.521f);
    float3 shape=abs(n*float3(1.03f,1.473f,1.211f));
    float ell=.823f/powr(dot(shape*shape,powr(shape,float3(1.211f))),.31142f);
    float notch=exp(-sq((n.x+.143f*n.y+.117f)/.286f));
    float ridge=ridgeF(tex,n*5.41f+.64f*warp,6,.473f);
    float mask=fbm(tex,n*5.331f+.42f*warp,7,.627f);
    float h=ell*(1.017f-.136f*notch+.041f*warp.x+.063f*warp.g-.043f*ridge);
    h=min(h,.521f/max(.01f,dot(n,normalize(float3(.29f,.84f,.371f)))));
    h=min(h,.627f/max(.01f,dot(n,normalize(float3(-.857f,-.171f,.414f)))));
    h=min(h,.673f/max(.01f,dot(n,normalize(float3(.913f,-.457f,.076f)))));
    h+=.0137f*mask;
    float2 crater=dent14(n,float3(.573f,.114f,.784f),.266f,.342f);
    crater+=dent14(n,float3(-.773f,-.417f,.69f),.279f,.341f);
    crater+=dent14(n,float3(-.363f,.117f,.891f),.183f,.357f);
    crater+=dent14(n,float3(.741f,-.537f,.397f),.218f,.333f);
    crater+=dent14(n,float3(.117f,.983f,.67f),.137f,.23f);
    crater+=dent14(n,float3(.718f,.553f,-.191f),.318f,.176f);
    crater+=pepper14(n,3.91f,19u)+pepper14(n,8.281f,414u)+pepper14(n,16.42f,711u)+pepper14(n,39.f,775u);
    float valley=abs(.71f*n.y+.23f*n.x+.116f*warp.b+.23f);
    h-=.019f*exp(-valley*94.f);
    h+=crater.x*(1.f+.23f*mask+.136f*warp.r);
    float tone=.711f+.236f*mask+.154f*warp.y+.681f*crater.y;
    float dark=abs(fbm(tex,n*16.673f,6,.617f));
    float basalt=ramp(.01f,.89f,warp.z+.573f*mask);
    m.write(float4(min(.959f,h),tone,basalt,dark),xy);
}
inline float4 surface14(Table lut,float3 v){
    float3 n=normalize(v);
    return lut.sample(longLat,float2(atan2(n.x,n.z)/TAU,asin(clamp(n.y,-1.f,1.f))/PI)+.5f);
}
inline float3 camera14(float t){
    return float3(-3.41f+6.17f*t,.827f-1.137f*t+.136f*sin(t*TAU),6.11f-5.03f*t);
}
inline float3 axis14(float t){
    return normalize(float3(.104f-.167f*t,-.083f+.147f*t,-1.f));
}
inline float roll14(float t){return .151f-.274f*t-.076f*sin(t*TAU);}
inline Body14 rock14(int id,float t){
    Body14 body;
    body.id=uint(id);
    float4 p;
    if(id==0)p=float4(-.319f,.211f,.0f,1.826f);
    else if(id==1)p=float4(4.22f,-.387f,-2.091f,1.861f);
    else if(id==2)p=float4(-3.741f,1.416f,4.873f,.637f);
    else if(id==3)p=float4(-2.341f,-.721f,3.411f,.731f);
    else if(id==4)p=float4(-5.311f,-1.033f,1.817f,1.394f);
    else if(id==5)p=float4(1.183f,1.437f,2.218f,.813f);
    else if(id==6)p=float4(3.891f,-.311f,.371f,.638f);
    else if(id==7)p=float4(-.47f,-1.631f,-3.571f,1.816f);
    else if(id==8)p=float4(2.671f,.963f,-2.716f,.631f);
    else if(id==9)p=float4(-6.761f,.471f,-1.371f,1.233f);
    else if(id==10)p=float4(4.081f,2.931f,-3.981f,1.731f);
    else if(id==11)p=float4(-1.811f,-.97f,-5.137f,.851f);
    else if(id==12)p=float4(-1.713f,.863f,3.897f,.171f);
    else if(id==13)p=float4(-.671f,-.164f,2.71f,.278f);
    else if(id==14)p=float4(1.06f,.184f,1.63f,.153f);
    else p=float4(1.936f,-.461f,.633f,.261f);
    float3 rv=rand3(745u*uint(id)+141u);
    body.c=p.xyz+(rv-.5f)*((id<12?.84f:.371f)*t);
    body.r=p.w*(id==0?1.f:(id==1?.831f:.634f));
    body.twist=(rv-.5f)*(3.131f+3.141f*t);
    if(id==0){
        body.c=p.xyz;
        body.twist=float3(-.467f+.764f*t,-.413f+1.893f*t,-.283f+.76f*t);
    }
    return body;
}
inline float3 local14(float3 p,Body14 b){
    return rotZ(rotY(rotX(p,b.twist.x),b.twist.y),b.twist.z);
}
inline float distance14(Lattice tex,Table lut,float3 p,uint id){
    if(id==0u)return length(p)-surface14(lut,p).x;
    float3 h=rand3(id*2717u);
    float3 q=p*mix(float3(.971f),float3(1.31f,1.29f,1.341f),h);
    float3 base=p*2.583f+h*51.73f;
    float3 v=abs(q);
    float r=powr(dot(v*v,powr(v,float3(.916f))),.34293f);
    return r-.714f+.084f*fbm(tex,base,4,.471f)+.043f*ridgeF(tex,base*3.417f,4,.516f);
}
inline float trace14(Lattice tex,Table lut,Body14 b,float3 o,float3 d,float limit){
    float2 bounds=sphere(o-b.c,d,b.r);
    if(bounds.y<0.f||bounds.x>limit)return BIG;
    float3 eye=local14(o-b.c,b)/b.r;
    float3 ray=local14(d,b);
    float start=max(.0f,bounds.x/b.r);
    float end=min(bounds.y,limit)/b.r;
    float dist=start;
    float last=dist;
    int n=b.id==0u?171:78;
    for(int i=0;i<n&&dist<end;i++){
        float3 p=eye+ray*dist;
        float h=distance14(tex,lut,p,b.id);
        if(h<0.f){
            for(int j=0;j<7;j++){
                float mid=.5f*(last+dist);
                if(distance14(tex,lut,eye+ray*mid,b.id)<0.f)dist=mid;
                else last=mid;
            }
            return b.r*dist;
        }
        last=dist;
        dist+=b.id==0u?max(.000961f,.264f*h):max(.0016f,.374f*h);
    }
    return BIG;
}
inline float3 normal14(Lattice tex,Table lut,float3 p,uint id,float e){
    float2 a=float2(e,0);
    float3 dx=a.xyy,dy=a.yxy,dz=a.yyx;
    return normalize(float3(distance14(tex,lut,p+dx,id)-distance14(tex,lut,p-dx,id),
                            distance14(tex,lut,p+dy,id)-distance14(tex,lut,p-dy,id),
                            distance14(tex,lut,p+dz,id)-distance14(tex,lut,p-dz,id)));
}
inline float3 paint14(Lattice tex,Table lut,Body14 b,float3 world,float3 d,float t){
    float3 p=local14(world-b.c,b)/b.r;
    float3 n=normal14(tex,lut,p,b.id,.0027f);
    float3 sun=local14(SUN14,b);
    float3 bounce=local14(normalize(float3(.944f,.531f,.086f)),b);
    float3 view=local14(-d,b);
    float3 q=p*47.91f+float(b.id)*7.31f;
    float3 grain=vectorF(tex,q,5,.711f);
    float3 shards=vectorF(tex,q*.313f,4,.719f);
    float3 fine=vectorF(tex,q*7.331f,3,.689f);
    float3 normal=normalize(n+.109f*grain+.079f*shards+.064f*fine);
    float4 material=b.id==0u?surface14(lut,p):float4(1.f,.73f+.31f*shards.r,.5f,.31f);
    float tone=max(.03f,material.y+.167f*grain.r+.133f*fine.b-.087f*material.w);
    float3 stone=mix(float3(.813f,.739f,.637f),float3(.381f,.331f,.271f),material.z);
    float shadow=1.f,ao=0.f,bounceShade=1.f;
    float s=.004f;
    for(int i=0;i<17;i++){
        float h=distance14(tex,lut,p+sun*s,b.id);
        shadow=min(shadow,ramp(-.019f*s,.035f*s,h+.00089f));
        float reflectedH=distance14(tex,lut,p+bounce*s,b.id);
        bounceShade=min(bounceShade,ramp(-.174f*s,.281f*s,reflectedH+.00137f));
        if(i<9)ao+=saturate(1.f-distance14(tex,lut,p+n*s,b.id)/s);
        s*=1.437f;
    }
    if(b.id>0u&&trace14(tex,lut,rock14(0,t),world,SUN14,BIG)<BIG)shadow=0.f;
    float occlusion=max(.16f,1.f-.093f*ao);
    float key=saturate(dot(sun,normal))*shadow;
    float reflected=saturate(dot(bounce,normal));
    float diffuse=key/(.236f+key+saturate(dot(view,normal)));
    float fresnel=powr(1.f-saturate(dot(view,normal)),3.573f);
    float gleam=powr(saturate(dot(normal,normalize(sun+view))),14.f)*key;
    float3 light=float3(4.127f,2.44f,1.37f)*diffuse*(1.f+.931f*fresnel);
    light+=float3(.159f,.283f,.418f)*(.067f+(.109f+1.068f*bounceShade)*reflected);
    float3 reflectedSun=float3(.821f,.471f,.217f)*gleam;
    light+=float3(.019f,.024f,.036f)*saturate(dot(normal,view))*(.631f+.219f*shards.z);
    return (stone*tone*light+reflectedSun)*occlusion;
}
inline float3 field14(Lattice tex,float3 d,float px){
    float3 sky=backdrop(tex,d,px)*.497f;
    sky+=galaxy(tex,rotZ(d,-.914f))*float3(.171f,.281f,.437f);
    return sky;
}
// A sheet of smaller fragments, sampled independently in depth. Each stone
// occupies only the interior of its cell, which makes the lookup local.
inline float3 belt14(Lattice tex,float3 o,float3 d,float t,float hit,float3 behind,float px){
    for(int i=0;i<43;i++){
        float level=float(i);
        float z=5.211f-.637f*level-.0271f*level*level;
        float s=(z-o.z)/d.z;
        if(s<.179f)continue;
        if(s>hit)break;
        float pitch=.371f+.034f*level+.0013f*level*level;
        pitch*=.647f+.671f*rand1(uint(i)*3743u);
        float2 sweep=(rand3(uint(i)*97341u).xy-.5f)*float2(.811f,.436f);
        float2 p=(o+d*s).xy;
        float lane=p.y-.296f*p.x+.047f*z+.311f;
        float width=.83f+.071f*abs(z);
        if(abs(lane)>3.317f*width)continue;
        float2 at=(p-t*sweep)/pitch;
        uint h=seed3(int3(int2(floor(at)),i));
        float4 rv=rand4(h),data=rand4(h+4313u);
        float2 u=fract(at)-.5f-(rv.xy-.5f)*.475f;
        float2 center=p-u*pitch;
        float y=center.y-.296f*center.x+.047f*z+.311f;
        float density=exp(-sq(y/width));
        if(data.z>.074f+.91f*density)continue;
        float r=(.0041f+.186f*powr(rv.w,12.19f))*ramp(.179f,.791f,s)*ramp(.0f,.61f,density+.13f);
        float2 uv=u/max(.00001f,r);
        if(dot(uv,uv)>2.17f)continue;
        float angle=TAU*(data.x+t*(rv.z-.51f)*.561f);
        float2 q=turn(uv,angle);
        q.y*=1.f+.62f*data.w;
        float3 crags=float3(q*1.77f,data.y*73.17f);
        float3 rough=curl3(tex,crags)+.716f*curl3(tex,crags*3.92f);
        float norm2=dot(q,q)/sq(.961f+.151f*rough.z);
        if(norm2>1.f)continue;
        float3 n=normalize(float3(turn(q,-angle),sqrt(max(.0f,1.f-norm2)))+.218f*rough);
        float edge=saturate(dot(n,SUN14));
        float bounced=saturate(dot(n,normalize(float3(.94f,.53f,.07f))));
        float3 color=edge*float3(2.91f,1.21f,.413f);
        color+=float3(.17f,.257f,.383f)*(.039f+.417f*bounced);
        color*=.519f+.271f*rough.y;
        float haze=ramp(3.f,33.f,s);
        return color+float3(.013f,.022f,.041f)*haze;
    }
    return behind;
}
inline float solar14(Lattice tex,Table lut,float3 o,float t){
    float n=0.f;
    for(int j=0;j<47;j++){
        float a=2.399963f*float(j);
        float2 offset=float2(cos(a),sin(a))*.018f*sqrt(float(j)/47.f);
        float3 d=normalize(SUN14+float3(offset,0));
        bool occluded=false;
        for(int i=0;i<16;i++){
            Body14 b=rock14(i,t);
            if(trace14(tex,lut,b,o,d,BIG)<BIG){occluded=true;break;}
        }
        if(!occluded)n+=1.f;
    }
    return n/47.f;
}
inline float3 optics14(float3 d,float3 axis,float visible,float t){
    float delta=length(d-SUN14);
    float3 sunlight=float3(1.f,.661f,.337f);
    float2 p=(d-SUN14).xy;
    float glow=.00121f/(.000139f+delta*delta)+.091f*exp(-3.71f*delta);
    float spokes=0;
    for(int i=0;i<3;i++){
        float2 q=turn(p,float(i)*PI/3.f-.162f-roll14(t));
        spokes+=.261f*exp(-abs(q.y)*613.f-abs(q.x)*14.3f);
    }
    float2 q=turn(p,-roll14(t));
    float streak=.281f*exp(-abs(q.y)*271.f-abs(q.x)*5.71f);
    float3 glare=sunlight*(glow+spokes)+float3(.721f,.716f,1.f)*streak;
    float3 path=normalize(2.f*axis-SUN14);
    float ghost=length(d-path);
    glare+=float3(.0028f,.0021f,.001f)*bell(ghost,.043f,.017f);
    glare+=float3(.001f,.0021f,.003f)*ramp(.089f,.019f,ghost);
    return glare*visible;
}
inline float3 render14(Lattice tex,Table lut,float t,float2 uv,float visible,float pixelScale){
    float3 eye=camera14(t);
    float3 axis=axis14(t);
    float3 d=lookAt(eye,eye+axis,uv,lens14,roll14(t));
    float hit=BIG;
    int nearest=-1;
    for(int i=0;i<16;i++){
        Body14 b=rock14(i,t);
        float k=trace14(tex,lut,b,eye,d,hit);
        if(k<hit){hit=k;nearest=i;}
    }
    float3 color;
    if(nearest>=0){
        Body14 b=rock14(nearest,t);
        color=paint14(tex,lut,b,eye+d*hit,d,t);
    }else {
        color=field14(tex,d,pixelScale);
        color+=float3(61.f,42.f,31.f)*ramp(.019f,.017f,length(d-SUN14));
    }
    color=belt14(tex,eye,d,t,hit,color,pixelScale);
    return color+optics14(d,axis,visible,t);
}
kernel void camera(constant Time& u [[buffer(0)]],Lattice tex [[texture(0)]],Table lut [[texture(1)]],Output hdr [[texture(2)]],uint2 xy [[thread_position_in_grid]],uint local [[thread_index_in_threadgroup]]){
    threadgroup float visible;
    if(local==0)visible=solar14(tex,lut,camera14(u.phase),u.phase);
    threadgroup_barrier(mem_flags::mem_threadgroup);
    float3 sum=0.f;
    const int samples=13;
    for(int i=0;i<samples;i++){
        float sub=(float(i)+.5f)/float(samples)-.5f;
        float t=u.phase+sub*min(.0071f,u.dt)*(.211f-.071f*bell(u.phase,.591f,.147f));
        float2 q=fract(float(i)*float2(8.f/13.f,5.f/13.f)+.03846f)-.5f;
        sum+=render14(tex,lut,t,film(float2(xy)+q,u),visible,u.pixelScale);
    }
    hdr.write(float4(sum/float(samples),1.f),xy);
}
