// Special Delivery. Distances are in visor radii, and time in film frames.
constant float R=1.036f;
constant float lens=2.24f;
constant float3 key=float3(-.7501f,.5807f,.3165f);
constant float3 ivory=float3(.942f,.911f,.837f);
constant float3 enamel=float3(.705f,.754f,.773f);
constant float3 brass=float3(.994f,.517f,.098f);
constant float3 steel=float3(.321f,.342f,.393f);
constant float3 tire=float3(.028f,.033f,.043f);
constant float3 vermilion=float3(.612f,.019f,.006f);
constant float contact=74.3f;
inline float3 spinBy(float3 p,float3 a){return rotY(rotX(rotZ(p,a.z),a.x),a.y);}
inline float3x3 pose(float3 a){
    return float3x3(spinBy(float3(1,0,0),a),spinBy(float3(0,1,0),a),spinBy(float3(0,0,1),a));
}
inline float pow4(float x){return sq(sq(x));}
inline float shin(float x,float power){return exp((min(1.f,x)-1.f)*power);}
inline float box(float2 p,float2 b,float r){
    float2 q=abs(p)-b+r;
    return length(max(q,0.f))+min(max(q.x,q.y),0.f)-r;
}
inline float box(float3 p,float3 b,float r){
    float3 q=abs(p)-b+r;
    return length(max(q,0.f))+min(max3(q),0.f)-r;
}
inline float wrap(float x,float period){return (fract(x/period+.5f)-.5f)*period;}
inline float stripe(float x,float c,float w,float aa){return ramp(w+aa,w-aa,abs(x-c));}
struct Flight {
    float f;
    float3 eye,head,body,mail;
    float3x3 turnHead,turnBody,turnMail;
    float3 bend;
};
inline Flight animate(float f){
    Flight m;
    m.f=f;
    float open=ramp(0.f,53.f,f),slow=ramp(26.f,154.f,f);
    m.eye=float3(mix(-.481f,.408f,open)+.087f*slow,
                 mix(.371f,-.169f,open)-.072f*slow,
                 1.521f+4.368f*ramp(-4.f,54.f,f)+1.26f*f/143.f);
    m.eye+=float3(.432f,-.306f,-.362f)*ramp(19.f,0.f,f);
    float arrive=ramp(39.f,63.f,f),lean=ramp(57.f,74.f,f);
    float back=ramp(contact,81.8f,f)*ramp(104.f,82.f,f);
    float see=ramp(83.f,109.f,f);
    float cock=ramp(86.f,101.f,f)*ramp(135.f,103.f,f);
    float nod=ramp(105.f,116.f,f)*ramp(132.f,118.f,f);
    float follow=ramp(101.f,155.f,f);
    float3 a;
    a.y=.117f+.129f*open+.248f*arrive-.211f*lean-.189f*back+.173f*see+.159f*follow;
    a.x=-.107f+.135f*open-.238f*arrive+.147f*lean-.234f*back+.066f*see+.117f*nod+.076f*follow;
    a.z=.008f+.051f*open-.173f*arrive+.022f*lean+.214f*back-.168f*cock+.167f*follow;
    m.turnHead=pose(a);
    m.turnBody=pose(float3(.0f,.289f+.103f*follow,-.018f+.032f*back));
    m.body=float3(-.031f*back+.074f*follow,.012f*sin(.073f*f),-.124f*back+.07f*follow);
    m.head=m.body+float3(-.033f+.033f*open-.151f*back+.049f*see,
                         .021f*arrive-.016f*lean+.054f*back-.062f*nod,
                         .042f*arrive-.035f*lean-.17f*back+.093f*see+.081f*nod);
    // The left edge of the tumbling sheet leads into a tangent contact.
    // The paper curls around the glass, then flexes in the opposite sense.
    float before=max(0.f,contact-f),after=max(0.f,f-contact);
    float drift=1.f-exp(-after*.076f),swing=sin(after*.136f)*exp(-after*.069f);
    float3 normal=normalize(float3(.398f,.109f,.951f));
    m.mail=normal*(R+.018f)+float3(0.f,-.004f,.007f);
    m.mail+=float3(.043f,.026f,.048f)*before+float3(.00191f,.00071f,.00088f)*sq(before);
    m.mail+=float3(.0091f*after-.057f*drift-.093f*swing,
                   -.0037f*after+.041f*drift+.098f*swing-.000027f*after*after,
                   .256f*drift+.0081f*after+.037f*swing);
    float3 angle;
    angle.y=.39637f+.77f*sin(before*.107f)-.67f*drift-.467f*swing+.096f*follow;
    angle.x=-.10535f-.445f*sin(before*.213f)+.427f*swing+.077f*drift-.068f*nod;
    angle.z=-.187f-.041f*before+.00413f*sq(before)+.683f*drift+.336f*swing-.0137f*after;
    m.turnMail=pose(angle);
    float bend=.385f*bell(f,contact+.45f,2.16f);
    m.bend=float3(.029f+.183f*sin(before*.45f)*ramp(0.f,8.f,before)-bend+.179f*swing,
                -.073f-.53f*bend-.257f*swing,.116f*sin(.127f*(f-contact)));
    return m;
}
// Intersect the actual bent stationary surface. The same equation is used
// by eye rays, sunlight, and the tiny reversed image in the gold coating.
inline float paperHit(Flight m,float3 o,float3 d,thread float2 &p){
    if(m.f<35.f)return BIG;
    float3 q=transpose(m.turnMail)*(o-m.mail),v=transpose(m.turnMail)*d;
    float3 k=m.bend;
    float a=dot(v.xy,v.xy*k.xy)+v.x*v.y*k.z;
    float b=dot(v.xy,2.f*k.xy*q.xy+q.yx*k.z)-v.z;
    float c=dot(q.xy,q.xy*k.xy)+q.x*q.y*k.z-q.z;
    float discr=b*b-4.f*a*c;
    if(discr<0.f)return BIG;
    float qroot=-.5f*(b+copysign(sqrt(discr),b));
    float t0=abs(a)>1.e-10f?qroot/a:BIG;
    float t1=abs(qroot)>1.e-10f?c/qroot:BIG;
    float2 at0=q.xy+t0*v.xy,at1=q.xy+t1*v.xy;
    if(t0<=0.f||box(at0,float2(.497f,.281f),.0073f)>0.f)t0=BIG;
    if(t1<=0.f||box(at1,float2(.497f,.281f),.0073f)>0.f)t1=BIG;
    p=t0<t1?at0:at1;
    return min(t0,t1);
}
inline float sealHeight(float2 p,Lattice tex){
    float l=length(p);
    float r=l+.0063f*signedN(tex,float3(59.f*p,7.f))+.0072f*signedN(tex,float3(17.f*p,4.3f));
    return .017f*ramp(.093f,.073f,r)+.0057f*bell(r,.076f,.0087f)
          +.0037f*bell(l,.055f,.0039f)+.0037f*bell(l,.033f,.021f)
          +.00045f*signedN(tex,float3(127.f*p,9.f));
}
inline float3 paper(Lattice tex,Flight m,float2 p,float3 d,float aa){
    bool front=dot(m.turnMail[2],d)<0.f;
    float3 nd=normalize(float3(-2.f*m.bend.xy*p-m.bend.z*p.yx,1.f));
    float v=dot(m.turnMail*nd,key);
    float lum=.291f+.82f*max(v,.0f)+.317f*max(-v,.0f);
    float fibers=fbm(tex,float3(p*91.f,67.731f),4,.72f);
    float3 stock=float3(1.f,.854f,.61f)*(.973f+.041f*fibers);
    float edgeX=.497f-abs(p.x),edgeY=.281f-abs(p.y);
    float edge=min(edgeX,edgeY);
    float ab=wrap((edgeX<edgeY?p.y-.57f*p.x:p.x-.566f*p.y),.144f);
    float paint=ramp(.0243f+aa,.0232f-aa,abs(abs(ab)-.036f));
    float rim=stripe(edge,.0301f,.0177f,aa);
    float3 pigment=ab>0.f?float3(.7f,.019f,.006f):float3(.013f,.123f,.347f);
    stock=mix(stock,pigment*(.931f+.078f*fibers),rim*paint);
    stock*=1.f-.31f*stripe(edge,.0031f,.0024f,aa);
    stock*=.86f+.14f*ramp(.046f,.06f,edge);
    float3 c=stock*lum;
    if(front){
        float flap=p.y+.060f-.682f*abs(p.x);
        float tail=p.y-.053f+.687f*abs(p.x);
        float lower=1.f-ramp(-.008f,.008f,flap);
        c*=1.f-.24f*lower*bell(tail,.0f,.003f+aa);
        c*=1.f-.345f*bell(flap,-.006f,.007f+aa)-.219f*bell(flap,-.003f,.002f+aa);
        c+=.172f*bell(flap,.003f,.003f+aa);
        c*=1.f-.086f*lower+.061f*ramp(-.018f,-.23f,p.x)*lower;
        float2 wax=p+float2(0,.038f);
        c*=1.f-.62f*ramp(.104f,.081f,length(wax-float2(.011f,-.011f)));
        if(length(wax)<.12f){
            float h=sealHeight(wax,tex),eps=.0017f+aa*.36f;
            float2 slope=float2(sealHeight(wax+float2(eps,0),tex)-sealHeight(wax-float2(eps,0),tex),
                               sealHeight(wax+float2(0,eps),tex)-sealHeight(wax-float2(0,eps),tex))/(2.f*eps);
            float3 n=normalize(m.turnMail*(nd-float3(slope,0.f)));
            float keycos=saturate(dot(key,n));
            float gloss=saturate(dot(normalize(key-d),n));
            float3 red=float3(.667f,.0039f,.0021f)*(.463f+.82f*keycos+.296f*bell(length(wax),.048f,.029f));
            red+=float3(1.f,.664f,.503f)*(.78f*shin(gloss,216.f)+.114f*shin(gloss,36.f));
            float3 softBox=normalize(float3(-.431f,.351f,.829f));
            float shine=saturate(dot(n,normalize(softBox-d)));
            red+=float3(.561f,.197f,.077f)*(.529f*shin(shine,161.f)+.071f*shin(shine,47.f));
            c=mix(c,red,ramp(.001f,.005f+aa*.36f,h));
        }
    }
    return c;
}
