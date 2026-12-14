// 04. Hot launch from a transfer station breaking up above a gas giant.
const vec3 cold=vec3(.323,.604,1.);
const vec3 ember=vec3(1.,.098,.037);
const vec3 white=vec3(.974,.891,.739);
vec3 star;
vec3 ship;
float alarm;
float travel;
float ignition;
vec3 wreck(vec3 p) {
    vec3 u=p-ship;
    u.xy=rot(.22+.46*T)*u.xy;
    u.xz=rot(.677-.22*T)*u.xz;
    u.yz=rot(.183+T*.122)*u.yz;
    return u;
}
vec2 trawler(vec3 p) {
    vec3 a=wreck(p);
    float bound=box(a,vec3(15.4,6.8,7.2));
    if(bound>1.)return vec2(bound,5.);
    // A long pressure hull with a pair of off-axis radiator spars.
    vec2 m=vec2(bevel(a,vec3(7.62,1.18,1.62),.47),5.);
    vec3 q=a;
    q.x=repeatN(q.x,1.36,5.);
    m=nearer(m,vec2(bevel(q,vec3(.47,1.32,1.72),.12),5.));
    vec3 truss=vec3(a.x,abs(a.y),a.z);
    float strut=box(truss-vec3(-1.,2.14,-.22),vec3(3.66,.088,.05));
    vec3 tri=vec3(repeatN(a.x+1.,1.72,2.),truss.y-1.78,a.z+.22);
    tri.x=abs(tri.x);
    strut=min(strut,rod(tri,vec3(.0,-.44,0.),vec3(.861,.37,0.),.042));
    m=nearer(m,vec2(strut,8.));
    vec3 hatch=vec3(repeatN(a.x+.59,2.67,2.),a.y,a.z+1.79);
    float latch=box(hatch,vec3(.657,.745,.128));
    latch=min(latch,box(vec3(abs(hatch.x)-.55,hatch.y,hatch.z),vec3(.076,.94,.212)));
    m=nearer(m,vec2(latch,6.));
    m=nearer(m,vec2(box(hatch-vec3(0.,.36,-.14),vec3(.384,.061,.043)),7.));
    m=nearer(m,vec2(bevel(a-vec3(-5.6,1.52,0.),vec3(1.16,.48,.91),.122),6.));
    m=nearer(m,vec2(box(a-vec3(-5.6,1.51,-.91),vec3(1.08,.122,.054)),7.));
    m=nearer(m,vec2(box(a-vec3(1.34,1.81,0.),vec3(.25,2.64,.19)),6.));
    m=nearer(m,vec2(rod(a,vec3(1.34,3.,0.),vec3(3.71,1.31,0.),.086),6.));
    m=nearer(m,vec2(rod(a,vec3(-5.91,1.4,0.),vec3(-6.47,3.91,0.),.051),6.));
    m=nearer(m,vec2(box(a-vec3(-9.,0.,0.),vec3(4.21,.126,.102)),6.));
    m=nearer(m,vec2(box(a-vec3(-11.43,0.,0.),vec3(.29,1.172,.58)),6.));
    vec3 v=vec3(a.x,abs(a.y),a.z);
    m=nearer(m,vec2(box(v-vec3(.46,1.45,-1.25),vec3(5.122,.121,.147)),8.));
    m=nearer(m,vec2(box(v-vec3(.46,1.43,-1.41),vec3(5.078,.052,.034)),7.));
    v=vec3(a.x,abs(a.y)-.75,abs(a.z)-.98);
    vec3 motor=vec3(v.z,v.x-8.17,v.y);
    float pod=min(cylinder(motor,.724,1.14),cylinder(motor,.824,.86));
    m=nearer(m,vec2(pod,8.));
    m=nearer(m,vec2(cylinder(motor-vec3(0.,1.18,0.),.58,.09),9.));
    vec3 g=a-vec3(5.82,0.,0.);
    g.yz=rot(.84)*g.yz;g.y=abs(g.y);
    m=nearer(m,vec2(box(g,vec3(.131,6.13,.123)),8.));
    m=nearer(m,vec2(box(g-vec3(0.,4.52,.0),vec3(2.45,1.51,.063)),10.));
    m=nearer(m,vec2(box(g-vec3(.0,6.13,0.),vec3(2.51,.071,.128)),8.));
    m=nearer(m,vec2(box(g-vec3(.0,2.91,0.),vec3(2.51,.071,.128)),8.));
    return m;
}
vec2 bay(vec3 p) {
    if(p.z>2.4)return vec2(p.z-2.15,1.);
    vec3 a=vec3(abs(p.x),abs(p.y),p.z);
    float nz=clamp(floor(a.z/4.3+.5),-8.,0.);
    vec3 b=vec3(a.xy,a.z-4.3*nz);
    vec2 m=vec2(box(b-vec3(7.2,.0,0.),vec3(.43,4.6,2.15)),1.);
    m=nearer(m,vec2(box(b-vec3(0.,4.62,0.),vec3(7.21,.39,2.15)),2.));
    m=nearer(m,vec2(box(b-vec3(0.,4.22,0.),vec3(6.82,.317,.227)),1.));
    m=nearer(m,vec2(box(b-vec3(6.68,0.,0.),vec3(.41,4.42,.26)),1.));
    vec3 r=b-vec3(5.61,3.33,0.);
    r.xy=rot(.785398)*r.xy;
    m=nearer(m,vec2(box(r,vec3(1.91,.24,.46)),1.));
    m=nearer(m,vec2(box(r-vec3(.0,-.229,.0),vec3(1.24,.052,.147)),3.));
    vec3 panel=b-vec3(6.55,.0,.0);panel.y=repeatN(panel.y,.924,4.);
    m=nearer(m,vec2(bevel(panel,vec3(.361,.381,1.986),.091),2.));
    m=nearer(m,vec2(box(b-vec3(6.101,1.26,0.),vec3(.121,.054,1.63)),4.));
    m=nearer(m,vec2(box(b-vec3(5.95,2.22,.0),vec3(.52,.338,1.56)),1.));
    m=nearer(m,vec2(box(b-vec3(5.457,2.16,.0),vec3(.11,.098,.85)),3.));
    m=nearer(m,vec2(box(b-vec3(2.67,3.94,0.),vec3(.87,.291,1.97)),1.));
    m=nearer(m,vec2(box(b-vec3(2.67,3.59,0.),vec3(.33,.071,1.67)),4.));
    m=nearer(m,vec2(box(b-vec3(.59,4.07,0.),vec3(.16,.202,2.15)),2.));
    return m;
}
vec2 wreckage(vec3 p) {
    vec3 v=p-vec3(.0,.0,26.);
    v.z+=.16*v.x;
    float bound=max(abs(v.z)-16.78,abs(v.y)-12.);
    if(bound>1.)return vec2(bound*.81,5.);
    vec3 idx=floor(v/4.81+.5);
    vec3 q=v-4.81*idx;
    float r=h3(idx+77.);
    float g=h3(idx+133.);
    q-=.55*sin(idx*9.61+vec3(.61,-.45,.22)*T);
    q.xy=rot(r*TAU+(.6+r)*T)*q.xy;
    q.yz=rot(.48*g+1.728*r*T)*q.yz;
    float diameter=.078+.89*pow(g,3.);
    diameter*=ramp(1.2,5.71,length(idx.xy)*4.81);
    if(abs(idx.z)>3.||abs(idx.y)>2.||r<.18)diameter=0.;
    float plate=box(q,vec3(1.28,.48,.092)*diameter);
    if(r<.426)plate=rod(q,vec3(-.71,0.,0.)*diameter,vec3(.71,0.,0.)*diameter,diameter*.45);
    if(r>.83)plate=max(plate,-box(q,vec3(.88,.36,.123)*diameter));
    if(g<.41)plate=length(q)-diameter;
    if(diameter==0.)plate=4.;
    float edge=max3(abs(v-4.81*idx));
    return vec2(min(plate,max(.65,3.51-edge))*.81,r<.62?11.:12.);
}
vec2 field(vec3 p) {
    vec2 m=bay(p);
    m=nearer(m,trawler(p));
    return nearer(m,wreckage(p));
}

