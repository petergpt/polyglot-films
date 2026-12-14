// 15 | A galaxy in mirror glaze.
// The coloured sugar flows along the geodesics of the mousse dome.
// Material coordinates wind around it as the turntable slows.
#define SAMPLES 7
#define HALATION .123f
#define VIGNETTE .182f
#define SHUTTER .362f
inline float amount15(float t){return blur(.006f,.827f,t);}
inline float spin15(float t){return 2.79f*t-.734f*t*t;}
inline float edge15(v3 p,float t){
    float a=atan2(p.z,p.x)-spin15(t);
    float u=amount15(t);
    float longDrip=pow4(sat(.5f+.5f*sin(8.f*a+1.67f*sin(a*3.f)+u*1.64f)));
    float scallop=sin(4.f*a+.716f*t)*.057f+.038f*sin(9.f*a-.79f*t)+.014f*cos(23.f*a);
    return .298f+1.487f*u+(scallop+.266f*longDrip)*sin(PI*u);
}
inline float satin15(v3 p,float t){
    float r=length(p.xz);
    float a=atan2(r,p.y+.33f);
    float front=edge15(p,t);
    float radius=1.033f+.015f*sin(20.1f*a-28.f*t)*expo((a-.364f)*4.13f)*inv(.52f,.77f,t);
    float d=length(p+C(0,.33f,0))-radius;
    float lip=front-a;
    float film=sx(d-.021f*expo((lip-.062f)*12.42f),-lip*.537f,.048f);
    film=sx(film,-.424f-p.y,.047f);
    float tail=blur(.548f,.677f,t);
    float neck=.121f+.037f*cos(p.y*12.74f+25.f*t)-.178f*tail;
    float x=.048f*sin(7.f*t+4.76f*p.y);
    float z=.033f*cos(p.y*8.91f+8.7f*t);
    float stream=length(p.xz-V(x,z))-neck;
    stream=sx(stream,.539f+1.47f*tail-p.y,.042f);
    film=sm(film,stream,.131f);
    return film;
}
inline v2 map15(v3 p,float t){
    float r=length(p.xz);
    float foam=sx(length(p+C(0,.33f,0))-.995f,-.354f-p.y,.035f);
    float cookie=sdBox2(V(r,p.y+.431f),V(.966f,.066f))-.021f;
    float glaze=satin15(p,t);
    float plate=sdBox2(V(r,p.y+.551f),V(1.394f,.028f))-.021f;
    float ring=length(V(r-1.337f,p.y+.494f))-.011f;
    v2 m=foam<cookie?V(foam,1):V(cookie,2);
    if(glaze<m.x)m=V(glaze,3);
    if(plate<m.x)m=V(plate,4);
    if(ring<m.x)m=V(ring,5);
    return m;
}
inline v3 surface15(v3 p,float t){
    v2 e=V(.00081f,-.00081f);
    return normalize(e.xyy*map15(p+e.xyy,t).x+e.yyx*map15(p+e.yyx,t).x+
                     e.yxy*map15(p+e.yxy,t).x+e.xxx*map15(p+e.xxx,t).x);
}
inline v3 cosmos15(v3 p,float t){
    float r=length(p.xz);
    float theta=atan2(r,p.y+.33f);
    float a=atan2(p.z,p.x);
    float clock=amount15(t);
    float stream=blur(.704f,.847f,p.y);
    float unwind=clock*.562f+.16f*t;
    float arc=(theta-.63f*unwind)+.05f*stream*sin(a*4.f);
    float spin=spin15(t)-3.35f*theta-.49f*sin(4.32f*theta)+.81f*unwind+.27f*stream*sin(6.f*p.y+9.f*t);
    v2 q=dir(a-spin)*(1.264f*theta/(1.f+.33f*theta)+.049f*(1.f-unwind)*blur(.0f,.186f,theta))*1.22f;
    q=mix(q,V(p.x*3.126f,.621f*p.y+.983f*t),stream);
    q+=V(.151f*arc,.095f*t);
    // Two scales of advected curl, with a sharp mineral boundary between
    // neighbouring runs of dark cocoa, blue, fuchsia and milk white.
    v2 fold=V(fb(q*1.13f),fb(q*1.31f+3.46f));
    v2 g=q+.591f*(fold-.5f);
    float m=fb(g*1.83f+.611f*fold);
    v2 rolled=g+V(.415f,-.181f)*m+.097f*V(fb(g*3.7f),fb(g*4.31f+m));
    float flow=fb(rolled*1.51f+V(.349f,.108f)*m);
    float dust=fb(rolled*13.86f+.48f*flow);
    float color=flow+.076f*(m-.42f)+.029f*(dust-.5f);
    v3 indigo=C(.002f,.001f,.019f),blue=C(.001f,.023f,.29f),turquoise=C(.002f,.287f,.582f);
    v3 rose=C(.673f,.004f,.151f),violet=C(.069f,.002f,.171f);
    v3 base=mix(indigo,blue,blur(.223f,.449f,color));
    base=mix(base,turquoise,blur(.411f,.501f,color));
    base=mix(base,indigo,blur(.477f,.532f,color));
    base=mix(base,violet,blur(.521f,.634f,color));
    base=mix(base,rose,blur(.606f,.746f,color));
    base=mix(base,C(1.538f,.591f,.637f),blur(.712f,.869f,color));
    base+=C(.121f,.661f,.942f)*expo((color-.491f)*171.f);
    base+=C(.29f,.031f,.461f)*expo((color-.584f)*193.f);
    base+=C(.873f,.277f,.139f)*expo((color-.673f)*151.f);
    base*=.44f+.78f*dust;
    float cloud=blur(.49f,.76f,dust+.146f*fold.x);
    base+=C(.022f,.0061f,.046f)*cloud;
    // Gold leaf and tiny points of light remain trapped in the viscous film.
    float metal=blur(.797f,.93f,fb(q*15.3f)+.149f*n2(q*143.f)+.081f*n2(q*279.f));
    base=mix(base,C(2.011f,.819f,.094f)*(.81f+.564f*dust),metal);
    for(int i=0;i<3;i++){
        v2 point=rot(q,1.2f*i)*(16.f+i*31.76f);
        v2 rnd=h22(floor(point)+i*5.16f);
        v2 dv=f2(point)-.22f-.56f*rnd;
        float light=expo(length(dv)*16.87f)+.42f*expo(length(dv)*6.27f);
        if(i==0)light+=.32f*expo(length(dv)*3.8f)*expo(fmin(fabs(dv.x),fabs(dv.y))*58.f);
        base+=C(1.86f,1.321f,.746f)*light*pow4(pow4(rnd.y));
    }
    return base;
}
inline v3 studio15(v3 r,float t){
    float key=panel(r,normalize(C(-.84f,.567f,.317f)),.082f,.817f,.069f);
    float fill=panel(r,normalize(C(.69f,.561f,-.62f)),.078f,.762f,.071f);
    float strip=panel(r,normalize(C(-.26f,.85f,-.65f)),.947f,.042f,.061f);
    float glow=phong(r,normalize(C(-.46f,.221f,-.64f)),38.f);
    return C(.112f,.121f,.176f)*(.39f+sat(.28f+r.y))
          +C(.746f,.917f,1.08f)*(key*5.61f+strip*1.59f)
          +C(1.f,.536f,.613f)*(fill*4.28f+glow*1.91f);
}
inline v3 shade15(v3 p,v3 n,v3 d,int id,float t){
    float rough=n3(p*196.f),grain=fb3(p*36.3f);
    float r=length(p.xz);
    v3 key=normalize(C(-.62f,.71f,.49f));
    float lit=sat(dot(n,key));
    v3 col=C(.101f,.042f,.03f);
    if(id==1){
        n=normalize(n+.069f*(C(n3(p*184.f),rough,n3(p*112.f))-.5f));
        col=C(.976f,.772f,.567f)*(.553f+.396f*grain+.237f*rough);
        col*=.26f+.84f*lit;
        float gap=atan2(r,p.y+.33f)-edge15(p,t);
        col*=.482f+.518f*blur(.016f,.101f,gap);
    }else if(id==2){
        col=C(.36f,.114f,.024f)*(.183f+.89f*grain+.341f*rough)*(.21f+.89f*lit);
    }else if(id==3){
        float fresnel=fres(sat(-dot(n,d)),.071f);
        v3 material=cosmos15(p,t);
        v3 reflect=studio15(refl(d,n),t);
        col=material*(.41f+.66f*lit+.168f*sat(n.y));
        col=mix(col,reflect,fresnel)+C(.636f,.817f,.951f)*1.24f*phong(refl(d,n),key,441.f);
        col+=C(.036f,.059f,.227f)*pow4(sat(1.f+dot(d,n)));
    }else if(id==4){
        col=C(.012f,.021f,.043f)*(.327f+.68f*grain+.141f*rough)+.023f*studio15(refl(d,n),t);
        col+=cosmos15(C(p.x,-.23f,p.z),t)*.051f*expo((r-1.043f)*8.f)*amount15(t);
        col*=.216f+.784f*blur(.914f,1.216f,r);
    }else col=C(1.54f,.754f,.153f)*(.236f+.82f*lit+.171f*boxes(refl(d,n),.061f));
    return col;
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    float angle=.25f+1.126f*blur(.129f,1.029f,t);
    v3 look=C(.023f, .062f-.302f*sin(t*PI),0);
    v3 eye=look+ry(C(0,4.67f*sin(angle),4.67f*cos(angle)),.32f-.746f*t);
    v3 d=camera(eye,look,uv,4.629f-.944f*blur(.028f,.766f,t));
    v3 j=ry(rx((v3)(lens*.014f,0.f),-angle),.32f-.746f*t);
    eye+=j;d=normalize(d-j/4.108f);
    float a=2.39f;
    int id=-1;
    for(int i=0;i<96;i++){
        v3 p=eye+d*a;
        v2 h=map15(p,t);
        if(h.x<.00069f){id=(int)h.y;break;}
        if(a>6.717f||p.y<-.64f)break;
        a+=.839f*h.x;
    }
    v3 col=C(.004f,.002f,.016f)+C(.044f,.027f,.128f)*expo(length(uv-V(-.827f,.697f)));
    if(id>0){
        v3 p=eye+a*d;
        col=shade15(p,surface15(p,t),d,id,t);
    }
    return col;
}
