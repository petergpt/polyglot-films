// 01. A dormant tidal portal breaks the surface above an island chain.
float lift;
float arc;
float key;
float surge;
const vec3 amber=vec3(1.00,.29,.048);
const vec3 blue=vec3(.23,.70,.87);
const vec3 sun=vec3(-.509,.296,.807);
const vec3 haze=vec3(.19,.349,.392);
vec3 local(vec3 p){return p-vec3(0.,lift,0.);}
vec2 field(vec3 p) {
    vec3 a=local(p);
    float r=length(a.xy);
    // Continuous annuli, alternating radial ribs and thin guide rails.
    vec2 m=vec2(ring(a,7.35,.96,1.32),1.);
    if(abs(a.z)<3.2 && abs(r-7.3)<3.5){
        vec3 q=vec3(spokes(rot(arc)*a.xy,24.),a.z);
        float rib=bevel(q-vec3(7.6,0.,0.),vec3(1.14,.84,1.61),.105);
        m=nearer(m,vec2(rib,2.));
        vec3 groove=vec3(spokes(rot(arc+.1)*a.xy,96.),a.z);
        m=nearer(m,vec2(box(groove-vec3(8.67,0,0),vec3(.206,.132,1.08)),3.));
        m=nearer(m,vec2(ring(a,6.54,.18,1.73),3.));
        m=nearer(m,vec2(ring(a,7.15,.046,1.65),4.));
        m=nearer(m,vec2(ring(a,8.20,.055,1.64),5.));
        m=nearer(m,vec2(ring(a,6.31,.065,1.35),6.));
        m=nearer(m,vec2(box(q-vec3(7.62,0.,0.),vec3(.18,.37,1.69)),3.));
        m=nearer(m,vec2(box(q-vec3(7.62,-.48,0.),vec3(.205,.034,1.73)),5.));
    } else m.x=min(m.x,max(.015,length(max(vec2(abs(r-7.3)-1.67,abs(a.z)-1.75),0.))));
    vec3 b=vec3(abs(p.x)-10.6,p.y,p.z);
    float body=bevel(b-vec3(0.,5.,.2),vec3(1.6,9.36,2.1),.28);
    body=min(body,bevel(b-vec3(.35,3.3,-1.4),vec3(1.64,8.34,1.55),.23));
    body=min(body,box(b-vec3(.32,15.,.62),vec3(.55,2.48,.94)));
    body=min(body,box(b-vec3(-.9,15.,-.98),vec3(.23,1.29,.32)));
    body=min(body,cylinder(b-vec3(.48,17.36,.26),.088,2.19));
    m=nearer(m,vec2(body,7.));
    vec3 f=b-vec3(.46,4.,-2.9);
    float rail=box(vec3(repeatN(f.x,.38,3.),f.y,f.z),vec3(.076,6.51,.173));
    rail=min(rail,box(vec3(f.x,repeatN(f.y,1.98,3.),f.z),vec3(1.33,.071,.266)));
    rail=min(rail,box(b-vec3(.54,11.59,-1.61),vec3(2.18,.143,2.24)));
    rail=min(rail,box(b-vec3(.59,11.97,-1.58),vec3(2.06,.062,2.18)));
    rail=min(rail,box(vec3(repeatN(b.x-.53,.41,4.),b.y-11.52,b.z+3.38),vec3(.047,.37,.215)));
    m=nearer(m,vec2(rail,8.));
    m=nearer(m,vec2(box(b-vec3(.53,11.78,-3.36),vec3(1.80,.105,.10)),5.));
    // Buttresses anchored in the sea. Two near caissons frame the shot.
    b.y+=1.;b.xy=rot(-.375)*b.xy;
    m=nearer(m,vec2(bevel(b-vec3(5.73,3.,.5),vec3(1.15,6.9,2.45),.11),7.));
    vec3 u=vec3(abs(p.x)-10.6,p.y,p.z+1.82);
    m=nearer(m,vec2(box(u-vec3(1.45,8.,-.93),vec3(.32,4.6,.27)),3.));
    m=nearer(m,vec2(box(u-vec3(1.45,8.,-1.27),vec3(.09,4.43,.05)),5.));
    m=nearer(m,vec2(box(u-vec3(-.94,8.,-.13),vec3(.14,6.05,.14)),3.));
    m=nearer(m,vec2(box(u-vec3(-.94,11.24,-.313),vec3(.039,1.5,.061)),4.));
    m=nearer(m,vec2(box(u-vec3(.32,16.9,1.45),vec3(.346,.08,.075)),5.));
    vec3 c=vec3(abs(p.x)-11.6,p.y,p.z+14.);
    m=nearer(m,vec2(bevel(c,vec3(1.58,4.34,1.73),.11),7.));
    m=nearer(m,vec2(box(c-4.25*Y,vec3(1.74,.135,1.83)),3.));
    m=nearer(m,vec2(box(c-4.46*Y,vec3(.86,.185,1.1)),5.));
    vec3 cap=c-vec3(0.,4.67,.0);
    float winch=box(cap,vec3(1.01,.15,1.17));
    winch=min(winch,box(cap-vec3(.4,.26,-.42),vec3(.58,.23,.42)));
    winch=min(winch,box(cap-vec3(.78,1.52,-.34),vec3(.08,1.46,.08)));
    winch=min(winch,box(vec3(c.x,repeatN(c.y-1.79,1.27,1.),c.z),vec3(1.64,.08,1.81)));
    winch=min(winch,box(vec3(c.x+1.56,c.y,repeatN(c.z,.46,3.)),vec3(.14,3.6,.046)));
    m=nearer(m,vec2(winch,8.));
    return m;
}
float coast(vec3 rd,float offset){
    vec3 q=vec3(9.*rd.x+offset,1.5*rd.y,rd.z*9.);
    return max(0.,f5(q)-.29)*(.92-.43*rd.z);
}
vec3 sky(vec3 rd,bool fast) {
    float h=max(0.,rd.y);
    vec2 p=rd.xz/(h+.10);
    vec3 a=vec3(p.x*.69+2.-T*.53,h,p.y*.73);
    float f=fast?f3(a):f5(a+f3(a*1.8)*.36);
    float angle=sat(dot(rd,sun));
    float eye=pow(angle,7.);
    float storm=ramp(.28,.72,f);
    vec3 top=mix(vec3(.133,.265,.32),vec3(.019,.048,.061),storm);
    vec3 c=mix(haze*1.35,top,ramp(0.,.46,h+.36*(f-.5)));
    c+=vec3(1.,.91,.74)*eye*(.074+1.75*ramp(.59,.36,f));
    c+=vec3(1.18,1.06,.83)*pow(angle,145.);
    if(!fast&&h<.49){
        float hi=coast(rd,37.);
        if(rd.y<hi)c=mix(c,.81*haze,ramp(-.002,.002,hi-rd.y)*.86);
        float lo=.58*coast(rd,2.);
        if(rd.y<lo)c=mix(c,.54*haze,ramp(-.002,.002,lo-rd.y)*.94);
    }
    return c;
}
vec3 gate(vec3 rd,vec3 a){
    float r=length(a.xy);
    vec2 q=a.xy+rd.xy*2.8;
    vec3 wind=vec3(q*.43+vec2(T*.85,0.),T*.47);
    float f=f5(wind+.91*nV(wind*1.17));
    float rad=abs(6.28-r);
    vec3 fire=vec3(1.,.28,.039);
    vec3 c=mix(vec3(.283,.041,.016),vec3(1.39,.532,.112),sat(2.28*(f-.22)+.08*(2.-q.y)));
    // Two light sources appear to coincide over a dune field.
    vec2 v=q-vec2(1.5-1.5*T,1.07);
    float disc=length(v);
    c+=fire*(.38+1.7*f)*exp(-.49*disc);
    c+=vec3(10.,6.36,1.65)*(1.-ramp(1.42,1.475,disc));
    vec2 occult=v-vec2(1.23-.96*T,.196-.24*T);
    float s=length(occult);
    c=mix(c,vec3(.063,.009,.008)+fire*(.082*f+.28*pow(sat(s/1.33),6.)),ramp(1.39,1.331,s));
    c+=fire*(.13+1.37*pow(f,2.))*exp(-abs(s-1.35)*1.69);
    for(int j=0;j<4;j++){
        float k=float(j);
        vec2 w=a.xy+rd.xy*(3.-k*.84);
        float height=-.84-k*.79+(.83+.28*k)*sin(1.+w.x*.47+k*2.4)+.9*f3(vec3(w.x*.89,k+1.24,3.1));
        float x=abs(w.x-(j==1?-3.46:3.62)-.51*k);
        float shard=(j==1?3.76:2.5)-x*(j==1?14.6:6.43)-.81*k;
        float slope=max(shard,height);
        vec3 sand=vec3(.42,.079,.014)*exp(-.72*k)*(.62+.47*f);
        c=mix(c,sand+fire*.08*(.35+.65*f),ramp(.026,-.018,w.y-slope));
    }
    c+=amber*(.21*exp(-1.7*rad)+2.*exp(-6.*rad));
    float wave=abs(r-6.3+8.5*ramp(.33,.73,T)+1.1*(f-.5));
    c+=vec3(4.8,1.7,.32)*exp(-3.*wave);
    return c;
}
vec3 surface(vec3 p,vec3 rd,float id,float at,bool fast) {
    vec3 q=local(p);float r=length(q.xy);
    vec3 n=normalAt(p,min(.026,.0014+.00038*at));
    vec2 v=planar(p,n);
    if(id<6.9)v=vec2(7.4*(atan(q.y,q.x)+arc),r+q.z);
    vec3 plate=cladding(v*1.2,at/res.y);
    vec3 albedo=vec3(.106,.147,.159)*plate.x;
    if(id==2.||id==7.)albedo=mix(albedo,vec3(.31,.182,.106),.48*ramp(.54,.81,f3(vec3(v*1.1,.47))));
    if(id==3.)albedo*=.65;
    if(id==8.)albedo*=.29;
    float streak=f3(vec3(v.x*28.,v.y*1.17,.72));
    albedo*=.58+.54*streak-.2*plate.z;
    float wet=n3(vec3(v.x*7.,v.y*2.,.118));
    n=normalize(n+.058*(nV(vec3(v*4.,2.1))-.5)*ramp(50.,5.,at));
    float nv=sat(-dot(n,rd));
    vec3 R=reflect(rd,n);
    float ao=fast?.7:occlusion(p,n,.093);
    float vis=fast?.48:visibility(p+n*.032,sun,.035,13.,16,9.);
    float sheen=sat(pow(1.-nv,4.)+.075+.12*wet);
    vec3 c=albedo*mix(vec3(.079,.138,.159),vec3(.34,.44,.49),.5+.5*n.y)*ao;
    c+=albedo*vec3(1.6,1.42,1.13)*sat(dot(n,sun))*vis;
    c+=sheen*mix(vec3(.015,.049,.068),haze,ramp(-.3,.6,R.y))*ao;
    c+=sheen*vec3(4.,3.7,3.25)*pow(sat(dot(R,sun)),76.)*vis;
    c+=plate.y*amber*1.18;
    c+=plate.z*vec3(.034,.03,.028)*wet;
    if(id==7.&&n.z<-.75){
        vec2 grid=v*vec2(8.,5.)*(p.z<-10.?1.43:1.);
        float stripe=ramp(.24,.42,fract(grid.y))*ramp(.83,.62,fract(grid.y))*step(.27,fract(grid.x));
        c+=amber*stripe*step(.77,h2(grid))*step(.56,h2(grid*vec2(.23,.38)))*.57;
    }
    if(id==5.)c+=amber*(2.2+1.8*key);
    if(id==4.)c+=blue*5.8;
    if(id==6.)c+=amber*(2.+key*17.);
    c+=amber*exp(-.96*abs(r-6.3))*key*sat(1.-abs(p.z)*.32)*(.34+.12*wet);
    c*=mix(.55,1.,ramp(.0,.5,p.y));
    return c;
}
float iris(vec3 a){
    float r=length(a.xy);
    float f=f3(vec3(a.xy*.67,T*2.));
    return ramp(-.42,.34,r-6.3+8.5*ramp(.33,.73,T)+1.1*(f-.5))*ramp(.30,.44,T);
}
vec3 world(vec3 o,vec3 d,float far,bool fast) {
    float gateT= -o.z/d.z;
    vec3 a=local(o+d*gateT);
    bool aperture=gateT>0.&&gateT<far&&length(a.xy)<6.36;
    float stop=aperture?gateT:far;
    vec2 m=traceRay(o,d,.02,stop,fast?54:94,.97,fast?.0011:.00042);
    vec3 c=haze;
    float at=m.x;
    if(m.y>=0.) c=surface(o+d*at,d,m.y,at,fast);
    else {
        c=sky(d,fast);
        if(aperture)c=mix(c,gate(d,a),iris(a));
    }
    float fog=1.-exp(-.009*(m.y>=0.||aperture?at:13.));
    c=mix(c,haze*.32,fog);
    if(gateT>0.){
        float b=min(gateT,at);
        float dist=length(local(o+d*b));
        c+=amber*(.035+key*.088)*exp(-.28*max(dist-5.8,0.))*ramp(-7.,1.,o.z+d.z*b);
    }
    return c;
}
float waves(vec2 q){
    q+=vec2(T*.62,T*2.7);
    float a=sin(1.13*q.x+.7*q.y)*.07+sin(2.27*q.y-.4*q.x)*.066;
    a+=.19*(n2(q*vec2(.95,2.3))-.5);
    q=rot(.38)*q*2.7;
    a+=.076*(n2(q*vec2(1.3,1.95)-T*2.3)-.5);
    a+=.026*(n2(q*vec2(3.1,6.4)+T*2.)-.5);
    return a;
}
float crest(vec2 q){
    float x=abs(length(q*vec2(.68,1.))+1.8-T*15.);
    return .62*exp(-1.03*x*x)*(1.-ramp(.75,1.11,T));
}
vec3 sea(vec3 o,vec3 d,float far){
    float t=far;
    vec2 p=o.xz+d.xz*t;
    float w=waves(p)+crest(p);
    t-=clamp(w/min(d.y,-.07),-1.,1.);
    p=o.xz+d.xz*t;
    float e=.021+.0028*t;
    vec2 u=vec2(e,0.);
    float h=waves(p)+crest(p);
    vec2 grad=(vec2(waves(p+u)+crest(p+u),waves(p+u.yx)+crest(p+u.yx))-h)/e;
    vec3 n=normalize(vec3(-grad.x*.47,1.,-grad.y*.47));
    vec3 reflectD=reflect(d,n); reflectD.y=max(.009,reflectD.y); 
    vec3 loc=o+d*t; loc.y=h; 
    vec3 refl=world(loc,normalize(reflectD),65.,true);
    float f=.052+.86*pow(1.-sat(-dot(n,d)),4.6);
    vec3 body=vec3(.009,.046,.052)*(1.+.8*h+.3*n.y);
    vec3 c=mix(body,refl,f);
    float foam=ramp(.16,.39,h+.23*quick(vec3(p*4.,T*3.))-.11);
    vec2 b=vec2(abs(p.x),p.y);
    float wharf=min(box2(b-vec2(10.6,-.52),vec2(1.52,2.42)),box2(b-vec2(11.6,-14.),vec2(1.56,1.73)));
    float froth=f3(vec3(p*3.2,T*5.23));
    foam+=pow(froth,3.)*exp(-.77*max(0.,wharf))*2.2;
    c+=foam*mix(haze,amber*.9,key*exp(-.19*abs(p.x)))*(.16+.39*f3(vec3(p*7.,T*2.8)));
    c+=amber*(.06+key*.27)*exp(-.34*abs(p.x)-.09*abs(p.y))*(.4+sat(grad.x+.44));
    return mix(c,haze*.7,1.-exp(-.015*t));
}
float showers(vec2 z,float k){
    z.x+=z.y*.37;z*=vec2(227.,9.4)*k;
    z+=vec2(0.,86.)*T*k;
    z.y+=hash(floor(z.x))*3.;
    float a=h2(z);
    float u=fract(z.y);
    float v=abs(fract(z.x)-.1-.8*hash(a*43639.));
    return ramp(.55,1.,a)*ramp(.21,.01,v)*pulse(.01,.43,.44,.99,u);
}
void main(){
    lift=-.17+6.1*ramp(.025,.87,T);
    arc=.68*ramp(.10,.84,T);key=ramp(.38,.71,T);
    surge=pulse(.17,.51,.65,.99,T);
    vec3 o=vec3(-8.4+12.2*T,1.62+2.37*T+sin(6.4*T)*.36,-26.4+8.2*T);
    vec2 s=uv();
    vec3 d=aim(o,vec3(.51,5.10+T*1.99,0.),.778,.019-.039*T,s);
    float t=d.y<-.005?plane(o,d,0.):1000.;
    vec3 c;
    if(t<64.){
        vec2 testHit=traceRay(o,d,.02,t,94,.97,.00042);
        float gateT=-o.z/d.z;
        vec3 gateA=local(o+d*gateT);
        bool throughGate=gateT>0.&&gateT<t&&length(gateA.xy)<6.36;
        if(testHit.y>=0.||(throughGate&&iris(gateA)>.0001))c=world(o,d,t,false);
        else c=sea(o,d,t);
        if(testHit.y<0.&&throughGate){
            float amount=iris(gateA);
            if(amount>.0001&&amount<1.)c=mix(sea(o,d,t),c,ramp(0.,.18,amount));
        }
    }else c=world(o,d,65.,false);
    // White water falls from the emerging rim.
    float ta=(-1.9-o.z)/d.z;
    vec3 p=o+ta*d;
    vec3 a=local(p);
    if(abs(a.x)<8.8&&ta<t&&p.y>0.){
        float u=abs(a.x);
        float height=lift+sqrt(max(0.,sq(8.62)-u*u));
        float fall=height-p.y;
        float smear=n3(vec3(p.x*10.3+.05*p.y,fall*.45-13.*T,3.1));
        float mist=f3(vec3(p.x*.4,.61*p.y+4.*T,1.38*T));
        float foam=(.78*pow(smear,4.)+.49*mist*mist)*pulse(0.,.24,4.,12.,fall)*ramp(3.4,7.6,u);
        float spray=pow(mist,2.)*exp(-p.y*.45)*ramp(3.,6.,u);
        c=mix(c,haze*1.7,sat((foam+spray)*surge));
    }
    c+=vec3(.043,.071,.083)*(showers(s,1.)+showers(s+11.,1.72)*.48);
    printLight(c*.77);
}
