#line 1 "coast.cl"
inline float sunlit(Scene g,global const uint *shadow,float3 p,float ndot,float spread){
    float3 q=lightPoint(g,p);
    int n=g.dims.z;
    float sum=0;
    float bias=(.0045f+.0035f*(1.f-ndot))*(3072.f/n);
    for(int i=0;i<12;i++){
        float a=2.39996f*i;
        float2 d=Q(cos(a),sin(a))*sqrt((i+.5f)/12.f);
        int2 tap=convert_int2_rtn(q.xy+d*spread);
        if(all(tap>=0)&&all(tap<n))sum+=sm(bias,bias+.009f,as_float(shadow[tap.y*n+tap.x])-q.z);
    }
    return 1.f-sum/12.f;
}
// A long sea road. All terrain and ripples are evaluated on world-space rays
// so the masonry passes quickly, islands drift and the sun remains fixed.
inline float lineBand(float x,float width,float feather){
    return 1.f-sm(width,width+feather,fabs(x));
}
inline float stonePart(float2 p,float2 scale,float edge,float blur){
    float2 cell=p/scale;
    float2 q=fabs(cell-floor(cell)-.5f);
    float2 d=(.5f-q)*scale;
    return sm(edge,edge+blur,min(d.x,d.y));
}
inline float3 promenade(Scene g,float3 p,global const uint *shadow){
    float3 q=p+X*g.dist;
    float2 uv=Q(q.x,q.z);
    float row=floor(q.z/.574f);
    uv.x+=.78f*row;
    float2 slabs=Q(1.613f,.574f);
    float rnd=rand2(convert_int2_rtn(uv/slabs));
    float mottle=fbm(q.xz*4.f);
    float stipple=noise(q.xz*158.f);
    uv+=.007f*(mottle-.5f);
    float joint=stonePart(uv,slabs,.004f,.012f);
    float bevel=stonePart(uv-Q(.012,.007),slabs,.003f,.017f);
    float3 c=mix(C(aa705c),C(e2b78c),.24f+.27f*rnd+.61f*mottle+.135f*(stipple-.5f));
    c*=.699f+.301f*joint+.149f*(joint-bevel);
    float exposure=sunlit(g,shadow,p,1.f,6.7f)*sm(-1.214,-.991,p.z);
    float3 light=mix(V(.314,.421,.597),V(1.43,1.047,.705),exposure);
    float3 wet=mix(C(367383),C(f8b46e),sat(.29f+.072f*p.x));
    float sheen=sm(.495,.774,mottle+.079f*stipple);
    float3 col=c*c*light+wet*wet*(.047f+.288f*sheen)*exposure;
    float2 d=Q(min(fabs(p.x-FRONT.x),fabs(p.x-REAR.x)),p.z);
    float contact=bell(d.x/.212f)*bell(d.y/.084f);
    float broad=bell(d.x/.504f)*bell(d.y/.271f);
    return col*(1.f-.831f*contact)*(1.f-.221f*broad);
}
inline float3 stone(Scene g,float3 p,int top){
    float2 uv=Q(p.x+g.dist,top?p.z:p.y);
    int coping=top||p.y>.425f;
    float2 blockSize=coping?Q(1.491,1.2):Q(1.055,.2125);
    if(!coping)uv.x+=.476f*floor(uv.y/blockSize.y);
    float2 q=uv/blockSize;
    float d=blockSize.x*min(fract1(q.x),1.f-fract1(q.x));
    float contact=sm(.003,.017,d);
    float mottle=fbm(uv*4.76f);
    float stain=noise(uv*Q(19.1,.977));
    float variation=rand2(convert_int2_rtn(q));
    float3 base=mix(C(524858),C(aa7765),.431f*mottle+.37f*variation+.09f*stain);
    float3 body=mix(base,C(d9ac7b),.122f);
    if(coping)body=mix(C(ae8069),C(e6c89b),.19f+.36f*mottle+.253f*variation);
    float tint=1.f;
    if(!top){
        if(!coping){
            tint=.803f+.18f*stonePart(uv,blockSize,.002f,.01f);
            tint*=1.f-.498f*sm(.361,.431,p.y);
        }else tint=.805f+.079f*stain;
        tint*=.68f+.32f*sm(.006,.114,p.y);
        float gleam=sm(.555,.59,p.y);
        body=mix(body,C(ffdc9b),gleam);
        tint+=.268f*gleam;
    }else tint=1.054f+.153f*mottle;
    tint*=.709f+.291f*contact;
    return sq(body*tint);
}
inline float3 skyColor(float3 ray,float3 sun,float t){
    float h=max(0.f,ray.y);
    float az=ray.x/max(.1f,-ray.z);
    float dist=length(ray-sun);
    float halo=exp(-dist*5.26f);
    float3 low=C(f1b783),mid=C(efbfa4),high=C(247b9f);
    float3 base=mix(low,mid,sm(.008,.074,h));
    base=mix(base,high,sm(.025,.198,h));
    float2 q=Q(az*3.059f+.015f*t,13.78f*h+9.536f);
    float swirl=fbm(q);
    float cloud=fbm(q*Q(.92,2.145)+swirl*.652f);
    float streak=sm(.511,.763,cloud)*(.28f+.72f*sm(.004,.082,h));
    float3 vapor=mix(C(e78c76),C(ffe9be),sat(.241f+2.04f*(swirl-.255f)));
    base=mix(base,vapor,streak*.855f);
    float3 color=base*base;
    color+=V(.551,.351,.158)*halo+.11f*V(1,.56,.21)*exp(-h*31.48f);
    color+=V(1.257,.683,.275)*exp(-dist*19.f);
    color+=V(3.92,2.54,1.452)*(1.f-sm(.021,.0223,dist));
    return color;
}
inline float3 island(Scene g,float3 ray,float far,float3 base,float warm){
    float x=g.dist+g.eye.x+(g.eye.z+far)*ray.x/(-ray.z);
    float y=g.eye.y+(g.eye.z+far)*ray.y/(-ray.z);
    float k=far<111.f?1.f:0.f;
    float3 tint=mix(C(9f8c98),C(526c80),k);
    float rise=fbm(Q(x*.038f,far*.31f));
    float h=(1.215f*rise+.4f*noise(Q(x*.133,15.12f))+.144f*noise(Q(x*.692,16.31f))-.372f);
    float mask=sat(1.168f*bell((x+54.f)/41.71f)+.793f*bell((x-91.f)/28.8f));
    float height=(2.5f+10.f*h)*mask*(.914f-.309f*k)-2.74f;
    float coastline=1.f-sm(height-.131f,height+.162f,y);
    float edge=sm(height-.884f,height+.13f,y);
    float3 side=mix(tint,C(b6a0a2),.265f+.163f*edge+.129f*h);
    float3 lit=side*side+.268f*warm*V(1,.539,.227);
    return mix(base,lit,coastline*sm(-1.477,-1.204,y)*.988f);
}
inline float3 water(Scene g,float3 p,float3 ray,float3 sun){
    float2 xz=p.xz+Q(g.dist,0);
    float t=g.t;
    float dz=max(0.f,-p.z);
    float horizon=sm(34,297,dz);
    float2 surf=Q(xz.x-.667f*t,xz.y+.811f*t);
    float surge=sin(.591f*xz.x-.732f*xz.y-1.911f*t)+.57f*cos(.427f*xz.x+1.311f*xz.y+2.16f*t);
    float2 q=surf+Q(.149f,.338f)*surge;
    float swell=fbm(q*Q(.387,1.22));
    float ripple=noise(q*Q(2.22,5.337)+Q(.623,.19)*t);
    float micro=noise(q*Q(5.132,8.491)+Q(-1.214,.239)*t);
    float wave=swell+.493f*(ripple-.5f)+.269f*(micro-.5f)+.056f*surge;
    float vary=sat(.519f+1.083f*(wave-.461f));
    float3 deep=mix(C(114967),C(35788a),horizon);
    float3 blue=mix(deep,C(2ca8b5),vary*(1.f-.729f*horizon));
    float3 sea=blue*blue;
    float shine=fabs(ray.x-sun.x);
    float path=exp(-shine*(12.f+11.f*horizon));
    float rays=sm(.448,.833,wave);
    float caustic=sm(.721,.845,wave);
    float scatter=exp(-shine*5.182f);
    float3 gold=V(1,.538,.182);
    sea+=V(.126,.213,.264)*caustic;
    sea+=gold*(.136f*scatter+.672f*path)*(.31f+.734f*rays);
    sea+=gold*(.245f*scatter+2.29f*path)*sm(.517,.864,wave+.155f*micro);
    sea+=gold*path*sm(.572,.781,ripple+.17f*swell)*1.028f;
    sea=mix(sea,V(.44,.533,.569)+gold*(.466f*path+.232f*scatter),horizon*.972f);
    return sea;
}
inline float3 sail(Scene g,float3 ray,float3 col){
    float z=-53.821f;
    float3 h=g.eye+ray*((z-g.eye.z)/ray.z);
    float2 q=Q(h.x+g.dist+13.664f-.312f*g.t,h.y+1.37f-.078f*sin(g.t*1.813f))/.718f;
    if(fabs(q.x)>3.74f||q.y>4.6f||q.y<-.79f)return col;
    q.x-=.048f*q.y*sin(g.t*2.45f+.6f);
    float mask=1.f-sm(.01,.104,fabs(q.x+.136f));
    mask*=sm(.21,.306,q.y)*(1-sm(4.21,4.334,q.y));
    col=mix(col,V(.162,.125,.18),mask*.78f);
    int starboard=q.x>-.14f;
    float x=starboard?q.x+.14f:-q.x-.14f;
    float y=(q.y-.504f)/(starboard?3.21f:3.74f);
    float len=(starboard?1.273f:1.067f)*(1.f-y)+.076f*sin(PI*y);
    float cloth=sm(.011,.119,x)*(1.f-sm(len-.021f,len+.079f,x))*sm(-.016,.024,y);
    float3 canvas=mix(C(fbd08d),C(fffbdc),sat(1.31f*x+.56f*y));
    if(!starboard)canvas=mix(canvas,C(ed6240),lineBand(y-.21f,.061f,.013f));
    col=mix(col,canvas*canvas,.88f*cloth);
    float hull=1.f-sm(1.291f+.79f*q.y,1.436f+.79f*q.y,fabs(q.x));
    hull*=sm(-.089,.039,q.y)*(1.f-sm(.245,.387,q.y));
    col=mix(col,V(.102,.146,.189),hull*.873f);
    float wake=bell((q.y+.066f)*9.72f)*bell((q.x+.918f)*.517f);
    return mix(col,V(.855,.902,.876),wake*.68f);
}
inline float3 coast(Scene g,float3 ray,global const uint *shadow){
    float3 sun=unit(V(.313,.029,-1));
    float3 face=g.eye+ray*((-1.615f-g.eye.z)/ray.z);
    if(face.y<0.f)return promenade(g,g.eye+ray*(-g.eye.y/ray.y),shadow);
    if(face.y<.59f)return stone(g,face,0);
    if(ray.y<-.001f){
        float3 spot=g.eye+ray*((.59f-g.eye.y)/ray.y);
        if(spot.z> -2.184f)return stone(g,spot,1);
    }
    float3 bg;
    if(ray.y<-.00035f)bg=water(g,g.eye+ray*((-1.37f-g.eye.y)/ray.y),ray,sun);
    else bg=skyColor(ray,sun,g.t);
    float warm=exp(-fabs(ray.x-sun.x)*4.77f);
    if(ray.y<.137f&&ray.y>-.061f){
        bg=island(g,ray,149.15f,bg,warm);
        bg=island(g,ray,86.84f,bg,warm);
    }
    return sail(g,ray,bg);
}
// An impact with a moving front along the wall. The first particles form
// the translucent body of the wave, then white foam, atomised mist and
// isolated droplets. Integer optical accumulators keep deposits reproducible.
kernel void surge(global const Scene *sp,global uint *air){
    Scene g=*sp;
    if(g.t<2.697f||g.t>4.727f)return;
    uint id=get_global_id(0);
    float3 r=hash3(3*id+402),s=hash3(3*id+1801),v=hash3(3*id+7711);
    int layer=id<4096?0:id<15872?1:id<18752?2:3;
    uint jet=id%127u;
    float3 seed=hash3(jet+8321);
    float3 fine=hash3(jet+5311);
    float lane=2.f*seed.x-1.f;
    float crest=.831f+.112f*cos(9.f*lane+.764f)+.098f*seed.y;
    float dt=g.t-2.914f-.133f*seed.z-.029f*lane+.048f*(s.z-.5f);
    if(layer==3)dt-=.109f*(r.z-.49f);
    if(dt<=0.f)return;
    float dx=.39f*(fine.x-.5f)+1.852f*lane;
    float launch=(6.053f+3.646f*fine.y)*crest;
    float drift=2.247f+3.253f*lane+1.482f*(fine.z-.5f);
    if(layer==3){
        launch+=3.272f*(s.x-.227f);
        drift+=3.91f*(r.x-.439f);
    }
    float gravity=8.96f;
    float h=launch*dt-gravity*dt*dt;
    if(h<-.06f)return;
    float u=r.x;
    if(layer==1)u=1.f-r.y*r.y;
    if(layer==2)u=.146f+.968f*r.x;
    if(layer==3)u=.718f+.371f*r.y;
    float arc=drift*dt*powr(max(.0001f,u),1.48f);
    float fuzz=layer==2?.436f:layer==1?.236f:.091f;
    float3 center=V(RAD*TAU*5.16f-g.dist+1.492f+dx+arc,.194+h*u,-2.732+.395*seed.z);
    center+=fuzz*(v-.5f)+V(.077*sin(11*u+lane*8),.119*sin(4*u+23*lane),.282*dt);
    if(center.y<.36f)return;
    float3 projection=viewPoint(g,center);
    if(projection.x < -g.dims.y*.12f||projection.x>g.dims.x+.12f*g.dims.y)return;
    float3 ray=unit(center-g.eye);
    float warm=exp(-length(ray-unit(V(.313,.029,-1)))*5.46f);
    float light=.371f+.402f*fine.z+.259f*seed.z;
    float radius,opacity;
    float3 tint;
    if(layer==0){
        radius=.102f*(1.27f-.604f*u)*(.79f+.44f*s.x);
        opacity=.197f;
        tint=mix(V(.046,.311,.406),V(.584,.822,.921),sat(.618f*u+.49f*light-.32f));
        tint+=warm*V(.912,.49,.135);
    }else if(layer==1){
        radius=.012f+.041f*s.x*s.x;
        opacity=.299f+.373f*r.z;
        tint=V(.689,.949,1.07)*(.55f+.52f*light+.264f*u)+V(1.476,.871,.361)*warm;
    }else if(layer==2){
        radius=.039f+.078f*r.y;
        opacity=.028f;
        tint=V(.827,.988,1.156)+V(.846,.567,.19)*warm;
    }else{
        radius=.0024f+.0212f*powr(s.y,5.f);
        opacity=.55f+1.355f*s.x;
        tint=V(.646,.904,1.083)+V(1.79,1.09,.324)*warm;
    }
    opacity*=sm(.39,.671,center.y);
    float scale=g.focal*projection.z;
    float rad=max(.762f,radius*scale);
    opacity*=min(1.f,sq(radius*scale/rad));
    float2 motion=Q(drift,-launch+2*gravity*dt);
    float2 orient=norm2(motion);
    float aspect=layer==3?1.f+min(3.76f,length(motion)*.00164f*scale/rad):1.f;
    float2 bound=rad*(1.f+(aspect-1.f)*fabs(orient));
    int2 lo=max((int2)0,convert_int2_rtn(projection.xy-bound)),hi=min(g.dims.xy-1,convert_int2_rtn(projection.xy+bound));
    for(int y=lo.y;y<=hi.y;y++)for(int x=lo.x;x<=hi.x;x++){
        float2 d=(Q(x+.5,y+.5)-projection.xy)/rad;
        d-=orient*dot(orient,d)*(1.f-1.f/aspect);
        float r2=dot(d,d);
        if(r2>1.f)continue;
        float falloff=1.f-r2;
        float density=opacity*falloff;
        float3 col=tint*(1.01f+.32f*d.x-.244f*d.y);
        if(layer==3){
            density=opacity*(1.f-sm(.49,1,r2));
            float sparkle=bell((d.x-.361f)*3.91f)*bell((d.y+.424f)*4.23f);
            col=tint*(.571f+.81f*r2)+V(2.87,2.46,1.88)*sparkle;
        }else if(layer==2)density*=falloff;
        int key=4*(x+g.dims.x*y);
        uint4 deposit=convert_uint4_sat_rte((float4)(col,1)*density*32768.f);
        atomic_add(air+key,deposit.x);
        atomic_add(air+key+1,deposit.y);
        atomic_add(air+key+2,deposit.z);
        atomic_add(air+key+3,deposit.w);
    }
}
