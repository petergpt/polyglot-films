// run glass W H
// run objective W H
// Peacock wing. Coordinates are in image heights, positive y down.
float2 flex(float2 q, float t){
    float phase=1.48f*t-3.8f*q.x+1.3f*q.y;
    return q+float2(.012f*cos(phase),.021f*sin(phase)+.009f*sin(t*2.2f-5.f*q.y));
}
float2 trail(float t){
    float u=t/6.f;
    return mix(float2(-.587f,-.296f), float2(.605f,.289f),u)+float2(.017f*sin(4.5f*t),.015f*sin(4.3f*t+.8f))*sin(PI*u);
}
float3 colorShift(float k){
    float3 c=mix(float3(.036,.068,.187),float3(.017,.33,.76),E(-1.f,-.44f,k));
    c=mix(c,float3(.01,.83,.92),E(-.48f,-.02f,k));
    c=mix(c,float3(.04,.74,.455),E(-.06f,.35f,k));
    c=mix(c,float3(.78,.85,.25),E(.37f,.65f,k));
    c=mix(c,float3(1.14,.436,.08),E(.61f,.93f,k));
    return mix(c,float3(.68,.142,.023),E(.98f,1.36f,k));
}
float3 wing(float2 q, float t, float px){
    float2 p=rot(q,-.42f);
    float ang=1.38f*t-3.8f*q.x+1.3f*q.y;
    p.y+=.091f*sin(p.x*3.2f-.65f)+.035f*sin(4.4f*q.y+1.f);
    p.x+=.061f*sin(4.1f*p.y+.7f*p.x)+.009f*sin(10.f*p.y-5.f*p.x);
    float2 g=p/float2(.082f,.052f);
    float feather=px/.082f;
    float3 c=float3(.009f,.025f,.034f);
    float spark=0;
    float seed=noise(q*565.f);
    // Work from the tips of the feathers in back to the nearest row.
    for(int j=0;j<3;j++){
        float y=floor(g.y)+1.f-float(j);
        float x=g.x-.5f*y-.24f*sin(.74f*y);
        for(int k=-1;k<=1;k++){
            float2 id=float2(floor(x)+k,y);
            float2 r=hash2(id+4.517f);
            float v=hash(id+13.1f);
            float2 u=float2(x-id.x-.5f,g.y-y);
            u+=float2(.175f,.35f)*(r-.5f);
            u.x+=u.y*(.26f*(v-.5f)+.068f*sin(y*2.3f));
            if(abs(u.x)>.73f ||u.y< -1.38f) continue;
            // Cupped, individual scales with unequal fingered tips.
            float l=u.x*(1.f+.16f*SQ(u.y-.29f))+.021f*sin(3.f*u.y+v*TAU);
            float a=abs(l);
            float edge=abs(fract(4.8f*l+.5f*r.y)-.5f)*2.f;
            float tip=.88f-.31f*pow(a*1.75f,4.f)+.17f*(r.x-.5f)+.07f*sin(15.f*l+r.y*5.f)-.10f*pow(edge,3.f);
            float side=.533f+.063f*r.y-a-.008f*sin(34.f*u.y+r.x*92.f);
            float m=min(side,(tip-u.y)*.61f);
            float coverage=E(-feather*.6f,feather*.6f,m);
            float shadow=E(-.17f,0.f,m);
            c*=1.f-.68f*shadow;
            if(coverage<.001f) continue;
            float bands=.16f*sin(q.x*5.f+q.y*6.f)+.11f*sin(q.y*10.f-q.x*5.f);
            float aperture=dot(q,float2(.76f,-.34f))+.056f*sin(q.y*15.f+q.x*3.f)+.026f*r.x;
            float gold=E(.13f,.23f,abs(aperture-.076f))*E(.57f,.398f,abs(aperture-.076f));
            float black=E(.018f,.068f,abs(abs(aperture-.076f)-.437f));
            float tilt=.363f*cos(ang)+.21f*sin(1.81f*t-5.f*q.y);
            float hue=-.255f+.235f*(v-.5f)+bands+tilt+.174f*l+.18f*u.y+.997f*gold;
            float3 film=colorShift(hue);
            float gleam=gauss((l+.15f+.37f*(tilt+.11f)+.18f*(r.x-.5f))*4.7f);
            // Longitudinal lamellae on the curved plate and the transverse crossbars.
            float pitch=12.2f+v*3.2f;
            float spine=l*pitch+.052f*sin(u.y*5.f+v*TAU);
            float amp=E(.9f,.14f,feather*pitch);
            float ridge=.5f+.5f*cos(TAU*spine);
            float stripe=mix(.58f,pow(ridge,.59f),amp);
            float bars=cos(132.f*u.y+23.f*l+2.3f*sin(l*18.f)+.87f*ridge);
            float shell=.45f+.6f*stripe+.09f*bars*amp+.31f*gleam;
            float3 plate=film*shell*(.68f+.45f*r.y)*(.6f+.43f*cos(2.26f*l));
            float rim=gauss((m-.009f)/max(.021f,feather));
            plate+=float3(.41f,.37f,.25f)*(.17f+rim*.85f)*(.27f+gleam);
            plate+=pow(ridge,6.f)*amp*gleam*float3(.4f,.37f,.28f)*(.32f+.49f*v);
            plate*=.49f+.51f*E(-.39f,.52f,u.y);
            plate=mix(float3(.012f,.021f,.037f)+.15f*plate,plate,black);
            plate*=.73f+.27f*E(0.f,.069f,m);
            c=mix(c,plate,coverage);
            spark=max(spark,pow(gleam,5.f)*pow(ridge,9.f)*pow(v,8.f)*amp);
        }
    }
    c+=spark*float3(1.58,1.4,.86);
    c*=(.92f+.17f*seed)*(.86f+.22f*cos(ang));
    return c;
}
float2 mergeSite(float moment, float r, float other){
    float2 dir=normalize(trail(moment+.03f)-trail(moment-.03f));
    return trail(moment)+rot(dir,moment<3.f?-.21f:.32f)*(r+other);
}
struct Drop {float d,rad; float2 c;};
Drop shape(float2 p, float t){
    float r=.128f+.0115f*E(2.03f,2.27f,t)+.016f*E(3.53f,3.8f,t);
    float2 c=trail(t);
    float2 dir=normalize(float2(1.f,.49f));
    float2 vv=p-c;
    float w=0.f;
    float d=100.f;
    for(int m=0;m<2;m++){
        float when=m==0?2.f:3.5f, a=t-when;
        float rr=m==0?.066f:.081f;
        float2 start=mergeSite(when,m==0?.128f:.1395f,rr);
        float z=E(.024f,.372f,a);
        float2 ss=mix(start,c,z*.882f);
        d=min(d,length(p-ss)-rr*(1-.81f*z));
        w+=.183f*sin(max(0.f,a)*25.f)*exp(-3.74f*max(a,0.f));
    }
    float2 q=float2(dot(vv,dir),dot(vv,perp(dir)));
    float elongate=.023f*sin(6.2f*t)*sin(PI*t/6.f)+w;
    q*=float2(1.f/(1.f+elongate),1.f+elongate);
    float base=length(q)-r+.0021f*sq(q)*cos(243.f*q.x*q.y);
    float k=.0001f+.049f*(E(-.01f,.095f,t-2.f)+E(-.01f,.095f,t-3.5f));
    k-=.049f*E(2.3f,2.5f,t);
    d=smoothMin(d,base,k);
    return {d,r,c};
}
float3 orchard(float3 v,float2 p0,float t){
    float2 p=v.xy/(1.f+abs(v.z)*.37f);
    p=rot(p,.062f*cos(t*1.65f)+p0.x*.21f)+.17f*p0;
    float sky=E(.26f,-.6f,p.y);
    float3 c=mix(float3(.009f,.028f,.031f),float3(.46f,.75f,.93f),sky);
    float foliage=fb(p*6.4f+9.f);
    c*=.34f+.71f*E(.36f,.55f,foliage);
    float2 box=rot(p+float2(.31f,.411f),-.38f);
    float streak=rect(box,float2(.203f,.027f))-.028f+.025f*sin(21.f*box.x)+.022f*(foliage-.45f);
    float2 other=p-float2(.422f,.32f);
    c+=float3(3.7f,4.36f,4.8f)*E(.038f,-.012f,streak)*(.77f+.23f*sin(28.f*box.x));
    c+=float3(1.91f,1.29f,.62f)*gauss(length(other)*8.7f);
    c+=float3(2.92f,3.48f,3.5f)*gauss(length(p+float2(.065f,.614f))*14.2f);
    c+=float3(.58f,.82f,.96f)*gauss((length(p)-.88f)/.042f)*E(.28f,-.22f,p.x*p.y);
    return c;
}
float3 optical(float2 q,float t,float px){
    Drop drop=shape(q,t);
    float3 c=wing(q,t,px);
    float d=drop.d;
    if(d>.088f) return c;
    float2 e=float2(.001f,0.f);
    float2 slope=float2(shape(q+e,t).d-shape(q-e,t).d,shape(q+e.yx,t).d-shape(q-e.yx,t).d)*500.f;
    float2 n=normalize(slope+1.e-5f);
    float r=drop.rad;
    for(int m=0;m<2;m++){
        float when=m==0?2.f:3.5f;
        float rr=m==0?.066f:.081f;
        float2 sc=mergeSite(when,m==0?.128f:.1395f,rr);
        float z=E(.024f,.372f,t-when);
        float dd=length(q-mix(sc,drop.c,.882f*z))-rr;
        r=mix(r,rr,(1.f-z)*E(.028f,-.012f,dd-(length(q-drop.c)-drop.rad)));
    }
    float a=clamp(1.f+d/r,0.f,1.f);
    float z=sqrt(max(.0f,1.f-a*a));
    float shade=dot(n,normalize(float2(1.f,1.36f)));
    c*=1.f-(.22f+.51f*E(-.6f,.8f,shade))*exp(-max(d,0.f)*41.f);
    c+=float3(1.f,.83f,.56f)*gauss((d-.006f)/.0034f)*pow(saturate(-shade),3.f)*.4f;
    if(d>px) return c;
    // Finite contact angle. A short refracted ray returns to the scale layer.
    float3 N=normalize(float3(n*a*.982f,sqrt(1.f-SQ(.982f*a))));
    float3 ray=refract(float3(0.f,0.f,-1.f),N,.75188f);
    float2 bend=ray.xy*(r*1.4f*(z+.18f)/max(.36f,-ray.z));
    float3 body=wing(q+bend,t,px*.64f);
    float3 env=orchard(reflect(float3(0.f,0.f,-1.f),N),q-.09f*n*a,t);
    float fres=.045f+.88f*pow(1.f-N.z,3.15f);
    float caustic=gauss((a-.724f)/.121f)*pow(saturate(shade),2.f);
    body*=.83f+.47f*shade*a+.46f*caustic;
    body+=float3(1.39f,1.09f,.75f)*caustic;
    body=mix(body,float3(.001f,.009f,.021f),.74f*E(.79f,.97f,a));
    body=mix(body,env,fres)+max(env-.86f,0.f)*(.61f+.43f*a);
    body+=float3(.48f,.72f,.81f)*gauss((a-.974f)*57.f)*(.48f+.44f*sin(n.x*16.f+n.y*4.1f));
    return mix(c,body,E(px*.62f,-px*.62f,d));
}
kernel void glass(ARGS){
    float px=1.f/s.h,t=s.t;
    float2 p=pos(ij,s);
    float2 q=flex(p,t);
    float2 f=trail(t);
    float3 c=0.f;
    for(int i=0;i<4;i++){
        float2 off=rot(float2(.36f*px,0.f),TAU*i/4.f+.45f);
        c+=optical(q+off,t,px)/4.f;
    }
    float d=shape(q,t).d;
    float tilt=dot(q-f,float2(-.34f,1.f));
    float coc=.00078f*E(.004f,.16f,d)+.019f*E(.1f,.72f,abs(tilt))+.011f*E(.41f,1.61f,length(q-f));
    coc*=E(.0f,.061f,d);
    A[ij.y*s.w+ij.x]=float4(c,coc);
}
kernel void objective(ARGS){
    uint idx=ij.y*s.w+ij.x;
    float4 a=A[idx];float2 p=pos(ij,s);
    float3 c=a.rgb;float weight=1.f;
    float radius=a.w*s.h;
    if(radius>.55f){
        float2 b=rot(float2(0.f,radius),hash(float2(ij))*TAU); 
        for(int i=0;i<70;i++){
            float4 u=readAt(A,float2(ij)+b*sqrt((i+.5f)/70.f),s);
            float w=saturate(2.f*u.w/max(1.e-5f,a.w));
            c+=w*u.rgb;weight+=w;
            b=rot(b,2.39996f);
        }
        c/=weight;
    }
    float3 glow=0.f;
    float2 ring=float2(0.f,1.f);
    for(int i=0;i<18;i++){
        float3 k=readAt(A,float2(ij)+ring*(.0025f+.0016f*i)*s.h,s).rgb;
        glow+=max(k-1.f,0.f);ring=rot(ring,2.39996f);
    }
    c+=glow*.011f;
    c*=1.09f-.51f*sq(p);
    c=c/(1.f+.37f*c); c=pow(max(.0f,c),float3(.856f));
    c+=(hash(float2(ij)+.525f)-.5f)*.014f;
    writeRGB(rgb,idx,c);
}
