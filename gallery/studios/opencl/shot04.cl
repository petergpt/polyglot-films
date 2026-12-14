// 04 | A rosetta written into a moving crema. The pouring hand oscillates,
// then draws one continuous stem back through the deposited leaves.
#define SAMPLES 6
#define HALATION .053f
#define VIGNETTE .16f
inline float ease4(float t){return sat((t-.068f)/.648f);}
inline float pull4(float t){return blur(.735f,.936f,t);}
// The camera, pour and the central foam share one rotating frame.
// Only the outer part of the design is pulled into the fast current.
inline float drift4(float t){return .214f*sin(3.72f*t)+.148f*t;}
inline v2 point4(float t){
    float e=ease4(t),pull=pull4(t);
    float x=.137f*sin(18.f*PI*e+.11f)*(1.f-.4f*e)*(1.f-pull);
    float y=-.392f+.778f*e-1.121f*pull;
    return V(x,y);
}
inline float bow4(float y,float t){return .019f*sin(y*5.7f+4.26f*t)+.014f*sin(y*7.23f-1.793f*t);}
inline v2 pour4(float t){
    v2 m=point4(t);
    m.x+=bow4(m.y,t);
    return rot(m,-drift4(t));
}
inline float fern4(v2 p,float t){
    float a=0.f,u=ease4(t),pull=pull4(t);
    float xp=p.x, py=p.y;
    // Pull the middle of each broad wave down to form the leaf's spine.
    float draw=blur(point4(t).y-.039f,point4(t).y+.155f,p.y)*blur(.719f,.79f,t);
    p.y+=.134f*draw*expo(xp*11.f)+.071f*draw*expo(xp*5.2f);
    for(int i=0;i<9;i++){
        float age=u*9.f-i;
        float phase=(i+.35f)/9.f;
        float reach=blur(-.25f,1.97f,age+.018f+1.62f*blur(.708f,.83f,t));
        float y=-.383f+.736f*phase-.127f*reach;
        float w=(.584f-.413f*pow(phase,1.62f))*reach+.064f;
        float x=fabs(xp+.017f*sin(13.f*phase+1.25f*t)+.004f*sin(9.f*t+i)) / w;
        if(x>1.16f)continue;
        float arc=.408f*(1.f-.69f*phase)*(.081f+.919f*reach);
        float kink=.016f*sin(5.1f*t+1.4f*i+4.f*x)+.014f*sin(7.6f*x+phase);
        float track=y+arc*(.198f*x+.476f*x*x+.326f*pow4(x))+x*kink;
        float thick=(.024f*sqrt(sat(1.15f-x*x))+.005f)*(.58f+.71f*sin(3.14f*x));
        float d=fabs(p.y-track)-thick*(.89f+.07f*sin(11.64f*x+t*3.42f+i));
        float fall=inv(-.012f,.018f+.008f*x,d);
        float edge=inv(.903f,1.075f,x);
        a=fmax(a,fall*edge*blur(-.17f,.42f,age));
    }
    // A heart at the end of the wiggle.
    v2 q=p-V(.003f,.411f);
    q.y-=.136f*draw*expo(xp*10.f);
    float tip=blur(.637f,.778f,t);
    float heart=length(V(fabs(q.x)-.069f,q.y-.063f+.045f*fmax(0.f,.34f-fabs(q.x)*2.f)));
    a=fmax(a,inv(.099f*tip,.12f*tip+.001f,heart)*tip);
    // The centre line reaches all the way to the contact, then stays put.
    float end=point4(t).y;
    float width=.007f+.014f*blur(-.744f,.189f,py)+.024f*blur(.187f,.383f,py);
    float stem=inv(-.006f,.011f,fabs(xp)-width)
       *blur(end-.012f,end+.012f,py)*inv(.337f,.438f,py)*blur(.715f,.777f,t);
    return fmax(a,stem);
}
inline v3 coffee4(v2 p,float t){
    float r=length(p),theta=atan2(p.y,p.x);
    float meniscus=expo((r-.947f)*75.f);
    v2 source=pour4(t);
    float impact=length(p-source);
    float on=inv(.891f,.935f,t);
    float pulses=sin(85.f*impact-65.f*t)*exp(-8.6f*impact)*on;
    // The same flow carries the foam and crema. A quiet narrow ribbon
    // around the centre preserves contact with the tapering stream.
    v2 k=rot(p,drift4(t));
    k.x-=bow4(k.y,t);
    float edge=blur(.026f,.364f,fabs(k.x));
    float travel=.151f*edge*(.72f*t+.734f*sin(5.33f*t-4.2f*r));
    k=rot(k,travel);
    v2 shear=V(fb(k*5.3f+t*.771f),fb(k*4.8f-t*.625f+2.f))-.5f;
    k+=edge*(.086f*shear+.021f*(V(fb(k*15.3f+t),fb(k*17.4f-t+2.f))-.5f));
    k.y+=.017f*pulses;
    float swirl=1.53f*r+1.74f*t*blur(.516f,.868f,r);
    v2 q=rot(k,swirl);
    q+=.078f*V(fb(q*5.f+t*.6f),fb(q*4.2f-t*.4f))-.039f;
    float marbling=fb(q*4.95f+.62f*V(fb(q*3.2f),fb(q*4.43f+6.f)));
    float silk=fb(q*12.6f+marbling*1.07f);
    float grain=n2(q*344.f);
    float light=blur(.34f,.74f,marbling*.76f+silk*.32f+grain*.058f);
    v3 crema=mix(C(.092f,.022f,.003f),C(.453f,.167f,.041f),light);
    crema=mix(crema,C(.045f,.009f,.002f),inv(.218f,.379f,marbling+.11f*silk)*.88f);
    crema+=C(.036f,.015f,.004f)*(grain+.57f*silk);
    float froth=blur(.52f,.736f,fb(q*10.7f+t*.09f)+.164f*expo((r-.89f)*6.f));
    crema+=C(.087f,.042f,.017f)*froth;
    float leaf=fern4(k,t);
    float spread=.102f-.094f*blur(.716f,.903f,t);
    float milkSpot=inv(.55f*spread,spread+.003f,impact+.034f*spread*(marbling-.5f));
    leaf=fmax(leaf,milkSpot);
    float wetEdge=fern4(k+.012f*V(1,1),t);
    crema+=C(.093f,.052f,.016f)*wetEdge;
    float milk=.897f+.07f*silk+.036f*grain;
    float fringe=4.f*leaf*(1.f-leaf);
    crema=mix(crema,C(1.06f,.891f,.673f)*(.702f+.271f*silk+.102f*grain),leaf*milk);
    crema=mix(crema,C(.681f,.328f,.103f),.19f*fringe*(1.2f-marbling));
    crema*=1.f+.23f*pulses;
    // Living foam, in three scales.
    for(int i=0;i<3;i++){
        v4 b=cells(q*(25.f+43.f*i)+3.41f*i,.94f);
        float rad=(.071f+.318f*pow4(b.z))*(.58f+.39f*blur(.68f,.9f,r));
        float dr=length(b.xy)/rad;
        float foam=blur(.76f-.16f*i,.979f,b.z)*inv(.898f,1.09f,dr);
        foam*=sat(.17f+.83f*blur(.50f,.87f,r)+.25f*silk);
        float spec=expo(length(b.xy/rad-V(-.41f,.4f))*4.25f);
        v3 bubble=crema*(.4f+.52f*dr)+C(.93f,.81f,.71f)*spec;
        crema=mix(crema,bubble,foam);
    }
    crema*=.46f+.54f*inv(.88f,.968f,r);
    crema+=C(.91f,.76f,.52f)*meniscus*pow4(sat(sin(theta-.27f)));
    crema+=C(.048f,.041f,.037f)*expo((p.x+.56f+.22f*p.y)*4.51f);
    return crema;
}
inline v3 bean4(v2 q,v3 under,float orient) {
    v2 f=rot(q,orient)*V(6.1f,8.99f);
    if(dot(f,f)>4.4f)return under;
    float h=length(f);
    v2 wrinkle=f+.068f*(V(n2(f*4.f),n2(f*7.4f))-.5f);
    float s=wrinkle.y-.073f*sin(wrinkle.x*4.1f);
    float seam=expo(s*13.f);
    float z=sqrt(sat(1.f-dot(wrinkle,wrinkle)));
    v3 n=normalize(C(wrinkle.x,wrinkle.y-.21f*sign(s)*seam,z)+
                   C(n2(f*21.f)-.5f,n2(f*24.f)-.5f,0)*.27f);
    v3 key=normalize(C(-.66f,.56f,.49f));
    v3 light=C(.142f,.037f,.012f)*(.21f+.84f*sat(dot(n,key)))*(.56f+fb(f*11.f))*(1.f-.78f*seam);
    light+=C(1,.74f,.42f)*.41f*phong(refl(C(0,0,-1),n),key,21.f);
    light+=C(.12f,.047f,.011f)*seam*inv(0,.039f,fabs(s));
    return mix(under*(.23f+.77f*blur(.68f,1.68f,length(f-V(.17f,-.15f)))),light,inv(.967f,1.f,h));
}
inline v3 glaze4(v3 n,float angle) {
    v3 l=normalize(C(-.49f,.55f,.77f));
    float nl=sat(dot(n,l));
    v3 base=C(.008f,.072f,.076f)*(.32f+1.38f*nl);
    v3 r=refl(C(0,0,-1),n);
    float fluting=.27f*pow4(.51f+.49f*cos(angle*81.f));
    return base*(.81f+fluting)+boxes(r,.131f)*fres(n.z,.047f)+C(1,.98f,.81f)*phong(r,l,132.f)*1.1f;
}
inline v3 art(v2 uv,float t,float px,v2 lens){
    // Almost directly overhead. The camera tracks the cup and tightens.
    float zoom=.756f+.437f*blur(.02f,1.16f,t);
    v2 p=rot((uv+V(.131f-.14f*t,.013f))/zoom,.25f-.423f*t);
    p.y*=1.035f;
    v2 z=p+.002f*lens;
    float r=length(z),a=atan2(z.y,z.x);
    v2 plank=rot(z,.52f);
    float knot=fb(plank*V(.87f,5.2f));
    float taper=fb(plank*V(2.1f,48.f)+knot*2.46f);
    float dark=fb(plank*V(.45f,2.56f));
    v3 c=C(.122f,.047f,.017f)*(.25f+.72f*taper+.48f*dark+.15f*n2(z*273.f));
    c*=.47f+.53f*blur(.82f,1.48f,dot(z,V(.33f,.84f))+1.05f+.17f*t);
    c*=.31f+.69f*blur(1.41f,1.93f,length(z-V(.13f,-.154f)));
    // Rounded saucer lip with gold underglaze and a cast shadow.
    if(r<1.444f){
        float angle=1.02f*blur(1.11f,1.426f,r)-1.58f*blur(1.42f,1.447f,r);
        v3 n=(v3)(-dir(a)*sin(angle),cos(angle));
        c=glaze4(n,a)*(.25f+.75f*blur(.99f,1.43f,length(z-V(.14f,-.14f))));
        c+=C(1,.49f,.096f)*(.22f+.73f*pow4(sat(cos(a+.64f))))*(expo((r-1.398f)*154.f)+.45f*expo((r-1.37f)*346.f));
    }
    // Glossy loop handle and porcelain wall.
    v2 u=(z-V(1.13f,0))*V(.91f,1.15f);
    float ring=length(u)-.276f;
    c*=1.f-.58f*expo((ring-.077f)*10.f);
    if(fabs(ring)<.083f){
        float k=ring/.083f;
        c=glaze4((v3)(normalize(u)*k,sqrt(sat(1.f-k*k))),a);
    }
    if(r<1.068f){
        float k=clamp((r-1.013f)/.056f,-1.f,1.f);
        v3 n=(v3)(dir(a)*k,sqrt(sat(1.f-k*k)));
        c=C(.87f,.792f,.688f)*(.22f+.82f*sat(dot(n,normalize(C(-.49f,.55f,.77f)))))+.044f*boxes(refl(C(0,0,-1),n),.1f);
        c=mix(c,C(.93f,.49f,.122f)*(.63f+2.76f*pow4(sat(sin(a*2.f)))),expo((r-1.026f)*118.f));
        if(r<.957f)c=coffee4(p,t);
    }
    if(r>1.392f){
        for(int j=0;j<21;j++) {
            v3 b=h13(41+j);
            v2 loc=dir(TAU*b.x)*(.4f*b.y+1.63f);
            c=bean4(z+.004f*lens-loc,c,b.z*5.07f);
        }
    }
    v2 source=pour4(t);
    v2 vec=normalize(V(.51f+.09f*cos(t*3.61f),.96f));
    v2 rel=p-source;
    float y=dot(vec,rel);
    float x=dot(vec,V(rel.y,-rel.x));
    // Closing the pour sends the trailing end down the stream to the leaf.
    float neck=.048f-.039f*blur(.719f,.893f,t);
    neck+=inv(.764f,.91f,t)*(.004f*sin(y*7.1f+26.f*t)+.026f*y);
    float tail=3.35f-3.41f*blur(.848f,.946f,t);
    x+=.018f*sin(2.3f*y+6.7f*t)*y+.018f*y*y+.0091f*lens.x*fmax(y,0.f);
    if(y>-.145f && y<3.3f && y<tail+.12f){
        neck*=.89f+.11f*blur(0.f,.39f,tail-y);
        float d=length(V(x,y-clamp(y,0.f,fmax(tail,0.f))))/fmax(.005f,neck);
        float contour=inv(.825f-.21f*fmax(0.f,y),1.09f+.21f*fmax(0.f,y),d)*blur(-.019f,0.f,tail);
        c*=1.f-.24f*expo((x+.053f)*7.3f)*inv(.06f,.79f,y)*blur(-.13f,.065f,y)*inv(tail-.05f,tail+.07f,y)*blur(0.f,.17f,tail);
        c=mix(c,C(1.42f,1.31f,1.083f)*(.93f-.29f*d*d+.71f*expo((x/fmax(.002f,neck)-.58f)*6.6f)+.21f*x/fmax(.002f,neck)),contour);
    }
    // Thin steam filaments pass through a shaft of light.
    v2 plume=V(uv.x*.98f,uv.y*.5f-1.15f*t);
    float steam=fb(plume*3.1f+1.9f*fb(plume*2.38f));
    c+=C(.96f,.88f,.78f)*.112f*blur(.43f,.82f,steam)*expo((p.x+.146f)*1.15f)*blur(-.46f,1.01f,p.y);
    return c*.84f;
}
