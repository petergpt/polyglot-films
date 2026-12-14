// Rain on a Butterfly
// Scales overlap from the root outward. Their ribs and cross-lamellae are evaluated
// at the point hit by the refracted eye ray, even at the crest of the water lens.
// dispatch wing 0 0
// dispatch microscope 0 0

float2 bow(float2 q, float t){
    return V2(.019f*sin(t*1.92f+4.f*q.y-1.7f*q.x),.023f*sin(t*2.1f-2.5f*q.x+q.y)+.006f*sin(5.8f*q.x+3.4f*t));
}
float2 materialPoint(float2 p,float t){
    float2 a=p-bow(p,t);
    return p-bow(a,t);
}
float3 interference(float g){
    float3 c=mix(V3(.135,.135,.48),V3(.035,.48,.97),ss(-.1f,.34f,g));
    c=mix(c,V3(.04,.89,.86),ss(.28f,.55f,g));
    c=mix(c,V3(.09,.77,.42),ss(.53f,.72f,g));
    c=mix(c,V3(.94,.72,.18),ss(.745f,.88f,g));
    c=mix(c,V3(1.05,.36,.064),ss(.86f,1.14f,g));
    return c;
}
float4 scaleField(float2 m,float t,float pix){
    float2 q=rot(m,-.52f);
    q=V2(q.x+.039f*sin(4.5f*q.y+2.2f*q.x),q.y+.065f*sin(3.68f*q.x+.8f*q.y));
    q/=V2(.152f,.115f);
    int k=(int)floor(q.y);
    float u=0.f,v=0.f,tip=1.f,shadow=2.f,seed=0.f,idx=0.f,row=0.f;
    bool hit=false;
    for(int j=k-1;j<=k+1 && !hit;j++){
        float phase=.5f*(j&1)+.27f*hash((uint)j+16493u);
        float w=q.x+phase;
        int near=(int)floor(w+.5f);
        float best=-1.f;
        for(int a=-1;a<=1;a++){
            int i=near+a;
            float r=rand2(i,j),r2=rand2(i+48,j-83),r3=rand2(i+258,j);
            float b=q.y-(float)j;
            float s=w-i+.13f*(r-.5f)+(.22f*r2-.11f)*b+.034f*b*b;
            float width=.558f+.07f*r3-.047f*sq(b-.41f);
            float n=s/fmax(.18f,width);
            float notch=sin((n+.12f*r)*(8.7f+3.f*r3));
            float end=1.06f+.36f*(r2-.5f)-(.31f+.33f*r)*sq(n)+(.081f*notch-.034f*notch*notch)*(1.f-.58f*n*n);
            end+=.009f*sin(75.f*n+4.f*r);
            float dist=fmin((1.f-fabs(n))*.75f,end-b);
            if(dist>0.f){
                if(r>best){best=r;u=n;v=b;tip=end-b;seed=r;idx=i;row=j;hit=true;}
            }else shadow=fmin(shadow,-dist);
        }
    }
    float2 orient=V2(idx,row);
    float wav=sin(2.f*t-3.8f*m.x+2.4f*m.y)+.31f*cos(3.1f*t-4.2f*m.y);
    float band=.5f+.23f*sin(4.63f*q.x*.24f-2.5f*q.y*.127f+1.15f)+.10f*cos(4.1f*m.x+2.4f*m.y);
    float color=band+.23f*wav+.17f*(seed-.5f)+.074f*u-.05f*v+.048f*noise(V2(u*3.f,v*1.1f)+orient);
    float3 base=interference(color);
    float f=(u*(1.f+.037f*v*v+.027f*v)+.019f*sin(5.f*u+3.7f*v+4.f*seed)+.011f*sin(13.f*v+5.f*seed))*(12.5f+3.5f*seed)+seed;
    float period=TAU*f;
    float fine=ss(.0039f,.0004f,pix);
    float ridge=cos(period);
    float crossbar=sin(253.f*v+u*14.f+4.f*sin(2.f*period)+14.f*seed);
    float gran=noise(V2(f*3.f,43.f*v)+10.f*orient);
    float threads=.61f+.24f*ridge+.085f*cos(2.f*period+.7f)+.115f*sin(period);
    threads+=(.062f*crossbar+.11f*(gran-.5f))*(1.f-ridge);
    threads=mix(.61f,threads,fine);
    float flash=gaussian((.28f+.29f*wav-.37f*seed+.44f*u-.29f*v+.038f*sin(period))/.223f);
    float feather=.72f+.35f*flash+.15f*seed+.25f*gaussian((u+.38f)/.45f);
    float shade=(.44f+.56f*ss(.0f,.303f,shadow))*(.72f+.28f*ss(.0f,.17f,1.f-fabs(u)));
    float3 c=base*threads*feather;
    c+=V3(.75f,.94f,1.f)*flash*(.055f+fine*.39f*pow(sat(cos(period-.25f)),9.f));
    c+=V3(.45f,.68f,.75f)*(.52f+.4f*seed)*gaussian((tip-.013f)/.012f)*(.51f+.38f*ridge);
    c*=shade;
    c+=V3(.019f,.013f,.047f);
    c*=.91f+.135f*noise(V2(u*21.f,v*52.f)+orient)+.07f*noise(V2(u*82.f,v*97.f));
    return V4(c,(1.05f-v)*.045f+.06f*seed);
}
typedef struct {
    float2 a,b,c;
    float ra,rb,rc;
    float deform,bridge1,bridge2;
} Drops;
float2 downhill(float t){
    return V2(-.634f+.204f*t+.012f*sin(3.f*t),-.278f+.090f*t+.015f*sin(2.2f*t+.4f));
}
float2 onWing(float2 m,float t){return m+bow(m,t);}
Drops waterState(float t){
    Drops d;
    float2 axis=normalize(V2(.89,.44));
    float g1=ss(1.995f,2.46f,t),g2=ss(3.495f,3.99f,t);
    float2 a=downhill(t)+.018f*axis*g1+.026f*axis*g2;
    float2 b=downhill(2.f)+V2(.168f,.101f);
    float2 c=downhill(3.5f)+axis*.018f+V2(.20f,.043f);
    d.a=onWing(a,t);
    d.b=onWing(mix(b,a,g1*.91f),t);
    d.c=onWing(mix(c,a,g2*.91f),t);
    d.ra=.126f+.006f*g1+.009f*g2;
    d.rb=.068f*sqrt(1.f-.94f*g1);
    d.rc=.080f*sqrt(1.f-.94f*g2);
    d.bridge1=.00004f+.011f*ss(1.965f,2.16f,t)*(1.f-g1);
    d.bridge2=.00004f+.012f*ss(3.455f,3.68f,t)*(1.f-g2);
    float e=fmax(0.f,t-2.23f),h=fmax(0.f,t-3.74f);
    d.deform=.028f*sin(5.f*t)+.117f*exp(-3.25f*e)*sin(22.f*e)+.125f*exp(-3.2f*h)*sin(22.f*h);
    return d;
}
float dome(float2 p,Drops d){
    float2 q=rot(p-d.a,-.39f);
    q*=V2(1.f-d.deform,1.f+d.deform);
    q.y+=q.x*q.x*.31f;
    float z=sq(d.ra)-dot(q,q);
    z=smax(z,sq(d.rb)-norm2(p-d.b),d.bridge1);
    return smax(z,sq(d.rc)-norm2(p-d.c),d.bridge2);
}
float3 skyInDrop(float3 r,float t){
    float2 g=r.xy+V2(.11f,-.21f)*r.z;
    float k=fbm(g*4.f+V2(.03f*t,0.f));
    float3 sky=mix(V3(.012,.025,.05),V3(.24,.355,.51),ss(.65f,-.83f,r.y)*(.35f+.68f*k));
    float window=ss(.71f,.48f,length((g+V2(.44f,.56f))*V2(.87f,2.1f)));
    sky+=V3(.58f,.64f,.68f)*window*ss(.2f,.55f,k);
    sky+=V3(1.55f,1.43f,1.2f)*gaussian(length((g+V2(.52f,.515f))*V2(.65f,1.65f))/.114f)*ss(-.23f,.57f,r.z);
    sky+=V3(.7f,.86f,1.12f)*gaussian(length(g+V2(.13f,.61f))/.037f);
    sky+=V3(.86f,.99f,1.07f)*ss(.08f,0.f,fabs(g.x-.755f))*ss(.55f,.2f,fabs(g.y))*ss(-.05f,.48f,r.z);
    return sky;
}
float4 microscopeRay(float2 p,Drops d,float t,float pix){
    float f=dome(p,d);
    float2 hit=p;
    float3 coat=0.f;
    float mag=1.f,trans=1.f;
    if(f>0.f){
        float h=sqrt(f), eps=.00032f;
        float2 grad=V2(dome(p+V2(eps,0.f),d)-dome(p-V2(eps,0.f),d),dome(p+V2(0.f,eps),d)-dome(p-V2(0.f,eps),d))/(eps*4.f);
        float3 N=normalize(V3(-grad,h));
        float eta=.745f;
        float bend=sqrt(1.f-eta*eta*(1.f-N.z*N.z))-eta*N.z;
        hit=p-N.xy*(bend*(1.39f*h+.007f)/(.745f+bend*N.z));
        float3 r=2.f*N*N.z-V3(0,0,1);
        float edge=pow(1.f-N.z,2.65f);
        float fresnel=.12f+.88f*edge;
        float3 env=skyInDrop(r,t);
        coat=env*(fresnel+.77f*sat(env.g-.29f));
        coat+=V3(.28,.68,.79)*pow(1.f-N.z,4.f);
        coat+=V3(.93,.98,.83)*gaussian((N.z-.305f)/.078f)*ss(-.18f,.93f,dot(N.xy,V2(.63f,.78f)));
        coat+=V3(.36,.74,.85)*gaussian((N.z-.42f)/.048f)*ss(.1f,.85f,-N.y);
        trans=(1.f-fresnel)*(.38f+.98f*ss(.13f,.73f,N.z));
        mag=.62f;
    }else{
        float occl=ss(-.0135f,.002f,dome(p-V2(.034f,.049f),d));
        trans=(1.f-.66f*occl)*(1.f-.36f*ss(-.004f,0.f,f));
        float caustic=gaussian((dome(p-V2(.026f,.038f),d)-.0018f)/.00215f)*occl;
        float2 delta=p-d.a;
        if(norm2(delta)>norm2(p-d.b))delta=p-d.b;
        if(norm2(delta)>norm2(p-d.c))delta=p-d.c;
        caustic*=ss(.18f,1.f,dot(normalize(delta+1.e-8f),V2(.64f,.768f)));
        coat+=V3(.41,.43,.26)*caustic;
    }
    float4 s=scaleField(materialPoint(hit,t),t,pix*mag);
    float focus=fabs(1.08f*(p.y-.42f*p.x)+.18f*sin(3.f*p.x-t*.7f)+s.w-.04f);
    return V4(coat+s.xyz*trans,f>0.f?.08f:focus);
}
STAGE(wing){
    PIXEL;
    Drops drops=waterState(t);
    int n=H>700?2:3;
    float4 sum=0.f;
    for(int j=0;j<n;j++)for(int i=0;i<n;i++){
        float2 q=p+((V2(i,j)+.5f)/(float)n-.5f)/(float)H;
        sum+=microscopeRay(q,drops,t,1.f/(n*H));
    }
    A[idx]=sum/(float)(n*n);
}
STAGE(microscope){
    PIXEL;
    float4 src=A[idx];
    float blurrad=8.f*ss(.122f,.75f,src.w)*(float)H/1080.f;
    float3 blur=src.xyz;
    if(blurrad>.25f){
        for(int i=1;i<19;i++){
            float2 off=rot(V2(sqrt((float)i/18.f),0.f),2.39996f*i);
            blur+=sampleAt(A,uv+blurrad*off,W,H).xyz;
        }
        blur/=19.f;
    }
    float3 halation=0.f;
    for(int i=1;i<=12;i++){
        float2 off=rot(V2((float)i/12.f,0.f),2.39996f*i);
        halation+=fmax(sampleAt(A,uv+.018f*H*off,W,H).xyz-.64f,0.f);
    }
    float3 c=blur+.031f*halation;
    c*=1.04f-.35f*norm2(p);
    finishPixel(rgb,idx,c);
}
