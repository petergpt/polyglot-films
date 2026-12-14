// 13 | Blooming tea. Each spiral of petals opens at a different rate.
// The vessel is an analytic glass profile. Its curved wall bends the
// view into the 3D flower, with the level and colour driven by the pour.
#define SAMPLES 6
#define HALATION .106f
#define VIGNETTE .135f
inline v3 teaPetal(v3 p,float t,int tier){
    float k=(float)tier;
    float count=13.f-1.f*k;
    float phase=.23f*k+.092f*sin(1.71f*k)+.165f*t;
    float step=TAU/count;
    float a=atan2(p.z,p.x)-phase;
    float n=rint(a/step);
    float id=modf1(n,count);
    float rand=h1((int)(id+27.f*k+29.f));
    float open=blur(.032f+.084f*k+.123f*rand,.597f+.075f*k+.11f*rand,t);
    v2 radial=rot(p.xz,-n*step-phase);
    float bank=.05f+.059f*k+.08f*rand+open*(1.48f-.296f*k)+.016f*sin(7.1f*t+k+id);
    float root=.042f+.079f*(4.f-k);
    root*=.353f+.281f*open;
    float y=p.y+.573f-.058f*k-.062f*open*k;
    v2 z=V(radial.x-root,y);
    float along=dot(z,V(sin(bank),cos(bank)));
    float offset=dot(z,V(cos(bank),-sin(bank)));
    float l=(.589f-.071f*k+.094f*rand)*(.497f+.635f*open);
    float u=sat(along/l);
    float w=pow(fmax(.001f,sin(PI*u)),.697f)*(.052f+.109f*open-.017f*k);
    float width=fmin(w,.229f*radial.x+.009f);
    float v=radial.y;
    float curl=(.119f-.031f*k)*sin(PI*u)*(.56f+.44f*open)+.042f*sin(4.6f*u+.86f*id)*u;
    float fold=.016f*cos(v*52.f)*u+.018f*sin(u*17.f+id)*(.32f+.71f*k/4.f);
    float lamina=fabs(offset-curl-fold)-(.0087f+.0091f*(1.f-u));
    float sdf=fmax(fmax(fabs(v)-width,lamina),fmax(-along,along-l));
    return C(sdf*.519f,u,v);
}
inline v2 flora13(v3 p,float t) {
    float r=length(p.xz);
    float bud=length((p+C(0,.497f,0))*C(.92f,1.31f,.92f))-.197f;
    v2 best=V(bud*.657f,-1.f);
    for(int tier=0;tier<5;tier++){
        v3 q=teaPetal(p,t,tier);
        if(q.x<best.x)best=V(q.x,tier);
    }
    float opened=blur(.344f,.807f,t);
    float golden=length((p-C(0,-.296f+.347f*opened,0))*C(.86f,1.11f,.86f))-.057f;
    if(golden<best.x)best=V(golden,5);
    return best;
}
inline v3 floraNormal(v3 p,float t,int tier){
    if(tier<0)return normalize(p+C(0,.497f,0));
    if(tier==5)return normalize(p-C(0,-.296f+.347f*blur(.344f,.807f,t),0));
    v2 e=V(.00086f,-.00086f);
    return normalize(e.xyy*teaPetal(p+e.xyy,t,tier).x+e.yyx*teaPetal(p+e.yyx,t,tier).x+
                     e.yxy*teaPetal(p+e.yxy,t,tier).x+e.xxx*teaPetal(p+e.xxx,t,tier).x);
}
inline v3 bloom13(v2 uv,float t,v3 behind,v2 lens){
    v3 o=C(.081f*sin(3.8f*t),.447f,3.79f);
    v3 d=camera(o,C(0,.01f,0),uv,4.068f+.14f*t);
    v3 jitter=(v3)(lens*.013f,0.f);o+=jitter;d=normalize(d-jitter/3.71f);
    float a=2.947f;
    int tier=-5;
    for(int i=0;i<111;i++){
        v3 p=o+d*a;
        v2 h=flora13(p,t);
        if(h.x<.00071f){tier=(int)h.y;break;}
        if(a>4.594f)break;
        a+=.801f*h.x;
    }
    if(tier==-5)return behind;
    v3 p=o+d*a;
    v3 n=floraNormal(p,t,tier);
    v3 g=teaPetal(p,t,max(0,min(tier,4)));
    float grain=fb3(p*47.f);
    float veins=pow4(cos(204.f*g.z+grain*1.43f));
    v3 base=mix(C(.019f,.071f,.003f),C(.206f,.567f,.014f),grain*.67f+.32f*g.y);
    if(tier>0)base=mix(C(.738f,.004f,.035f),C(1.83f,.294f,.324f),.69f*g.y+.32f*grain);
    if(tier==1)base=mix(C(.019f,.076f,.002f),C(.226f,.416f,.015f),g.y);
    if(tier==3)base=mix(C(.959f,.012f,.058f),C(1.53f,.676f,.514f),pow4(g.y));
    if(tier==4)base=mix(C(1.46f,.073f,.01f),C(1.61f,.452f,.023f),g.y);
    if(tier==5)base=C(1.62f,.57f,.008f);
    base*=.544f+.419f*grain+.247f*veins;
    float light=sat(dot(n,normalize(C(-.419f,.633f,.687f))));
    float translucence=sat(dot(-n,normalize(C(.521f,.526f,-.69f))));
    v3 color=base*(.211f+1.07f*light+.764f*translucence);
    color+=boxes(refl(d,n),.162f)*.011f;
    color+=base*.369f*pow4(sat(1.f+dot(n,d)));
    return color;
}
inline v3 garden13(v2 uv,float t){
    float greens=fb(uv*1.4f+V(t*.19f,0));
    v3 sky=mix(C(.049f,.119f,.059f),C(.473f,.719f,.337f),greens);
    sky+=C(.84f,.69f,.394f)*expo(length(uv-V(-1.13f,.613f))*.943f);
    sky*=.3f+.72f*blur(-.87f,.654f,uv.y);
    for(int j=0;j<3;j++){
        v2 p=uv*(1.13f+.984f*j)+V(t*.07f,3.64f*j);
        v2 rnd=h22(floor(p)+.63f*j);
        float b=bokeh(f2(p)-.329f-.342f*rnd,.091f+.11f*rnd.x,.116f);
        sky+=C(1.64f,1.51f,.744f)*pow4(rnd.y)*b;
    }
    
    v3 table=C(.264f,.137f,.073f)*(.57f+.49f*fb(uv*V(2.41f,44.4f)));
    table+=C(.08f,.046f,.028f)*fb(uv*V(7.3f,172.f));
    table*=.28f+.72f*blur(.351f,1.14f,length((uv+V(-.019f,.649f))*V(1.f,3.61f)));
    table+=C(.621f,.287f,.044f)*expo((uv.y+.779f)*13.67f)*expo(uv.x*1.747f)*t;
    table*=1.f-.69f*expo((uv.y+.659f)*35.f)*expo(uv.x*2.317f);
    return mix(table,sky,blur(-.531f,-.377f,uv.y));
}
inline v3 glass13(v3 behind,v3 n,float ratio){
    v3 r=refl(C(0,0,-1),n);
    float edge=fres(sat(n.z),.038f);
    v3 reflected=boxes(r,.052f)*C(.982f,1.f,.863f)+
         C(1.68f,1.44f,.936f)*panel(r,normalize(C(-.437f,.167f,.841f)),.064f,.489f,.031f);
    float dark=panel(r,normalize(C(.73f,.116f,.32f)),.146f,.837f,.042f);
    return behind*(1.f-edge*.72f)*(1.f-.74f*dark*ratio)+reflected*(edge+.041f*ratio);
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    float zoom=1.036f+.171f*blur(.117f,1.f,t);
    v2 p=uv/zoom+V(.031f+.021f*t,-.017f-.037f*t);
    v3 color=garden13(p,t);
    float fill=blur(.014f,.769f,t);
    float water=-.106f+.487f*fill;
    // Handle and spout seen side-on through clear glass.
    v2 h=(p-V(-.851f,.026f))*V(1.12f,1.f);
    float ring=length(h)-.371f;
    if(fabs(ring)<.054f){
        float u=ring/.054f;
        v3 n=(v3)(normalize(h)*u,sqrt(sat(1.f-u*u)));
        color=glass13(garden13(p+n.xy*.144f,t)*.641f,n,1.f);
    }
    float u=sat((p.x-.59f)/.726f);
    float track=-.176f+.731f*blur(0,1.059f,u);
    float width=.186f-.146f*u+.019f*pow4(u);
    float v=(p.y-track)/width;
    if(p.x>.595f && p.x<1.322f-.027f*v && fabs(v)<1.f){
        v3 n=normalize(C(-.813f*v,v,sqrt(sat(1.f-v*v))));
        v3 base=garden13(p-n.xy*.193f,t)*.787f;
        if(p.y<water)base*=mix(C(1,.941f,.723f),C(1,.571f,.107f),fill);
        color=glass13(base,n,.741f)+.324f*expo((p.x-1.302f+.027f*v)*143.f);
    }
    v2 spout=rot(p-V(1.322f,.547f),-.454f);
    float hole=length(spout*V(1.f,.38f));
    if(hole<.027f)color=color*(.43f+.44f*blur(.008f,.021f,hole))+.93f*expo((hole-.021f)*342.f);
    v2 radial=p/V(.839f,.752f);
    float r=length(radial);
    float lip=length((p-V(0,.496f))*V(1.f,7.12f))-.637f;
    int body=r<1.f && p.y<.496f-.079f*sqrt(sat(1.f-sq(p.x/.637f))) && p.y>-.659f;
    float line=water-.054f*sqrt(sat(1.f-sq(p.x/.782f)))+.0087f*sin(12.3f*p.x-21.f*t);
    if(body){
        v3 n=(v3)(radial,sqrt(sat(1.f-r*r)));
        v2 q=p*(.917f+.048f*r);
        v3 base=garden13(q+.041f*n.xy,t)*.726f;
        float immersed=inv(line-.014f,line+.017f,p.y);
        float tannin=blur(-.337f,.801f,t-.36f*p.y+.21f*fb(p*V(6.4f,3.11f)-V(0,t)));
        v3 tint=mix(C(.963f,.964f,.714f),C(1.491f,.467f,.043f),tannin);
        float veil=fb(p*V(8.73f,3.51f)+V(.111f,t*1.13f)+1.44f*fb(p*5.39f-t*.741f));
        v3 tea=base*tint+C(.493f,.17f,.008f)*veil*tannin;
        tea*=.49f+.691f*n.z;
        if(r<.971f && p.y<.355f)tea=bloom13(q,t,tea,lens);
        base=mix(base,tea,immersed);
        base+=C(.919f,.681f,.274f)*expo((p.y-line)*151.f);
        base*=.69f+.31f*inv(.89f,.981f,r);
        for(int j=0;j<4;j++){
            v2 z=q*(7.18f+j*7.39f)-V(.13f,1.631f)*t*(2.19f+j);
            v2 b=h22(floor(z)+j*2.62f);
            float d=length(f2(z)-.19f-.62f*b);
            base+=C(1.26f,1.13f,.781f)*expo((d-.043f)*37.f)*pow4(pow4(b.x))*immersed*(1.f-.73f*blur(.51f,.83f,t));
        }
        color=glass13(base,n,.32f);
        color+=C(.69f,.862f,.421f)*expo((r-.982f)*114.f);
    }
    // Thin stream breaks up as the pour stops.
    float stream=inv(.697f,.807f,t);
    float x=p.x-.176f-.013f*sin(14.4f*p.y+16.f*t)-.072f*p.y;
    float width0=stream*(.039f+.006f*cos(21.77f*p.y+42.f*t));
    if(fabs(x)<width0 && p.y>line){
        float f=x/width0;
        color=glass13(color*.782f,C(f,0,sqrt(sat(1.f-f*f))),.91f);
    }
    if(fabs(lip)<.023f)color+=C(1,.943f,.784f)*(.21f+1.21f*expo(lip*121.f));
    float foot=length((p+V(0,.64f))*V(1,11.9f))-.396f;
    if(fabs(foot)<.046f)color+=C(1.083f,.651f,.293f)*(.17f+expo(foot*54.f));
    float steam=fb(V(4.71f*p.x,2.53f*p.y-1.96f*t)+1.83f*fb(p*5.3f-t*.92f));
    color+=C(.863f,.891f,.704f)*.237f*blur(.49f,.827f,steam)*blur(.364f,.671f,p.y)*expo(p.x*1.65f);
    return color*.692f;
}
