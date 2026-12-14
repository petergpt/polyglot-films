// 02 | Boundaries between polished liquid and a tempered bar.
// The pool advances over scored squares. A stream buckles on contact and
// corrugations travel out along the collar. Gold follows a different clock.
#define SAMPLES 7
#define VIGNETTE .125f
#define HALATION .13f
inline float slab(v3 p) {
    v3 q=p; q.xz-=clamp(rint(q.xz/V(1.12f,.98f)-V(0,.5f)),V(-1,-1),V(1,0))*V(1.12f,.98f)+V(0,.49f);
    q.xz*=1.f+.24f*fmax(0.f,p.y+.06f);
    float top=sdfBox(q,C(.496f,.143f,.424f))-.049f;
    float groove=sdBox2(q.xz,V(.352f,.29f))-.031f;
    top-=.009f*expo(groove*74.f)+.004f*expo((groove+.032f)*103.f);
    float base=sdfBox(p+C(0,.236f,0),C(1.63f,.048f,.93f))-.044f;
    return sm(top,base,.018f);
}
inline v2 hitcenter(float t){
    return V(-.5f+.81f*t+.13f*sin(7.8f*t),.035f+.17f*cos(8.7f*t));
}
inline float pool(v3 p,float t) {
    v2 center=hitcenter(t);
    v2 c=p.xz-center;
    float r=length(c);
    float phase=4.f*p.y+18.f*t;
    float w=.18f+.025f*cos(phase)+.047f*sin(phase*.6f);
    v2 curve=V(.19f*p.y+.045f*sin(phase),.062f*cos(phase*.7f))*(.42f+.58f*blur(.43f,.95f,p.y));
    float neck=length((c-curve)*V(.83f,1.1f))-(w+.042f*expo((p.y-.56f)*8.6f));
    neck=sx(neck,.24f-p.y,.06f);
    v2 s=p.xz-V(-.36f+.35f*t,.11f);
    s*=V(.83f,1.f);
    float a=atan2(s.y,s.x);
    float front=.37f+1.24f*t+.095f*sin(3.f*a+1.8f*t)+.047f*cos(5.f*a+3.f*t)+.026f*cos(9.f*a-t);
    float excess=length(s)-front-.048f*sin(13.7f*a+2.16f*t)*blur(.293f,.669f,t)-.023f*expo((p.x-.976f)*8.f);
    float h=.266f+.114f*exp(-2.1f*r)+.051f*expo((r-.29f)*9.3f)
           +.044f*sin(19.f*r-26.f*t+1.3f*sin(5.f*c.y))*exp(-1.84f*r)
           +.011f*sin(12.f*p.x-9.f*t+2.f*cos(8.2f*p.z))+.039f*expo((excess+.065f)*17.f);
    // Fold the free boundary over the bar as a rounded, thinning meniscus.
    // Its underside sags furthest between squares once the glaze runs past the lip.
    float wave=.028f*sin(5.62f*p.x+5.19f*t)+.014f*cos(11.18f*p.x-3.3f*t);
    float stop=sdBox2(p.xz,V(1.48f,.802f))-.218f+wave;
    float rim=sx(excess,stop,.237f);
    float apron=blur(.788f,1.022f,fabs(p.z)) * inv(-.276f,.012f,excess);
    float thin=blur(-.241f,.013f,rim);
    h=mix(h,.209f+.006f*sin(19.f*p.x+4.f*t),.92f*thin);
    float floorY=.137f-.027f*thin-apron*(.093f+.047f*sin(7.29f*p.x+2.1f*t));
    float radius=.5f*(h-floorY);
    float centre=.5f*(h+floorY);
    float shoulder=fmax(rim+1.52f*radius,0.f)/1.52f;
    float roll=thin*(.008f+.036f*apron);
    float sheet=length(V(shoulder,p.y-centre+roll))-radius;
    float d=sm(neck,sheet,.157f);
    // Different speeds for each stream over the front lip.
    for(int j=0;j<4;j++){
        float x=-1.31f+.798f*j+.11f*h1(j*7+81);
        float start=.29f+.125f*fabs(x)+.13f*(j%2);
        if(j==3)start=.772f;
        if(j==0)start=.574f;
        if(j==2)start=.49f;
        float fall=blur(start,start+.315f,t);
        float width=.069f+.052f*fall+.055f*expo((p.y-.204f)*8.f)+.021f*sin((float)j);
        float y=.295f-(.51f+.21f*h1(j+3))*fall;
        v3 a=C(x,.199f,.887f),b=C(x+.04f*sin((float)j),y,.983f);
        float edge=sdSeg(p,a,b)-width+.31f*(1.f-blur(start-.012f,start+.081f,t));
        edge=sm(edge,length(p-b)-width*1.2f+.37f*(1.f-blur(start,start+.26f,t)),.063f);
        d=sm(d,edge,.156f);
    }
    return d;
}
inline float scene2(v3 p,float t){
    float second=slab(ry(p+C(.14f,.524f,.146f),.238f));
    return fmin(fmin(fmin(slab(p),second),pool(p,t)),p.y+.849f);
}
inline v3 norm2(v3 p,float t){
    v3 e=C(.00072f,-.00072f,0);
    return normalize(e.xyy*scene2(p+e.xyy,t)+e.yyx*scene2(p+e.yyx,t)
                  +e.yxy*scene2(p+e.yxy,t)+e.xxx*scene2(p+e.xxx,t));
}
inline v3 environ(v3 r,float t,float soft){
    float a=.23f*sin(3.14f*t-.8f);
    float lbox=panel(r,normalize(C(-.81f,.45f+a,.1f)),.073f,.98f,soft);
    float track=panel(r,normalize(C(.47f,.84f,-.61f)),.69f,.153f,soft);
    float edge=panel(r,normalize(C(.91f,.08f,.15f)),.12f,1.03f,soft);
    float strip=panel(r,normalize(C(-.35f,.75f,-1)),.31f,.116f,soft);
    return C(1,.895f,.81f)*(5.3f*lbox+1.84f*track+4.5f*strip)+C(1,.52f,.22f)*(6.9f*edge)+C(1.f,.68f,.37f)*1.7f*panel(r,normalize(C(.22f,.01f,1.f)),.095f,.91f,soft+.13f)
        +C(.68f,.32f,.138f)*pow4(sat(.77f+r.y*.45f))+
        C(1,.58f,.22f)*(4.5f*phong(r,normalize(C(-.46f,.23f,-1)),18.f));
}
inline v3 art(v2 uv,float t,float px,v2 lens) {
    float yaw=mix(-.49f,.54f,t);
    v3 center=C(-.24f+.49f*t,.26f-.16f*t,.132f+.38f*t*t),eye=center+ry(C(0,2.47f-1.12f*t,3.63f),yaw);
    v3 rd=camera(eye,center,uv,4.13f+.69f*t);
    v3 jitter=ry(C(lens.x,lens.y,-lens.y*.62f),yaw)*.039f;
    rd=normalize(rd-jitter/length(eye-center));eye+=jitter;
    float distance=1.53f;
    for(int i=0;i<103;i++){
        v3 p=eye+distance*rd;
        float dist=scene2(p,t);
        if(dist<.0007f||distance>12.f) break;
        distance+=dist*.665f;
    }
    v3 p=eye+distance*rd;
    v3 n=norm2(p,t);
    int wet=pool(p,t)<.0014f && p.y>-.84f;
    int table=p.y<=-.846f || distance>10.f;
    float grain=n3(p*338.f),silk=fb3(p*24.5f);
    float amp=table?.085f:(wet?.0041f:.038f);
    n=normalize(n+amp*(C(n3(p*135.f),n3(p*174.f),grain)-.5f));
    if(wet) {v3 f=p*C(51.f,6.9f,55.f)-C(0,-11.f*t,0);n=normalize(n+C(n3(f),n3(f+45.f),n3(f+23.f))*.029f);}
    v3 r=refl(rd,n);
    v3 l=normalize(C(-.47f,.79f,-.62f));
    float ndl=sat(dot(n,l)),ndv=sat(-dot(rd,n));
    float occ=1.f;
    for(int i=0;i<4;i++){
        float d=.022f+.011f*(float)(i*i*i);
        occ*=.49f+.51f*sat(scene2(p+n*d,t)/d);
    }
    float shadow=1.f;
    for(float d=.03f;d<2.f;d*=1.84f)shadow=fmin(shadow,sat(3.f*scene2(p+d*l,t)/d));
    float ss=.15f+.85f*shadow;
    float ridge=blur(.15f,.28f,n.y);
    v3 light=C(1,.78f,.54f)*(.27f+1.35f*ndl*ss)+C(.31f,.29f,.26f)*(.02f+sat(n.y));
    v3 albedo=wet?C(.134f,.033f,.014f):C(.111f,.027f,.012f)*(.74f+grain*.38f+.29f*silk);
    if(table)albedo=C(.023f,.0065f,.0065f)*(.34f+.56f*grain+.62f*silk);
    float soft=wet?.073f:(table?.65f:.21f);
    float ref=fres(ndv,wet?.068f:.034f);
    v3 spec=environ(r,t,soft);
    spec*=wet?1.f:(table?.057f:.29f);
    float reflectVis=sat(.5f+.52f*scene2(p+.12f*r,t)/.12f);
    v3 color=albedo*light+spec*ref*reflectVis;
    color*=occ*(.91f+.1f*ss);
    // Thin edible leaf adheres to the dry chocolate.
    if(!wet && !table && ridge>.2f && p.y>.171f) {
        v2 g=p.xz*11.42f;
        float gold=n2(g)+.19f*n2(g*3.3f)+.15f*n2(g*12.7f)+.16f*grain;
        v3 foil=C(1.f,.46f,.04f)*(.22f+1.4f*silk+2.1f*grain);
        color=mix(color,foil*occ*(.4f+ss),blur(1.12f,1.225f,gold));
    }
    // A tumble of tiny crumpled gold leaves through the light.
    for(int j=0;j<44;j++){
        v3 rand=h13(j+39),m=h13(j+273);
        float age=1.52f*t-.82f*rand.z;
        v3 loc=C((rand.x-.5f)*3.5f+.21f*sin(age*6.f+j),1.62f-2.34f*age+sin(age*5.f)*.092f,(rand.y-.5f)*2.2f);
        v3 q=loc-eye;
        float b=dot(q,rd);
        v3 u=b*rd-q;
        float size=.012f+.044f*pow4(m.x);
        if(dot(u,u)>size*size*2.2f || b>distance || loc.y<.215f)continue;
        v2 eta=rot(u.xy,age*9.5f+j*1.17f)/size;
        eta.x/=fmax(.095f,fabs(sin(age*11.f+j)));
        float d=sdBox2(eta,V(.94f,.61f))+.5f*n2(eta*3.7f);
        float flash=pow4(sat(sin(age*13.42f+j+1.01f*eta.x)));
        v3 leaf=C(1,.55f,.083f)*(.162f+5.8f*flash+.23f*n2(eta*11.f));
        color=mix(color,leaf,inv(-.052f,.035f,d)*blur(.21f,.39f,loc.y));
    }
    return color*.93f;
}
