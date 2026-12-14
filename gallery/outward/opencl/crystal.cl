// Thirteen pairs of clipping planes cut small, uneven facets off a cube.
// One ray goes through the entry and exit faces and can reflect internally.
typedef struct {float lo,hi;v3 enter,leave;} Interval;
inline v3 inside(v3 v,Pose p){
    return rz(ry(rx(v,p.tilt+p.pitch),p.yaw),p.roll);
}
inline v3 outside(v3 v,Pose p){
    return rx(ry(rz(v,-p.roll),-p.yaw),-p.pitch-p.tilt);
}
inline void slab(v3 o,v3 d,v3 plane,float w,Interval *a){
    float denom=dot(d,plane);
    float side=denom<0.f?-1.f:1.f;
    float u=dot(o,plane)*side;
    float base=1.f/fmax(.000001f,fabs(denom));
    float lo=(-w-u)*base;
    float hi=( w-u)*base;
    if(lo>a->lo){a->lo=lo;a->enter=-plane*side;}
    if(hi<a->hi){a->hi=hi;a->leave=plane*side;}
}
inline Interval crystal(v3 o,v3 d){
    Interval a={-1.e5f,1.e5f,C(0,1,0),C(0,1,0)};
    slab(o,d,C(1,0,0),.415f,&a);
    slab(o,d,C(0,1,0),.391f,&a);
    slab(o,d,C(0,0,1),.396f,&a);
    slab(o,d,C(1,1,0),.719f,&a);
    slab(o,d,C(1,-1,0),.743f,&a);
    slab(o,d,C(1,0,1),.747f,&a);
    slab(o,d,C(1,0,-1),.719f,&a);
    slab(o,d,C(0,1,1),.724f,&a);
    slab(o,d,C(0,-1,1),.702f,&a);
    slab(o,d,C(1,1,1),1.02f,&a);
    slab(o,d,C(1,-1,1),1.016f,&a);
    slab(o,d,C(-1,1,1),1.024f,&a);
    slab(o,d,C(1,1,-1),1.042f,&a);
    return a;
}
inline float frozen(v3 eye,v3 ray,Pose cam,v3 *col,float *through){
    v3 o=inside(eye-C(cam.cubeX,cam.cubeY,cam.cubeZ),cam);
    v3 d=inside(ray,cam);
    if(length(cross(o,d))>.722f)return INF;
    Interval a=crystal(o,d);
    if(a.lo>a.hi||a.hi<0.f||a.lo<.001f)return INF;
    float f=cam.f;
    v3 p=o+a.lo*d;
    v3 n=normalize(a.enter);
    v3 warp=C(n3(6.62f*p),n3(8.13f*p+3.23f),n3(7.96f*p+5.413f))-.5f;
    float ridges=1.f-sat((dot(fabs(p),C(1,1,1))-.571f)*2.12f);
    float fissure=fb3(p*13.46f+warp*.498f);
    float frost=expo((fissure-.493f)*171.f)*(.11f+.351f*(1.f-ridges));
    float face=blur(.991f,.998f,n.z);
    v3 normal=normalize(n+warp*.134f+frost*.131f);
    v3 refracted=refr(d,normal,.755f);
    Interval path=crystal(p,refracted);
    v3 back=p+path.hi*refracted;
    v3 exitnormal=-normalize(path.leave+.127f*warp);
    v3 exitdir=refr(refracted,exitnormal,1.318f);
    v3 edge=room(outside(refl(d,normal),cam),f);
    int tir=dot(exitdir,exitnormal)>0.f;
    if(tir){
        Interval bounce=crystal(back,exitdir);
        exitdir=refr(exitdir,-normalize(bounce.leave+.087f*warp),1.318f);
    }
    v3 wt=outside(exitdir,cam);
    float horizon=sat(-wt.y*4.f);
    v3 light=room(wt,f);
    float streak=fb(back.xy*11.f+3.71f*back.z);
    float glint=expo((streak-.466f)*87.f);
    float submerge=blur(59.f,68.f,f);
    v3 sea=mix(C(.002f,.041f,.137f),C(.112f,.772f,.874f),sat(.304f+wt.y*.811f+.72f*streak));
    sea*=.546f+.217f*streak+.24f*fb3(back*13.f);
    sea+=C(.28f,1.35f,1.37f)*glint;
    v3 ref=mix(sea,light*(tir?.311f:.596f),.274f+.486f*horizon+.14f*submerge);
    ref=mix(ref,MANGO*(.676f+1.945f*streak+.516f*glint),blur(45.f,67.f,f)*sat(.24f-.744f*wt.y));
    ref*=mix(C(1,.938f,.896f),C(.206f,.781f,.959f),sat(path.hi));
    float fresnel=fres(sat(-dot(normal,d)),.036f);
    v3 ice=mix(ref,edge,fresnel);
    float facet=fabs(dot(n,d));
    float crease=fb3(back*9.f+n*.713f);
    float jewel=blur(.41f,.593f,crease);
    float facetEdge=1.f-smoothstep(.018f,.082f,fmin(.737f-fabs(p.x)-fabs(p.z),.713f-fabs(p.y)-fabs(p.z)));
    ice*=.621f+.617f*jewel+.119f*facet;
    ice*=1.f-.49f*facetEdge;
    ice+=AIR*frost*.61f+AIR*pow4(1.f-ridges)*.12f;
    ice+=C(.139f,.411f,.49f)*expo((facet-.36f)*15.3f);
    ice+=C(.279f,.43f,.519f)*expo((crease-.534f)*93.f);
    float sparkle=phong(outside(refl(d,normal),cam),SUN,146.f);
    ice+=GOLD*sparkle*19.f;
    float crush=0.f;
    // Rounded veins of trapped air run under the largest facet and show
    // the thickness of the ice before its rim appears over the old view.
    for(int j=0;j<2;j++){
        v2 core=(p.xy+(j?back.yx:back.xy)*.138f)*(11.81f+17.13f*j);
        v4 pockets=cells(core,.928f);
        float rr=length(pockets.xy)/(.021f+.142f*pow4(pockets.z));
        float ring=expo((rr-.831f)*5.f)+.29f*expo((rr-.43f)*2.76f);
        crush+=ring*blur(.36f,.812f,pockets.z);
    }
    ice+=AIR*.928f*crush;
    // At glancing incidence the front face goes silver, then turns away.
    float extent=sat((fmax(fabs(p.x),fabs(p.y))-.176f)*4.93f);
    float rim=pow4(extent);
    float rise=blur(3.f,18.f,f);
    float glancing=blur(.81f,1.552f,cam.yaw+.206f*p.x);
    float cover=blur(35.f,43.f,f);
    float flash=expo((cam.yaw+1.037f*p.x+.18f*p.y-1.168f)*8.97f);
    float varnish=rise*sat(.067f+.286f*rim+.549f*crush+.393f*frost+.246f*glancing+flash*.825f);
    float blocked=blur(.23f,.34f,cover+.173f*p.x);
    float aperture=face*(1.f-blocked)*inv(43.f,46.f,f);
    v3 mirror=C(.013f,.179f,.328f)*(.6f+.366f*streak)+edge*.173f+AIR*(frost+.66f*crush+flash*2.197f);
    *col=mix(ice+AIR*flash*face*1.7f,mirror,aperture);
    *through=aperture*(1.f-varnish);
    return a.lo;
}