vec3 stars(vec3 d) {
    vec2 p=d.xy/max(.05,d.z);
    vec3 v=vec3(.002,.0027,.0064);
    for(int i=1;i<4;i++){
        float k=float(i);
        vec2 a=p*154./k;
        float rnd=h2(a);
        vec2 off=.42*vec2(rnd-.5,h2(a+114.)-.5);
        float r=length(fract(a)-.5+off);
        v+=mix(cold,white,rnd)*exp(-r*(23.+9.*k))*step(.942,rnd)*ramp(.86,1.,rnd)*1.57;
    }
    float f=f5(d*6.+vec3(1.5,.0,7.6));
    v+=mix(vec3(.137,.067,.103),vec3(.028,.045,.078),f)*sq(sat((f-.35)*3.2))*exp(-2.44*abs(d.y-.318*d.x-.41));
    return v;
}
float swirl(vec2 p){
    float f=f5(vec3(p*.76,T*.072));
    float b=f5(vec3(p*1.84+vec2(2.1*f,.86*f),3.22));
    float c=f5(vec3(p*6.5+vec2(2.1*b,2.8*f),7.23));
    return b+.81*(c-.5)+.23*(f3(vec3(p*24.1+7.13*c,6.9))-.5);
}
vec3 giant(vec3 o,vec3 d,vec3 sky) {
    vec3 centre=vec3(42.,-248.,316.);
    vec3 v=centre-o;
    float t=dot(v,d);
    float radius=285.;
    float h=length(cross(d,v))-radius;
    vec3 tint=vec3(.293,.504,.98);
    vec3 c=sky;
    if(h<0.&&t>0.) {
        float dt=sqrt(-h*(2.*radius+h));
        vec3 p=o+d*(t-dt);
        vec3 n=(p-centre)/radius;
        float mu=sat(-dot(n,d));
        vec3 a=n;
        a.xy=rot(-.343)*a.xy;
        vec2 g=vec2(atan(a.x,-a.z)*4.83,a.y*14.72);
        vec2 off=g-vec2(-.52,6.97);
        float l=length(off);
        g=vec2(-.52,6.97)+rot(exp(-l*l*.64)*5.44)*off;
        float f=swirl(g);
        float belt=.52+.26*sin(g.y*6.32+3.13*f)+.121*sin(g.y*19.61+5.32*f)+.33*(f-.48);
        belt+=.066*sin(g.y*64.+6.*f)+.15*(f3(vec3(g*24.,1.))- .5);
        vec3 mat=mix(vec3(.062,.031,.134),vec3(.537,.239,.289),ramp(.21,.73,belt));
        mat=mix(mat,vec3(.922,.711,.67),ramp(.61,.912,belt+.44*(f-.5)));
        float sunlight=ramp(-.35,.52,dot(star,n));
        c=mat*(.125+1.34*sunlight);
        c=mix(c,tint*(.61+sunlight),pow(1.-mu,3.1));
        c+=vec3(.068,.114,.323)*pow(1.-mu,2.36);
    }
    c+=tint*exp(-abs(h)*.29)*(.69+1.25*pow(sat(dot(star,d)),12.));
    c+=vec3(.984,.568,.286)*pow(sat(dot(star,d)),235.)*.92;
    return c;
}
vec3 shell(vec3 p,vec3 d,vec3 n,float t,float id) {
    bool hall=id<4.5;
    vec2 v=hall?planar(p,n):planar(wreck(p),n);
    if(id>10.){
        vec3 u=p-vec3(.0,.0,26.);
        u.z+=.16*u.x;
        vec3 idx=floor(u/4.81+.5);
        u-=4.81*idx+.55*sin(idx*9.61+vec3(.61,-.45,.22)*T);
        float rr=h3(idx+77.);
        u.xy=rot(rr*TAU+(.6+rr)*T)*u.xy;
        u.yz=rot(.48*h3(idx+133.)+1.728*rr*T)*u.yz;
        v=u.xy;
    }
    vec3 j=cladding(v*(hall?.93:1.72),t/res.y);
    float f=f3(p*2.);
    vec3 paint=vec3(.31,.328,.361);
    if(id==1.||id==6.)paint*=.35;
    if(id==8.)paint=vec3(.525,.169,.041);
    if(id==10.||id==12.)paint=vec3(.031,.059,.119)+vec3(.14,.161,.194)*ramp(.094,.027,edge2(v*vec2(6.,2.)));
    if(hall&&abs(n.x)>.79&&abs(abs(p.y)-1.72)<.146)paint=mix(vec3(.029),vec3(1.,.595,.122),step(.5,fract((p.z+p.y)*2.569)));
    paint*=j.x*(.46+.89*f);
    if(hall)paint*=.61;
    float ao=occlusion(p,n,.078);
    vec3 R=reflect(d,n);
    vec3 halfvec=normalize(star-d);
    float softr=ramp(-.467,.787,-R.y);
    vec3 up=mix(cold,vec3(.633,.226,.389),softr);
    float sunLine=visibility(p+.031*n,star,.028,15.,12,8.);
    vec3 c=paint*(.044*ao+.25*up*sat(.48-.52*n.y)*ao+white*sat(dot(n,star))*sunLine*1.94);
    c+=up*pow(1.-sat(-dot(n,d)),3.14)*ao*.134;
    c+=white*sunLine*pow(sat(dot(n,halfvec)),46.)*1.23;
    if(hall){
        float stripe=exp(-1.52*abs(abs(p.y)-1.26))+exp(-1.15*abs(abs(p.x)-2.67));
        float red=exp(-1.87*abs(abs(p.y)-2.21))+.53*ramp(3.13,6.5,abs(p.x));
        c+=paint*(cold*stripe*1.68+ember*red*(1.4+1.82*alarm))*(.5+.5*ao);
        c+=j.y*vec3(1.,.182,.045)*alarm;
    }else c+=j.y*vec3(1.,.58,.14)*2.;
    if(id==3.)c+=ember*(2.74+3.9*alarm);
    if(id==4.)c+=cold*2.48;
    if(id==7.)c+=vec3(1.,.46,.094)*3.11;
    if(id==9.)c+=vec3(.22,.56,1.)*(.46+7.4*ignition);
    return c;
}
vec3 exhaust(vec3 o,vec3 d,float t){
    vec3 a=wreck(o),b=wreck(o+d)-a;
    vec3 c=vec3(0.);
    for(int j=0;j<4;j++){
        vec3 e=vec3(9.27,j<2?.75:-.75,(j%2)==0?.98:-.98);
        vec3 p=a-e;
        float s=clamp(-dot(p.yz,b.yz)/max(dot(b.yz,b.yz),.001),.0,t);
        vec3 v=p+b*s;
        float hot=ramp(-.2,.28,v.x)*ramp(12.*ignition,0.,v.x);
        float r=length(v.yz);
        float core=exp(-sq(r)*8.2);
        float glow=exp(-r*1.94);
        float shock=sq(.72+.14*sin(4.62*v.x-T*64.+float(j)*2.1)+.14*(f3(v*2.1-T*12.)-.5));
        c+=(vec3(.13,.32,1.27)*glow*1.39+vec3(.09,.17,.77)*glow*shock+vec3(.85,2.1,4.63)*core*shock)*hot;
    }
    return c*ignition;
}
void main(){
    ignition=ramp(.502,.662,T);
    star=normalize(vec3(-.532,.374,1.));
    alarm=.26+.72*pow(.5+.5*cos(T*TAU*4.),4.);
    travel=-22.65+46.7*T+1.7*T*T;
    ship=vec3(3.1-5.7*T-1.77*sq(ignition),2.1+1.28*T+.48*ignition,41.65+1.1*ignition);
    vec3 o=vec3(.6*sin(5.12*T),.65*cos(6.91*T)+2.4*ramp(.48,1.09,T),travel);
    vec3 d=aim(o,o+vec3(.165*sin(T*6.4),.058+.063*sin(6.*T),1.),.67+.128*T,.14-.49*ramp(.16,.76,T)+.58*ramp(.69,1.23,T),uv());
    vec2 hit=traceRay(o,d,.037,78.,148,.977,.00036);
    vec3 c;
    if(hit.y<0.){
        c=giant(o,d,stars(d));
        float a=length(d-star);
        c+=white*(.006/(a*a+.0017)+20.*ramp(.028,.019,a));
        vec2 spike=spokes(d.xy-star.xy,6.);
        c+=vec3(.325,.261,.231)*exp(-189.*abs(spike.y)-6.2*abs(spike.x));
        c+=vec3(.091,.126,.224)*exp(-57.*abs(d.y-star.y))*ramp(.28,.06,a);
    }else{
        vec3 p=o+d*hit.x;
        vec3 n=normalAt(p,max(.001,hit.x*.00028));
        c=shell(p,d,n,hit.x,hit.y);
        if(hit.y<4.5)c+=vec3(.011,.013,.019)*min(1.,hit.x*.124);
    }
    if(ignition>.0)c+=exhaust(o,d,hit.x);
    printLight(c*.84);
}
