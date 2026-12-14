// The Moon has no aerial perspective. Distance here comes from parallax,
// the angular size of the rubble, and a slight defocus on the background.
inline float3 earth(Lattice t,float3 d,float px){
    float3 aim=normalize(float3(.553f,.266f,-lens));
    float radius=.0387f;
    float sun=dot(d,aim);
    if(sun<.996f)return 0.f;
    float3 rel=(d*sun-aim)/radius;
    float r=length(rel);
    float3 n=normalize(rel-d*sqrt(max(.00001f,1.f-r*r)));
    float3 q=rotY(rotZ(n,.291f),.817f);
    float sunCos=dot(n,normalize(float3(key.xy,-.171f)));
    float3 cloudQ=q+.065f*vectorF(t,q*4.f+53.f,4);
    float land=fbm(t,q*3.13f+17.38f,6,.62f);
    float humidity=fbm(t,cloudQ*7.14f+float3(0,17,12),6,.69f);
    float3 white=float3(.78f,.871f,.991f);
    float3 blue=mix(float3(.022f,.101f,.357f),float3(.127f,.282f,.319f),ramp(.11f,.32f,land));
    float3 color=mix(blue,white,ramp(.079f,.839f,humidity+.27f*abs(q.y)));
    float limb=powr(saturate(r),3.7f);
    float3 atmosphere=float3(.031f,.326f,.979f)*(.081f+.647f*limb);
    color=(color+atmosphere)*(.032f+1.537f*ramp(-.11f,.617f,sunCos));
    float edge=max(.0147f,px/radius);
    color*=ramp(1.f+edge,1.f-edge,r);
    color+=float3(.081f,.547f,1.51f)*bell(r,.993f,.021f+edge)*ramp(-.39f,.374f,sunCos);
    return color;
}
inline float3 space(Lattice t,float3 d,float px){
    float2 a=float2(atan2(d.x,-d.z),d.y);
    float3 c=float3(.0023f,.0057f,.0141f)*(.81f+.26f*fbm(t,d*17.3f,3));
    c+=speckle(a,31.f,px,479u,.47f)+speckle(a,73.f,px,943u,.193f);
    c+=earth(t,d,px);
    return c;
}
inline float2 impact(float2 p,uint seed){
    float2 tile=floor(p);
    float4 h=rand4(seed2(int2(tile))^seed);
    float r=.077f+.304f*sq(h.z);
    float2 d=fract(p)-.5f-(.76f-r*1.81f)*(h.xy-.5f);
    float l=length(d)/r;
    float slope=l*ramp(1.f,.73f,l)+.42f*bell(l,.92f,.09f)-.697f*bell(l,1.075f,.14f);
    return normalize(d+1e-8f)*slope;
}
constant float extent=84.f;
constant float2 legSite=float2(-.513f,.858f)*10.83f;
inline float depression(float d,float radius){
    float x=d/radius;
    return radius*(.081f*bell(x,1.f,.197f)-.273f*ramp(1.f,.33f,x)+.024f*bell(x,.07f,.131f));
}
inline float bowl(float2 q,float width,uint key){
    float2 st=q/width;
    float4 r=rand4(seed2(int2(floor(st)))^key);
    float radius=(.083f+.228f*sq(r.x))*width;
    float d=length(fract(st)-.5f-(.774f-2.173f*radius/width)*(r.yz-.5f))*width;
    return depression(d,radius);
}
// A 4 cm survey grid. The broad caldera, concentric ejecta, small bowl
// craters and breakup at the lip share one actual surface in both views.
kernel void profile(Lattice tex [[texture(0)]],Output grid [[texture(1)]],uint2 i [[thread_position_in_grid]]){
    float2 q=((float2(i)+.5f)/float2(grid.get_width(),grid.get_height())-.5f)*extent;
    float3 p=float3(q.x,3.53f,q.y);
    float2 warp=vectorF(tex,p*.217f,4,.617f).xz;
    float r=length(q+warp*1.45f);
    float rim=bell(r,34.f,7.f);
    float rille=bell(r,21.f,5.61f);
    float rough=fbm(tex,p*.097f+47.f,6,.619f);
    float ridges=1.13f-ridgeF(tex,p*.27f+13.f,5,.727f);
    float h=rim*(1.92f+.691f*rough+.557f*ridges);
    h+=bell(q.x,8.57f,5.71f)*bell(q.y,-31.87f,5.11f)*(1.281f+.841f*rough+.68f*ridges);
    h+=rille*(.327f+.237f*rough+.273f*ridges);
    h+=.089f*fbm(tex,p*.41f,6,.52f)+.034f*fbm(tex,p*2.17f,3,.55f);
    h+=bowl(q-1.17f,7.1f,317u)+bowl(q,.91f,911u)+bowl(q*.79f+7.17f,2.311f,151u);
    h+=depression(length(q-float2(3.41f,-11.7f)+.277f*warp),2.27f);
    h+=depression(length(q-float2(-2.27f,7.91f)+.067f*warp),1.21f);
    h+=depression(length(q-float2(2.6f,4.41f)+.067f*warp),1.13f);
    float gravel=.007f*fbm(tex,p*6.17f,3,.537f);
    h=mix(gravel,h,ramp(3.37f,4.36f,length(q-legSite)));
    float brightness=.687f+.121f*fbm(tex,p*.453f+5.f,5,.637f)+.192f*ridges;
    grid.write(float4(h,brightness,rim+rille,rough),i);
}
inline float4 land(Table grid,float2 p){return grid.sample(linearClamp,.5f+p/extent);}
inline float hitLand(Table grid,float3 o,float3 d){
    if(d.y>.242f)return BIG;
    float t=.29f,prev=.001f,prevH=3.f;
    float tEnd=min(40.31f,d.y<-.21f?3.437f/-d.y:40.31f);
    for(int i=0;i<103;i++){
        float3 p=o+d*t;
        float gap=p.y-land(grid,p.xz).x;
        if(gap<.006f)return mix(prev,t,saturate(prevH/max(.0001f,prevH-gap)));
        prev=t;prevH=gap;
        t+=max(.043f,gap*.718f);
        if(t>tEnd)break;
    }
    return BIG;
}
inline float3 groundColor(Lattice tex,Table grid,float3 p,float3 d,float px){
    float4 h=land(grid,p.xz);
    float e=.0341f;
    float2 k=float2(e,0.f);
    float2 slope=float2(land(grid,p.xz+k.xy).x-land(grid,p.xz-k.xy).x,
                       land(grid,p.xz+k.yx).x-land(grid,p.xz-k.yx).x)/(2.f*e);
    float3 grit=vectorF(tex,p*35.f,3,.73f);
    slope+=.337f*impact(p.xz*6.f,481u)+.203f*impact(p.xz*11.9f,133u);
    float3 n=normalize(float3(-slope.x,1.f,-slope.y)+grit*.237f);
    float occ=1.f,t=.063f;
    for(int i=0;i<12;i++){
        float3 q=p+t*key;
        float g=land(grid,q.xz).x;
        occ=min(occ,12.f*(q.y-g+.017f)/t);
        t*=1.619f;
    }
    float cosLight=saturate(dot(n,key)),cosEye=saturate(dot(n,-d));
    float diffuse=cosLight*saturate(occ)/(.533f+cosEye+.79f*cosLight);
    float albedo=h.y*(.91f+.143f*grit.y+.107f*grit.x);
    float3 sky=float3(.019f,.026f,.041f);
    float3 ray=float3(.511f,.506f,.521f)*diffuse;
    return max(.161f,albedo)*(sky+ray);
}
inline float3 tender(Lattice t,float3 o,float3 d,bool shadow);
inline float3 regolith(Lattice tex,Table grid,float3 eye,float3 d,float px,bool mirror){
    float3 o=eye*.189f+float3(0,1.641f,0);
    float3 dir=normalize(d+float3(0,mirror?.011f:.041f,0));
    float dist=hitLand(grid,o,dir);
    if(dist>=BIG)return float3(-1.f);
    float3 p=o+dist*dir;
    float3 soil=groundColor(tex,grid,p,dir,px*dist);
    if(mirror){
        float pad=length(p.xz-legSite);
        if(pad<7.413f){
            float3 shadow=tender(tex,p+float3(0,.023f,0),key,true);
            soil*=1.f-.371f*ramp(2.9f,.661f,pad);
            if(shadow.x>=0.f)soil*=.119f;
        }
    }
    return soil;
}
inline float3 moon(Lattice tex,Table grid,float3 eye,float3 d,float px){
    float3 terrain=regolith(tex,grid,eye,d,px,false);
    return terrain.x<0.f?space(tex,d,px):terrain;
}
// The visor looks back at the spindly lunar tender. All supports, pistons,
// pads, aerials and foil panels are real reflected geometry.
struct Crossing { float t;float3 n;float3 color; };
inline void caseHit(thread Crossing &hit,float3 o,float3 d,float3 centre,float3 size,float3 color){
    float3 p=o-centre;
    float2 h=slab(p,d,size);
    if(h.x>0.f&&h.x<hit.t&&h.x<h.y){
        float3 n=(p+h.x*d)/size;
        float3 nabs=abs(n);
        float3 a=nabs.x>nabs.y?float3(1,0,0):float3(0,1,0);
        if(nabs.z>max(nabs.x,nabs.y))a=float3(0,0,1);
        hit=Crossing{h.x,a*sign(n),color};
    }
}
inline void strut(thread Crossing &hit,float3 o,float3 d,float3 a,float3 b,float r,float3 color){
    float3 ax=b-a;
    float s=1.f/dot(ax,ax);
    float3 p=o-a-ax*dot(o-a,ax)*s,v=d-ax*dot(d,ax)*s;
    float v2=dot(v,v),c=dot(v,p),det=c*c-v2*(dot(p,p)-r*r);
    if(det<0.f)return;
    float t=(-c-sqrt(det))/v2;
    if(t<=0.f||t>hit.t)return;
    float h=dot(o-a+t*d,ax)*s;
    if(h<0.f||h>1.f)return;
    hit=Crossing{t,normalize(p+t*v),color};
}
inline float3 tender(Lattice t,float3 eye,float3 d,bool shadow){
    const float3 axis=float3(-.513f,0.f,.858f);
    const float3 across=float3(.858f,0.f,.513f);
    float3 k=eye-axis*10.83f;
    float3 o=float3(dot(k,across),k.y,-dot(k,axis));
    float3 v=float3(dot(d,across),d.y,-dot(d,axis));
    if(!shadow&&(v.z>-.83f||abs(v.x)>.39f||abs(v.y)>.34f))return float3(-1.f);
    Crossing hit={BIG,float3(0),float3(0)};
    float3 dark=float3(.019f,.015f,.011f);
    caseHit(hit,o,v,float3(.0f,1.353f,0.f),float3(1.24f,.489f,1.171f),brass);
    caseHit(hit,o,v,float3(.0f,1.809f,.04f),float3(1.289f,.063f,1.227f),steel);
    caseHit(hit,o,v,float3(.0f,2.277f,.193f),float3(.833f,.461f,.951f),enamel);
    caseHit(hit,o,v,float3(.0f,2.918f,.039f),float3(.669f,.269f,.737f),ivory);
    caseHit(hit,o,v,float3(.0f,3.247f,.099f),float3(.771f,.071f,.843f),steel);
    caseHit(hit,o,v,float3(.0f,2.367f,1.151f),float3(.33f,.415f,.041f),dark);
    for(int i=0;i<4;i++){
        float3 u=rotY(float3(0,0,1),float(i)*1.570796327f+.361f);
        float3 side=float3(u.z,0,-u.x);
        float3 end=u*3.02f;
        float3 anchor=u*1.177f+float3(.0f,1.561f,.0f);
        float3 knee=u*2.481f+float3(.0f,.891f,.0f);
        strut(hit,o,v,anchor,knee,.082f,brass);
        strut(hit,o,v,knee,end,.049f,steel);
        strut(hit,o,v,knee,knee*.47f+end*.53f,.097f,brass);
        strut(hit,o,v,knee,u*.849f+float3(0,.888f,0),.051f,steel);
        strut(hit,o,v,end,anchor-.63f*side,.037f,dark);
        strut(hit,o,v,end,anchor+.63f*side,.037f,enamel);
        caseHit(hit,o,v,end,float3(.291f,.061f,.241f),brass);
        if(i<2){
            float signX=float(i*2-1);
            caseHit(hit,o,v,float3(.73f*signX,2.371f,.427f),float3(.306f,.313f,.484f),steel);
            caseHit(hit,o,v,float3(.361f*signX,2.931f,.791f),float3(.216f,.173f,.061f),dark);
            strut(hit,o,v,float3(signX*.163f,1.838f,1.193f),float3(signX*.163f,.099f,2.431f),.023f,ivory);
        }
    }
    for(int step=0;step<8;step++){
        float j=float(step)/7.f;
        float3 q=mix(float3(0,1.838f,1.193f),float3(.0f,.099f,2.431f),j);
        strut(hit,o,v,q-float3(.163f,0,0),q+float3(.163f,0,0),.017f,ivory);
    }
    strut(hit,o,v,float3(-.43f,3.278f,-.091f),float3(-.43f,4.336f,-.091f),.023f,ivory);
    strut(hit,o,v,float3(.483f,3.278f,.361f),float3(.483f,3.841f,.361f),.039f,steel);
    strut(hit,o,v,float3(.161f,3.526f,.361f),float3(.814f,3.918f,.361f),.128f,ivory);
    if(hit.t>=BIG)return float3(-1.f);
    if(shadow)return float3(0.f);
    float3 p=o+v*hit.t;
    float3 sun=float3(dot(key,across),key.y,-dot(key,axis));
    float ncos=saturate(dot(hit.n,sun));
    float foil=fbm(t,p*17.141f,4,.641f);
    return hit.color*(.211f+1.16f*ncos)*(.681f+.481f*foil);
}
