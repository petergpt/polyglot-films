#line 1 "light.cl"
// Short-range ambient occlusion reconstructed with the true camera rays.
// Neighbour taps use view-space radii to remain stable at proof resolution.
inline float occlusion(Scene g,global const uint *depth,float2 xy,float3 p,float3 n){
    float reach=g.focal/dot(p-g.eye,g.aim);
    float occ=0.f;
    for(int j=0;j<28;j++){
        float v=(j+.6f)/28.f;
        float a=2.39996f*j;
        float2 tap=xy+Q(cos(a),sin(a))*max(1.09f,reach*(.004f+.168f*v*v));
        int2 pixel=convert_int2_rtn(tap);
        if(all(pixel>=0)&&all(pixel<g.dims.xy)){
            float z=as_float(depth[4*(pixel.x+pixel.y*g.dims.x)+j%4]);
            if(z>0){
                float2 screen=(convert_float2(pixel)+Q(offX[j%4],offY[j%4])-.5f*convert_float2(g.dims.xy))/g.focal;
                float3 step=g.eye-p+(g.aim+screen.x*g.right-screen.y*g.up)/z;
                float d=length(step);
                occ+=sat((dot(step,n)-.0011f)/(d+.00048f)-.052f)*(1.f-sm(.055,.255,d));
            }
        }
    }
    return max(.24f,1.f-occ*.076f);
}
inline float3 specMap(float3 r,float3 l){
    float z=sm(-.12,.13,r.y);
    float3 col=mix(V(.45,.191,.085)*(1.f-.742f*fabs(r.y)),V(.268,.52,.914)*(1.04f-.64f*sat(r.y)),z);
    float stripe=1.f-sm(.036,.098,fabs(r.y-.14f-.055f*r.x));
    col+=V(1.615,1.32,.85)*stripe;
    col+=V(.86,.96,1.42)*bell((r.y-.73f-.21f*r.x)/.13f);
    col+=V(.625,.352,.173)*bell((r.y+.65f+.115f*r.x)/.08f);
    col+=V(6.2,4.1,2.1)*powr(max(.00001f,dot(r,l)),91.f);
    return col;
}
inline float3 shade(Scene g,Surface s,float3 p,float3 n,float2 uv,float3 v,global const uint *shadow,float ao){
    int m=s.kind.y;
    float3 c=s.color.xyz;
    float rim=sq(1.f-sat(dot(n,v)));
    float angle=TAU*uv.x,t=uv.y,u=cos(angle);
    float gloss=.012f,rough=45.f;
    float transmission=0.f;
    float3 secondary=O;
    int feather=m==FEATHER||m==QUILL;
    if(m==SPOKE){
        float3 dir=unit(s.d.xyz-s.a.xyz);
        float haze=sin(2.78f*dot(dir,g.sun)+.37f*t);
        return c*c*(.57f+.13f*haze+.11f*sat(n.y)+.037f*sat(n.x))*(.536f+.464f*ao);
    }
    if(m==DOWN){
        float2 fiber=Q(uv.x*381.f+4.f*sin(t*23.f),t*53.f);
        float ridges=noise(fiber)-.5f;
        c+=ridges*.031f;
        c*=1.f-.05f*noise(fiber*.135f);
        n=unit(n+.056f*ridges*g.right);
        transmission=.173f;
    }
    if(feather){
        float3 along=tangent(s.a.xyz,s.b.xyz,s.c.xyz,s.d.xyz,t);
        float edge=fabs(u);
        float wave=sin(21.f*t+s.idx.z);
        float splay=uv.y-.133f*edge+.017f*u*wave;
        float ridge=noise(Q(167.f*splay,3.f*edge))-.5f;
        float hairs=sin(PI*289.f*splay+2.379f*ridge);
        float hue=noise(Q(43.f*splay,1.54f*u))-.5f;
        float shaft=(1.f-sm(.014,.061,edge))*(1.f-sm(.63,1,t));
        c*=1.f+.06f*ridge+.052f*hue-.043f*sq(edge)+.008f*hairs;
        n=unit(n+along*(.133f*ridge+.107f*hue+.018f*hairs)+unit(cross(along,n))*.086f*shaft);
        c=mix(c,m==QUILL?C(9b8067):C(ffeaca),shaft*.51f);
        if(m==QUILL){
            c+=V(.065,.104,.109)*rim+.036f*powr(edge,4.f);
            gloss=.077f;rough=15.f;
            transmission=.026f;
        }else transmission=.208f;
    }
    if(m==POUCH){
        float fold=sin(17.f*angle+2.f*sin(t*4.9f)-1.315f*t);
        float vein=noise(Q(uv.x*196.f,t*14.f))-.5f;
        float fiber=sin(137.f*angle+5.f*sin(11.4f*t)+3.1f*vein);
        float pores=noise(Q(284.f*uv.x,t*458.f))-.5f;
        float red=sm(.768,.991,noise(Q(uv.x*67.f+1.08f*sin(t*9.4f),t*5.1f)));
        c=mix(C(f65a27),C(ffa322),sat(.23f+1.03f*t+.119f*fold-.375f*sin(angle)));
        c+=V(.031,.041,.017)*(vein+.73f*pores+.211f*fiber)-V(.016,.118,.113)*red;
        float3 along=tangent(s.a.xyz,s.b.xyz,s.c.xyz,s.d.xyz,t);
        n=unit(n+cross(n,along)*(.038f*fold+.035f*vein+.011f*fiber));
        transmission=.426f;
        secondary=V(.351,.067,.005)*(.6f+.49f*sin(angle)+.22f*fold);
        gloss=.043f;rough=26.f;
    }
    if(m==BILL||m==SKIN){
        if(m==BILL&&s.kind.x==MUZZLE){
            float stripe=sin(48*angle+3*t);
            c=mix(C(fb7518),C(ffce37),sat(.54f-.375f*sin(angle)+.063f*stripe-.45f*sm(.72,.99,t)));
            c*=.971f+.048f*noise(Q(185.f*uv.x,9.f*t));
        }
        transmission=m==SKIN?.097f:.195f;
        gloss=m==SKIN?.028f:.073f;
        rough=m==SKIN?32.f:84.f;
    }
    if(m==LACQUER){
        gloss=.098f;rough=121.f;
        c=mix(c,C(ff5830),.292f*sat(n.y));
    }
    if(m==STEEL||m==BRASS){gloss=.68f;rough=241.f;}
    if(m==RUBBER){
        gloss=.015f;rough=18.f;
        if(s.kind.x==HOOP){
            float tread=sin(361.f*t*PI+3.47f*fabs(sin(angle)));
            c*=.946f+.153f*tread;
            n=unit(n+.062f*tread*V(cos(TAU*t),sin(TAU*t),0));
        }
    }
    if(m==LEATHER){c*=.944f+.112f*noise(uv*113.f);gloss=.061f;}
    if(m==IRIS){
        float lat=(t-.5f)*PI;
        float2 onEye=Q(sin(lat),cos(angle)*cos(lat));
        float2 q=onEye-s.g.xy;
        float r=length(q),a=atan2(q.y,q.x);
        float depth=sat((r-s.g.w)/(s.g.z-s.g.w));
        float iris=1.f-sm(s.g.z-.012f,s.g.z+.004f,r);
        float pupil=1.f-sm(s.g.w-.009f,s.g.w+.009f,r);
        float freckle=noise(Q(a*39.f,sin(a*23.3f)+.89f*r));
        float3 green=mix(C(0e4850),C(34d2b1),sat(.275f-.84f*q.y+.534f*freckle));
        green=mix(green,C(11272e),sm(.586,.923,depth));
        green=mix(green,C(10111a),pupil);
        c=mix(c,green,iris);
        secondary=V(.019,.04,.069)*sm(.051,.62,onEye.y);
        float glint=1.f-sm(.147,.17,length(onEye-Q(.346,.414)));
        glint+=1.f-sm(.057,.069,length(onEye-Q(.092,.275)));
        glint+=.72f*(1.f-sm(.037,.048,length(onEye-Q(.46,-.372))));
        secondary+=V(2.424,2.767,2.961)*glint;
        gloss=.014f;
    }
    if(m==GLASS){
        gloss=.194f;
        secondary=c*c*(.336f+.712f*sq(sat(dot(v,n))))*(.79f+.21f*cos(67*angle));
    }
    if(m==ENAMEL)gloss=.028f;
    float nv=sat(dot(n,v)),nl=dot(g.sun,n);
    float sun=sunlit(g,shadow,p,nl,m==DOWN||feather?3.4f:2.25f);
    if(feather)transmission*=.44f+.56f*sm(.01,.34,nv);
    float3 reflected=n*(2.f*nv)-v;
    float3 sky=V(.402,.569,.843)*(.593f+.325f*n.y);
    float3 bounce=V(.768,.498,.408)*(.277f-.159f*n.y);
    float soft=sq(sat(dot(n,V(-.458,.608,.647))*.821f+.179f));
    float3 fill=V(.468,.509,.531)*soft;
    float3 diffuse=(sky+bounce+fill)*ao;
    float wrap=transmission+.047f;
    float direct=sat((nl+wrap)/(1.f+wrap));
    float3 warm=V(1.947,1.105,.508);
    float bright=direct+.48f*transmission;
    diffuse+=warm*bright*sun;
    diffuse+=V(1.6,.896,.419)*(sun*.85f+.15f)*transmission*rim;
    diffuse+=V(.121,.189,.29)*rim*(feather?.31f:.8f);
    float3 dye=c*c;
    if(m==STEEL||m==BRASS){
        float3 ref=specMap(reflected,g.sun);
        float3 tint=m==BRASS?mix(dye,V(1,.604,.194),.45f):dye;
        return tint*(ref*(.85f+.42f*rim)*(.61f+.39f*sun)+diffuse*.295f)*(.16f+.84f*ao);
    }
    if(feather)diffuse*=.824f+.176f*sm(.035,.394,nv);
    float3 result=diffuse*dye+secondary*(.669f+.331f*ao);
    float fresnel=gloss*(1.f+(feather?.88f:2.84f)*rim);
    float spec=powr(max(.00001f,dot(n,unit(g.sun+v))),rough);
    float broad=powr(max(.00001f,dot(n,unit(V(-.26,.66,.74)+v))),rough*.68f);
    result+=warm*spec*gloss*(m==LACQUER?13.f:4.f)*sun;
    result+=V(.93,1,1.14)*broad*gloss*1.18f*ao;
    result+=specMap(reflected,g.sun)*fresnel*(.21f+.79f*ao)*.615f;
    return result;
}
kernel void beauty(global const Scene *sp,global const Surface *surfs,global const Vertex *verts,global const int4 *tris,
                   global const uint *shadow,global const uint *depth,global const uint *index,global float4 *film){
    Scene g=*sp;
    int i=get_global_id(0);if(i>=g.dims.x*g.dims.y)return;
    float2 xy=Q(i%g.dims.x,i/g.dims.x);
    float3 ray=rayAt(g,xy+.5f);
    float3 col=O;
    uint4 ids=vload4(i,index);
    int misses=0,wire=0;float proximity=1.f,prior=0.f;
    for(int j=0;j<4;j++){
        uint id=ids[j];
        if(id==0xffffffffu){misses++;continue;}
        int4 f=tris[id];
        Vertex a=verts[f.x],b=verts[f.y],c=verts[f.z];
        float2 center=xy+Q(offX[j],offY[j]);
        float2 e=b.v.xy-a.v.xy,q=c.v.xy-a.v.xy,d=center-a.v.xy;
        float x=det2(d,q)/det2(e,q),y=det2(e,d)/det2(e,q);
        float3 w=V(1-x-y,x,y)*V(a.v.z,b.v.z,c.v.z);
        w=w/(w.x+w.y+w.z);
        float3 p=a.p.xyz*w.x+b.p.xyz*w.y+c.p.xyz*w.z;
        float3 n=unit(a.n.xyz*w.x+b.n.xyz*w.y+c.n.xyz*w.z);
        if(dot(n,ray)>0)n=-n;
        float2 uv=Q(dot(w,V(a.p.w,b.p.w,c.p.w)),dot(w,V(a.v.w,b.v.w,c.v.w)));
        float z=as_float(depth[4*i+j]);
        if(fabs(prior-z)>.000473f){proximity=occlusion(g,depth,center,p,n);prior=z;}
        wire|=surfs[f.w].kind.y==SPOKE;
        col+=shade(g,surfs[f.w],p,n,uv,-ray,shadow,proximity);
    }
    float optics=0.f;
    if(misses>0){
        float3 coastColor=coast(g,ray,shadow);
        float4 spray=convert_float4(as_uint4(film[i]))*(1.f/32768.f);
        if(spray.w>0.f)coastColor=mix(coastColor,spray.xyz/spray.w,1.f-exp(-spray.w));
        if(misses==4){
            float y=g.eye.y+ray.y*((-1.615f-g.eye.z)/ray.z);
            optics=spray.w>.26f?2.f:y<0.f?3.f:y<.626f?4.f:1.f;
        }
        col+=misses*coastColor;
    }
    film[i]=(float4)(col*.25f,wire?-1.f:optics);
}
// A short exposure for the ground, far-focus falloff and restrained glare.
// Each tap comes from the current native frame. The subject mask keeps the
// white profile crisp against the blurred moving water.
kernel void print(global const Scene *sp,global const float4 *film,global uchar *rgb){
    int i=get_global_id(0);
    int2 size=sp->dims.xy;
    if(i>=size.x*size.y)return;
    int2 pixel=(int2)(i%size.x,i/size.x);
    float2 uv=(convert_float2(pixel)+.5f)/convert_float2(size)-.5f;
    float4 src=film[i];
    float3 c=src.xyz;
    if(src.w<0.f){
        float3 average=O;
        for(int j=-1;j<=1;j++)for(int k=-1;k<=1;k++){
            int2 tap=clamp(pixel+(int2)(j,k),(int2)0,size-1);
            float4 sample0=film[tap.x+tap.y*size.x];
            average+=sample0.w<0.f?sample0.xyz:c;
        }
        c=mix(c,average/9.f,.719f);
    }
    if(src.w>.5f){
        float2 radius=src.w==1.f?Q(1.414f,1.f)*(.844f+size.y*.00168f):
                      src.w==2.f?Q(1.21f,.83f)*(.381f+size.y*.00051f):
                      src.w==3.f?Q(.426f+.0034f*size.y,.38f+.00044f*size.y):
                                  Q(.42f+.0025f*size.y,.281f+.00046f*size.y);
        float w=1.f;
        for(int j=0;j<24;j++){
            float phi=2.39996f*j,r=(j+.5f)/24.f;
            float2 tap=Q(cos(phi),sin(phi))*sqrt(r)*radius;
            int2 n=clamp(pixel+convert_int2_rte(tap),(int2)0,size-1);
            float4 col=film[n.x+n.y*size.x];
            float a=col.w>.5f?(1.f-r*.817f):0.f;
            c+=col.xyz*a;w+=a;
        }
        c/=w;
    }
    float3 glow=O;
    for(int j=0;j<20;j++){
        float phi=2.39996f*j;
        float r=(j+.91f)/20.f;
        float2 shift=Q(cos(phi),sin(phi))*(.61f+size.y*(.00278f+.017f*r)*r);
        int2 n=clamp(pixel+convert_int2_rte(shift),(int2)0,size-1);
        float3 tap=film[n.x+n.y*size.x].xyz;
        glow+=max(O,tap-.97f)*(.011f-.006f*r);
    }
    glow*=.12f+.827f*sm(.084,.493,max(c.y,c.z));
    float3 x=(c+glow*V(1,.816,.654))*(1.04f-.336f*dot(uv,uv));
    float3 code=sqrt(sat(min(x,(float3)(.733f))+.267f*(1.f-exp(-max(O,x-.733f)/.267f))));
    code+=.0031f*(hash(i)-.5f);
    vstore3(convert_uchar3_sat_rte(code*255.f),i,rgb);
}
