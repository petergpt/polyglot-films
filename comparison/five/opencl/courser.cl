// Courser
// Each thread traces one span of a hair over a moving skeletal landmark or muscle.
// The four light planes are accumulated as fixed-point integers, independent of thread order.
// dispatch night 0 0
// dispatch weave 3552 56
// dispatch sparks 448 1
// dispatch expose 0 0
// dispatch flare 0 0
// dispatch track 0 0
#define GROUND .310f
#define RATE 1.681f
#define OFFSET .772f
#define STEP .193f
float2 bz(float2 a,float2 b,float2 c,float2 d,float s){
    float v=1.f-s;
    return v*v*v*a+3.f*v*s*(v*b+s*c)+s*s*s*d;
}
float2 herm(float2 a,float2 b,float2 da,float2 db,float s,float duration){
    float u=sat(s/duration);return bz(a,a+da*(duration/3.f),b-db*(duration/3.f),b,u);
}
float stance(float t){return ss(2.53f,3.47f,t);}
float miles(float t){
    float a=sat((t-2.53f)/.94f);
    return RATE*(1.644f*t+.401f*(.94f*a*a*a*(1.f-.5f*a)+fmax(0.f,t-3.47f)));
}
float stride(float t){return 1.644f+.401f*stance(t);}
float gallop(float t){return RATE*t+OFFSET;}
float2 hinge(float2 a,float2 b,float l,float r,float bend){
    float2 axis=b-a;float d=fmax(.0001f,length(axis));
    float h=(l*l-r*r+d*d)/(2.f*d);
    float k=sqrt(fmax(0.f,l*l-h*h));
    return a+axis*clamp(h/d,.24f,.73f)-perp(axis)*(bend*k/d);
}
float beat(float leg){return leg<.5f?0.f:leg<1.5f?.131f:leg<2.5f?.337f:.475f;}
float legLand(int leg,float t){
    float lead=(leg&1)?.030f:-.018f;
    return ((leg<2)?-.234f:.211f)+.102f*stride(t)+lead;
}
typedef struct {float2 hip,skull,fore; float neck,angle,tilt,reach,theta;} Horse;
float2 spine(float2 p,Horse h){return rot(p,h.tilt)+h.hip;}
Horse carriage(float t){
    float g=gallop(t)*TAU;
    float flight=cos(g+.76f);
    Horse h;
    h.tilt=-.077f*sin(g-.08f);
    h.hip=V2(.005f*sin(g-.32f),-.016f-.029f*flight-.007f*cos(2.f*g-.18f));
    h.theta=g;
    h.reach=stance(t);
    h.skull=spine(V2(.448f+.013f*sin(g+.26f)+.034f*h.reach,-.274f-.017f*sin(g+1.82f)+.010f*h.reach),h);
    h.angle=.70f+.097f*sin(g+.8f)+h.tilt-.055f*h.reach;
    h.fore=spine(V2(.239f,-.091f),h);
    h.neck=sin(g+.30f);
    return h;
}
typedef struct { float2 root,j1,j2,ankle,toe; float tilt; } Leg;
Leg runningLeg(int leg,Horse h,float t){
    bool hind=leg<2;
    float u=fpart(gallop(t)-beat(leg));
    float start=t-u/RATE;
    float x0=legLand(leg,start),x1=legLand(leg,start+1.f/RATE);
    float2 back=V2(x0+miles(start)-miles(start+STEP/RATE),GROUND);
    float2 startVel=V2(-stride(start+STEP/RATE),0.f),endVel=V2(-stride(start+1.f/RATE),0.f);
    float2 foot;
    float pitch=0.f,esc=stance(t);
    float lead=(leg&1)?.018f:-.016f;
    if(u<STEP) foot=V2(x0+miles(start)-miles(t),GROUND);
    else if(hind){
        float2 out=V2(-.595f-.063f*esc+lead,.207f-.023f*esc);
        float2 backSweep=V2(-.476f+lead,.095f);
        float2 tuck=V2(-.228f+lead,.116f);
        float2 fwd=V2(-.005f+lead+.037f*esc,.189f);
        if(u<.341f)foot=herm(back,out,startVel,V2(-.14f,-.99f),u-STEP,.341f-STEP);
        else if(u<.492f)foot=herm(out,backSweep,V2(-.14f,-.99f),V2(1.52f,-.16f),u-.341f,.151f);
        else if(u<.668f)foot=herm(backSweep,tuck,V2(1.52f,-.16f),V2(1.54f,.22f),u-.492f,.176f);
        else if(u<.868f)foot=herm(tuck,fwd,V2(1.54f,.22f),V2(.38f,.9f),u-.668f,.20f);
        else foot=herm(fwd,V2(x1,GROUND),V2(.38f,.9f),endVel,u-.868f,.132f);
        pitch=1.06f*ss(STEP,.36f,u)*(1.f-ss(.43f,.84f,u))-.145f*ss(.78f,.87f,u)*(1.f-ss(.88f,1.f,u));
    }else{
        float2 pull=V2(-.093f-.029f*esc+lead,.241f);
        float2 fold=V2(.038f+lead,.112f);
        float2 up=V2(.247f+lead,.112f);
        float2 out=V2(.561f+.065f*esc+lead,.182f);
        if(u<.307f)foot=herm(back,pull,startVel,V2(-.18f,-1.12f),u-STEP,.307f-STEP);
        else if(u<.455f)foot=herm(pull,fold,V2(-.18f,-1.12f),V2(1.25f,-.55f),u-.307f,.148f);
        else if(u<.578f)foot=herm(fold,up,V2(1.25f,-.55f),V2(1.95f,.27f),u-.455f,.123f);
        else if(u<.808f)foot=herm(up,out,V2(1.95f,.27f),V2(.08f,.65f),u-.578f,.23f);
        else foot=herm(out,V2(x1,GROUND),V2(.08f,.65f),endVel,u-.808f,.192f);
        pitch=1.36f*ss(STEP,.38f,u)*(1.f-ss(.51f,.77f,u))-.39f*ss(.595f,.81f,u)*(1.f-ss(.81f,1.f,u));
    }
    Leg l;
    l.toe=foot;
    l.tilt=pitch;
    l.ankle=foot+rot(V2(-.022f,-.053f),pitch);
    if(hind){
        l.root=spine(V2(-.228f-.014f*sin(TAU*u),-.126f),h);
        float ang=.27f-.53f*ss(0.f,.18f,u)-.73f*ss(.15f,.34f,u)*(1.f-ss(.43f,.636f,u))+.96f*ss(.462f,.74f,u)-.43f*ss(.86f,1.f,u);
        l.j2=l.ankle-V2(.139f*sin(ang),.139f*cos(ang));
        l.j1=hinge(l.root,l.j2,.167f,.159f,1.f);
        float femur=atan2(l.j1.y-l.root.y,l.j1.x-l.root.x);
        l.j1=l.root+length(l.j1-l.root)*rot(V2(1,0),clamp(femur,.50f,1.83f));
    }else{
        l.root=h.fore+V2(.019f*cos(TAU*(u+.09f)),.011f*sin(TAU*u));
        float ang=clamp((l.ankle.x-l.root.x)*2.03f-.402f,-1.35f,.55f);
        l.j1=l.root+.116f*V2(sin(ang),cos(ang));
        l.j2=hinge(l.j1,l.ankle,.153f,.15f,1.f);
        float radius=atan2(l.j2.y-l.j1.y,l.j2.x-l.j1.x);
        l.j2=l.j1+length(l.j2-l.j1)*rot(V2(1,0),clamp(radius,-.28f,2.72f));
    }
    return l;
}
float profile(float s,float u,float r){
    return sat(u+.041f*sin(s*8.f+u*15.f+3.f*r)*sin(PI*u)+.005f*sin(19.f*s+7.f*r));
}
float2 muscle(float2 a,float2 b,float w0,float w1,float peak,float s,float u,float r){
    float2 d=b-a;float2 n=normalize(perp(d)+1.e-8f);
    float width=mix(w0,w1,s)+peak*sin(s*PI);
    return mix(a,b,s)+n*(2.f*profile(s,u,r)-1.f)*width;
}
float2 legFibre(Leg l,bool hind,int n,float s,float u,float r){
    if(n<71){
        float2 a=l.root+V2(.012f-.025f*r,-.031f);
        return muscle(a,l.j1,hind?.103f:.061f,hind?.034f:.032f,.014f,s,u,r);
    }
    if(n<116) return muscle(l.j1,l.j2,hind?.038f:.032f,.0161f,.006f,s,u,r);
    if(n<151) return muscle(l.j2,l.ankle,.0136f,.0126f,-.0038f,s,u,r);
    if(n<171) return muscle(l.ankle,l.toe+rot(V2(-.006f,-.018f),l.tilt),.0143f,.0115f,-.003f,s,u,r);
    if(n<201){
        float2 a=bz(V2(-.027f,-.001f),V2(-.022f,-.017f),V2(-.024f,-.032f),V2(-.009f,-.033f),s);
        float2 b=bz(V2(.031f,.0f),V2(.027f,-.015f),V2(.006f,-.029f),V2(-.009f,-.033f),s);
        return l.toe+rot(mix(a,b,u),l.tilt);
    }
    float2 pt=n<215?l.j1:(n<224?l.j2:l.ankle);
    float2 size=n<215?V2(.032f,.033f):(n<224?V2(.017f,.021f):V2(.014f,.017f));
    return pt+size*rot(V2(.76f+.24f*u,0.f),s*TAU);
}
// Rounded longitudinal tendons bridge the joints and extend up into the shoulder or rump.
float2 tendon(Leg l,bool hind,float s,float u,float r) {
    float w=2.f*u-1.f;
    float2 d=normalize(l.j1-l.root);
    float2 e=normalize(l.j2-l.j1);
    float2 f=normalize(l.ankle-l.j2);
    float2 g=normalize(l.toe-l.ankle);
    float2 a=l.root+w*perp(d)*(hind?.094f:.055f)-V2(.017f,.025f);
    float2 b=l.j1+w*normalize(perp(d+e))*(hind?.044f:.032f);
    float2 c=l.j2+w*normalize(perp(e+f))*.0165f;
    float2 end=l.ankle+w*normalize(perp(f+g))*.0126f;
    float2 foot=l.toe+rot(V2(-.005f-.016f*w,-.027f),l.tilt);
    if(s<.34f) return bz(a,a+d*.06f+perp(d)*.015f*w,b-.016f*(d+e),b,s/.34f);
    if(s<.63f) return bz(b,b+.019f*(d+e),c-.012f*(e+f)+perp(e)*w*.004f,c,(s-.34f)/.29f);
    if(s<.9f) return bz(c,c+.010f*(e+f),end-.018f*(f+g),end,(s-.63f)/.27f);
    return bz(end,end+.006f*(f+g),foot-g*.013f,foot,(s-.9f)/.1f);
}
float2 contouredHoof(Leg l,float s,float u){
    float k=.032f*(1.f-u)+.003f*u;
    return l.toe+rot(V2(mix(-.023f+.009f*(1.f-u),.031f-.025f*(1.f-u),s),-k-.002f*sin(PI*s)),l.tilt);
}
float2 headPoint(float2 p,Horse h){return h.skull+rot(p*1.087f,h.angle);}
float2 crown(float s,Horse h){
    return bz(spine(V2(.061f,-.185f),h),spine(V2(.255f,-.23f),h),h.skull+V2(-.151f,-.099f),headPoint(V2(-.014f,-.041f),h),s);
}
float2 bodyFibre(int n,float s,float u,float r,Horse h){
    float w=profile(s,u,r);
    float2 top,low;
    if(n<269){ // spine and barrel
        if(s<.5f){
            top=bz(V2(-.339f,-.123f),V2(-.334f,-.271f),V2(-.135f,-.197f),V2(-.029f,-.173f),s*2.f);
            low=bz(V2(-.339f,-.123f),V2(-.312f,-.055f),V2(-.166f,-.054f),V2(-.029f,.026f),s*2.f);
        }else{
            top=bz(V2(-.029f,-.173f),V2(.109f,-.167f),V2(.189f,-.285f),V2(.294f,-.101f),s*2.f-1.f);
            low=bz(V2(-.029f,.026f),V2(.120f,.068f),V2(.298f,.025f),V2(.294f,-.101f),s*2.f-1.f);
        }
        return spine(mix(top,low,w)+V2(0,.013f*sin(7.f*s+5.f*u)*sin(PI*w)),h);
    }
    if(n<394){ // sweeping croup
        float2 a=bz(V2(-.091f,-.198f),V2(-.284f,-.256f),V2(-.393f,-.169f),V2(-.286f,-.032f),s);
        float2 b=bz(V2(-.111f,-.172f),V2(-.186f,-.129f),V2(-.073f,-.088f),V2(-.176f,-.018f),s);
        return spine(mix(a,b,w),h);
    }
    if(n<478){ // scapula
        top=bz(V2(.09f,-.177f),V2(.143f,-.186f),V2(.122f,-.002f),V2(.218f,.018f),s);
        low=bz(V2(.145f,-.208f),V2(.289f,-.177f),V2(.348f,-.087f),V2(.248f,-.011f),s);
        return spine(mix(top,low,w),h);
    }
    if(n<690){
        top=crown(s,h);
        low=bz(spine(V2(.216f,.010f),h),spine(V2(.34f,-.037f),h),h.skull+V2(-.103f,.065f),headPoint(V2(.028f,.042f),h),s);
        return mix(top,low,w);
    }
    if(n<835){ // facial plane and nasal bridge
        top=bz(V2(-.047f,-.011f),V2(-.023f,-.091f),V2(.059f,-.035f),V2(.178f,-.027f),s);
        low=bz(V2(-.047f,-.011f),V2(-.051f,.145f),V2(.070f,.046f),V2(.171f,.033f),s);
        return headPoint(mix(top,low,w),h);
    }
    if(n<892){
        top=bz(V2(.132f,-.028f),V2(.170f,-.052f),V2(.206f,-.019f),V2(.193f,.017f),s);
        low=bz(V2(.139f,.027f),V2(.157f,.047f),V2(.183f,.052f),V2(.193f,.017f),s);
        return headPoint(mix(top,low,w),h);
    }
    if(n<950){
        bool far=n<921;
        float2 tip=far?V2(.023f,-.078f):V2(-.032f,-.067f+.007f*h.neck);
        float2 root=headPoint(far?V2(.000f,-.033f):V2(-.019f,-.031f),h);
        return root+mix(bz(V2(-.011f,.009f),V2(-.031f,-.029f),tip-V2(.014f,-.017f),tip,s),bz(V2(.015f,.009f),V2(.021f,-.014f),tip+V2(.007f,.022f),tip,s),w);
    }
    if(n<977){
        float2 pt=V2(.001f,.022f)+V2(.045f,.049f)*rot(V2(.7f+.3f*u,0.f),-.2f+3.33f*s);
        return headPoint(pt,h);
    }
    if(n<997)return headPoint(V2(.035f,-.018f)+V2(.014f,.007f)*rot(V2(.86f+.14f*u,0.f),s*TAU),h);
    if(n<1012)return headPoint(V2(.164f,-.012f)+V2(.013f,.008f)*rot(V2(.86f+.14f*u,0.f),s*TAU),h);
    return headPoint(bz(V2(.131f,.027f),V2(.154f,.018f+.002f*u),V2(.166f,.033f),V2(.195f,.025f),s),h);
}
float2 plume(int n,float s,float u,float r,Horse h,float t){
    float delay=TAU*RATE*s;
    if(n<246){
        float2 a=spine(V2(-.292f-.028f*r,-.168f+.044f*(u-.5f)),h);
        float len=.30f+.126f*r+.047f*cos(u*7.f)+.031f*h.reach;
        float wave=.036f*sin(h.theta-4.9f*s+1.75f*u)+.018f*sin(17.f*s-13.f*t+9.f*u);
        float fall=.080f+.145f*u+.054f*sin(8.f*u+.41f*t);
        float2 b=a+V2(-.129f,-.053f+u*.033f);
        float2 c=a+V2(-len*.63f,fall*.97f);
        float2 d=a+V2(-len,fall);
        return bz(a,b,c,d,s)+V2(.013f*sin(delay+4.f*u),wave+.009f*sin(31.f*s+11.f*u-t*9.f+r))*s;
    }
    float2 a=crown(.24f+.72f*u,h);
    float len=.118f+.177f*r+.028f*h.reach;
    float wave=.021f*sin(9.f*s-10.f*t+10.f*u)+.008f*sin(16.f*s+4.f*u-7.2f*t);
    return a+V2(-len*s,-.045f*sin(s*2.70f)+s*(wave+.030f*sin(h.theta-6.1f*s+u*4.f)+.071f*(r-.41f)+.010f*sin(4.4f*r+9.f*u)));
}
void lightLine(global float4* target,int W,int H,int layer,float2 a,float2 b,float radiance,float width){
    float2 center=.5f*V2(W,H);
    a=a*H+center;b=b*H+center;
    float radius=width*H;
    float softness=radius+.72f;
    int x0=max(0,(int)floor(fmin(a.x,b.x)-softness));
    int x1=min(W-1,(int)ceil(fmax(a.x,b.x)+softness));
    int y0=max(0,(int)floor(fmin(a.y,b.y)-softness));
    int y1=min(H-1,(int)ceil(fmax(a.y,b.y)+softness));
    float2 d=b-a;
    float len=length(d);float2 axis=d/fmax(.0001f,len);
    float energy=128.f*radiance*fmin(1.f,2.f*radius);
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
        float2 z=V2(x+.5f,y+.5f)-a;
        float w=fabs(dot(perp(axis),z)),a0=dot(axis,z);
        float coverage=sat(.5f+radius-w)*fmax(0.f,fmin(.5f,a0)-fmax(-.5f,a0-len));
        uint added=convert_uint_sat_rte(coverage*energy);
        if(added)atomic_add((volatile global uint*)target+4*(y*W+x)+layer,added);
    }
}
STAGE(night){ PIXEL; A[idx]=0.f; }
STAGE(weave){
    int n=get_global_id(0),j=get_global_id(1);
    int layer=1;
    float s=(float)j/56.f,ds=1.f/56.f;
    float u=hash(n+1314),r=hash(n+875),intensity=hash(n+5521);
    if(n%19==0)u=(n%2==0)?0.f:1.f;
    Horse h=carriage(t);
    float2 a,b;
    float width=.00071f;
    float amp=.27f+1.03f*pow(intensity,3.f);
    if(n<1024){
        a=bodyFibre(n,s,u,r,h);b=bodyFibre(n,s+ds,u,r,h);
        amp*=(.48f+.8f*sq(cos(9.f*s+7.f*u+1.0f*h.neck+5.f*r)))*(.68f+1.25f*pow(fabs(2.f*u-1.f),5.f));
        if(n>=977)layer=2;
        if(n>477)amp*=.90f;
        if(n>=269 && n<478) amp*=.81f*ss(0.f,.28f,s)*ss(1.f,.74f,s);
        if(n>=690 && n<892) amp*=1.17f;
        if(n>=950 && n<977) amp*=.45f;
        if(n>=977)amp*=1.4f;
    }else if(n<1792){
        n-=1024;
        if(n>=495)return;
        a=plume(n,s,u,r,h,t);b=plume(n,s+ds,u,r,h,t);
        float pulse=gaussian((t-3.f-(n<246?.24f:0.f)-s*.51f)/.155f);
        amp*=(.95f+1.36f*s)*(1.f-.81f*pow(s,4.f))*(1.f+4.65f*pulse);
        width=.00049f;
    }else if(n<2816){
        int leg=(n-1792)/256;
        int k=n%256;if(k>=235)return;
        Leg l=runningLeg(leg,h,t);
        a=legFibre(l,leg<2,k,s,u,r);b=legFibre(l,leg<2,k,s+ds,u,r);
        layer=(leg&1)?2:0;
        amp*=(k<71?1.18f:1.29f)*(.72f+.75f*pow(fabs(2.f*u-1.f),4.f));
        if(k>200)amp*=.31f;
        if(k<71)amp*=ss(0.f,.42f,s);
        width=.00076f;
    }else if(n<3328){
        int leg=(n-2816)/128;
        int k=n%128;
        Leg l=runningLeg(leg,h,t);
        if(k<92){
            a=tendon(l,leg<2,s,u,r);
            b=tendon(l,leg<2,s+ds,u,r);
            amp*=ss(0.f,.21f,s)*(.38f+.95f*pow(fabs(2.f*u-1.f),3.f))*(1.f-.45f*s);
        }else{
            a=contouredHoof(l,s,u);
            b=contouredHoof(l,s+ds,u);
            amp*=1.27f;
        }
        width=.00071f;
        layer=(leg&1)?2:0;
    }else{
        // Interwoven arcing fibres describe the changing rise of the rib cage.
        float2 aa=V2(-.169f+.299f*u,-.176f-.013f*cos(6.28f*u));
        float2 bb=V2(-.073f+.214f*u,.009f+.014f*sin(3.14159f*u));
        float2 cc=aa+V2(-.067f+.036f*r,.094f);
        float2 dd=bb+V2(-.055f+.029f*r,-.054f);
        a=spine(bz(aa,cc,dd,bb,s),h);
        b=spine(bz(aa,cc,dd,bb,s+ds),h);
        amp*=.73f*ss(0.f,.21f,s)*ss(1.f,.75f,s);
        width=.00061f;
    }
    amp*=1.f+.9f*gaussian((t-3.01f-.27f*(.27f-a.x))/.115f);
    lightLine(A,W,H,layer,a,b,amp,width);
}
STAGE(sparks){
    int i=get_global_id(0),leg=i/112;
    float age=fpart(gallop(t)-beat(leg))/RATE;
    float launch=t-age;
    float a=age-.061f*hash(i+99);
    if(a<0.f)return;
    float speed=.22f+1.13f*pow(hash(i+2188),1.77f);
    float h=a*(speed-4.66f*a);
    if(h<0.f)return;
    float dx=-.31f-1.53f*hash(i+201);
    float2 tip=V2(legLand(leg,launch)+miles(launch)-miles(t)+dx*a,GROUND-h);
    float2 past=tip-(.001f+.003f*hash(i+2934))*V2(dx-stride(t)*RATE,9.32f*a-speed);
    lightLine(A,W,H,3,tip,past,(.63f+hash(i+782)*3.6f)*exp(-7.2f*a),.00085f);
}
STAGE(expose){
    PIXEL;
    float4 f=convert_float4(as_uint4(A[idx]))*(1.f/128.f);
    Horse h=carriage(t);
    float2 head=rot(p-h.skull,-h.angle)/1.087f;
    float eye=length((head-V2(.035f,-.018f))*V2(.73f,1.17f));
    float nose=length((head-V2(.164f,-.012f))*V2(.78f,1.19f));
    float lips=fabs(head.y-.021f-.002f*sin(100.f*head.x))+.25f*fmax(0.f,fabs(head.x-.166f)-.021f);
    float mask=ss(.006f,.012f,eye)*ss(.005f,.011f,nose)*ss(.001f,.0035f,lips);
    float glint=gaussian(length(head-V2(.039f,-.020f))/.0032f);
    float mainGlow=mask*f.y*.865f+f.z*.94f+.40f*f.x+mask*f.w+glint*4.f;
    float3 emission=V3(1.31f,.456f,.109f)*mainGlow;
    emission+=V3(.028f,-.029f,-.012f)*f.x;
    emission+=V3(.13f,.19f,.041f)*f.w+V3(.08f,.115f,.081f)*f.z+glint*V3(.33f,.54f,.68f);
    A[idx]=V4(emission,mainGlow);
}
STAGE(flare){
    PIXEL;
    float4 sum=0.f;float weights=0.f;
    for(int i=-20;i<=20;i++){
        float v=(float)i;
        float b=exp(-.01275f*v*v);
        sum+=b*A[indexAt(x+(int)round(v*.00180f*H),y,W,H)];
        weights+=b;
    }
    B[idx]=sum/weights;
}
float3 backcloth(float2 p,float t){
    float2 cloudUV=V2(.43f*(p.x+.028f*t),1.63f*p.y);
    float clouds=fbm(cloudUV*4.14f+V2(16.2f,8.91f));
    float glow=gaussian(length((p-V2(.52f,.048f))*V2(.69f,1.f))/.64f);
    float3 col=mix(V3(.009,.018,.045),V3(.095,.235,.328),(.41f+.72f*glow)*ss(-.62f,.203f,p.y));
    col*=.55f+.72f*clouds;
    col+=V3(.04,.095,.11)*glow*(.7f+clouds);
    for(int j=0;j<4;j++){
        float shift=(.008f+.004f*j*j)*miles(t);
        float u=p.x+shift+12.5f*j;
        float y=.06f+.045f*j+.06f*sin(5.6f*u)+.172f*(fbm(V2(2.34f*u,3.123f+j))-.5f);
        y+=.011f*noise(V2(u*64.f,j+.5f));
        float3 shade=mix(V3(.088,.173,.235),V3(.013,.043,.069),j*.33f);
        shade+=V3(.03f,.072f,.087f)*gaussian((p.y-y)/.05f)*glow;
        col=mix(col,shade,ss(y-.003f,y+.003f,p.y));
    }
    col+=V3(.044,.101,.12)*gaussian((p.y-.249f)/.032f)*(.42f+.58f*clouds);
    return col;
}
float3 filament(float3 val){
    return 1.f-exp(-val*V3(1.19f,1.07f,.89f));
}
STAGE(track){
    PIXEL;
    float3 col=backcloth(p,t)*V3(.69f,.72f,.82f);
    float4 wires=A[idx];float3 bloom=0.f;
    float weights=0.f;
    for(int i=-20;i<=20;i++){
        float b=exp(-.01275f*i*i);
        bloom+=b*B[indexAt(x,y+(int)round(i*.00180f*H),W,H)].xyz;weights+=b;
    }
    bloom/=weights;
    float ly=p.y-GROUND;
    if(ly>-.049f){
        float2 wet=V2(p.x+miles(t),ly);
        float ripple=noise(wet*V2(8.f,194.f))+.5f*noise(wet*V2(26.f,388.f))-.75f;
        float small=noise(wet*V2(52.f,623.f))-.5f;
        float low=ss(-.05f,.115f,ly);
        float2 ref=V2(p.x+(.022f*ripple+.016f*small)*low,GROUND-ly*2.16f+(.118f*ripple+.047f*small)*low);
        float2 ru=ref*H+.5f*V2(W,H);
        float3 reflection=.65f*sampleAt(A,ru,W,H).xyz+.6f*sampleAt(B,ru,W,H).xyz;
        float3 water=V3(.019,.044,.071)+V3(.027,.070,.099)*(.62f+ripple+small*.47f);
        water+=V3(.103,.173,.235)*gaussian((p.x-.58f+.23f*ripple)/.23f)*(.58f+.76f*small);
        water+=V3(.035,.063,.096)*pow(sat(.44f+small+.73f*ripple),4.f);
        water+=filament(reflection)*ss(-.012f,.008f,ly)*(.67f+.56f*ripple);
        col=mix(col,water,ss(-.046f,-.027f,ly));
    }
    float3 glow=filament(bloom*V3(.78f,.42f,.18f));
    col+=.62f*glow;
    col=mix(col,V3(.999,1,1),filament(wires.xyz));
    col*=1.f-.32f*norm2(p);
    finishPixel(rgb,idx,col);
}
