// 11 | Salmon over vinegared rice. A matched pair of lacquer chopsticks
// closes, lifts and changes angle. The soy on the underside falls back.
#define SAMPLES 5
#define HALATION .071f
#define VIGNETTE .13f
typedef struct {v3 pos;float theta;float roll;float grip;float lift;float t;} serve11;
inline serve11 setup11(float t){
    serve11 s;
    s.grip=blur(.017f,.309f,t);
    s.lift=blur(.314f,.892f,t);
    s.t=t;
    s.pos=C(-.21f+.194f*s.lift,-.334f+.944f*s.lift,.043f+.279f*s.lift);
    s.roll=-.102f*s.lift+.096f*sin(6.83f*t)*s.lift;
    s.theta=.245f-.45f*s.lift;
    return s;
}
inline v3 tray11(v3 p,serve11 s){
    return rz(ry(p-s.pos,s.theta),s.roll);
}
inline float fillet11(v3 q) {
    float envelope=sdfBox(q,C(.94f,.362f,.461f));
    float x=q.x/.829f;
    float sag=.263f*pow4(x)+.061f*pow4(q.z/.35f);
    q.z-=.043f*sin(4.3f*q.x);
    q.y+=sag+.009f*sin(15.7f*q.x+7.f*q.z)-.178f;
    q.x+=q.z*.126f;
    q.z*=1.f+.084f*sin(3.82f*q.x)+.06f*x;
    return fmin(fmax(.061f,envelope), (sdfBox(q,C(.765f,.034f,.284f))-.061f)*.479f);
}
inline float riceBed(v3 q){
    float y=q.y+.057f;
    q.y=y-.013f*sin(8.6f*q.x+9.f*q.z);
    q.z*=1.f+.16f*q.x*q.x;
    return sdfBox(q,C(.428f,.016f,.132f))-.149f;
}
// Only the nearest lattice cells contribute to the rough silhouette.
// Each short grain is a separate tilted ellipsoid, packed over a soft bed.
inline float rice11(v3 p){
    float bed=riceBed(p);
    if(bed>.056f)return bed-.028f;
    v3 step=C(.068f,.043f,.041f);
    v3 org=floor(p/step);
    float best=bed+.029f;
    for(int j=0;j<8;j++){
        v3 k=org+C(j&1,(j>>1)&1,(j>>2)&1);
        float seed=h3(k),v=h3(k+41.f),w=h3(k+23.f);
        v3 mid=(k+.416f*(C(seed,v,w)-.5f))*step;
        if(riceBed(mid)>-.0035f)continue;
        v3 d=rz(ry(p-mid,(v-.5f)*1.046f),(seed-.5f)*1.434f);
        float shape=length(d*C(.489f+.056f*w,.94f,1.f))-.024f-.006f*v;
        best=fmin(best,shape);
    }
    return best*.797f;
}
inline float sticks11(v3 q,serve11 s) {
    q.x-=.424f*(1.f-s.grip);
    float u=q.x+.355f;
    float open=1.f-s.grip;
    float width=.327f+.198f*open+u*.028f;
    float d=length(V(q.y-.011f-.294f*open-.193f*u,fabs(q.z)-width));
    return sx(d-.042f-.021f*sat(u),-u,.026f);
}
inline float glaze11(v3 p,serve11 s) {
    float age=fmax(0.f,s.t-.596f);
    float stuck=inv(.59f,.671f,s.t);
    v3 q=tray11(p,s);
    float hanging=length((q-C(-.283f,-.213f-.057f*stuck,.09f))*C(1,.67f,1))-.059f*stuck;
    v3 center=C(-.344f,-.145f-15.11f*age*age,.247f);
    float drop=length((p-center)*C(1,.924f,1))-.058f;
    return mix(hanging,drop,blur(.554f,.627f,s.t));
}
inline v2 map11(v3 p,serve11 s) {
    v3 q=tray11(p,s);
    float rice=rice11(q),fish=fillet11(q),chop=sticks11(q,s);
    float soy=glaze11(p,s);
    v2 best=rice<fish?V(rice,1):V(fish,2);
    if(chop<best.x)best=V(chop,3);
    if(soy<best.x)best=V(soy,4);
    float r=length(p.xz);
    float lip=sdBox2(V(fabs(r-.982f),p.y+.578f),V(.038f,.078f))-.023f;
    float pool=p.y+.553f-.013f*expo((r-.91f)*26.f);
    float rt=s.t-.741f;
    float rr=length(p.xz-V(-.344f,.247f));
    pool-=.039f*sin(41.f*rr-96.f*rt)*expo((rr-2.77f*rt)*8.f)*blur(0,.058f,rt);
    if(r<.974f && pool<best.x)best=V(pool,5);
    if(lip<best.x)best=V(lip,6);
    return best;
}
inline v3 normal11(v3 p,serve11 s){
    v2 e=V(.00086f,-.00086f);
    return normalize(e.xyy*map11(p+e.xyy,s).x+e.yyx*map11(p+e.yyx,s).x+
                     e.yxy*map11(p+e.yxy,s).x+e.xxx*map11(p+e.xxx,s).x);
}
inline v3 sashimi11(v3 p,v3 n,v3 d,int mat,serve11 s){
    v3 q=tray11(p,s);
    float rough=.127f,gloss=.027f;
    v3 base=C(.017f,.011f,.015f);
    v3 key=normalize(C(-.39f,.77f,.47f));
    float fine=n3(q*256.f),grain=fb3(q*32.f);
    if(mat==1){
        float starchy=n3(q*C(21.4f,42.2f,35.7f));
        base=C(1.27f,1.119f,.922f)*(.703f+.317f*starchy+.092f*grain);
        gloss=.043f;
    }
    if(mat==2){
        // Fat and lean follow the grain of a single curved muscle.
        float u=q.x+.449f*q.z-.286f*q.y+.058f*sin(11.7f*q.z+1.87f*q.x)+.033f*sin(3.67f*q.x)+.027f*sin(8.7f*q.x-4.3f*q.y);
        float v=6.74f*u+.098f*sin(u*8.31f)+.118f*(grain-.5f)+.044f*n3(q*67.f);
        float stripe=fabs(frac(v)-.5f);
        float fat=inv(.015f,.121f+.047f*sin(14.3f*q.z+v*2.7f),stripe)+.236f*expo((stripe-.181f)*27.f);
        float stria=pow4(cos(v*31.4159f+grain*1.26f));
        v3 flesh=mix(C(.711f,.043f,.012f),C(1.48f,.217f,.083f),.71f*grain+.167f*fine+.11f*stria);
        base=mix(flesh,C(1.37f,.679f,.471f)*(.621f+.41f*grain),fat);
        base*=.81f+.25f*blur(.067f,.214f,q.y);
        n=normalize(n+.057f*C(sin(v*TAU)+fine,grain-.5f,n3(q*45.f)-.46f)+.048f*C(0,-.24f,fat));
        gloss=.073f;rough=.126f;
    }
    if(mat==3){
        float groove=expo((q.x-.942f)*83.f)+expo((q.x-1.016f)*136.f);
        base=mix(C(.064f,.004f,.001f)*(.47f+.8f*grain),C(1.59f,.667f,.128f),groove);
        gloss=.063f;rough=.053f;
    }
    if(mat==4||mat==5){base=C(.029f,.003f,.0005f);gloss=.075f;rough=.062f;}
    if(mat==6){
        float scale=fb3(p*66.f);
        base=C(.039f,.086f,.103f)*(.414f+.78f*scale);
        base+=C(1.f,.587f,.087f)*expo((p.y+.487f)*121.f);
        gloss=.041f;
    }
    float ao=1.f;
    for(int i=1;i<=4;i++){
        float dist=.017f*i*i;
        ao*=.419f+.581f*sat(1.54f*map11(p+n*dist,s).x/dist);
    }
    v3 r=refl(d,n);
    float fresnel=fres(sat(-dot(n,d)),gloss);
    float rim=sat(dot(n,normalize(C(.86f,.36f,-.482f))));
    v3 shade=base*(C(.36f,.413f,.52f)*(.38f+.247f*sat(n.y))+C(1,.86f,.71f)*(.091f+.94f*sat(dot(n,key)))+C(1,.464f,.206f)*rim*.596f);
    v3 reflections=boxes(r,rough)*C(.821f,.843f,.901f);
    if(mat==5)reflections*=C(.918f,.561f,.243f)*(.413f+.786f*sat(r.y));
    shade+=reflections*fresnel*.658f;
    if(mat==4)shade+=C(1.54f,.413f,.027f)*pow4(sat(1.f+dot(d,n)))+.56f*phong(r,key,22.f);
    return shade*(.19f+.81f*ao);
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    serve11 s=setup11(t);
    v3 eye=C(.46f-.741f*t,1.679f-.73f*t,4.611f);
    v3 target=C(-.077f,-.126f+.337f*s.lift+.139f*blur(.812f,.995f,t),0);
    v3 ray=camera(eye,target,uv,5.088f+.384f*s.lift+.73f*blur(.812f,1.f,t));
    v3 aperture=(v3)(lens*.029f,0.f);
    eye+=aperture;ray=normalize(ray-aperture/(4.62f-.559f*s.lift));
    float depth=2.511f;
    int mat=0;
    for(int i=0;i<104;i++){
        v3 p=eye+depth*ray;
        v2 m=map11(p,s);
        if(m.x<.00059f){mat=(int)m.y;break;}
        if(depth>6.84f)break;
        depth+=m.x*.871f;
    }
    v3 color=mix(C(.0013f,.0042f,.0076f),C(.011f,.053f,.081f),.5f+.44f*uv.y);
    // Afternoon lanterns dissolve into the shallow focal plane.
    for(int i=0;i<3;i++){
        v2 q=uv*(1.32f+.81f*i)+V(i*4.13f+.117f*t,i*1.18f);
        v2 b=h22(floor(q)+17.f*i);
        float v=bokeh(f2(q)-.338f-.324f*b,.068f+.193f*b.x,.073f);
        color+=C(1,.471f,.131f)*v*pow4(pow4(b.y))*.431f;
    }
    float dz=(-.664f-eye.y)/ray.y;
    if(dz>0.f){
        v3 p=eye+ray*dz;
        float streak=fb(p.xz*V(2.13f,66.9f));
        v3 slate=C(.024f,.062f,.079f)*(.471f+.462f*streak+.142f*n3(p*174.f));
        slate*=.24f+.76f*blur(.861f,1.24f,length(p.xz));
        color=mix(slate,color,blur(5.164f,7.14f,dz));
    }
    if(mat>0){
        v3 p=eye+depth*ray;
        color=sashimi11(p,normal11(p,s),ray,mat,s);
    }
    return color;
}
