// Daybreak Array | A wave of mirrors turns across an orbital collector.
#define SUN15 normalize(float3(.943f,.432f,.151f))
#define EXPOSURE 1.038f
#define EDGE .293f
#define GLOW .109f
#define COLOR 1.056f
constant int bays15=68;
constant float cell15=TAU/float(bays15);
constant float3 up15=float3(0,0,1);
enum Facade15 { Mirror=1, Compression=2, Ivory=3, Carbon=4, Copper=5, Beacon=6, Hub=7, Aperture=8, Conduit=9 };
struct Contact15{
    float depth;
    int surface;
    float3 normal;
    float3 p;
    float3 extent;
    float phase;
    uint id;
};
inline float q15(float x){return abs(x)<1.e-7f?1.e-7f:x;}
inline float3 safe15(float3 d){return float3(q15(d.x),q15(d.y),q15(d.z));}
inline void box15(thread Contact15& hit,float3 o,float3 d,float3 c,float3 size,int mat,uint id,float phase){
    float3 v=o-c;
    float3 t=-v/d,span=size/abs(d);
    float3 front=t-span,back=t+span;
    float near=max3(front),far=-max3(-back);
    if(near<.00031f||near>far||near>=hit.depth)return;
    float3 p=v+d*near;
    float3 n=-sign(d)*float3(front==near);
    hit={near,mat,n,p,size,phase,id};
}
// Short cylindrical brace with circular end caps.
inline void brace15(thread Contact15& hit,float3 o,float3 d,float3 a,float3 b,float r,int mat,uint id,float phase){
    float3 axis=normalize(b-a);
    float l=length(b-a);
    float3 q=o-a;
    float h=dot(axis,q),w=dot(axis,d);
    float3 v=q-axis*h,u=d-axis*w;
    float A=dot(u,u),B=dot(v,u),C=dot(v,v)-r*r;
    float det=B*B-A*C;
    if(det<0.f||A<1.e-7f)return;
    float k=(-B-sqrt(max(.0f,det)))/A;
    if(k<.00031f||k>=hit.depth)return;
    float y=h+k*w;
    float3 n=(v+k*u)/r;
    if(y<0.f||y>l){
        float cap=clamp(y,.0f,l);
        k=(cap-h)/q15(w);
        if(k<.00031f||k>=hit.depth||sum2(v+k*u)>sq(r))return;
        n=cap>0.f?axis:-axis;
        y=cap;
    }
    hit={k,mat,n,float3(y,.0f,.0f),float3(l,r,r),phase,id};
}
inline void panel15(thread Contact15& hit,float3 o,float3 d,float3 center,float3 size,float tilt,uint id,float pulse){
    float3 ro=rotY(o-center,-tilt),rd=safe15(rotY(d,-tilt));
    float3 t=-ro/rd,span=size/abs(rd);
    float3 near=t-span,far=t+span;
    float a=max3(near),b=-max3(-far);
    if(a<.00031f||a>b||a>=hit.depth)return;
    float3 n=-sign(rd)*float3(near==a);
    float cut=size.x+size.y-.063f;
    for(int corner=0;corner<4;corner++){
        float3 plane=float3(corner%2==0?1.f:-1.f,corner<2?1.f:-1.f,0);
        float cosine=q15(dot(plane,rd));
        float k=(cut-dot(plane,ro))/cosine;
        if(cosine<.0f&&k>a){a=k;n=normalize(plane);}
        else if(cosine>.0f)b=min(b,k);
    }
    if(a>b||a>=hit.depth)return;
    float3 p=ro+rd*a;
    if(n.z>.91f){
        float2 border=size.xy-abs(p.xy);
        float edge=1.f-ramp(.0f,.0131f,min(border.x,border.y));
        n=normalize(n+.731f*edge*float3(sign(p.xy)*float2(border.x<border.y,border.y<=border.x),0));
    }
    hit={a,Mirror,rotY(n,tilt),p,size,pulse,id};
}
inline float sweep15(float theta,int row,float t){
    float azimuth=abs(atan2(sin(theta+1.433f),cos(theta+1.433f)));
    return (t+.146f*t*t)*3.193f-azimuth-.061f*float(row);
}
inline void sector15(thread Contact15& hit,float3 o,float3 d,int index,float theta,float t){
    uint k=uint((index+bays15*3)%bays15);
    float phase=sweep15(theta,1,t);
    float arc=.5f*cell15;
    float halfSpan=10.12f*tan(arc);
    // Four independently driven ranks. The spindle sits below the face.
    for(int row=0;row<4;row++){
        float r=8.18f+float(row)*1.282f;
        float3 center=float3(r,0,.041f);
        float pulse=sweep15(theta,row,t);
        float progress=ramp(-.291f,.269f,pulse);
        float tilt=mix(-1.031f,.361f+.087f*sin(1.371f*theta+.61f*float(row)),progress);
        float span=(r-.541f)*tan(arc);
        float3 size=float3(.589f,span-.012f,.041f);
        panel15(hit,o,d,center,size,tilt,k*4u+uint(row),pulse);
        brace15(hit,o,d,center-float3(0,span+.073f,.021f),center+float3(0,span+.073f,-.021f),.054f,Compression,k,pulse);
        float3 pillar=float3(r,-span-.029f,-.291f);
        box15(hit,o,d,pillar,float3(.076f,.026f,.341f),Ivory,k,pulse);
    }
    // The structural ring, inboard and outboard service decks, and lattice.
    box15(hit,o,d,float3(10.103f,0,-.839f),float3(.284f,halfSpan+.009f,.281f),Compression,k,phase);
    box15(hit,o,d,float3(10.103f,0,-.581f),float3(.348f,halfSpan-.021f,.053f),Ivory,k,phase);
    box15(hit,o,d,float3(10.103f,0,-1.126f),float3(.337f,halfSpan-.013f,.073f),Ivory,k,phase);
    box15(hit,o,d,float3(10.103f,-halfSpan*.861f,-.671f),float3(2.674f,.054f,.072f),Carbon,k,phase);
    for(int i=0;i<2;i++){
        float side=i==0?-1.f:1.f;
        float r=10.103f+side*2.661f;
        float dy=r*tan(arc);
        box15(hit,o,d,float3(r,0,-.511f),float3(.141f,dy+.006f,.181f),Ivory,k,phase);
        box15(hit,o,d,float3(r+.141f*side,0,-.516f),float3(.017f,dy-.041f,.049f),Beacon,k,phase);
        box15(hit,o,d,float3(r-.031f*side,0,-.281f),float3(.083f,dy-.017f,.071f),Compression,k,phase);
        brace15(hit,o,d,float3(r,-dy,-.184f),float3(r,dy,-.184f),.031f,Copper,k,phase);
        brace15(hit,o,d,float3(r,-dy+.063f,-.719f),float3(10.11f+side*.29f,halfSpan,-1.016f),.048f,Ivory,k,phase);
        brace15(hit,o,d,float3(r,dy-.041f,-.661f),float3(10.11f+side*.29f,-halfSpan,-.771f),.041f,Carbon,k,phase);
        bool platform=(k%9u==3u&&i==1)||(k%17u==3u&&i==0);
        if(platform){
            float mount=r+side*.176f;
            float3 a=float3(mount,0,-.474f);
            float3 arm=a+up15*1.293f;
            box15(hit,o,d,a+up15*.641f,float3(.048f,.067f,.651f),Compression,k,phase);
            box15(hit,o,d,a+float3(.051f*side,0,.619f),float3(.014f,.026f,.517f),Copper,k,phase);
            box15(hit,o,d,a,float3(.251f,dy-.067f,.239f),Ivory,k,phase);
            box15(hit,o,d,a+float3(.237f*side,0,.021f),float3(.026f,dy-.116f,.093f),Carbon,k,phase);
            for(int post=-1;post<=1;post+=2){
                float3 slide=float3(0,float(post)*.091f,0);
                brace15(hit,o,d,a+slide,arm+slide,.036f,Ivory,k,phase);
                brace15(hit,o,d,a+slide*2.71f,arm+slide,.017f,Copper,k,phase);
            }
            box15(hit,o,d,arm,float3(.117f,.257f,.131f),Carbon,k,phase);
            box15(hit,o,d,arm+up15*.131f,float3(.141f,.278f,.057f),Ivory,k,phase);
            box15(hit,o,d,arm+float3(-.117f*side,0,.0f),float3(.021f,.179f,.033f),Beacon,k,phase);
            brace15(hit,o,d,arm,arm+up15*.611f,.011f,Copper,k,phase);
            box15(hit,o,d,arm+up15*.586f,float3(.026f,.027f,.047f),Beacon,k,phase);
        }
    }
}
inline float2 cylinder15(float3 o,float3 d,float r){
    float A=max(1.e-10f,dot(d.xy,d.xy)),B=dot(d.xy,o.xy),C=dot(o.xy,o.xy)-r*r;
    float det=B*B-A*C;
    if(det<0.f)return float2(BIG,-BIG);
    return (-B+float2(-1,1)*sqrt(max(.0f,det)))/A;
}
// Angular traversal of each occupied annulus interval. No geometry buffers.
inline void walk15(thread Contact15& hit,float3 o,float3 d,float a,float b,float t){
    if(a>=b||a>=hit.depth)return;
    float2 p=o.xy+(a+.00017f)*d.xy;
    float angle=atan2(p.y,p.x);
    int index=int(floor(angle/cell15+.5f));
    int direction=(o.x*d.y-o.y*d.x)>.0f?1:-1;
    float side=float(direction)*tan(.5f*cell15);
    for(int i=0;i<36&&a<b&&a<hit.depth;i++){
        float theta=float(index)*cell15;
        float3 eye=rotZ(o,-theta),ray=safe15(rotZ(d,-theta));
        float edge=(side*eye.x-eye.y)/q15(ray.y-side*ray.x);
        if(edge<=a+.00001f)edge=b;
        Contact15 local=hit;
        sector15(local,eye,ray,index,theta,t);
        if(local.depth<hit.depth){
            hit=local;
            hit.normal=rotZ(hit.normal,theta);
        }
        index+=direction;
        a=edge;
    }
}
inline void drum15(thread Contact15& hit,float3 o,float3 d,float lo,float hi,float radius,int mat,uint id,float phase){
    float2 z=(float2(lo,hi)-o.z)/q15(d.z);
    float2 circle=cylinder15(o,d,radius);
    float a=max(circle.x,min(z.x,z.y)),b=min(circle.y,max(z.x,z.y));
    if(a<.00031f||a>b||a>=hit.depth)return;
    float3 p=o+d*a;
    float3 n=a>circle.x?-sign(d.z)*up15:normalize(float3(p.xy,0));
    float angle=atan2(p.y,p.x)/TAU+.5f;
    hit={a,mat,n,float3(angle,(p.z-lo)/(hi-lo),length(p.xy)/radius),float3(radius,hi-lo,0),phase,id};
}
inline void mast15(thread Contact15& hit,float3 o,float3 d,float t){
    float2 zone=slab(o-float3(0,0,1.37f),d,float3(2.326f,2.326f,4.72f));
    if(zone.y<.00031f||zone.x>hit.depth||zone.y<=zone.x)return;
    float power=ramp(.739f,.943f,t);
    // Concentric pressure housings and a rotating receive head.
    drum15(hit,o,d,-1.761f,-1.26f,1.211f,Hub,0u,power);
    drum15(hit,o,d,-1.26f,.327f,1.493f,Hub,1u,power);
    drum15(hit,o,d,-.781f,-.441f,1.61f,Hub,2u,power);
    drum15(hit,o,d,-.174f,.016f,1.54f,Aperture,0u,power);
    drum15(hit,o,d,.326f,.519f,1.326f,Hub,3u,power);
    drum15(hit,o,d,.517f,1.174f,1.127f,Hub,4u,power);
    drum15(hit,o,d,1.171f,1.331f,1.24f,Aperture,1u,power);
    drum15(hit,o,d,1.331f,1.527f,1.167f,Hub,5u,power);
    drum15(hit,o,d,1.527f,3.856f,.517f,Hub,6u,power);
    drum15(hit,o,d,2.87f,3.171f,.633f,Hub,1u,power);
    drum15(hit,o,d,3.27f,3.414f,.581f,Aperture,1u,power);
    drum15(hit,o,d,2.171f,2.711f,.633f,Aperture,2u,power);
    drum15(hit,o,d,3.767f,4.077f,.713f,Hub,7u,power);
    drum15(hit,o,d,4.07f,4.39f,.821f,Hub,8u,power);
    drum15(hit,o,d,4.39f,4.831f,.387f,Aperture,3u,power);
    drum15(hit,o,d,4.831f,4.933f,.484f,Hub,9u,power);
    drum15(hit,o,d,4.933f,5.594f,.173f,Hub,10u,power);
    drum15(hit,o,d,5.594f,5.72f,.231f,Aperture,4u,power);
    float angle=(.13f+.671f*t);
    for(int j=0;j<12;j++){
        float theta=TAU*float(j)/12.f+angle;
        float3 eye=rotZ(o,-theta),ray=safe15(rotZ(d,-theta));
        Contact15 local=hit;
        float lift=ramp(.692f,.961f,t+.016f*sin(2.31f*float(j)));
        float tilt=mix(-1.013f,-.34f,lift);
        float3 arm=rotY(float3(1,0,0),tilt);
        float3 joint=float3(.793f,0,4.19f);
        float3 center=joint+.569f*arm;
        panel15(local,eye,ray,center,float3(.587f,.191f,.043f),tilt,uint(350+j),.39f-.431f*lift);
        brace15(local,eye,ray,joint-float3(0,.171f,0),joint+float3(0,.171f,0),.074f,Compression,uint(j),power);
        float3 guide=joint+.937f*arm;
        brace15(local,eye,ray,guide,guide+up15*.341f,.021f,Copper,uint(j),power);
        box15(local,eye,ray,guide+up15*.337f,float3(.037f,.07f,.073f),Beacon,uint(j),.163f*power);
        if(local.depth<hit.depth){
            hit=local;
            hit.normal=rotZ(hit.normal,theta);
        }
    }
}
inline void span15(thread Contact15& hit,float3 o,float3 d,int index,float t){
    float2 zone=slab(o-float3(4.174f,0,.431f),d,float3(3.334f,.721f,2.58f));
    if(zone.y<.00031f||zone.x>hit.depth||zone.y<=zone.x)return;
    uint id=uint(index);
    float phase=t-.823f;
    for(int side=-1;side<=1;side+=2){
        float shift=float(side);
        float y=.193f*shift;
        float3 a=float3(1.211f,y,-.347f),b=float3(7.436f,y,-.347f);
        brace15(hit,o,d,a,b,.056f,Ivory,id,phase);
        brace15(hit,o,d,a-up15*.436f,b-up15*.436f,.039f,Copper,id,phase);
        brace15(hit,o,d,float3(.47f,y,2.661f),float3(7.433f,2.131f*y,-.426f),.017f,Compression,id,phase);
        brace15(hit,o,d,float3(.577f,y,1.991f),float3(7.433f,-1.093f*y,-.421f),.009f,Carbon,id,phase);
        for(int j=0;j<10;j++){
            float x=1.443f+.5971f*float(j);
            float3 u=float3(x,y,-.347f),v=float3(x+.5971f,y,-.783f);
            if((j+side)%2==0){u.z=-.783f;v.z=-.347f;}
            brace15(hit,o,d,u,v,.021f,Compression,id,phase);
        }
    }
    box15(hit,o,d,float3(4.337f,0,-.614f),float3(3.116f,.081f,.143f),Carbon,id,phase);
    box15(hit,o,d,float3(4.337f,0,-.361f),float3(3.116f,.034f,.027f),Conduit,id,phase);
    for(int j=0;j<3;j++){
        float x=1.971f+2.317f*float(j);
        box15(hit,o,d,float3(x,0,-.567f),float3(.151f,.281f,.336f),Ivory,id,phase);
        box15(hit,o,d,float3(x,0,-.281f),float3(.079f,.357f,.081f),Compression,id,phase);
    }
    if(index%2==0){
        for(int side=-1;side<=1;side+=2){
            float y=.417f*float(side);
            brace15(hit,o,d,float3(3.871f,y,-.341f),float3(5.327f,y,-.341f),.214f,Ivory,id,phase);
            for(int j=0;j<6;j++){
                float x=3.897f+float(j)*.254f;
                brace15(hit,o,d,float3(x,y,-.341f),float3(x+.033f,y,-.341f),.231f,Copper,id,phase);
            }
        }
    }
}
inline void hub15(thread Contact15& hit,float3 o,float3 d,float t){
    if(cylinder15(o,d,7.49f).y<.0f)return;
    mast15(hit,o,d,t);
    for(int j=0;j<6;j++){
        float theta=TAU*float(j)/6.f+.281f;
        float3 eye=rotZ(o,-theta),ray=safe15(rotZ(d,-theta));
        Contact15 local=hit;
        span15(local,eye,ray,j,t);
        if(local.depth<hit.depth){
            hit=local;
            hit.normal=rotZ(hit.normal,theta);
        }
    }
}

