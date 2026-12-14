//! 0 288 2800 add
//! 0 6 560 add
//! 1 3 1 paint
//! 2 3 1 paint
//! 6 3 1 paint
// Courser. Bone space, then braided fibre bundles, then the wet negative.
const float ground=.805;
float easeIntegral(float u){
    float v=sat(u);
    return v*v*v*(1.-.5*v)+max(0.,u-1.);
}
float cycle(){return 1.768*time+.185*.78*easeIntegral((time-2.57)/.78)+.183;}
float advance(float n){return 1.97*n+.34*1.38*easeIntegral((n-4.91)/1.38);}
float kick(){return ramp(4.91,6.29,cycle());}
float phase(){return TAU*cycle();}
float pulse(float x){
    float leading=time-2.87-(1.53-x)*.640;
    return bell(leading/.135)+.24*bell((leading-.206)/.212);
}
float pitch(){return -.064*sin(phase()-3.48);}
vec2 core(vec2 p){
    vec2 ctr=vec2(.856,.362);
    p-=ctr;
    p.x*=1.+.022*cos(phase()-1.36)+.033*kick();
    return rot(pitch())*p+ctr+vec2(.007*sin(phase()-.3),-.034*cos(phase()-5.08));
}
vec2 poll(){return core(vec2(1.344+.023*kick()+.015*cos(phase()-.97),.172+.027*kick()+.011*sin(phase()+2.17)));}
float bob(){return .083*sin(phase()+.93)+.44*pitch()-.165*kick();}
vec2 head(vec2 p){return poll()+rot(bob())*(p-vec2(1.344,.172));}
vec2 toScreen(vec2 p){return vec2(p.x,p.y*.94+.016);}
vec2 unproject(vec2 p){return vec2(p.x,(p.y-.016)/.94);}
vec2 bez(vec2 a,vec2 b,vec2 c,vec2 d,float f){
    float g=1.-f;
    return a*g*g*g+3.*f*g*(b*g+c*f)+d*f*f*f;
}
vec2 quad(vec2 a,vec2 b,vec2 c,float t){return mix(mix(a,b,t),mix(b,c,t),t);}
vec2 norm(vec2 d){return vec2(-d.y,d.x)/max(1e-6,length(d));}
float offset(int leg){return leg==0?0.:leg==1?.135:leg==2?.318:.454;}
float planted(int leg){
    float lead=leg%2==1?1.:0.;
    return (leg<2?.806:1.265)+.105*lead+.043*kick();
}
const float stance=.215;
#if PASS<2 && defined(VERTEX)
vec2 hermite(vec2 a,vec2 b,vec2 da,vec2 db,float t,float span){
    return bez(a,a+da*span/3.,b-db*span/3.,b,t/span);
}
// In stance the support point is fixed in track coordinates. The four flight
// paths then lift, fold at the carpus / hock and reach to the next support.
vec2 hoof(int leg,float u){
    bool fore=leg>=2;
    float x=planted(leg);
    float rate=1.97+.34*kick();
    vec2 velocity=vec2(-rate,0.);
    if(u<=stance)return vec2(x-(advance(cycle())-advance(cycle()-u)),ground);
    vec2 a=vec2(x-rate*stance,ground);
    vec2 b=vec2(a.x-.104-.029*kick(),fore?.655:.631);
    vec2 c=vec2(x-(fore?.32:.311),fore?.543:.53);
    vec2 d=vec2(x-(fore?.084:.035),fore?.515:.571);
    vec2 e=vec2(x+(fore?.178:.119)+.034*kick(),fore?.591:.675);
    vec2 f=vec2(x,ground);
    vec2 vb=vec2(.1,-1.29),vc=vec2(1.65,-.47),vd=vec2(1.87,.17),ve=vec2(.0,.88);
    if(u<.327)return hermite(a,b,vec2(-rate,-.54),vb,u-stance,.327-stance);
    if(u<.486)return hermite(b,c,vb,vc,u-.327,.159);
    if(u<.635)return hermite(c,d,vc,vd,u-.486,.149);
    if(u<.817)return hermite(d,e,vd,ve,u-.635,.182);
    return hermite(e,f,ve,vec2(-rate,.63),u-.817,.183);
}
struct Legs{vec2 hip,high,mid,ankle,toe;float angle,u;};
Legs solve(int leg){
    bool fore=leg>=2;
    float u=fract(cycle()-offset(leg));
    vec2 hip=core(fore?vec2(1.107,.340):vec2(.645,.336));
    vec2 toe=hoof(leg,u);
    float tuck=ramp(.14,.374,u)*ramp(.794,.566,u);
    float reach=bell((u-.852)/.11);
    float theta=.436-.259*sin(TAU*u)-1.35*tuck+.125*reach;
    vec2 ankle=toe-vec2(sin(theta),cos(theta))*.069;
    vec2 v=ankle-hip;
    float d=length(v);
    float a=fore?.147:.159,b=fore?.190:.171,c=fore?.156:.155;
    float bend=acos(clamp((a*a+d*d-sq(b+c))/(2.*d*a),-1.,1.));
    float alpha=atan(v.x,v.y);
    float ang=fore?clamp(alpha-.73*bend,-1.23,.71):clamp(alpha+.705*bend,-.81,1.31);
    vec2 high=hip+a*vec2(sin(ang),cos(ang));
    v=ankle-high;
    float l=max(.001,length(v)),height=(l*l+b*b-c*c)/(2.*l);
    float span=sqrt(max(.0,b*b-height*height));
    vec2 mid=high+v/l*height+(fore?-1.:1.)*span*norm(v);
    float angle=(1.135*tuck-.38*reach+.19*bell((u-.255)/.092))*ramp(stance,.30,u)*ramp(1.,.931,u);
    return Legs(hip,high,mid,ankle,toe,angle,u);
}
out vec3 light;
out float crosssection;
#endif
#if PASS==0 && defined(VERTEX)
// Each instance is one hairline. The same rest coordinates are sampled for
// outlines, internal highlights and longitudinal muscle fibres.
vec2 legFiber(int leg,float q,float y,float t,out float lamp){
    Legs l=solve(leg);
    bool fore=leg>=2;
    float s=2.*q-1.;
    lamp=(leg%2==0?.57:1.)*(.8+.26*cos(t*23.+q*4.));
    vec2 a=l.hip,b=l.high,c=l.mid,d=l.ankle,e=l.toe;
    if(y>.802){
        float s2=.52+.48*q;
        vec2 v;
        if(t<.32) v=quad(vec2(-.033,-.002),vec2(-.018,-.046),vec2(.009,-.036),t/.32);
        else if(t<.60) v=quad(vec2(.009,-.036),vec2(.021,-.032),vec2(.035,-.001),(t-.32)/.28);
        else v=quad(vec2(.035,-.001),vec2(-.018,.001),vec2(-.033,-.002),(t-.60)/.4);
        v=mix(vec2(0.,-.018),v,s2);
        lamp*=.68+.67*ramp(.8,1.,q);
        return e+rot(l.angle)*v;
    }
    vec2 k0=fore?core(vec2(1.023,.258)):core(vec2(.584,.275));
    vec2 k1=fore?core(vec2(1.12,.307)):core(vec2(.627,.333));
    vec2 n0=fore?vec2(-.944,.35):vec2(-.965,.14);
    vec2 n1=norm(c-a),n2=norm(d-b),n3=norm(e-c);
    n3=mix(n3,rot(l.angle)*vec2(-1.,0.),.21);
    vec2 u0=k0+vec2(s*(fore?.053:.067),.04*s*s);
    vec2 u1=a+n0*s*(fore?.063:.089);
    vec2 u2=b+n1*s*(fore?.045:.067);
    vec2 u3=c+n2*s*(fore?.025:.026);
    vec2 u4=d+n3*s*.022;
    vec2 u5=e+rot(l.angle)*vec2(-s*.018,-.028);
    if(t<.26){
        float f=t/.26;
        lamp*=.64*ramp(.0,.27,f)+.15;
        float muscle=fore?.049:.095;
        return bez(u0,k1+n0*s*muscle,mix(u1,u2,.19)+n0*s*.015,mix(u1,u2,.38),f);
    }
    if(t<.56){
        float f=(t-.26)/.30;
        vec2 j=mix(u1,u2,.38);
        vec2 m=mix(u2,u3,.29);
        lamp*=.81;
        return bez(j,mix(u1,u2,.86),u2+n1*.013*s,m,f);
    }
    vec2 ja=mix(u2,u3,.86),jb=mix(u3,u4,.14);
    vec2 jc=mix(u3,u4,.91),jd=mix(u4,u5,.22);
    if(t<.728){
        float f=(t-.56)/.168;
        vec2 m=mix(u2,u3,.29);
        return bez(m,mix(u2,u3,.69)-n2*.009*s,mix(u2,u3,.79)-n2*.003*s,ja,f);
    }
    if(t<.786)return quad(ja,u3+n2*s*.004,jb,(t-.728)/.058);
    if(t<.912){
        float f=(t-.786)/.126;
        return bez(jb,mix(u3,u4,.32)-n2*s*.012,mix(u3,u4,.74)-n3*s*.010,jc,f);
    }
    if(t<.947)return quad(jc,u4+n3*s*.004,jd,(t-.912)/.035);
    return quad(jd,mix(jd,u5,.57)-n3*.005*s,u5,(t-.947)/.053);
}
vec2 spine(float t,float q,float seed){
    vec2 hi,lo;
    if(t<.45){
        float f=t/.45;
        hi=bez(vec2(.511,.347),vec2(.504,.236),vec2(.592,.213),vec2(.755,.253),f);
        lo=bez(vec2(.511,.347),vec2(.528,.475),vec2(.672,.418),vec2(.755,.470),f);
    }else{
        float f=(t-.45)/.55;
        hi=bez(vec2(.755,.253),vec2(.947,.286),vec2(.991,.169),vec2(1.139,.288),f);
        lo=bez(vec2(.755,.470),vec2(.854,.541),vec2(1.205,.514),vec2(1.139,.288),f);
    }
    float a=sin(PI*q);
    vec2 p=mix(hi,lo,q);
    p.y+=sin(PI*t)*a*(.027*sin(6.1*t+1.5*q+seed*.4)-.015*sin(12.*t+seed*3.1));
    p.x+=sin(PI*t)*a*.029*cos(7.*t+q*4.);
    return core(p);
}
vec2 neck(float t,float q){
    vec2 x=bez(core(vec2(.883,.248)),core(vec2(1.06,.224)),head(vec2(1.14,.109)),head(vec2(1.358,.155)),t);
    vec2 y=bez(core(vec2(1.028,.485)),core(vec2(1.154,.485)),head(vec2(1.217,.288)),head(vec2(1.392,.271)),t);
    vec2 v=mix(x,y,q);
    v+=sin(PI*q)*vec2(-.020*cos(5.*t),.021*sin(5.3*t+q*2.3));
    return v;
}
vec2 skull(float t,float q){
    vec2 a,b;
    if(t<.52){
        float f=t/.52;
        a=bez(vec2(1.289,.199),vec2(1.319,.110),vec2(1.427,.168),vec2(1.456,.218),f);
        b=bez(vec2(1.289,.199),vec2(1.278,.253),vec2(1.338,.311),vec2(1.421,.289),f);
    }else{
        float f=(t-.52)/.48;
        a=bez(vec2(1.456,.218),vec2(1.483,.251),vec2(1.601,.297),vec2(1.551,.336),f);
        b=bez(vec2(1.421,.289),vec2(1.49,.298),vec2(1.518,.394),vec2(1.551,.336),f);
    }
    vec2 v=mix(a,b,q);
    v.y+=sin(PI*q)*.007*cos(t*9.+q*2.);
    return head(v);
}
vec2 ring(vec2 c,vec2 rad,float angle,float t,float q){
    float a=t*TAU+.105*sin(3.*t*TAU);
    return c+rot(angle)*(rad*unit(a))*(.41+.59*q);
}
vec2 strand(int i,float t,out float power,out float width){
    float id=float(i);
    vec3 r=h3(id);
    float q=.5+.5*cos(PI*r.x);
    float seed=r.y;
    float ph=TAU*seed;
    float lamp=.78;
    width=.00049+.00052*pow(r.z,3.);
    vec2 p;
    if(i<780){
        p=legFiber(i/195,q,r.z,t,lamp);
        lamp*=.86;
    }else if(i<1150){
        p=spine(t,q,r.y);
        lamp=.77*(.44+.56*sin(t*PI))*ramp(.0,.077,t)*ramp(1.,.946,t);
    }else if(i<1430){
        p=neck(t,q);
        p+=.014*seed*sin(q*PI)*vec2(sin(7.*t),cos(8.*t+ph));
        lamp=.66*ramp(.0,.38,t);
    }else if(i<1600){
        p=skull(t,q);
        lamp=.72*ramp(.0,.32,t)*ramp(1.05,.9,t);
    }else if(i<1650){
        bool nearEar=i>1625;
        vec2 ear=nearEar?vec2(1.35,.16):vec2(1.376,.164);
        float flick=.14*sin(5.*time)+.28*bell((time-2.97)/.23);
        vec2 tip=nearEar?vec2(-.011,-.078):vec2(.043,-.064);
        p=head(ear+rot(flick)*(t*tip+sin(PI*t)*vec2((q-.53)*.031-.004,0.)));
        lamp=nearEar?1.18:.52;
    }else if(i<1780){
        float r0=.48+.52*q;
        vec2 x=ring(vec2(.634,.344),vec2(.104,.108)*r0,-.71,t,q);
        x+=vec2(.012,-.021)*(.5-q)+.012*vec2(sin(ph),cos(ph));
        p=core(x);
        lamp=.60*ramp(.0,.16,t)*ramp(1.,.83,t);
    }else if(i<1900){
        vec2 x=ring(vec2(1.036,.374),vec2(.082,.128),.38,t,q);
        p=core(x);
        lamp=.56*(.52+.48*sin(TAU*t));
    }else if(i<2010){
        vec2 rad=vec2(.144,.119)*(.51+.47*q);
        vec2 x=vec2(.85,.370)+rot(.09)*(rad*unit(mix(-1.343,1.569,t)));
        p=core(x);
        lamp=.31*sin(PI*t);
    }else if(i<2060){
        p=head(ring(vec2(1.35,.228),vec2(.062,.061),-.23,t,q));
        lamp=.58;
    }else if(i<2420){
        float u=t*(.34+.63*sqrt(r.z));
        float a=phase()*.98;
        vec2 k=core(vec2(.54+.081*r.x,.283+.039*seed));
        float flow=u*9.-a*1.31+1.4*r.x;
        p=k+vec2(-(.48+.053*r.x)*u,.1*u*u-.031*sin(u*5.8+.4*ph));
        p.y+=u*(.135*(seed-.5)+.065*sin(flow*.61)+.049*cos(11.*u-a+2.5*r.x));
        p.y+=.013*sin(19.*u+ph-a)*u+.1*u*(r.x-.5);
        p.x+=.034*u*cos(7.*u-a+r.x*2.);
        lamp=.94*ramp(1.,.38,t)*ramp(0.,.13,t);
        width*=.92;
    }else if(i<2760){
        float f=.18+.81*r.x;
        vec2 base=neck(f,.025+.068*seed);
        float u=t*(.255+.74*sqrt(r.z));
        float wave=phase()+2.73*f+1.2*r.y;
        p=base+vec2(-u*(.25+.07*f),-.082*sin(2.95*u)+u*(.119*(seed-.5)+.068*sin(9.*u-wave+2.*r.x)));
        p.y+=u*(.021*cos(17.*u+ph-1.73*phase())+.066*(1.-f));
        p.y=.014+.021*log(1.+exp((p.y-.014)/.021));
        lamp=.98*ramp(1.,.37,t)*ramp(0.,.045,t);
    }else{
        vec2 p0=vec2(1.386,.161);
        p=head(bez(p0,vec2(1.361,.109),vec2(1.336,.149)+.027*(q-.5),vec2(1.265,.118+.064*seed+.018*sin(phase())),t));
        lamp=.65*ramp(1.,.41,t);
    }
    float f=sin(PI*t);
    p+=.00091*f*vec2(sin(29.*t+ph),cos(t*31.+id));
    float br=1.+.38*cos(10.*t+11.*r.z)+.22*cos(t*18.+ph);
    float pulseStrength=pulse(p.x)*(i>2059?2.75:.98);
    br+=2.62*exp(20.*(cos(ph+15.*t-6.5*time)-1.))*step(.77,h(id+237.));
    power=lamp*br*(.088+.25*pow(r.y,3.))*(1.+pulseStrength);
    width*=1.+.28*pulseStrength;
    return toScreen(p);
}
void main(){
    vec2 uv=corner(gl_VertexID);
    float t=(float(gl_VertexID/6)+uv.x)/48.;
    float lum,w,bb,ww;
    int k=gl_InstanceID;
    vec2 p=strand(k,t,lum,w);
    vec2 a=strand(k,t+.004,bb,ww);
    vec2 b=strand(k,t-.004,bb,ww);
    vec2 v=norm(a-b);
    float size=max(w,1.08/res.y);
    crosssection=uv.y*2.-1.;
    p+=crosssection*v*size;
    light=vec3(lum*w/size,0.,0.);
    gl_Position=vec4(p*res.y/res*2.-1.,0.,1.);
}
#elif PASS==1 && defined(VERTEX)
// A fixed set of ballistic points for each hoof impact.
void main(){
    int i=gl_InstanceID,leg=i/140;
    vec3 r=h3(float(i));
    float n=cycle(),u=fract(n-offset(leg));
    float e=u-.032*r.y;
    float run=advance(n)-advance(n-u);
    vec2 p=vec2(planted(leg)-run,ground);
    float z=e*(.86+.44*r.x);
    float vx=(r.x-.54)*1.32;
    float vy=-.13-.95*r.z*r.z;
    float gravity=1.67;
    p+=vec2(vx*z,z*(vy+gravity*z));
    float age=sat(z*gravity/(-vy));
    vec2 uv=corner(gl_VertexID)*2.-1.;
    float rad=.00083+.0019*r.y*r.y;
    vec2 vel=normalize(vec2(-1.91+vx,vy+2.*gravity*z));
    float w=max(rad,1.03/res.y);
    vec2 pix=toScreen(p)+uv.x*vel*(rad+.011*r.z*r.y)+uv.y*norm(vel)*w;
    float l=(.42+2.82*r.x)*(1.-age)*float(e>0.);
    light=vec3(l*rad/w,uv.x,0.);
    crosssection=uv.y;
    gl_Position=vec4(pix*res.y/res*2.-1.,0.,1.);
}
#elif PASS<=1
in vec3 light;
in float crosssection;
void main(){
    float l=min(5.,max(0.,light.x))*bell(crosssection*1.915)*bell(light.y*1.67);
    frag=vec4(l,0.,0.,1.);
}
#elif defined(VERTEX)
void main(){canvas();}
#elif PASS==2
void main(){
    vec2 uv=UV;
    vec3 c=vec3(texture(buf0,uv).r);
    for(int i=-15;i<=15;i++){
        float j=float(i);
        c.y+=texture(buf0,uv+vec2(j*.00071,0.)).r*bell(j*.15)*.085;
        c.z+=texture(buf0,uv+vec2(j*.0027,0.)).r*bell(j*.113)*.062;
    }
    frag=vec4(c,1.);
}
#elif PASS==3
void main(){
    vec2 uv=UV;
    vec3 c=vec3(texture(buf1,uv).r,0.,0.);
    for(int i=-15;i<=15;i++){
        float j=float(i);
        c.y+=texture(buf1,uv+vec2(0.,j*.00108)).g*bell(j*.15)*.085;
        c.z+=texture(buf1,uv+vec2(0.,j*.0042)).b*bell(j*.113)*.062;
    }
    frag=vec4(c,1.);
}
#else
vec3 copper(vec3 lum){
    float hot=lum.r;
    vec3 c=1.-exp(-vec3(2.29,.88,.245)*hot);
    c+=vec3(.87,.242,.042)*(lum.g*.46+lum.b*.44);
    return c;
}
vec3 hills(vec2 p){
    float x=p.x,y=p.y,d=advance(cycle());
    vec3 sky=mix(vec3(.016,.023,.057),vec3(.174,.295,.428),ramp(.0,.714,y));
    float cloud=fbm(vec2(x*.95+d*.011,y*6.6));
    sky+=vec3(.13,.195,.236)*(cloud-.40);
    sky+=vec3(.095,.092,.119)*bell((y-.501)*7.)*bell((x-1.407)*1.63);
    vec2 star=vec2(x+d*.002,y)*173.;
    vec2 e=fract(star)-.5;
    sky+=vec3(.44,.62,.85)*bell(length(e)*4.7)*ramp(.993,.999,hash(star))*ramp(.44,.23,y);
    for(int j=0;j<4;j++){
        float f=float(j);
        float k=x+d*(.011+.024*f);
        float edge=.638+.035*f-(.242-.029*f)*fbm(vec2(k*(1.81+.31*f),5.93*f+5.13));
        float fog=bell((y-edge)*10.);
        vec3 color=mix(vec3(.073,.138,.215),vec3(.012,.024,.056),f/3.)+.022*fog;
        sky=mix(sky,color,ramp(-.0018,.0055,y-edge));
    }
    float townX=(p.x+d*.128)*181.;
    float starY=.692+.004*h(floor(townX));
    float haze=bell((p.y-starY)*313.)*bell((fract(townX)-.5)*4.6);
    sky+=haze*vec3(.77,.47,.22)*ramp(.72,.995,h(floor(townX)+219.))*(.23+.77*noise(vec2(townX*.062,1.)));
    return sky;
}
float ell(vec2 p,vec2 r,float a){return length((rot(a)*p)/r);}
vec3 maskDetails(vec3 c,vec2 p){
    vec2 eye=p-vec2(1.404,.209);
    eye.y+=.15*abs(eye.x);
    float d=ell(eye,vec2(.015,.0077),.19);
    c=mix(c,vec3(.084,.018,.008),ramp(1.21,.83,d));
    c+=vec3(1.,.48,.16)*(.84*bell((d-1.07)*6.)+1.4*bell(length(eye-vec2(.005,-.001))*301.));
    float nose=ell(p-vec2(1.538,.306),vec2(.012,.007),-.82);
    c*=.22+.78*ramp(.48,1.14,nose);
    c+=vec3(.76,.19,.033)*bell((nose-1.2)*5.);
    c*=.16+.84*ramp(.0009,.003,seg(p,vec2(1.491,.315),vec2(1.551,.34)));
    return c;
}
void main(){
    vec2 p=POS;
    vec2 uv=UV;
    float floorY=.94*ground+.016;
    float d=p.y-floorY,travel=advance(cycle());
    vec3 c=hills(p);
    vec3 lum=texture(buf2,uv).rgb;
    if(d>-.053){
        float rings=0.;
        for(int i=0;i<4;i++){
            float u=fract(cycle()-offset(i));
            float pos=planted(i)-(advance(cycle())-advance(cycle()-u));
            float x=length(vec2(p.x-pos,d*7.4));
            rings+=ramp(.493,.032,u)*(.49*bell((x-.46*u-.025)*132.)+.97*bell(x*14.));
        }
        vec2 q=vec2(p.x+travel*(.74+.28*ramp(-.044,.012,d)),p.y);
        float n=noise(vec2(q.x*39.,q.y*671.));
        float b=fbm(vec2(q.x*6.,q.y*168.));
        float m=fbm(vec2(q.x*23.,q.y*348.));
        float wet=.43*n+.27*b+.30*m;
        vec3 floorCol=vec3(.018,.039,.075)*(.24+1.07*wet);
        floorCol+=vec3(.19,.34,.51)*ramp(.61,.98,wet)*(.4+.87*b);
        floorCol+=vec3(.115,.154,.19)*bell((d+.023)*53.)*wet;
        vec2 rr=vec2(p.x+(n-.5)*.026+(m-.5)*.055,floorY-max(0.,d)*2.11+(b-.5)*(.039+max(0.,d)*.51));
        vec3 mirror=texture(buf2,rr*res.y/res).rgb;
        floorCol+=copper(mirror)*ramp(-.014,.012,d)*(.18+.85*wet)*(.78+.46*bell((n-.64)*13.));
        floorCol+=vec3(1.,.39,.072)*rings*(.19+.85*wet);
        c=mix(c,floorCol,ramp(-.053,-.023,d));
    }
    c*=.064+.936*exp(-2.6*lum.g-.64*lum.b);
    c+=copper(lum);
    vec2 q=rot(-bob())*(unproject(p)-poll())+vec2(1.344,.172);
    c=maskDetails(c,q);
    c*=1.13-.24*dot2(uv-.5)*4.;
    c+=.011*(hash(gl_FragCoord.xy)-.5);
    frag=vec4(c,1.);
}
#endif
