// Terminal Light | A rigid, fractured bolide flying through a blue atmosphere.
#define GLOW .116f
#define EDGE .34f
#define EXPOSURE 1.03f
#define COLOR 1.17f
constant int pieces=6;
constant float3 seeds[pieces]={
    float3(.34f,.09f,.27f),float3(-.33f,.379f,.26f),float3(-.219f,-.41f,.22f),
    float3(-.26f,-.024f,-.41f),float3(.33f,-.29f,-.39f),float3(.175f,.479f,-.23f)
};
constant float3 course[pieces]={
    float3(-.042f,-.137f,.076f),float3(-1.031f,.961f,.36f),float3(-2.08f,-1.012f,.843f),
    float3(-2.89f,.16f,-1.16f),float3(-.579f,-1.293f,-1.89f),float3(-.913f,.92f,-1.72f)
};
inline float separation(float t){return max(0.f,t-.462f)/.538f;}
struct Shard{
    float3 origin,axis,center;
    float spin,rad;
};
inline float3 axis8(float3 p,float t){return rotY(rotZ(p,t*1.98f-.491f),t*1.214f-.904f);}
inline float3 unaxis8(float3 p,float t){return rotZ(rotY(p,.904f-t*1.214f),.491f-t*1.98f);}
inline Shard fragment8(int i,float t){
    float s=separation(t);
    float3 axis=normalize(rand3(521u+uint(i)*173u)-.5f);
    float spin=(i==0?.773f:2.23f+1.71f*axis.y)*s;
    float3 center=axis8(seeds[i],t)+course[i]*s+float3(-.268f*s*s,0.f,0.f);
    float3 origin=center-axisRot(axis8(seeds[i],t),axis,spin);
    return Shard{origin,axis,center,spin,.498f+.047f*axis.y};
}
inline float3 toShard(float3 p,Shard part,float t){
    return unaxis8(axisRot(p,part.axis,-part.spin),t);
}
inline float3 fromShard(float3 p,Shard part,float t){
    return axisRot(axis8(p,t),part.axis,part.spin);
}
inline float rough(Lattice tex,float3 p){
    float f=fbm(tex,p*2.11f+float3(7.f,4.f,8.f),5,.518f);
    return length(p*float3(1.113f,.983f,1.013f))-.887f-.136f*f;
}
inline float3 warp8(Lattice tex,float3 p){
    return p+.049f*vectorF(tex,p*5.413f+3.1f,5,.543f);
}
inline float2 splitDistance(Lattice tex,float3 p,int index){
    float3 z=warp8(tex,p);
    float2 result=float2(-BIG,-1.f);
    for(int i=0;i<pieces;i++){
        if(i==index)continue;
        float distance=dot(z-.5f*(seeds[i]+seeds[index]),normalize(seeds[i]-seeds[index]));
        if(distance>result.x)result=float2(distance,float(i));
    }
    return result;
}
// Clip to conservative envelopes, then march a shared warped fracture field.
inline float3 partHit(Lattice tex,float3 ro,float3 d,int piece){
    float2 lo=sphere(ro,d,1.331f);
    float nearT=lo.x,farT=lo.y;
    if(farT<.0f)return float3(BIG,-1.f,0.f);
    for(int j=0;j<pieces;j++){
        if(j==piece)continue;
        float3 normal=normalize(seeds[j]-seeds[piece]);
        float boundary=.141f+dot(.5f*(seeds[j]+seeds[piece])-ro,normal);
        float denom=dot(normal,d);
        if(denom<0.f)nearT=max(nearT,boundary/denom);
        else farT=min(farT,boundary/max(1e-8f,denom));
    }
    if(nearT>farT)return float3(BIG,-1.f,0.f);
    float t=nearT;
    for(int i=0;i<109 && t<farT;i++){
        float3 pos=ro+d*t;
        float body=rough(tex,pos);
        float2 shard=splitDistance(tex,pos,piece);
        float h=max(body,shard.x);
        if(h<.0012f)return float3(t,shard.x>body?shard.y:-1.f,h);
        t+=.401f*h;
    }
    return float3(BIG,-1.f,0.f);
}
inline float3 hot8(float a){
    float v=max(0.f,a);
    return float3(1.646f,.363f*sqrt(v),.041f*v)*v;
}
inline float3 stone(Lattice tex,float3 p,float3 d,float t,int piece,int face,Shard part){
    float e=.0028f;
    float2 dv=float2(e,.0f);
    float3 n;
    if(face>=0)n=normalize(float3(splitDistance(tex,p+dv.xyy,piece).x-splitDistance(tex,p-dv.xyy,piece).x,
        splitDistance(tex,p+dv.yxy,piece).x-splitDistance(tex,p-dv.yxy,piece).x,
        splitDistance(tex,p+dv.yyx,piece).x-splitDistance(tex,p-dv.yyx,piece).x));
    else n=normalize(float3(rough(tex,p+dv.xyy)-rough(tex,p-dv.xyy),rough(tex,p+dv.yxy)-rough(tex,p-dv.yxy),rough(tex,p+dv.yyx)-rough(tex,p-dv.yyx)));
    n=normalize(n+.186f*vectorF(tex,p*31.2f,4,.763f));
    n=fromShard(n,part,t);
    float pits=ridgeF(tex,p*8.6f,6,.621f);
    float3 dark=float3(.024f,.021f,.019f)*sq(pits);
    float3 sun=normalize(float3(-.42f,.639f,.21f));
    float3 c=dark*(.254f+1.25f*saturate(dot(sun,n)));
    c+=float3(.016f,.029f,.047f)*saturate(-n.y)*pits;
    float3 flow=vectorF(tex,p*4.3f,4,.517f);
    float cells=abs(fbm(tex,p*7.18f+.32f*flow,4,.571f));
    float distance=abs(splitDistance(tex,p,piece).x);
    float cracks=exp(-distance*163.f)*ramp(.027f,.45f,t);
    float heat=powr(saturate(n.x+.113f),1.66f);
    float molten=exp(-cells*26.f)*(1.f+.771f*flow.x);
    float pulse=1.f+3.43f*bell(t,.483f,.046f);
    float front=saturate(p.x+.76f);
    float energy=.001f+heat*sq(pits)*(.251f+.126f*t)+.218f*molten+1.127f*heat*molten;
    energy+=.39f*powr(saturate(1.f+dot(d,n)),7.f)*heat;
    energy*=ramp(-.72f,.24f,p.x+t*.28f);
    if(face>=0)energy+=pulse*(.032f+1.462f*molten+.071f*sq(pits));
    else energy+=pulse*cracks*(.21f+1.67f*front);
    c+=hot8(energy*.853f);
    return c;
}
inline float3 earth8(Lattice tex,float3 o,float3 d,float t,float px){
    const float R=97.f;
    float3 a=o+normalize(float3(.135f,1.f,.039f))*(R+.871f);
    float2 h=sphere(a,d,R);
    float tangent=length(cross(a,d))-R;
    if(h.y<0.f)return backdrop(tex,d,px)*.317f+float3(.028f,.113f,.311f)*exp(-tangent*1.53f)+float3(.193f,.431f,.814f)*exp(-tangent*9.7f);
    float3 p=a+d*h.x;
    float3 q=p+float3(10.31f*t,0.f,1.99f*t);
    float3 warp=vectorF(tex,q*.331f,5,.578f);
    float cloud=fbm(tex,q*.862f+warp*.481f,7,.651f);
    float wide=fbm(tex,q*.131f,5,.713f);
    float ocean=fbm(tex,q*.39f,4,.51f);
    float3 sea=mix(float3(.001f,.007f,.027f),float3(.003f,.031f,.076f),saturate(ocean+.26f));
    float3 top=mix(sea,float3(.009f,.019f,.023f),ramp(.367f,.51f,wide+.28f*ocean));
    float3 storm=float3(.071f,.097f,.173f)*(.739f+.28f*cloud);
    float cover=ramp(.017f,.876f,cloud+wide*.21f);
    float3 c=mix(top,storm,cover);
    float3 air=float3(.017f,.083f,.217f);
    c=mix(c,air,.275f+.57f*exp(tangent*.982f));
    return c+float3(.197f,.376f,.622f)*exp(tangent*8.f);
}
inline float4 trail8(Lattice tex,float3 o,float3 d,float t,float hit,float jitter,float edge,thread Shard* part){
    float2 span=slab(o+float3(2.91f,0.f,0.f),d,float3(4.61f,3.2f,3.27f));
    float a=max(.01f,span.x),b=min(span.y,hit);
    if(a>b)return float4(.0f,.0f,.0f,1.f);
    float open=ramp(.434f,.68f,t);
    float heat=.746f+.163f*t+1.907f*bell(t,.483f,.033f);
    float through=1.f;float3 c=.0f;
    const int count=122;
    float step=(b-a)/float(count);
    for(int i=0;i<count;i++){
        float3 p=o+d*(a+step*(i+jitter));
        float back=max(0.f,-p.x);
        float3 shift=vectorF(tex,float3(.77f*(p.x+11.27f*t),2.87f*p.yz),3,.649f);
        float2 eddy=shift.xy*.167f*ramp(.139f,1.711f,back);
        float3 q=float3(max(.0f,p.x),p.yz+eddy);
        float ship=length(q)-.969f-.121f*back;
        float debris=9.1f;
        for(int k=0;k<pieces;k++){
            float3 v=p-part[k].center;
            float lag=max(0.f,-v.x);
            v.yz+=course[k].yz*min(separation(t),lag*.143f)+eddy*.671f;
            v.x=max(0.f,v.x);
            debris=min(debris,length(v)-part[k].rad-.071f*lag);
        }
        float r=mix(ship,debris,open);
        if(r>.931f)continue;
        float3 uv=p+float3(13.417f*t,0.f,0.f);
        uv*=float3(.731f,3.93f,3.93f);
        uv+=.431f*shift;
        float turbulence=fbm(tex,uv,5,.638f);
        float streak=fbm(tex,uv*float3(2.246f,4.381f,4.381f),4,.692f);
        float flow=.057f+.327f*ramp(.0f,2.67f,back);
        float shock=r+flow*turbulence+.033f*streak;
        float glow=gauss(shock/.108f);
        float shockIon=gauss((shock-.132f)/.029f);
        float fire=ramp(.019f,-.463f,shock);
        float dusk=exp(-.248f*back);
        float burn=heat*dusk*(.572f+.617f*turbulence+.57f*streak);
        float hotCore=.63f+1.36f*ramp(.41f,1.19f,turbulence+.413f*streak);
        float opacity=ramp(.93f,.51f,r)*(hit<BIG?.021f+.193f*edge:1.f);
        float rim=exp(-abs(r)*10.3f)*exp(-1.31f*back)*ramp(.91f,.49f,r);
        float fizzle=.41f+.59f*ramp(.126f,.94f,streak);
        float density=(glow*2.1f+fire*1.92f)*dusk*(.27f+fizzle);
        float tr=exp(-step*density*opacity);
        float3 radiance=hot8(max(.09f,burn)*hotCore)*1.366f;
        radiance+=float3(1.43f,.434f,.119f)*glow*heat*dusk;
        c+=through*((1.f-tr)*radiance+opacity*step*(float3(.893f,.511f,.269f)*rim*heat+float3(.571f,.811f,1.28f)*shockIon*heat*exp(-1.74f*back)));
        through*=tr;
    }
    return float4(c,through);
}
inline float3 eye8(float t){return float3(2.711f-.963f*t,3.183f-1.581f*t,6.61f-2.81f*t);}
inline float3 target8(float t){return float3(-1.042f+.383f*t,0.f,.0f);}
inline float bank8(float t){return .298f+.128f*t;}
inline float3 project8(float3 p,float t){
    float3 f=normalize(target8(t)-eye8(t));
    float3 right=normalize(cross(f,float3(0,1,0)));
    float3 up=cross(right,f);
    float3 rel=p-eye8(t);
    float2 plane=turn(float2(dot(rel,right),dot(rel,up)),-bank8(t))*1.411f/dot(f,rel);
    return float3(plane,length(rel));
}
TABLE_FRAME{
    if(xy.x!=0)return;
    float t=u.phase;
    uint n=0;
    float2 tile=float2(xy.y%32u,xy.y/32u)+.5f;
    float2 scale=float2(float(u.h)/float(u.w),-1.f);
    for(uint i=0;i<2976u;i++){
        float4 a=rand4(i*9041u+144u),b=rand4(i*53881u+379u);
        float burst=i<1376u?.474f+.185f*a.x:1.433f*a.x-.317f;
        float age=t-burst;
        if(age<0.f || age>.384f)continue;
        int k=int(a.w*5.999f);
        Shard anchor=fragment8(k,burst);
        float2 dir=float2(cos(TAU*a.y),sin(TAU*a.y));
        float speed=6.17f+14.72f*a.z;
        float speedOut=.28f+2.669f*b.y+1.78f*bell(burst,.481f,.117f);
        float radius=mix(.866f,.449f,ramp(.432f,.692f,burst));
        float3 emit=mix(float3(0),anchor.center,ramp(.432f,.638f,burst));
        float3 velocity=float3(-speed,speedOut*dir);
        float3 p=emit+float3(.194f-.611f*b.z,dir*radius)+age*velocity;
        float3 f=project8(p,t);
        if(any(abs((f.xy*scale+.5f)*32.f-tile)>.852f))continue;
        float dt=.0031f;
        float2 delta=project8(p+dt*velocity,t+dt).xy-f.xy;
        float sz=(.0014f+.00941f*powr(b.x,7.f))/f.z*1.411f;
        float light=(.35f+7.f*powr(b.w,3.f))*ramp(.384f,.127f,age);
        if(n<1022u){
            m.write(float4(f,sz),uint2(1u+2u*n,xy.y));
            m.write(float4(delta,light,b.z),uint2(2u+2u*n,xy.y));
            n++;
        }
    }
    m.write(float4(float(n),0,0,0),uint2(0u,xy.y));
}
inline float3 sparks8(Table lut,uint2 xy,constant Time& u,float hit){
    float3 shine=0.f;
    float2 f=film(xy,u);
    uint2 tile=xy*32u/uint2(u.w,u.h);
    uint id=32u*tile.y+tile.x;
    uint n=uint(lut.read(uint2(0u,id)).x);
    for(uint i=0;i<n;i++){
        float4 a=lut.read(uint2(1u+2u*i,id));
        if(a.z>hit)continue;
        float4 b=lut.read(uint2(2u+2u*i,id));
        float2 along=f-a.xy;
        float lam=clamp(dot(along,b.xy)/max(1e-9f,dot(b.xy,b.xy)),-.5f,.5f);
        float r2=sum2(along-lam*b.xy);
        float rr=sq(a.w)+.296f*sq(u.pixelScale);
        float glow=exp(-r2/rr)*min(1.f,4.f*sq(a.w)/rr);
        shine+=glow*b.z*(.76f+.422f*lam)*mix(float3(2.14f,.44f,.081f),float3(2.21f,1.476f,.52f),b.w);
    }
    return shine;
}
SHOT{
    float3 sum=0.f;
    float centerHit=BIG;
    for(int sample=0;sample<5;sample++){
        float v=(float(sample)+.5f)*.2f;
        float t=saturate(u.phase+min(.007f,u.dt)*.237f*(v-.5f));
        float3 o=eye8(t);
        float2 sub=fract(float2(3.f*v,.51f+v))-.5f;
        float3 d=lookAt(o,target8(t),film(float2(xy)+sub,u),1.411f,bank8(t));
        Shard part[pieces];float hit=BIG;int index=-1,face=-1;
        for(int i=0;i<pieces;i++){
            part[i]=fragment8(i,t);
            float3 h=partHit(tex,toShard(o-part[i].origin,part[i],t),toShard(d,part[i],t),i);
            if(h.x<hit){hit=h.x;index=i;face=int(h.y);}
        }
        float3 c;
        float rim=0.f;
        if(index<0)c=earth8(tex,o,d,t,u.pixelScale);
        else {
            float3 p=o+d*hit;
            float3 local=toShard(p-part[index].origin,part[index],t);
            float3 center=mix(part[index].origin,part[index].center,ramp(.412f,.671f,t));
            float q=max(.0f,1.f+dot(normalize(p-center),d));
            rim=saturate(q*q);
            c=stone(tex,local,d,t,index,face,part[index]);
        }
        if(sample==2)centerHit=hit;
        float4 plume=trail8(tex,o,d,t,hit,fract(v+rand1(seed2(int2(xy)))),rim,part);
        sum+=c*plume.a+plume.rgb;
    }
    float3 c=sum*.2f+sparks8(lut,xy,u,centerHit);
    hdr.write(float4(c,1.f),xy);
}