inline Contact15 structure15(float3 o,float3 d,float t){
    Contact15 hit={BIG,0,up15,float3(0),float3(0),0.f,0u};
    hub15(hit,o,d,t);
    float2 shell=cylinder15(o,d,13.531f);
    float2 z=(float2(-1.29f,1.57f)-o.z)/q15(d.z);
    float a=max(.0f,max(shell.x,min(z.x,z.y))),b=min(shell.y,max(z.x,z.y));
    if(a>=b)return hit;
    float2 hole=cylinder15(o,d,6.971f);
    walk15(hit,o,d,a,min(b,hole.x),t);
    if(hole.y>.0f)walk15(hit,o,d,max(a,hole.y),b,t);
    return hit;
}
inline float3 ray15(float3 w,float2 uv,float lens,float roll){
    float3 r=normalize(cross(w,up15));
    float3 v=cross(r,w);
    float2 f=turn(uv,roll);
    return normalize(w*lens+r*f.x+v*f.y);
}
inline float3 sky15(Lattice tex,float3 o,float3 d,float t,float px){
    float3 sky=backdrop(tex,rotX(d,1.137f),px)*.411f;
    float3 origin=float3(8.f,11.f,-92.1f);
    
    float2 root=sphere(o-origin,d,89.f);
    float limb=length(cross(d,o-origin))-89.f;
    if(root.x>.0f&&root.x<BIG){
        float3 n=normalize(o+d*root.x-origin);
        float3 p=rotY(n,t*.074f);
        float3 warp=vectorF(tex,p*17.51f,5,.613f);
        float land=fbm(tex,p*8.731f,6,.621f);
        float3 water=mix(float3(.003f,.013f,.061f),float3(.009f,.127f,.213f),ramp(-.617f,.761f,land));
        float gas=smoothF(tex,p*31.3f+1.73f*warp,6,.686f);
        float cover=ramp(.017f,.817f,gas+.471f*warp.r);
        float3 cloud=float3(.791f,.861f,.91f)*cover;
        float erosion=fbm(tex,p*93.717f+1.878f*warp,5,.736f);
        cloud*=max(.0f,.671f+.331f*erosion-.216f*warp.z);
        water+=float3(.093f,.213f,.186f)*ramp(.371f,.916f,land+.364f*gas);
        float key=saturate(dot(n,SUN15));
        float3 q=rotY(normalize(n+.0037f*SUN15),t*.074f);
        float3 w=vectorF(tex,q*17.51f,5,.613f);
        float shadow=ramp(.071f,.791f,smoothF(tex,q*31.3f+1.73f*w,6,.686f)+.471f*w.r);
        float high=fbm(tex,q*47.f+.39f*w,6,.636f);
        cloud*=.571f+.711f*ramp(-.391f,.431f,cover-shadow);
        water*=1.f-.716f*shadow;
        float reflection=gauss(length(reflect(d,n)-SUN15)/.181f);
        water+=float3(1.f,.617f,.317f)*reflection*(1.f-cover);
        float3 air=float3(.024f,.134f,.337f)*exp(.162f*limb);
        sky=(water+cloud+.174f*ramp(.49f,1.43f,high))*(.096f+.957f*key)+air;
    }
    if(dot(d,origin-o)>.0f)sky+=float3(.194f,.611f,1.281f)*fall(limb,2.101f);
    float l=length(d-SUN15);
    sky+=float3(1.f,.713f,.412f)*(41.f*ramp(.029f,.027f,l)+.00217f/(l*l+.000131f));
    return sky;
}
inline float3 reflectedSky15(Lattice tex,float3 world,float3 d,float t){
    float3 origin=float3(8.f,11.f,-92.1f);
    float2 root=sphere(world-origin,d,89.f);
    float3 tint=float3(.029f,.047f,.061f)*(.817f+.216f*signedN(tex,d*2.81f));
    if(root.x>.0f&&root.x<BIG){
        float3 n=normalize(world+d*root.x-origin);
        float cloud=smoothF(tex,n*13.91f+float3(t,.0f,.0f),4,.613f);
        tint=float3(.039f,.231f,.437f)+float3(.36f,.31f,.28f)*ramp(.016f,.931f,cloud);
    }
    float3 gleam=float3(1.f,.771f,.466f)*(.00371f/(.00173f+sum2(d-SUN15)));
    return tint+gleam;
}
inline float3 hex15(float2 p){
    float2 size=float2(1.f,1.73205f);
    float2 a=(fract(p/size)-.5f)*size;
    float2 b=(fract(p/size+.5f)-.5f)*size;
    float2 v=dot(a,a)<dot(b,b)?a:b;
    float edge=.5f-max(abs(v.x),dot(abs(v),float2(.5f,.866025f)));
    return float3(v,edge);
}
inline float3 light15(Lattice tex,Contact15 hit,float3 world,float3 d,float t,float px){
    float3 n=hit.normal,sun=SUN15;
    float3 p=hit.p,sz=hit.extent;
    float3 material=float3(.716f,.719f,.676f);
    float3 F0=float3(.251f,.241f,.237f);
    float3 emission=0.f;
    float rough=.211f;
    float reflectivity=.291f;
    float ao=1.f;
    float pulse=bell(hit.phase,.0f,.093f);
    float opened=ramp(-.14f,.217f,hit.phase);
    float3 id=rand3(hit.id*17u+443u);
    float3 regular=float3(.017f,.026f,.043f);
    float3 steel=float3(.327f,.359f,.397f);
    float3 enamel=float3(.734f,.764f,.741f);
    float3 amber=float3(1.f,.471f,.091f);
    float3 blue=float3(.036f,.531f,1.173f);
    if(hit.surface==Mirror){
        float2 q=p.xy;
        float2 border=sz.xy-abs(q);
        float edge=min(min(border.x,border.y),border.x+border.y-.063f);
        float2 uv=q/sz.xy;
        bool front=p.z>.0395f;
        if(front&&edge>.043f){
            // Foil tiles share the hinge normal and carry small figure errors.
            float pitch=.084f;
            float3 cell=hex15(q/pitch);
            float2 index=q/pitch-cell.xy;
            float3 rv=rand3(seed2(int2(round(index*2.f)))^hit.id);
            float3 foil=vectorF(tex,float3(q*71.3f,id.x*7.13f),4,.517f);
            float footprint=hit.depth*px/pitch/max(.117f,abs(dot(d,n)));
            float alias=ramp(.139f,.647f,footprint);
            float seam=mix(1.f-ramp(.009f,.024f,cell.z),.067f,alias);
            rv=mix(rv,float3(.5f),alias*.641f);
            float score=bell(abs(q.x),.221f,.005f)+bell(abs(q.y),.143f,.0043f);
            float3 metal=mix(float3(.924f,.316f,.043f),float3(1.f,.689f,.239f),rv.r*.781f);
            bool pv=(hit.id%4u==1u);
            if(pv)metal=mix(float3(.014f,.081f,.177f),float3(.093f,.197f,.387f),rv.g);
            F0=metal;
            material=metal*(.093f+.119f*id.x+.034f*foil.x);
            float3 twist=.041f*(rv-.5f)+.0051f*foil+.071f*(id-.5f);
            n=normalize(n+twist);
            rough=.073f+.039f*id.z+.036f*rv.x;
            reflectivity=1.461f;
            ao=.821f+.179f*ramp(.043f,.076f,edge);
            if(pv){
                float line=abs(fract(q.x*71.3f)-.5f);
                material+=float3(.037f,.059f,.073f)*mix(ramp(.079f,.013f,line),.139f,alias);
            }
            material=mix(material,regular,seam*.94f);
            reflectivity*=1.f-seam*.91f;
            material+=float3(.037f,.041f,.049f)*score;
            float radialWave=bell(t,.904f+.017f*float(hit.id%4u),.017f);
            emission+=amber*(pulse*.147f)*(1.f-seam);
            emission+=blue*seam*radialWave*.967f;
        }else if(front){
            material=edge<.027f?enamel:regular;
            if(edge<.0117f)material=steel;
            float notch=abs(fract((abs(q.x)+abs(q.y))*7.317f)-.5f);
            if(notch<.073f)material*=.237f;
            if(edge<.0371f&&edge>.03f&&abs(q.x)<.211f){
                emission=blue*(.061f+.874f*opened+3.791f*pulse);
            }
        }else{
            material=regular;
            float ribs=abs(fract(p.x*8.51f)-.5f);
            if(ribs<.117f||edge<.046f)material=steel;
            if(p.z>-.03f&&p.z<.031f){
                material=p.z>.0f?enamel:steel;
                float trim=abs(fract((abs(q.x)+abs(q.y))*8.877f)-.5f);
                if(trim<.061f)material=regular;
                if(abs(q.x)<.0917f)emission=amber*(.061f+1.74f*pulse);
            }
        }
    }else if(hit.surface==Hub){
        float2 q=float2(fract((p.x+.017f*t)*36.f),p.y);
        material=hit.id%3u==1u?regular:enamel;
        float window=ramp(.316f,.311f,abs(q.x-.5f))*ramp(.269f,.214f,abs(q.y-.5f));
        if(abs(n.z)<.71f){
            material=mix(material,steel,window);
            if(q.x<.037f||q.y<.051f)material=regular;
            if(q.y>.63f&&q.y<.713f)emission=blue*window*(.613f+2.131f*hit.phase);
            if(q.x>.89f)material=amber*.54f;
        }else{
            float band=fract(p.z*17.17f);
            material=band>.73f?regular:(q.x<.11f?steel:enamel);
        }
    }else if(hit.surface==Aperture){
        float angle=fract((p.x-.31f*t)*59.f);
        material=regular;
        float charge=hit.phase;
        float beam=(hit.id==4u?23.791f:(hit.id==3u?4.167f:.891f));
        emission=blue*(.061f+charge*beam)*(.36f+.641f*bell(p.y,.5f,.266f))*(angle>.311f?1.f:.073f);
        material+=steel*ramp(.237f,.391f,abs(p.y-.5f));
    }else if(hit.surface==Conduit){
        material=regular;
        float pulseLoc=(p.x+3.116f)+(t-.91f)*37.13f;
        emission=blue*(.174f+7.611f*gauss(pulseLoc/.876f));
    }else if(hit.surface==Copper){
        material=float3(.337f,.071f,.019f);F0=amber;
        reflectivity=1.071f;rough=.131f;
    }else if(hit.surface==Compression){
        material=steel;
        if(fract(p.x*15.f)<.37f)material*=.561f;
    }else if(hit.surface==Carbon)material=regular;
    else if(hit.surface==Beacon){
        material=regular;
        if(abs(p.y)<sz.y*.837f){
            float glow=.073f+opened*.61f+5.87f*pulse;
            emission=blue*glow*(fract(p.y*17.71f)>.16f?1.f:.069f);
        }
    }else if(hit.surface==Ivory){
        float2 grid=abs(fract(p.yz*float2(3.127f,11.4f))-.5f);
        if(min(grid.x,grid.y)<.017f)material*=.26f;
        if(abs(p.y)>.871f*sz.y)material=steel;
    }
    float3 r=reflect(d,n);
    float key=saturate(dot(n,sun));
    float3 start=world+hit.normal*.00237f;
    float shadow=key>.0f&&structure15(start,sun,t).depth<BIG?.0f:1.f;
    float3 reflected=reflectedSky15(tex,world,r,t);
    if(reflectivity>.471f){
        Contact15 other=structure15(start,r,t);
        if(other.depth<BIG){
            float3 facing=other.surface==Mirror?float3(.691f,.293f,.041f):float3(.349f,.373f,.417f);
            reflected=facing*(.071f+.711f*saturate(dot(other.normal,sun)));
        }
    }
    float fres=powr(1.f-saturate(dot(-d,n)),5.f);
    float3 F=mix(F0,float3(1.f),fres);
    float spec=gauss(length(r-sun)/rough)*13.7f;
    float3 direct=shadow*float3(3.37f,2.731f,1.891f);
    float3 ambient=float3(.109f,.191f,.267f)*(.681f-.486f*n.z);
    float3 toward=float3(0,0,5.723f)-world;
    float capture=ramp(.81f,.947f,t)+3.716f*bell(t,.927f,.041f);
    ambient+=capture*blue*1.773f*saturate(dot(n,normalize(toward)))/(.531f+sum2(toward));
    float3 diffuse=material*(direct*key+ambient);
    float3 sheen=reflectivity*F*(reflected+direct*spec);
    return ao*(diffuse+sheen)+emission;
}

