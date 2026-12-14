// 03 | A lathed beech dipper rising through a bath of honey.
// Trace the front interface, then travel inside the amber until the ray
// finds either the carved wood or the back surface. A neck snaps in flight.
#define SAMPLES 5
#define HALATION .142f
#define VIGNETTE .135f
typedef struct {v3 head;float tilt;float t;float root;float level;float bead;float touch;} gather3;
inline gather3 rig3(float t){
    gather3 s;
    s.t=t;
    float up=blur(.01f,.85f,t);
    s.head=C(.19f-.25f*up,.027f+.687f*up,-.013f);
    s.tilt=.37f-.179f*up;
    s.root=s.head.x-.427f-.046f*sin(t*7.f);
    s.level=s.head.y-.39f-.48f*sin(s.tilt);
    s.bead=s.level-.12f-.28f*blur(.12f,.662f,t)-19.3f*sq(fmax(0.f,t-.655f));
    s.touch=blur(.789f,.837f,t);
    return s;
}
inline float wood3(v3 p,gather3 s){
    v3 q=rz(p-s.head,-s.tilt);
    float r=length(q.yz);
    float x=q.x-.213f*clamp(rint(q.x/.213f),-3.f,3.f);
    float section=sdBox2(V(x,r),V(.022f,.32f-.118f*q.x*q.x))-.048f;
    float core=sdBox2(V(q.x,r),V(.603f,.169f))-.074f;
    float handle=sdBox2(V(q.x-1.77f,r),V(1.46f,.076f+.061f*expo((q.x-.81f)*7.f)))-.029f;
    return fmin(fmin(core,section),handle);
}
inline float honey3(v3 p,gather3 s){
    float t=s.t;
    v3 q=rz(p-s.head,-s.tilt);
    float r=length(q.yz);
    float sculpt=.413f-.127f*q.x*q.x+.013f*cos(29.49f*q.x-.35f*sin(11.f*t))+.016f*sin(q.y*16.f+3.56f*t);
    float coat=sdBox2(V(q.x,r),V(.60f,sculpt-.116f))-.13f;
    float f=sat((s.level-p.y)/.38f);
    float u=blur(.18f,.653f,t);
    float x=s.root+.022f*sin((p.y-s.level)*6.f+3.6f*t)*f;
    float radial=length(p.xz-V(x,-.013f));
    float tip=s.level-.11f-.265f*u+.256f*blur(.652f,.75f,t);
    float wide=.073f-.061f*u+.047f*blur(.679f,.833f,t);
    float thread=radial-wide-.103f*expo((p.y-s.level-.039f)*10.2f);
    thread=sx(thread,fmax(p.y-s.level-.172f,tip-p.y),.034f);
    float bead=length((p-C(s.root-.016f,s.bead,-.013f))*C(1,.728f+.295f*blur(.646f,.793f,t),1))
              -.094f-.037f*u;
    float d=sm(coat,thread,.152f);
    d=sm(d,bead,.091f);
    float bridgeTime=inv(.065f,.3f,t);
    float lower=radial-.048f*bridgeTime+.13f*(1.f-bridgeTime);
    lower=sx(lower,p.y-s.level,.03f);
    d=sm(d,lower,.078f);
    // A tiny secondary pendant clings to the lower right ridges.
    float bud=length((p-(s.head+C(.204f,-.411f+.051f*s.tilt,.011f)))*C(1,.53f,1))-.036f-.029f*blur(.16f,.9f,t);
    d=sm(d,bud,.072f);
    float rr=length(p.xz-V(-.416f,-.013f));
    float ripples=.025f*sin(24.f*rr-22.f*t)*expo((rr-.7f*t)*3.6f)*inv(.45f,.84f,t)
                 +.071f*sin(rr*23.f-78.f*(t-.812f))*expo((rr-4.8f*(t-.812f))*6.6f)*s.touch;
    float pool=p.y+.767f-ripples-.033f*sin(p.x*3.4f+.67f*t)*sin(p.z*3.9f+.84f*t)*inv(1.f,3.3f,fabs(p.z));
    return sm(d,pool,.127f);
}
inline v3 nhoney(v3 p,gather3 s) {
    v2 e=V(.00071f,-.00071f);
    return normalize(e.xyy*honey3(p+e.xyy,s)+e.yyx*honey3(p+e.yyx,s)
                    +e.yxy*honey3(p+e.yxy,s)+e.xxx*honey3(p+e.xxx,s));
}
inline v3 nwood(v3 p,gather3 s) {
    v2 e=V(.0011f,-.0011f);
    return normalize(e.xyy*wood3(p+e.xyy,s)+e.yyx*wood3(p+e.yyx,s)
                    +e.yxy*wood3(p+e.yxy,s)+e.xxx*wood3(p+e.xxx,s));
}
inline v3 field3(v2 q,float t){
    float cloud=fb(1.77f*q+V(t*.11f,0));
    float h=blur(-.16f,1.f,q.y+.74f*cloud);
    v3 col=mix(C(.0021f,.013f,.009f),C(.097f,.213f,.074f),h)*(.08f+cloud);
    col+=C(1.f,.69f,.16f)*1.31f*expo(length(q-V(-1.04f,.52f))*1.51f)*cloud;
    for(int j=0;j<4;j++){
        v2 a=q*(1.26f+j*1.186f)+V(3.13f*j+.13f*t,.13f*t+j);
        v2 id=floor(a);
        v2 rnd=h22(id+51.f*j);
        float light=h2(id+37.f*j);
        float b=bokeh(f2(a)-.324f-.352f*rnd,.08f+.14f*light,.088f);
        col+=C(1,.91f,.52f)*b*(.015f+.69f*pow4(light))*(.07f+.93f*blur(-.28f,.62f,q.y));
    }
    return col;
}
inline v3 reflections3(v3 r){
    v3 warm=C(1,.81f,.41f);
    v3 sky=C(1,.93f,.81f);
    float light=phong(r,normalize(C(-.76f,.44f,-.85f)),22.f);
    return sky*(.84f*boxes(r,.055f)+2.68f*panel(r,normalize(C(.68f,.034f,.79f)),.062f,.84f,.045f))
         +warm*(6.34f*light+1.69f*sat(.2f+r.y)*sat(-r.z));
}
inline v3 beech(v3 p,v3 n,v3 d,gather3 s){
    v3 q=rx(rz(p-s.head,-s.tilt),1.16f*s.t);
    float r=length(q.yz-V(.055f,.042f));
    float phase=178.f*r+4.4f*n3(q*C(2,11,15))+2.f*cos(q.x*4.f)+2.f*q.x;
    float grain=sin(phase)+.42f*sin(phase*2.15f)+.31f*sin(phase*3.31f);
    float pores=n3(q*C(35,302,278));
    float lit=sat(dot(n,normalize(C(-.39f,.86f,.71f))));
    float occ=blur(.18f,.365f,length(q.yz))+.32f;
    float guard=mix(occ,1.f,blur(.68f,.72f,q.x));
    return C(.72f,.338f,.114f)*(.79f+.16f*grain+.29f*pores)*(.24f+1.12f*lit)*guard+
           C(.118f,.079f,.043f)*phong(refl(d,n),normalize(C(-.4f,.8f,.62f)),14.f);
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    gather3 s=rig3(t);
    float lensZoom=4.29f+.64f*t+.21f*sin(t*5.5f);
    v3 focus=C(-.14f-.12f*t,.005f,.01f),eye=C(-.34f+.52f*t,.44f-.3f*t,4.67f);
    v3 d=camera(eye,focus,uv,lensZoom);
    v3 aperture=(v3)(lens,0.f)*.018f;
    d=normalize(d-aperture/length(eye-focus));eye+=aperture;
    float a=2.48f;
    float wd=0.f,hd=0.f;
    for(int i=0;i<84;i++){
        v3 p=eye+d*a;
        hd=honey3(p,s);wd=wood3(p,s);
        if(fmin(wd,hd)<.00055f || a>11.f)break;
        a+=.83f*fmin(wd,hd);
    }
    v3 background=field3(uv*.966f+V(.21f*t,.03f),t);
    float level=eye.y+9.37f*d.y+.767f;
    v3 farPool=mix(C(.63f,.163f,.025f)+.087f*background,background,blur(-.18f,.17f,level));
    if(a>9.f || fmin(wd,hd)>.007f)return farPool;
    v3 p=eye+d*a;
    if(wd<hd) return beech(p,nwood(p,s),d,s);
    v3 n=nhoney(p,s);
    float fresnel=fres(sat(dot(n,-d)),.035f);
    v3 rr=refl(d,n);
    v3 reflection=reflections3(rr);
    if(p.y<-.64f) {
        v3 proj=s.head-p;
        float falloff=length(proj-rr*dot(proj,rr));
        v3 glazing=C(.63f,.136f,.012f)+C(.22f,.074f,.007f)*fb(rr.xy*4.f+t*.17f);
        glazing+=C(2.1f,.98f,.271f)*phong(rr,normalize(C(-.29f,.245f,-1.f)),54.f);
        glazing*=1.f-.84f*inv(.182f,.694f,falloff);
        reflection=glazing;
    }
    v3 transmitted=refr(d,n,1.f/1.478f);
    float thickness=.0021f;
    v3 g=p;
    for(int i=0;i<42;i++){
        g=p+transmitted*thickness;
        wd=wood3(g,s);hd=-honey3(g,s);
        if(fmin(wd,hd)<.0004f || thickness>1.65f)break;
        thickness+=fmin(wd,hd)*.84f;
    }
    v3 beam=0.f;
    if(wd<=hd){
        beam=beech(g,nwood(g,s),transmitted,s)*C(1.36f,.578f,.095f);
    }else{
        v3 back=-nhoney(g,s);
        v3 out=refr(transmitted,back,1.478f);
        beam=C(1.f,.69f,.295f)*(.116f+.83f*reflections3(out));
        beam+=C(1.76f,.844f,.18f)*phong(out,normalize(C(.17f,.68f,-.92f)),6.f);
    }
    v3 absorb=exp(-thickness*C(1.41f,7.9f,34.8f));
    v3 honey=beam*absorb+C(.081f,.012f,.0003f)*(1.f-absorb);
    // A trail of small air inclusions on the moving meniscus.
    v2 texture=V(p.x+.43f*p.z,p.y-s.head.y+.23f*t);
    if(p.y<-.647f)texture=p.xz*1.14f+.014f*t;
    v4 bubble=cells(texture*27.f,.96f);
    float dr=length(bubble.xy)/(.047f+.16f*pow4(bubble.z));
    float ring=expo((dr-.86f)*4.f)*blur(.58f,.96f,bubble.z);
    honey+=C(1,.66f,.17f)*ring*sat(.46f-3.4f*bubble.y)*.74f;
    v3 color=mix(honey,reflection,fresnel);
    color+=C(1,.86f,.49f)*8.31f*phong(refl(d,n),normalize(C(-.92f,.46f,.19f)),317.f);
    return mix(color,farPool,blur(5.83f,8.76f,a));
}
