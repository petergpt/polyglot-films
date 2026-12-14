// 10 | Expansion under pressure. The split hull hinges away and inflated
// lobes roll out around the warm centre before the neighbours catch up.
#define SAMPLES 6
#define SHUTTER .41f
#define VIGNETTE .147f
#define HALATION .094f
inline float shell10(v3 p,float pressure,float open,float side) {
    p.y+=.208f*open;
    p.x-=side*(.253f*open);
    p=rz(p,-side*.99f*open);
    p.x*=1.f-.54f*p.y;
    float v=length(p*C(1.159f,.962f,1.394f))-.403f-.016f*pressure;
    v=sx(v,p.y-.359f-.012f*pressure,.116f);
    return fmax(fabs(v)-.013f,-side*(p.x+.027f*sin(19.f*p.y+3.4f*p.z)+.024f*cos(32.f*p.z)+.009f*sin(65.f*p.y))+.006f*pressure)*.543f;
}
inline v2 map10(v3 p,float t){
    float pressure=blur(.043f,.284f,t);
    float open=blur(.263f,.571f,t);
    float split=fmin(shell10(p,pressure,open,1.f),shell10(p,pressure,open,-1.f));
    // Expansion is deliberately asymmetric, with later and smaller petals.
    float cloud=length((p-C(0,.027f,0))*C(1.05f,1.02f,1.16f))-.288f-.252f*open;
    float swell=blur(.229f,.458f,t);
    for(int i=0;i<8;i++){
        v3 b=h13(i+921);
        float k=blur(.244f+b.x*.082f,.457f+b.y*.172f,t);
        float angle=2.39f*i;
        float h=1.f-(i+.48f)/4.f;
        v2 lateral=dir(angle)*sqrt(sat(1.f-h*h));
        v3 origin=C(lateral.x,h+.21f,lateral.y)*(.586f+.142f*b.y)*k;
        v3 q=p-origin;
        float r=(.234f+.191f*b.z)*k;
        float lobe=length(q)-r;
        v3 extra=origin+C(.125f*cos(3.f*i),.13f,.196f*sin(4.1f*i))*k;
        float cap=length(p-extra)-r*.661f;
        cloud=sm(cloud,sm(lobe,cap,.064f),.091f);
    }
    float folds=.043f*sin(11.6f*p.x+4.3f*p.z)*sin(16.7f*p.z+9.7f*p.y)*cos(13.4f*p.y)
               +.016f*cos(21.f*p.y-19.f*p.x)*sin(25.f*p.z)+.009f*sin(64.1f*p.x+17.9f*p.y)*cos(39.f*p.z);
    cloud=(cloud+swell*folds)*.557f;
    return V(fmin(split,cloud),split<cloud?1.f:2.f);
}
inline v3 normal10(v3 p,float t){
    v2 e=V(.0017f,-.0017f);
    return normalize(e.xyy*map10(p+e.xyy,t).x+e.yyx*map10(p+e.yyx,t).x+
                     e.yxy*map10(p+e.yxy,t).x+e.xxx*map10(p+e.xxx,t).x);
}
inline v3 seasoning10(v3 p,v3 n,v3 d,int kind,float t){
    float coarse=fb3(p*9.67f),grain=fb3(p*49.1f),micro=n3(p*189.f);
    v3 bump=C(n3(p*61.f),n3(p*78.f),n3(p*83.f))-.5f;
    n=normalize(n+bump*(kind==1?.069f:.249f));
    v3 key=normalize(C(-.44f,.773f,.51f));
    float f=sat(-dot(n,d)),nl=sat(dot(n,key));
    v3 r=refl(d,n);
    float occ=1.f;
    for(int i=1;i<=4;i++){
        float gap=.022f*i*i;
        occ*=.411f+.589f*sat(1.77f*map10(p+gap*n,t).x/gap);
    }
    float side=sat(dot(n,normalize(C(.91f,.26f,-.39f))));
    if(kind==1){
        float eye=expo(length((p.xy-V(.021f,-.263f))*V(11.33f,5.94f)));
        float ridges=fb3(p*C(31.f,5.4f,31.f));
        v3 base=mix(C(.451f,.053f,.002f),C(1.16f,.449f,.004f),sat(.106f+1.38f*p.y+.84f*ridges));
        base=mix(base,C(1.91f,1.145f,.538f),eye);
        base*=.64f+.36f*inv(.326f,.568f,t);
        base*=.714f+.481f*coarse+.076f*grain;
        v3 color=base*(.221f+.89f*nl+.46f*side);
        color+=boxes(r,.091f)*(.036f+.208f*pow4(1.f-f))+C(1,.82f,.54f)*phong(r,key,106.f);
        color+=C(.97f,.401f,.026f)*pow4(1.f-f);
        return color*(.38f+.62f*occ);
    }
    float browned=blur(.56f,.839f,coarse+.176f*grain-.129f*occ);
    v3 base=mix(C(1.21f,1.064f,.833f),C(.889f,.394f,.037f),browned);
    base*=.58f+.461f*grain+.297f*micro;
    v3 c=base*(C(1,.926f,.83f)*(.323f+.919f*nl)+C(.96f,.476f,.117f)*side*.61f);
    c*=.276f+.724f*occ;
    c+=C(.846f,.547f,.194f)*.47f*pow4(1.f-f)*side;
    c+=C(.989f,.903f,.748f)*blur(.858f,.928f,micro)*.39f;
    return c;
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    float open=blur(.244f,.592f,t);
    float zoom=mix(7.45f,3.28f,blur(.211f,.564f,t))-.275f*t;
    v3 eye=C(0,.178f,4.53f);
    v3 ray=camera(eye,C(0,.017f,0),uv,zoom);
    v3 aperture=(v3)(lens*.032f,0.f);eye+=aperture;ray=normalize(ray-aperture/4.15f);
    float pitch=.186f*sin(4.6f*t)+.59f*open;
    float roll=.167f+.48f*t+.37f*sin(PI*t)+.084f*expo((t-.26f)*21.f)*sin(83.f*t);
    float shake=.017f*sin(122.f*t)*expo((t-.27f)*20.f);
    v3 center=C(.094f*sin(6.7f*t)-.03f,.096f*sin(5.66f*t-.75f)+shake,0.f);
    v3 o=rz(rx(ry(eye-center,3.44f*t-.92f),pitch),roll);
    v3 d=rz(rx(ry(ray,3.44f*t-.92f),pitch),roll);
    float pleat=.5f+.5f*sin(10.94f*uv.x+.91f*sin(3.53f*uv.x)+.299f*uv.y+.38f*t);
    v3 col=mix(C(.0073f,.0008f,.0024f),C(.168f,.0027f,.007f),pleat*pleat);
    col+=C(.039f,.002f,.005f)*expo(uv.y+1.f);
    float depth=9.f;
    float a=3.118f;
    for(int i=0;i<86;i++){
        v3 p=o+a*d;
        v2 h=map10(p,t);
        if(h.x<.00062f){
            col=seasoning10(p,normal10(p,t),d,(int)h.y,t);
            depth=a;
            break;
        }
        if(a>6.01f)break;
        a+=h.x*.894f;
    }
    // A chorus of smaller pops behind the main kernel.
    for(int i=0;i<23;i++){
        v3 rnd=h13(i+865),b=h13(226+i);
        float age=sat((t-.208f-.46f*rnd.y)*3.45f);
        float swell=blur(.16f,.76f,age);
        float angle=i*2.39996323f;
        v2 xy=dir(angle)*(.873f+.689f*b.x+.32f*swell);
        xy.y+=.41f*sin(t*4.79f+i);
        xy.x+=.136f*sin(6.1f*t+i);
        v2 q=uv-xy+.018f*lens;
        float size=(.034f+.059f*rnd.x)*(1.f+1.37f*swell);
        if(dot(q,q)>size*size*1.94f || depth<7.f)continue;
        v3 hit=C(0,0,-2);
        v2 f=rot(q/size,i+1.7f*t);
        float speck=fb(f*12.f+i);
        f+=.092f*(V(fb(f*5.f+11.f*i),fb(f*6.75f+i))-.5f);
        float best=-3.f,second=-4.f;
        for(int j=0;j<7;j++){
            v3 detail=h13(16*j+i*91);
            v2 cent=dir(j*2.41f)*swell*(.184f+.592f*detail.x);
            float radius=.792f-.632f*swell+.496f*detail.y*swell;
            v2 z=(f-cent)/radius;
            if(dot(z,z)<1.f){
                float z0=sqrt(sat(1.f-dot(z,z)));
                float z1=z0*radius+.296f*swell*detail.z;
                if(z1>best){second=best;best=z1;hit=(v3)(z,z0);}
                else second=fmax(second,z1);
            }
        }
        if(hit.z>0.f){
            float k=.246f+.72f*sat(dot(hit,normalize(C(-.743f,.52f,.66f))));
            float ao=.541f+.459f*blur(.011f,.179f,best-second);
            float brown=blur(.6f,.775f,speck);
            v3 toast=mix(C(1.21f,1.021f,.761f),C(.866f,.374f,.061f),brown);
            col=mix(C(.84f,.256f,.017f),toast,swell)*k*(.31f+.66f*b.y)*ao*(.47f+.92f*speck);
        }
    }
    for(int i=0;i<123;i++){
        v3 rnd=h13(i+101);
        float age=t-.271f-.148f*rnd.z;
        if(age<0.f)continue;
        float angle=TAU*rnd.x;
        v2 jump=dir(angle)*(.586f+(1.71f+2.164f*rnd.y)*age);
        jump.y+=age*(.81f-2.4f*age);
        v2 q=rot(uv-jump,i+13.6f*t);
        float scale=.0029f+.028f*pow4(h1(i+436));
        if(dot(q,q)>scale*scale*2.7f)continue;
        float h=sdBox2(q/scale,V(.94f,.421f))+.43f*n2(q/scale*4.f);
        float flash=pow4(.5f+.5f*sin(i+13.94f*t));
        v3 chip=mix(C(.66f,.186f,.004f),C(1.55f,1.38f,.69f),flash);
        col=mix(col,chip,inv(-.11f,.14f,h)*blur(0.f,.048f,age));
    }
    return col;
}