inline float2 project15(float3 source,float3 w,float lens,float roll){
    float3 r=normalize(cross(w,up15));
    float3 v=cross(r,w);
    return turn(float2(dot(source,r),dot(source,v))*(lens/max(.031f,dot(w,source))),-roll);
}
inline float3 frame15(Lattice tex,float2 uv,float t,float px){
    float theta=-.5f*PI+1.132f*(t+.547f*t*t*(1.f-t));
    float3 radial=float3(cos(theta),sin(theta),0);
    float3 tangent=float3(-sin(theta),cos(theta),0);
    float lift=ramp(.326f,1.089f,t);
    float3 eye=radial*(9.679f+3.201f*t+6.816f*lift)+up15*(1.261f+.961f*t+13.19f*lift);
    float3 forward=normalize(tangent-(.264f+.76f*t)*radial-(.173f+.89f*t)*up15);
    float3 aim=normalize(mix(forward,normalize(float3(2.116f,1.817f,1.761f)-eye),.961f*lift));
    float3 d=ray15(aim,uv,1.058f,.061f-.347f*t);
    Contact15 hit=structure15(eye,d,t);
    float3 color=hit.surface==0?sky15(tex,eye,d,t,px):light15(tex,hit,eye+d*hit.depth,d,t,px);
    float2 glint=uv-project15(SUN15,aim,1.058f,.061f-.347f*t);
    float lens=length(d-SUN15);
    float3 golden=float3(1.f,.813f,.539f);
    color+=golden*(.0019f/(.004f+lens*lens)+.271f*exp(-236.f*abs(glint.y)-4.61f*lens));
    float3 source=float3(0,0,5.681f)-eye;
    float3 axis=normalize(source);
    float delta=length(d-axis);
    float signal=ramp(.817f,.93f,t)+2.791f*bell(t,.911f,.039f);
    float3 blue=float3(.189f,.618f,1.027f);
    float2 q=uv-project15(axis,aim,1.058f,.061f-.347f*t);
    float streak=.191f*exp(-557.f*abs(q.y)-4.741f*delta);
    color+=blue*signal*(.000311f/(.000079f+delta*delta)+.381f*exp(-41.3f*delta)+streak);
    return color;
}
SHOT{
    float3 sum=.0f;
    int samples=13;
    for(int k=0;k<samples;k++){
        float2 q=fract(float(k)*float2(5.f/13.f,8.f/13.f)+.0384615f)-.5f;
        float t=u.phase+(float(k)-6.f)*.0221f*min(u.dt,.007f);
        sum+=frame15(tex,film(float2(xy)+q,u),t,u.pixelScale);
    }
    hdr.write(float4(sum/float(samples),1.f),xy);
}
