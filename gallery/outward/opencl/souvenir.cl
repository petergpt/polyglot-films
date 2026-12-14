// Airmail from the slipway. Samples are integrated in linear light with
// associated alpha. The final development step returns straight RGBA.
#define APERTURE .009f
#define LENS_SAMPLES 12
inline v4 scene(v2 uv,float f,v2 lens){
    Pose p=pose(f);
    v3 center=C(p.aimX,p.aimY,0);
    v3 o=center+rx((v3)(lens,p.dist),-p.tilt);
    v3 ray=normalize(C(uv.x,uv.y,-p.lens));
    ray=normalize(rx(ray-(v3)(lens/(p.dist-.173f),0.f),-p.tilt));
    v3 c=shore(ray,f);
    float nearest=INF;
    if(ray.y<-.0001f){
        float floorD=-o.y/ray.y;
        v3 hit=o+ray*floorD;
        if(hit.z>-3.74f){
            nearest=floorD;
            c=teak(hit.xz,f);
        }
    }
    v3 tint=0.f;
    float t=letter(o,ray,f,&tint);
    if(t<nearest){nearest=t;c=tint;}
    t=blossom(o,ray,f,&tint);
    if(t<nearest){nearest=t;c=tint;}
    t=parasol(o,ray,f,&tint);
    if(t<nearest){nearest=t;c=tint;}
    t=garnish(o,ray,f,&tint);
    if(t<nearest){nearest=t;c=tint;}
    float transmission=0.f,a=0.f;
    t=frozen(o,ray,p,&tint,&a);
    if(t<nearest){nearest=t;c=tint;transmission=a;}
    if(transmission==0.f){
        t=sheet(o,ray,f,nearest,&tint);
        if(t<nearest){nearest=t;c=tint;}
        drink(o,ray,f,&nearest,&c);
        spray(o,ray,f,nearest,&c);
    }
    float opacity=sat(1.f-transmission);
    c=fmin(fmax(c,0.f),20.f);
    return (v4)(c*opacity,opacity);
}
__kernel void expose(__global v4 *hdr,int frame){
    int x=get_global_id(0),y=get_global_id(1),w=get_global_size(0),h=get_global_size(1);
    float pixel=2.f/h;
    v2 uv=V(x+.5f-w*.5f,h*.5f-y-.5f)*pixel;
    float noise=h2(V(x,y)),angle=TAU*noise;
    v4 accum=0.f;
    for(int i=0;i<LENS_SAMPLES;i++){
        float s=(i+.5f)/LENS_SAMPLES;
        v2 aa=V(s,frac(i*.5833333333333f+.0416666666667f))-.5f;
        v2 lens=dir(angle+2.39996323f*i)*sqrt(s)*APERTURE*blur(6.f,18.f,frame);
        accum+=scene(uv+aa*pixel,frame+(s-.5f)*.387f,lens);
    }
    hdr[y*w+x]=accum/(float)LENS_SAMPLES;
}
inline v3 developColor(v3 x){
    v3 y=x*(2.04f*x+.068f)/(x*(2.06f*x+.509f)+.136f);
    return pow(sat(y), (v3)(1.f/2.2f));
}
__kernel void develop(__global const v4 *hdr,__global uchar4 *out,int frame){
    int x=get_global_id(0),y=get_global_id(1),w=get_global_size(0),h=get_global_size(1),i=y*w+x;
    v4 color=hdr[i];
    float noise=h2(V(x+73,y));
    v2 uv=V(x+.5f-w*.5f,h*.5f-y-.5f)*2.f/h;
    v3 glow=0.f;
    for(int j=0;j<21;j++){
        float r=(j+.5f)/21.f;
        v2 offset=dir(2.39996323f*j+TAU*noise)*(.721f+r*r*.0481f*h);
        int xx=clamp(x+(int)rint(offset.x),0,w-1),yy=clamp(y+(int)rint(offset.y),0,h-1);
        v3 p=hdr[yy*w+xx].xyz;
        glow+=fmin(p,7.f)*blur(.55f,1.771f,vmax(p));
    }
    v3 li=color.xyz/fmax(.001f,color.w)+.0034f*glow*C(1.13f,.904f,.791f);
    li*=.816f/(1.f+.139f*dot(uv,uv));
    v3 image=developColor(li)+.009f*(noise-.5f);
    float alpha=color.w;
    Pose m=pose(frame);
    v2 q=rot(uv-V((m.tx-.5f)*2.f*w/h,(.5f-m.ty)*2.f),m.degrees*(PI/180.f));
    float inside=fmin(m.scale-fabs(q.y),m.scale*w/h-fabs(q.x));
    if(frame>=47||inside<.0001f)alpha=1.f;
    out[i]=convert_uchar4_sat_rte((v4)(image,alpha)*255.f);
}
