// 06 | A strawberry breaks the surface of cream. A serrated calyx
// rotates with the fruit while the crown of the splash expands in world space.
#define SAMPLES 6
#define HALATION .05f
#define VIGNETTE .123f
inline v3 fruitPos(float t) {
    float dip=blur(.149f,.607f,t);
    return C(-.29f+.43f*t,.283f-.744f*dip+.237f*blur(.60f,.963f,t),.011f+.084f*t);
}
inline v3 berrySpace(v3 p,float t){
    p=rz(p-fruitPos(t),-.603f+.973f*t);
    p=rx(p,.346f+.39f*t+.12f*sin(8.4f*t));
    return ry(p,2.17f*t-.34f);
}
inline float berry6(v3 q){
    float r=length(q.xz);
    float scale=.802f+.265f*q.y+.058f*cos(q.y*4.6f-.286f)+.035f*q.x;
    float y=q.y+.084f*expo(r*4.91f)*blur(.1f,.56f,q.y);
    return (length(C(q.x/scale,y*.924f,q.z/scale))-.67f+.011f*sin(q.x*9.6f)*sin(q.y*5.6f)*cos(q.z*3.8f))*.75f;
}
inline v3 leaves6(v3 p,float t){
    float a=atan2(p.z,p.x);
    float sector=TAU/9.f;
    float index=rint(a/sector);
    v2 leaf=rot(p.xz,-index*sector);
    float w=frac(index/9.f+.05f);
    float id=h1((int)rint(w*9.f)+83);
    float size=.495f+.331f*id;
    float u=leaf.x/size;
    float v=leaf.y+.043f*sin(index*4.2f)*u*u;
    float wid=.127f*sat(sin(u*PI))+.022f*(1.f-u);
    float lift=.439f*(id-.5f)*u*u+.099f*sin(u*3.71f)+.041f*sin(9.f*t+id*6.f)*u;
    float y=.611f+lift+.072f*fabs(v)*7.7f+.008f*sin(18.5f*u+3.3f*id);
    float surface=fabs(p.y-y)-.0091f;
    float d=sx(fmax(-u,u-1.f)*size,fabs(v)-wid+.005f*sin(88.f*u),.021f);
    d=sx(d,surface,.008f);
    float stem=sdSeg(p,C(0,.565f,0),C(-.135f,.943f,.021f))-.042f;
    return C(fmin(d*.66f,stem),u,v);
}
inline float milk6(v3 p,float t){
    float time=sat((t-.314f)/.686f);
    float energy=sin(PI*time);
    float r=length(p.xz);
    float a=atan2(p.z,p.x);
    float floorY=-.738f+.016f*sin(5.f*p.x-3.1f*t)*sin(7.f*p.z+1.44f*t)
                +.06f*energy*sin(15.f*r-31.f*t)*expo((r-.5f-1.1f*time)*2.4f);
    float y=p.y-floorY;
    if(time<.001f || time>.999f) return y;
    float teeth=pow4(.50f+.50f*sin(a*11.f+.21f*sin(a*3.f)))+.6f*pow4(sin(a*8.f+1.6f));
    float height=energy*(.52f+.34f*teeth+.154f*cos(a*5.f)+.103f*sin(13.f*a+.8f*t))*(1.f-.43f*sin(a))-.157f*inv(.01f,.19f,energy);
    float b=.37f+.67f*time+.17f*sin(a*4.f+.39f)*energy;
    float sheet=r-b-.321f*y-.27f*y*y;
    float thickness=.033f+.086f*expo(y*7.6f)+.021f*expo((y-height)*16.f);
    float crest=sx(fabs(sheet)-thickness,(y-height)*.303f,.044f);
    return sm(y*.84f,crest*.514f,.067f);
}
inline float scene6(v3 p,float t) {
    v3 q=berrySpace(p,t);
    float d=berry6(q);
    if(q.y>.179f)d=fmin(d,leaves6(q,t).x);
    else d=fmin(d,.418f-q.y);
    return fmin(d,milk6(p,t));
}
inline v3 normal6(v3 p,float t) {
    v2 e=V(.00091f,-.00091f);
    return normalize(e.xyy*scene6(p+e.xyy,t)+e.yyx*scene6(p+e.yyx,t)
                   +e.yxy*scene6(p+e.yxy,t)+e.xxx*scene6(p+e.xxx,t));
}
// Achene placement along curved, staggered latitude bands.
inline v4 seed6(v3 q){
    float ang=atan2(q.z,q.x);
    float y=asin(clamp(q.y*1.347f,-.99f,.99f));
    float row=rint((y+.076f*sin(ang*3.f)*.18f)*5.71f);
    v3 best=C(3,0,0);
    float id=0.f;
    for(int j=-1;j<=1;j++){
        float band=row+j;
        float theta=band*.17513f;
        float count=rint(3.f+22.f*sat(cos(theta))*(.91f+.271f*sin(theta)));
        float k=ang*count/TAU+.469f*band;
        float cell=rint(k);
        v2 rnd=h22(V(modf1(cell,count),band));
        v2 d=V((k-cell+.215f*(rnd.x-.5f))*1.24f,(y-theta+.033f*(rnd.y-.5f))*5.71f);
        d=rot(d,.652f*(rnd.x-.5f));
        float dst=length(d);
        if(dst<best.x){best=C(dst,d.x,d.y);id=rnd.y;}
    }
    float d=length(best.yz*V(1.f,.64f));
    float h=-.024f*expo(best.x*3.92f)+.018f*expo(d*7.02f)+.004f*expo((best.x-.31f)*8.f);
    return W(h,d,id,best.z);
}
inline v3 berryColor(v3 p,v3 q,v3 normal,v3 d,float t){
    v4 s=seed6(q);
    float e=.00148f;
    v3 g=C(seed6(berrySpace(p+C(e,0,0),t)).x,
           seed6(berrySpace(p+C(0,e,0),t)).x,
           seed6(berrySpace(p+C(0,0,e),t)).x);
    v3 bump=(g-s.x)/e;
    bump-=dot(bump,normal)*normal;
    v3 n=normalize(normal-bump*.77f+.043f*(C(n3(q*73.f),n3(q*121.f),n3(q*164.f))-.5f));
    v3 key=normalize(C(-.55f,.71f,.51f));
    float light=sat(dot(n,key));
    float f=sat(-dot(d,n));
    float grain=fb3(q*23.f);
    float colorBand=blur(.14f,.93f,q.y+.32f*grain);
    float ox=blur(.124f,.868f,fb3(q*5.8f));
    v3 red=mix(C(.38f,.0017f,.0034f),C(1.64f,.022f,.004f),ox);
    red=mix(red,C(1.23f,.175f,.016f),.46f*colorBand);
    red*=.334f+1.13f*grain+.21f*n3(q*146.f);
    float seed=inv(.076f,.118f+.021f*s.z,s.y);
    v3 base=mix(red,mix(C(.31f,.065f,.003f),C(1.24f,.682f,.121f),s.z),seed);
    base*=.81f+.19f*blur(.002f,.39f,s.y);
    v3 r=refl(d,n);
    v3 diff=base*C(1.f,.92f,.85f)*(.096f+.89f*light+.184f*sat(.56f+n.x));
    diff+=C(.633f,.012f,.006f)*pow4(1.f-f)*sat(.62f+n.x);
    v3 color=diff+boxes(r,.149f)*(.012f+.251f*fifth(1.f-f))+
             C(1,.974f,.88f)*phong(r,key,136.f)*.58f;
    v4 dew=cells((q.xy+.16f*q.zz)*19.f,.94f);
    float rad=.036f+.201f*pow4(dew.z);
    v2 pos=dew.xy/rad;
    float dr=length(pos);
    if(dr<1.f&&dew.z>.54f){
        v3 drop=(v3)(pos,sqrt(sat(1.f-dr*dr)));
        v3 gl=refl(C(0,0,-1),drop);
        v3 lens=color*(.53f+.89f*sat(-pos.y))+.056f*boxes(gl,.072f)+2.11f*phong(gl,key,87.f);
        color=mix(color,lens,inv(.88f,1.f,dr));
    }
    return color*(.42f+.58f*inv(.439f,.704f,q.y));
}
inline v3 froth6(v3 p,v3 n,v3 d,float t){
    float shadow=inv(.32f,.94f,length((p-fruitPos(t)).xz))*.61f;
    float light=sat(dot(n,normalize(C(-.43f,.76f,.52f))));
    float occ=blur(.005f,.152f,berry6(berrySpace(p,t)));
    v3 color=mix(C(.29f,.307f,.42f),C(1.41f,1.212f,1.085f),light)*(.75f+.25f*occ)*(1.f-shadow);
    v3 spec=boxes(refl(d,n),.041f);
    color+=spec*fres(-dot(n,d),.038f)*.85f;
    return color;
}
inline v3 art(v2 uv,float t,float px,v2 lens) {
    float zoom=3.79f+.14f*blur(.12f,.63f,t)+.74f*blur(.699f,1.f,t);
    v3 eye=C(-.52f+.88f*t,.54f-.52f*t,4.21f);
    v3 center=C(-.083f+.15f*t,.237f-.379f*blur(.223f,.569f,t),.114f);
    v3 d=camera(eye,center,uv,zoom);
    v3 aperture=(v3)(lens*.019f,0.f);eye+=aperture;d=normalize(d-aperture/3.94f);
    float depth=2.51f; int hit=0;
    for(int i=0;i<194;i++){
        v3 p=eye+d*depth;
        float h=scene6(p,t);
        if(h<.00061f){hit=1;break;}
        if(depth>7.12f)break;
        depth+=h*.79f;
    }
    v3 color=C(.007f,.002f,.013f)+C(.076f,.012f,.037f)*expo(length(uv-V(-.463f,.7f))+t*.17f);
    color+=C(.069f,.084f,.172f)*expo(length(uv-V(1.49f,.35f))*1.19f);
    v3 sky=color;
    float horizon=eye.y+d.y*6.49f+.738f;
    sky=mix(C(.549f,.481f,.496f),sky,blur(-.052f,.065f,horizon));
    if(hit){
        v3 p=eye+depth*d;
        v3 q=berrySpace(p,t),n=normal6(p,t);
        float cap=leaves6(q,t).x;
        if(milk6(p,t)<.00088f)color=froth6(p,n,d,t);
        else if(cap<berry6(q)&&q.y>.18f){
            v3 g=leaves6(q,t);
            float vein=expo(g.z*141.f)+.56f*pow4(cos(g.y*36.f-17.f*fabs(g.z)))*.58f;
            color=mix(C(.009f,.051f,.003f),C(.254f,.582f,.027f),fb3(q*21.f)+.25f*vein);
            color*=.23f+.79f*sat(dot(n,normalize(C(-.32f,.73f,.61f))));
            color+=C(.31f,.66f,.047f)*.064f+.017f*boxes(refl(d,n),.15f);
        }else color=berryColor(p,q,n,d,t);
        color=mix(color,sky,blur(5.107f,6.32f,depth));
    }else{depth=12.f;color=sky;}
    // Ballistic satellites are born along a fast-moving ring.
    if(t>.355f)for(int i=0;i<113;i++){
        v3 rnd=h13(i+77);
        float age=t-.355f-.182f*rnd.x;
        if(age<0.f)continue;
        float angle=TAU*rnd.y;
        float speed=1.4f+2.11f*h1(i+507);
        v2 xz=dir(angle)*(.63f+age*speed);
        float y=-.563f+age*(3.2f+5.21f*rnd.z)-12.87f*age*age;
        float radius=(.007f+.055f*pow4(h1(i+349)))*blur(0,.053f,age);
        v3 loc=C(xz.x,y,xz.y);
        v2 time=sphere(eye-loc,d,radius);
        if(time.x>0.f&&time.x<depth){
            depth=time.x;
            v3 p=eye+d*depth,n=normalize(p-loc);
            color=froth6(p,n,d,t);
        }
    }
    return color;
}
