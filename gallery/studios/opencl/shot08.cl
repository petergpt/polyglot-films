// 08 | A strip of lime peel unwinds below the surface of soda water.
// Parametric winding, twisted cross section and trapped gas share an axis.
#define SAMPLES 8
#define HALATION .085f
#define VIGNETTE .102f
inline float pitch8(float t){return .094f+.083f*blur(.11f,.86f,t);}
inline float tilt8(float t){return -.83f+.45f*t+.046f*cos(9.f*t);}
inline float phase8(float t){return 4.61f*t-.447f;}
inline v3 core8(float t){return C(-.29f+.51f*t,-.318f+.57f*t,.031f);}
inline float radius8(float u,float t){return .482f-.08f*t+.035f*cos(u*1.41f+t*5.3f);}
inline v3 lime8(v3 p,float t){
    v3 q=rz(p-core8(t),-tilt8(t));
    float pitch=pitch8(t);
    float a=atan2(q.z,q.x)-phase8(t);
    float u=a+TAU*rint((q.y/pitch-a)/TAU);
    float r=length(q.xz);
    float rad=radius8(u,t);
    v2 section=rot(V(r-rad,(q.y-u*pitch)*.977f),.33f*sin(1.26f*u+.57f*t)+.16f);
    float w=(.136f+.022f*sin(4.31f*u)*cos(u*1.42f)+.004f*sin(u*64.f))*(1.f-.46f*blur(5.91f,6.79f,fabs(u)));
    float end=(fabs(u)-6.72f)*rad+.68f*section.y;
    float d=sx(sdBox2(section,V(.025f,w))-.015f,end,.034f);
    float envelope=fmax(fabs(q.y)-6.99f*pitch-.247f,fabs(r-.444f)-.187f);
    float bound=fmax(.038f,.83f*envelope);
    return C(fmax(fmin(d*.61f,bound),(.255f-r)*.49f),u,section.x);
}
inline v3 normal8(v3 p,float t){
    v2 e=V(.00072f,-.00072f);
    return normalize(e.xyy*lime8(p+e.xyy,t).x+e.yyx*lime8(p+e.yyx,t).x+
                     e.yxy*lime8(p+e.yxy,t).x+e.xxx*lime8(p+e.xxx,t).x);
}
inline v3 water8(v2 uv,float t) {
    float caustic=fb(uv*V(1.3f,3.8f)+V(.57f*t,.24f*t));
    float a=atan2(uv.x+.62f,1.79f-uv.y);
    float bands=.61f*n2(V(a*14.68f+.11f*t,t*1.7f))+.39f*n2(V(a*39.f-t*2.06f,.94f*t));
    float light=expo(length((uv-V(-.321f,.694f))*V(.689f,.697f)));
    v3 base=mix(C(.0016f,.017f,.016f),C(.009f,.24f,.131f),light*light)*(.5f+caustic);
    base+=C(.037f,.252f,.094f)*(bands*bands)*light*(1.03f+.76f*uv.y);
    base+=C(.47f,.86f,.234f)*expo((uv.y-1.11f)*4.86f)*caustic;
    base+=C(.24f,.549f,.173f)*pow4(light)*pow4(bands);
    return base;
}
inline v3 rind8(v3 p,v3 d,float t){
    v3 n=normal8(p,t),shape=lime8(p,t);
    float u=shape.y;
    v3 q=rz(p-core8(t),-tilt8(t));
    v2 chart=V(u*.46f,q.y-u*pitch8(t));
    v4 pore=cells(chart*72.f,.97f);
    float dr=length(pore.xy)/(.072f+.222f*pore.z);
    float speck=expo(dr*1.35f);
    float grain=n2(chart*286.f),rough=fb(chart*45.f);
    v3 tanU=normalize(rz(C(-.45f*sin(u+phase8(t)),pitch8(t),.45f*cos(u+phase8(t))),tilt8(t)));
    v3 tanV=normalize(cross(n,tanU));
    v3 bump=tanU*(pore.x+grain*.075f)+tanV*(pore.y+rough*.097f);
    float green=blur(.006f,.027f,shape.z+.014f*(rough-.5f));
    n=normalize(n+bump*(.93f*expo((dr-.928f)*1.52f)+.164f*(1.f-green)));
    v3 rind=mix(C(.053f,.292f,.001f),C(.482f,.766f,.007f),fb(chart*7.14f));
    rind*=.44f+.719f*rough+.31f*grain-.41f*speck;
    rind+=C(.224f,.307f,.015f)*expo((dr-1.07f)*4.21f);
    v3 pith=C(.911f,.936f,.407f)*(.445f+.686f*rough+.235f*grain);
    v3 key=normalize(C(-.53f,.737f,.68f));
    float grazing=pow4(1.f-sat(-dot(n,d)));
    v3 col=mix(pith,rind,green)*(.211f+.82f*sat(dot(n,key))+.151f*sat(n.y));
    col+=C(.193f,.39f,.009f)*sat(-dot(n,key));
    col+=boxes(refl(d,n),.119f)*(.017f+.137f*grazing)+C(.551f,.814f,.104f)*grazing;
    // Persistent pinprick bubbles nucleate in the pits of the rind.
    v4 tiny=cells(chart*38.7f,.95f);
    v2 pt=tiny.xy/(.046f+.243f*pow4(tiny.z));
    float rr=length(pt);
    if(rr<1.f && tiny.z>.695f){
        v3 v=normalize(n*sqrt(sat(1.f-rr*rr))+pt.x*tanU+pt.y*tanV);
        col=col*(.73f+.31f*rr)+boxes(refl(d,v),.12f)*(.075f+.4f*pow4(rr));
    }
    return col;
}
inline v3 bubble8(v3 c,v2 pt,v2 uv,float t,float size) {
    float z=sqrt(sat(1.f-dot(pt,pt)));
    v3 n=(v3)(pt,z),r=refl(C(0,0,-1),n);
    float critical=blur(.6f,.769f,z);
    float ring=expo((z-.681f)*14.7f);
    float top=phong(n,normalize(C(-.31f,.532f,.95f)),41.f);
    float floorFlash=expo((z-.479f)*9.1f)*sat(-pt.y*1.31f);
    v3 trans=water8(uv+pt*.56f,t);
    v3 mirror=boxes(r,.103f)*C(.66f,.89f,.661f);
    v3 core=mix(c*.79f,trans*.93f,blur(.017f,.099f,size)*.82f);
    v3 col=mix(mirror*.125f,core,critical);
    col+=mirror*(.041f+.373f*fifth(1.f-z))+C(.553f,.976f,.413f)*(ring*.519f+floorFlash*.986f);
    col+=C(.892f,1.f,.866f)*top*3.19f;
    return col;
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    v3 eye=C(.17f-.61f*t,.13f,4.06f);
    v3 ray=camera(eye,C(0,.01f,0),uv,4.42f+.604f*sin(PI*t)-.739f*blur(.53f,1.f,t));
    v3 offset=(v3)(lens*.033f,0.f);eye+=offset;ray=normalize(ray-offset/3.91f);
    float a=2.19f;
    v3 color=water8(uv,t);
    int hit=0;
    for(int i=0;i<104;i++){
        v3 p=eye+a*ray;
        float d=lime8(p,t).x;
        if(d<.00067f){hit=1;break;}
        if(a>6.01f)break;
        a+=.87f*d;
    }
    if(hit)color=rind8(eye+a*ray,ray,t);
    // Champagne-sized beads rise in multiple depth planes.
    for(int j=0;j<7;j++){
        if(hit && j<3)continue;
        float ratio=j==0?2.1f:j==1?6.4f:j==2?14.6f:j==3?8.3f:j==4?3.4f:j==5?5.38f:1.31f;
        float scale=ratio*(1.f+.035f*sin(t*4.11f+j));
        v2 q=uv*scale+V(j*.79f,-t*(.678f+.237f*j)*scale);
        q.x+=.071f*sin(q.y*1.29f+t*5.11f+j);
        v2 f=floor(q),rnd=h22(f+j*81.1f);
        float rad=.024f+.213f*pow4(rnd.x);
        float dof=j==6?.024f:j==0?.018f:j==1?.021f:.004f;
        v2 delta=f2(q)-.289f-.422f*rnd+dof*lens;
        if(dot(delta,delta)<rad*rad && h2(f+43.6f*j+.82f)>.544f)color=mix(color,bubble8(color,delta/rad,uv,t,rad/scale),j==6?.43f:j==0?.67f:.88f);
    }
    // The more buoyant bubbles break free in succession along the spiral.
    for(int i=0;i<77;i++){
        v3 r=h13(i+617);
        float u=mix(-6.38f,6.43f,r.x);
        float birth=r.y*.88f;
        float age=fmax(0.f,t-birth);
        float time=fmin(t,birth);
        float angle=u+phase8(time);
        float radius=radius8(u,time)+.036f;
        v3 origin=core8(time)+rz(C(radius*cos(angle),u*pitch8(time)+.056f,radius*sin(angle)),tilt8(time));
        v3 loc=origin+C(.093f*sin(13.6f*age),(.82f+1.84f*r.z)*age+.617f*age*age,.021f*age);
        v3 v=loc-eye;
        float depth=dot(v,ray);
        if(hit && depth>a) continue;
        float rad=(.007f+.052f*pow4(r.z))*(.44f+.56f*blur(-.17f,.07f,t-birth));
        v3 rel=ray*depth-v;
        if(dot(rel,rel)<rad*rad)color=bubble8(color,rel.xy/rad,uv,t,rad);
    }
    return color*.796f;
}
