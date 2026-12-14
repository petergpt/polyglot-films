// Golden punch. A curved wall, a moving free surface, an expanding sheet
// thrown up by the ice, and sixty-eight drops on ballistic trajectories.
#define LIP 1.954f
#define BASE .691f
#define SLOPE .143f
inline float waterline(float f){return 1.583f+.139f*blur(55.f,65.f,f);}
inline float level(v2 p,float f){
    float age=fmax(0.f,f-56.f),r=length(p);
    float wave=sin(19.740f*r-.411f*age+2.43f*p.x)*.073f;
    wave+=.162f*cos(7.14f*r-.256f*age)*expo((r-.61f)*2.425f);
    wave+=.095f*sin(atan2(p.y,p.x)*4.f+.187f*age);
    return waterline(f)+.013f*sin(6.13f*p.x-.14f*f)+wave*blur(0.f,9.f,age)*exp(-.037f*age);
}
inline v3 amber(v3 p,v3 d,float f){
    float y=p.y;
    float x=atan2(p.x,p.z);
    float bu=blur(50.f,76.f,f);
    v2 uv=V(x,y);
    v2 w=uv+V(.099f*sin(7.f*y+f*.073f),.091f*sin(6.36f*x+f*.097f))*bu;
    v4 gem=cells(w*V(2.25f,2.739f),.791f);
    float distort=fb(w*V(4.f,3.f)+gem.xy*.54f);
    float beams=sin(18.1f*x+4.4f*distort+sin(6.3f*y-.074f*f));
    float sparkle=expo((distort-.447f)*34.f)+.58f*expo((distort-.641f)*41.f);
    float sun=expo((x-.436f)*2.21f);
    v3 juice=mix(C(.262f,.009f,.0006f),C(1.474f,.338f,.009f),blur(.238f,1.47f,y+.095f*beams));
    juice*=.23f+.536f*distort+.266f*gem.z+.671f*sun+.215f*beams;
    juice+=C(1.163f,.306f,.009f)*sparkle*sat(.116f+.77f*sun);
    juice+=C(.943f,.349f,.009f)*expo(gem.w*15.69f)*sat(.332f*beams+.337f);
    juice*=.515f+.54f*inv(.92f,1.544f,fabs(x));
    // Drifting springs of fine bubbles, refracted through the front glass.
    for(int j=0;j<3;j++){
        v2 q=w*(13.f+16.f*j);
        float phase=.72f*sin(.047f*f+8.92f*x);
        q.y-=f*(.093f+.039f*j)+phase;
        v4 cell=cells(q+V(j*177.63f,j*16.92f),.998f);
        float rad=.042f+.206f*pow4(cell.z);
        float r=length(cell.xy)/rad;
        if(r<1.f){
            v3 n=(v3)(cell.xy/rad,sqrt(sat(1.f-r*r)));
            float lens=.241f+.91f*expo((r-.871f)*8.86f);
            juice=juice*(.58f+.33f*lens)+GOLD*(.417f*lens+3.21f*phong(n,normalize(C(.48f,.59f,.29f)),36.f));
        }
    }
    return juice;
}
inline v3 glass(v3 p,v3 d,float f,v3 bg){
    float angle=atan2(p.x,p.z);
    float wave=.031f*sin(angle*26.f);
    v3 n=normalize(C(p.x,-.127f,p.z));
    float rim=expo((p.y-LIP+.024f)*79.f);
    float foot=expo((p.y-.062f)*22.1f)+.701f*expo((p.y-.174f)*47.f);
    float floorGlass=inv(.182f,.202f,p.y);
    v2 uv=V(angle,p.y);
    float damp=n2(uv*25.f);
    float cont=0.f;
    for(int i=0;i<2;i++){
        v2 q=uv*(8.7f+17.96f*i)+V(i*31.41f,1.43f*i);
        float drip=blur(34.f,121.f,f)*blur(.419f,.96f,h1((int)floor(q.x)+81*i));
        q.y+=drip*.987f;
        v4 b=cells(q,.928f);
        float r=.027f+.229f*pow4(b.z);
        v2 drop=b.xy/r;
        drop.y*=.869f-.217f*drip;
        float wet=length(drop);
        if(wet<1.f){
            v3 tangent=normalize(C(p.z,0,-p.x));
            n=normalize(n*(.43f+.52f*sqrt(sat(1.f-wet*wet)))+drop.x*tangent+C(0,drop.y,0));
            cont=fmax(cont,inv(.881f,1.01f,wet));
        }
    }
    float grazing=fres(sat(fabs(dot(n,d))),.035f);
    v3 reflection=room(refl(d,n),f);
    float roll=sat(.046f+.77f*rim+.57f*foot+.31f*cont+grazing);
    v3 wall=mix(bg,reflection,roll*.61f);
    wall*=1.f-.72f*expo((p.y-LIP+.048f)*116.f)-.59f*expo((p.y-.036f)*77.f);
    float band=expo((angle+1.06f+wave)*24.f)+.31f*expo((angle+.818f)*36.f)
              +.72f*expo((angle-.747f)*16.f)+.61f*expo((angle-1.27f)*41.f);
    wall+=AIR*band*(.311f+.742f*damp);
    wall+=GOLD*(1.11f*rim+foot*.476f+.391f*cont+expo((p.y-LIP+.006f)*187.f));
    wall*=1.f-.666f*expo((p.y-.119f)*29.f);
    wall+=AIR*floorGlass*pow4(.382f+.537f*sin(27.f*angle+2.32f*sin(angle*7.53f)+.719f*sin(p.y*37.f)))*.429f;
    wall+=C(.846f,.342f,.069f)*floorGlass*expo((p.y-.097f)*51.f)*(.481f+.372f*sin(angle*10.86f));
    wall+=GOLD*.621f*floorGlass*expo((p.y-.078f)*143.f);
    wall+=GOLD*phong(refl(d,n),SUN,123.f)*11.73f;
    return fmax(0.f,wall);
}
inline v3 fluid(v3 p,v3 d,v3 n,float f,float thick){
    n=normalize(n);
    float fresnel=fres(fabs(dot(d,n)),.039f);
    v3 mirror=room(refl(d,n),f);
    v3 dir=refr(d,n,.736f);
    v3 light=room(dir,f);
    float sun=phong(dir,normalize(C(.35f,.19f,-.64f)),5.71f);
    float grain=fb3(p*6.52f+f*.016f);
    float stria=sin(9.3f*n.x+4.42f*n.y+3.47f*grain);
    float bright=sat(.206f+.59f*sun+.31f*n.y+.096f*stria);
    float rim=pow4(sat(1.f-fabs(dot(n,d))));
    v3 gold=mix(C(.402f,.051f,.001f),C(1.92f,.722f,.078f),bright);
    v3 juice=mix(gold,light*C(.824f,.326f,.041f),.149f+.126f*grain);
    juice*=.419f+.641f*grain+.293f*stria;
    juice+=C(1.712f,.892f,.311f)*expo((stria-.74f)*4.36f)*.29f;
    juice+=C(.291f,.123f,.018f)*expo((grain-.411f)*68.f);
    v3 c=mix(juice,mirror,sat(fresnel*.849f))+AIR*phong(refl(d,n),SUN,89.f)*18.f;
    c+=GOLD*rim*.596f+AIR*phong(refl(d,n),normalize(C(-.781f,.354f,-.574f)),86.f)*4.83f;
    return c;
}
inline float crown(v3 p,float f){
    float time=f-56.f;
    float u=sat(time/41.f);
    float phase=atan2(p.z,p.x);
    float radius=length(p.xz);
    float base=waterline(f);
    float y=p.y-base-.57f*(level(p.xz,f)-base);
    float tongue=sin(6.f*phase+.917f*sin(3.f*phase)+.035f*time);
    float lip=.685f+.236f*tongue+.104f*cos(11.f*phase+.106f*time)+.146f*sin(4.f*phase);
    lip+=.163f*expo((sin(5.f*phase+.142f*time)-.82f)*7.13f);
    lip*=.511f+.51f*inv(.21f,.92f,sin(phase));
    float h=lip*sin(PI*pow(u,.788f));
    float limit=.396f+.158f*u+.243f*sin(PI*u)+.616f*y+.053f*sin(phase*5.f+.061f*time)+.047f*tongue;
    limit+=.092f*y*sin(phase*4.f+2.849f*y);
    float width=.021f+.091f*expo(y*4.82f)+.019f*expo((y-h)*18.54f);
    float wall=fabs(radius-limit)-width;
    float neck=sin(3.f*phase-.075f*time);
    float gap=length(V(.147f*sin(4.f*phase+.122f*time),y-.398f-.119f*neck));
    float radiusHole=.072f*blur(6.f,14.f,time)*inv(24.f,37.f,time)*(.807f+.249f*neck);
    if(radiusHole>.009f)wall=sx(wall,radiusHole-gap,.018f);
    return sx(sx(wall,(y-h)*.487f,.024f),-.116f-y,.039f);
}
inline v3 normalCrown(v3 p,float f){
    v2 e=V(.00087f,-.00087f);
    return normalize(e.xyy*crown(p+e.xyy,f)+e.yyx*crown(p+e.yyx,f)+e.yxy*crown(p+e.yxy,f)+e.xxx*crown(p+e.xxx,f));
}
inline float sheet(v3 o,v3 d,float f,float nearest,v3 *col){
    if(f<=56.f||f>=97.f)return INF;
    v2 range=sphere(o-C(0,2.3f,0),d,1.96f);
    if(range.y<0.f||range.x>nearest)return INF;
    float t=fmax(.01f,range.x),end=fmin(range.y,nearest);
    for(int i=0;i<88&&t<end;i++){
        v3 p=o+d*t;
        float h=crown(p,f);
        if(h<.0017f){
            v3 n=normalCrown(p,f);
            float grain=fb3(p*14.3f-.042f*f);
            v3 micro=C(n3(p*7.71f),n3(p*8.37f),n3(p*4.86f))-.5f;
            n=normalize(n+.351f*micro);
            float facing=sat(-dot(n,d));
            float thickness=.142f/fmax(.224f,facing)+.712f*expo((p.y-1.72f)*3.51f);
            v3 bend=refr(d,n,.746f);
            v3 lens=room(bend,f);
            v3 env=room(refl(bend,-normalize(n+.671f*micro)),f);
            v3 light=mix(lens,env,sat(.372f+.43f*grain));
            v3 transmit=exp(-thickness*C(.247f,1.82f,6.13f));
            float sparkle=expo((dot(n,normalize(C(.71f,.321f,.613f)))-.562f)*31.91f);
            float caustic=expo((grain-.427f)*36.f)*.412f;
            v3 sheetColor=(.32f*AIR+light)*transmit+C(1.386f,.336f,.017f)*(1.f-transmit);
            sheetColor+=GOLD*(2.424f*sparkle+.727f*caustic);
            *col=mix(fluid(p,d,n,f,.128f),sheetColor,.165f+.443f*facing);
            return t;
        }
        t+=.557f*h;
    }
    return INF;
}
inline void spray(v3 o,v3 d,float f,float nearest,v3 *col){
    if(f<57.f||f>121.f)return;
    float closest=nearest;
    v3 n=0.f;
    for(int i=0;i<68;i++){
        v3 r=h13(i+205),w=h13(i+51);
        float age=f-56.f-11.6f*w.x;
        float radius=.016f+.059f*pow4(w.z);
        float y=1.735f+(.102f+.076f*r.z)*age-.00589f*age*age;
        if(age<0.f||y<-.02f)continue;
        float radial=.436f+.181f*w.x+(.019f+.044f*r.y)*age;
        if(y<1.678f&&radial<1.032f)continue;
        v2 xz=dir(TAU*r.x+.012f*w.y*age)*radial;
        v3 pos=C(xz.x,y,xz.y);
        v2 hit=sphere(o-pos,d,radius*blur(-.03f,2.f,age));
        if(hit.x>.001f&&hit.x<closest){
            closest=hit.x;n=normalize(o+d*hit.x-pos);
        }
    }
    if(closest<nearest){
        float edge=fres(sat(-dot(n,d)),.147f);
        v3 light=room(refr(d,n,.714f),f);
        v3 gold=mix(*col*.64f,light,.398f)*C(1.13f,.646f,.127f);
        *col=mix(gold,room(refl(d,n),f),edge)+GOLD*(.137f+.77f*expo((n.y-.61f)*7.4f));
        *col+=AIR*phong(refl(d,n),SUN,45.f)*20.f;
    }
}
// Intersections with the front and back walls of the tumbler and the
// undulating free surface. The entry wall stays in front of submerged ice.
inline void drink(v3 o,v3 d,float f,float *nearest,v3 *col){
    float base=BASE+SLOPE*o.y;
    float a=dot(d.xz,d.xz)-sq(SLOPE*d.y);
    float b=dot(o.xz,d.xz)-base*d.y*SLOPE;
    float disc=b*b-a*(dot(o.xz,o.xz)-sq(base));
    if(disc<0.f)return;
    float lo=(-b-sqrt(disc))/a,hi=(-b+sqrt(disc))/a;
    if(hi<0.f||lo>*nearest)return;
    v3 front=o+d*lo,back=o+d*hi;
    if(hi<*nearest&&back.y>0.f&&back.y<LIP){
        float fill=level(back.xz,f);
        *col=mix(*col,C(1.27f,.394f,.057f),inv(-.023f,.044f,back.y-fill));
        *col=mix(*col,glass(back,d,f,*col),.47f);
        *nearest=hi;
    }
    float height=waterline(f);
    float surface=(height-o.y)/fmin(-.00025f,d.y);
    if(d.y<-.005f&&surface>lo-.71f&&surface<hi+.71f){
        float t=surface;
        for(int i=0;i<3;i++){
            v2 xz=(o+t*d).xz;
            t=.61f*t+.39f*(level(xz,f)-o.y)/d.y;
            t=clamp(t,lo,hi);
        }
        v3 p=o+t*d;
        if(t<*nearest&&t>0.f&&length(p.xz)<BASE+SLOPE*p.y-.028f){
            float e=.0042f;
            v2 dx=V(e,0);
            v3 n=C(level(p.xz-dx,f)-level(p.xz+dx,f),2.f*e,level(p.xz-dx.yx,f)-level(p.xz+dx.yx,f));
            *col=fluid(p,d,n,f,.69f);
            *nearest=t;
        }
    }
    if(lo<0.f||lo>*nearest||front.y<0.f||front.y>LIP)return;
    float line=level(front.xz,f);
    float drink=blur(.183f,.213f,front.y)*inv(-.005f,.014f,front.y-line);
    float path=(*nearest-lo);
    if(drink>.001f){
        v3 color=amber(front,d,f);
        float transmit=.316f*inv(.594f,1.953f,path);
        color=mix(color,C(1.f,.49f,.061f)*(*col),transmit);
        color+=GOLD*1.691f*expo((line-front.y)*63.f);
        *col=mix(*col,color,drink);
    }
    *col=glass(front,d,f,*col);
    *nearest=lo;
}
