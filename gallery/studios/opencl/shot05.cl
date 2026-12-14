// 05 | Two matching fracture surfaces, a slowly increasing gap and the
// paths of the air bubbles released by it. Light crosses each piece.
#define SAMPLES 6
#define VIGNETTE .133f
#define HALATION .103f
inline v3 localIce(v3 p,float t,float side) {
    float apart=blur(.375f,1.039f,t);
    v3 center=C(-.37f+.54f*t,-.024f-.098f*sin(t*TAU),.062f);
    p-=center+side*apart*C(.84f,.532f,.206f);
    p=ry(p,-.59f-1.01f*t-side*.31f*apart);
    p=rz(p,.14f-.305f*t+side*.495f*apart);
    return rx(p,.284f+.265f*t+side*.14f*apart);
}
inline float fault(v3 p){
    return p.y-.28f*p.x+.096f*p.z+.079f*sin(6.4f*p.z+3.1f*p.x)
        +.026f*sin(14.2f*p.x-4.7f*p.z)+.011f*cos(28.f*p.z+8.3f*p.x);
}
inline float ice(v3 p,float t,float side){
    v3 q=localIce(p,t,side);
    float mould=sdfBox(q,C(.527f,.531f,.516f))-.143f;
    float melt=.011f*cos(q.z*13.4f+q.x*8.3f)*cos(q.y*11.7f)+.008f*sin(q.x*13.4f+q.y*5.67f);
    if(side==0.f)return mould+melt;
    float split=-side*fault(q)+.003f;
    return sx(mould+melt,split,.016f);
}
inline v3 iceNormal(v3 p,float t,float side) {
    v2 e=V(.0016f,-.0016f);
    v3 n=normalize(e.xyy*ice(p+e.xyy,t,side)+e.yyx*ice(p+e.yyx,t,side)
                 +e.yxy*ice(p+e.yxy,t,side)+e.xxx*ice(p+e.xxx,t,side));
    v3 q=localIce(p,t,side);
    v3 b=C(n3(q*11.f),n3(q*12.f+33.f),n3(q*14.f+14.f))-.5f;
    float crack=inv(.02f,.069f,fabs(fault(q)))*blur(.28f,.4f,t)*fabs(side);
    return normalize(n+(.095f+.64f*crack)*b);
}
inline v3 pool5(v2 q,float t) {
    float glow=expo(length(q-V(.95f,.87f))*.83f);
    v3 col=C(.0018f,.019f,.048f)+C(.005f,.344f,.682f)*glow;
    float a=atan2(q.x-1.84f,q.y-2.57f);
    float beam=fb(V(a*11.f+.56f*t,t*.41f))*.74f+.26f*n2(V(a*56.f+t*.33f,.5f));
    col+=C(.014f,.226f,.313f)*beam*beam*(.61f+q.y*.58f);
    col+=C(.028f,.78f,.922f)*expo((q.y-1.14f)*4.f)*beam;
    return col;
}
inline v3 iceEnv(v3 r,float t) {
    float sun=phong(r,normalize(C(.74f,.58f,-.55f)),11.f);
    float key=panel(r,normalize(C(-.43f,.64f,-.82f)),.24f,.73f,.06f);
    float cyan=panel(r,normalize(C(.65f,-.48f,-.36f)),.07f,.95f,.08f);
    return C(.46f,.75f,1.f)*(.053f+.725f*boxes(r,.055f))+C(.087f,.65f,.81f)*(1.24f*sat(r.y)+2.1f*cyan)
         +C(.89f,1.f,1.f)*(6.46f*sun+3.3f*key)+C(.48f,.55f,.94f)*phong(r,normalize(C(-.5f,-.15f,1.f)),21.f);
}
inline v3 icicle(v3 point,v3 ray,float t,float side,float seed) {
    v3 n=iceNormal(point,t,side);
    float f=fres(sat(-dot(ray,n)),.036f);
    v3 inside=refr(ray,n,1.f/1.311f);
    v3 spec=iceEnv(refl(ray,n),t);
    float d=.003f;
    for(int i=0;i<44;i++){
        float h=-ice(point+inside*d,t,side);
        if(h<.00068f || d>2.3f)break;
        d+=h*.638f;
    }
    v3 exit=point+inside*d;
    v3 back=-iceNormal(exit,t,side);
    v3 out=refr(inside,back,1.311f);
    float internal=blur(.49f,.755f,sat(-dot(inside,back)));
    v3 light=iceEnv(out,t);
    v3 q=localIce(point,t,side),q2=localIce(exit,t,side);
    // Air inclusions and compressed fan-shaped fractures, embedded through the ice.
    float snow=0.f,cracks=0.f,frost=0.f;
    for(int j=0;j<12;j++){
        v3 u=mix(q,q2,((float)j+seed)/12.f);
        float grain=n3(u*46.f);
        float m=n3(u*5.64f+.48f*grain);
        float cloud=expo(length(u-C(-.16f,.094f,.12f))*2.39f);
        snow+=blur(.585f,.82f,m)*(.127f+.87f*grain)*cloud;
        float bands=fabs(fault(u))-.18f*fb(u.xz*4.f+.079f*grain);
        float shear=exp(-13.f*fabs(bands))*.58f*blur(.32f,.55f,m);
        cracks+=shear*blur(.18f,.39f,t);
        frost+=blur(.79f,.87f,grain);
    }
    
    float vein=cells(q.xz*4.3f+q.y*.85f,1.f).w;
    float sparkle=expo(vein*43.f)*(.19f+.43f*blur(.64f,.89f,n3(q*13.4f)));
    v4 air=cells((q.xz+q.yy*.716f)*19.4f,.92f);
    float bubble=length(air.xy)/(.031f+.166f*pow4(air.z));
    float micro=expo((bubble-.73f)*6.7f)*blur(.61f,.83f,air.z);
    v3 through=light*exp(-d*C(2.15f,.761f,.305f))*(.098f+.638f*internal);
    float flash=expo((t-.387f)*25.f)*expo(fault(q)*5.f);
    float plane=inv(.021f,.052f,fabs(fault(q)))*blur(.298f,.392f,t)*fabs(side);
    v3 haze=C(.28f,.814f,.99f)*(.018f+snow*.11f+frost*.038f+cracks*.063f+sparkle*.24f+micro*.57f);
    haze+=C(.64f,.942f,1.f)*(plane*(.108f+.24f*fb(q.xz*26.f))+flash*.89f);
    return mix(through+haze,spec,f)+C(.85f,.97f,1.f)*phong(refl(ray,n),normalize(C(-.64f,.62f,.47f)),344.f)*2.5f;
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    v3 eye=C(.12f*sin(t*3.f),.15f,4.87f);
    v3 d=camera(eye,C(.034f,.033f,0),uv,4.43f+.27f*sin(t*PI)-1.27f*blur(.412f,1.024f,t));
    v3 jitter=(v3)(lens*.01f,0.f);eye+=jitter;d=normalize(d-jitter/4.87f);
    float depth=9.f,side=1.f;
    float crackTime=.151f+.094f*(uv.x+1.16f);
    int cut=t>crackTime;
    float a=3.16f;
    for(int i=0;i<76;i++){
        v3 pos=eye+a*d;
        float top=ice(pos,t,cut?1.f:0.f),bot=cut?ice(pos,t,-1.f):top;
        float h=fmin(top,bot);
        if(h<.00073f){depth=a;side=cut?(top<bot?1.f:-1.f):0.f;break;}
        if(a>6.78f)break;
        a+=h*.663f;
    }
    v3 color=pool5(uv,t);
    if(depth<8.f){
        color=icicle(eye+d*depth,d,t,side,lens.y*.38f+.49f);
        if(cut && t<crackTime+.047f)color=mix(icicle(eye+d*depth,d,t,0.f,lens.y*.38f+.49f),color,blur(0,.047f,t-crackTime));
    }
    // Dissolved air drifts slowly upward. The release jet runs faster.
    for(int i=0;i<6;i++){
        float scale=2.3f+i*2.98f;
        v2 q=(uv+V(.03f*sin(3.7f*t+i),-t*(.49f+.13f*i)))*scale+2.39f*i;
        v2 b=h22(floor(q)),u=f2(q)-.5f-.547f*(b-.5f);
        float radius=.045f+.128f*pow4(b.x);
        float defocus=(i==0?.036f:.008f);
        float r=length(u+defocus*lens)/radius;
        if(r<1.f && b.y>.658f && (depth>8.f || i<2)){
            v3 n=(v3)((u+defocus*lens)/radius,sqrt(sat(1.f-r*r)));
            float rim=expo((r-.86f)*7.1f);
            float glint=phong(n,normalize(C(.56f,.56f,.69f)),49.f);
            color=color*(.79f+.163f*r)+C(.44f,.82f,.94f)*(.31f*rim+1.43f*glint)*b.x;
        }
    }
    float time=fmax(0.f,t-.361f);
    for(int i=0;i<74;i++){
        v3 rnd=h13(i+403);
        float age=time-.154f*rnd.x;
        if(age<0.f) continue;
        v2 q=V(-.074f,.05f)+V(rnd.y-.5f,.13f*(rnd.y-.5f))+
            V((rnd.y-.5f)*3.1f,.67f+1.48f*rnd.z)*age;
        q.x+=.082f*sin(17.f*age+i);
        float rad=.0024f+.018f*pow4(h1(i+113));
        float r=length(uv-q)/rad;
        if(r<1.f)color+=C(.75f,.94f,1.f)*(.14f+.82f*expo((r-.66f)*5.39f))*blur(0,.051f,age);
    }
    return color;
}
