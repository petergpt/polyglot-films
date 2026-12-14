// 08. A distress flare over the last polar listening station.
const vec3 ice=vec3(.203,.433,.709);
const vec3 red=vec3(1.,.037,.016);
const vec3 warm=vec3(1.,.309,.072);
const vec3 cold=vec3(.36,.628,.927);
const vec3 sun=vec3(-.658,.475,.585);
vec3 flare;
float fire,pan;
vec3 trajectory(float t) {
    float s=sat((t-.185)/.47);
    return vec3(2.88+5.83*s-3.98*ramp(.62,1.25,t),5.93+9.73*(1.-sq(1.-s))-4.31*ramp(.54,1.24,t),5.14-.97*s);
}
vec3 dish(vec3 p) {
    vec3 q=p-vec3(-5.39,8.41,5.76);
    q.xz=rot(pan)*q.xz;
    q.yz=rot(.81)*q.yz;
    return q;
}
vec2 installation(vec3 p){
    vec3 q=dish(p);
    float radius=length(q.xz);
    float height=q.y-.132*sq(min(radius,4.51));
    vec2 m=vec2(max(abs(height)*.63-.091,radius-4.67),1.);
    m=nearer(m,vec2(length(vec2(radius-4.56,q.y-2.69))-.133,2.));
    vec3 b=vec3(spokes(q.xz,19.),q.y);
    float strut=max(abs(height+.18)*.63-.124,max(abs(b.y)-.065,radius-4.637));
    m=nearer(m,vec2(strut,2.));
    vec3 s=vec3(spokes(q.xz,4.),q.y);
    m=nearer(m,vec2(rod(s,vec3(4.548,.0,2.592),vec3(.0,.0,4.733),.047),2.));
    m=nearer(m,vec2(cylinder(q-vec3(0.,4.74,0.),.327,.383),3.));
    vec3 a=p-vec3(-5.39,.0,5.76);
    m=nearer(m,vec2(cylinder(a-4.09*Y,1.033,4.21),2.));
    m=nearer(m,vec2(cylinder(a-7.52*Y,1.49,.247),1.));
    m=nearer(m,vec2(cylinder(a-6.93*Y,1.832,.113),4.));
    vec3 w=vec3(abs(a.x),a.y,abs(a.z));
    m=nearer(m,vec2(rod(w,vec3(2.293,0.,2.284),vec3(.991,6.974,.992),.204),1.));
    vec3 u=p-vec3(1.21,1.713,6.34);
    
    float module=bevel(u,vec3(5.815,1.11,1.54),.31);
    m=nearer(m,vec2(module,5.));
    m=nearer(m,vec2(box(u-vec3(0.,1.133,.0),vec3(5.883,.111,1.631)),1.));
    m=nearer(m,vec2(box(u-vec3(0.,.13,-1.56),vec3(5.438,.319,.068)),4.));
    vec3 legs=vec3(repeatN(u.x,2.41,2.),u.y,abs(u.z)-1.21);
    m=nearer(m,vec2(box(legs+1.266*Y,vec3(.186,.981,.194)),2.));
    vec3 mast=p-vec3(2.88,4.4,5.14);
    m=nearer(m,vec2(cylinder(mast,.183,1.44),2.));
    m=nearer(m,vec2(cylinder(mast-1.495*Y,.244,.12),3.));
    vec3 v=p-vec3(-11.7,.0,7.935);
    m=nearer(m,vec2(cylinder(v,.071,11.67),2.));
    m=nearer(m,vec2(cylinder(v-11.777*Y,.137,.177),3.));
    m=nearer(m,vec2(rod(v,vec3(-3.6,0.,0.),vec3(0.,9.71,0.),.024),2.));
    vec3 ladder=vec3(abs(a.x)-.512,a.y,a.z+1.19);
    m=nearer(m,vec2(box(ladder-vec3(.0,3.4,.0),vec3(.054,3.52,.057)),1.));
    m=nearer(m,vec2(box(vec3(a.x,repeatN(a.y-3.6,.406,8.),a.z+1.2),vec3(.51,.038,.04)),1.));
    m=nearer(m,vec2(box(u-vec3(2.84,1.41,-.083),vec3(1.14,.237,.743)),2.));
    m=nearer(m,vec2(box(u-vec3(-1.28,1.526,.13),vec3(.71,.283,.582)),2.));
    m=nearer(m,vec2(box(u-vec3(1.11,-.54,-1.59),vec3(5.99,.098,.24)),2.));
    float r=length((p.xz-vec2(-2.,5.7))*vec2(.81,1.339));
    float bank=(.49+.47*sin(.523*p.x)+.317*f3(p*.88))*ramp(10.8,6.8,r)-.123;
    float drift=max(.734*(p.y-bank),r-11.);
    return nearer(m,vec2(drift,6.));
}
vec2 field(vec3 p){return installation(p);}
vec3 aurora(vec3 d) {
    float h=max(.0,d.y);
    vec3 c=mix(vec3(.063,.131,.197),vec3(.001,.005,.032),ramp(.0,.646,h));
    vec2 uv=d.xy/(.316+max(.0,d.z));
    vec2 cell=uv*156.;
    float star=h2(cell);
    vec2 delta=fract(cell)-.25-.51*vec2(star,h2(cell+279.));
    c+=vec3(.532,.644,.824)*exp(-21.*length(delta))*ramp(.884,.997,star);
    float a=atan(d.x,d.z);
    float flow=.382+.164*sin(2.63*a+T*.781+1.317)+.113*sin(a*5.92-.76*T);
    float rare=.041*sin(a*13.13+T*2.39)+.026*sin(22.7*a+.817*T);
    float ribbon=flow+rare;
    float v=h-ribbon;
    float rip=f3(vec3(a*32.32-T*1.14,v*2.16,T*.146));
    rip+=.18*(f3(vec3(a*136.2,v*2.81,T*.326))-.5);
    float n=pow(.17+1.41*rip,2.);
    float base=ramp(-.066,.012,v)*exp(-max(.0,v)*8.42);
    vec3 shade=mix(vec3(.043,.863,.437),vec3(.286,.057,.631),ramp(.031,.244,v));
    c+=shade*base*n*.917;
    float v2=h-.113-.713*ribbon-.072*sin(13.*a-T*2.32);
    c+=vec3(.096,.462,.379)*ramp(-.044,.039,v2)*exp(-max(.0,v2)*9.)*n*.571;
    return c;
}
float ridged(vec2 v){
    vec3 q=vec3(v*.057,1.718);
    float k=1.-abs(2.*n3(q)-1.);
    float amplitude=k;
    float height=k;
    for(int i=0;i<4;i++){
        q=basis*q*2.12+5.42;
        float newK=1.-abs(2.*n3(q)-1.);
        amplitude*=.48;
        height+=amplitude*newK*newK;
    }
    float l=length(v);
    float envelope=ramp(43.,89.,l)*ramp(164.,101.,l);
    return .79+envelope*(3.+17.3*height*(.32+.931*f3(vec3(v*.029,5.1))));
}
vec3 landscape(vec3 d) {
    vec3 c=aurora(d);
    if(d.y>.439)return c;
    float h=43.;
    float old=43.;
    
    for(int i=0;i<76;i++){
        vec3 p=d*h;
        float gap=p.y-ridged(p.xz);
        if(gap<=0.0){
            for(int j=0;j<4;j++){
                float mid=.5*(h+old);
                if(d.y*mid<ridged(d.xz*mid))h=mid;
                else old=mid;
            }
            p=h*d;
            float y=ridged(p.xz);
            vec2 e=vec2(.067,.0);
            vec3 n=normalize(vec3(y-ridged(p.xz+e),.067,y-ridged(p.xz+e.yx)));
            float rock=f3(p*.89);
            float cap=ramp(.03,.34,n.y+.21*(rock-.5))*ramp(.0,4.31,y);
            float moon=sat(dot(n,sun));
            float q=ramp(.0,.337,d.y);
            vec3 stone=mix(vec3(.008,.024,.052),ice*.69,cap);
            c=stone*(.153+.96*moon)*(.81+.24*rock);
            c=mix(c,vec3(.041,.098,.183),ramp(41.,147.,h)*.67);
            c+=ice*(.018+.08*exp(-14.*max(.0,d.y)));
            return c;
        }
        old=h;
        h+=1.47;
        if(h>149.)break;
    }
    return c;
}
vec3 material(vec3 p,vec3 d,vec3 n,float id,float t){
    vec3 q=dish(p);
    float angle=atan(q.z,q.x),r=length(q.xz);
    float fres=pow(1.-sat(-dot(n,d)),2.16);
    float a=occlusion(p,n,.064);
    vec3 albedo=vec3(.427,.561,.632);
    vec3 c=vec3(0.);
    vec3 plate=cladding(planar(p,n)*1.42,t/res.y);
    if(id==1.&&p.y>7.7&&r<4.71){
        vec2 pattern=vec2(angle*24./TAU,r*1.68);
        float panel=ramp(.057,.008,edge2(pattern));
        albedo*=.73+.24*h2(pattern)-.47*panel;
        albedo+=vec3(.134)*ramp(.3,1.,n.y);
    } else albedo*=plate.x;
    if(id==2.)albedo*=.142;
    if(id==3.)c+=red*(1.71+.65*sin(T*11.));
    if(id==4.){
        float pane=ramp(.064,.139,bar(p.x*1.04))*(.34+.76*h2(p.xz*1.04));
        c+=warm*1.72*pane;
        albedo*=.031;
    }
    if(id==5.)albedo=vec3(.276,.058,.034)*plate.x;
    if(id==6.)albedo=vec3(.482,.656,.738)*(.59+.77*f3(p*.963));
    vec3 L=flare-p;
    float range=length(L);
    float strike=sat(dot(n,L/range));
    c+=albedo*(vec3(.042,.103,.153)+cold*.365*sat(dot(n,sun)))*a;
    c+=albedo*red*fire*(.19+strike)*61./(1.+.14*range*range);
    c+=cold*fres*.121;
    return c;
}
vec3 trail(vec3 o,vec3 d,float end,float jitter) {
    float at=(5.0-o.z)/d.z;
    if(at<.0||at>end)return vec3(0.);
    vec3 p=o+d*at;
    vec3 r=flare-o;
    float h=length(cross(normalize(r),d))*length(r);
    vec3 c=fire*(red*(1.116*exp(-.931*h)+17.11*exp(-6.13*h))+vec3(13.,5.3,.843)*exp(-h*13.71));
    if(p.y<4.6||p.x<-.87||fire<.001)return c;
    float age=min(.482,max(.0,T-.185));
    float tracer=0.;
    float ash=0.;
    for(int i=0;i<32;i++){
        float dt=age*(float(i)+jitter)/32.;
        float time=T-dt;
        if(time<.185)break;
        vec3 a=trajectory(time);
        a.x-=dt*4.1+.34*dt*sin(dt*27.1);
        a.y+=dt*2.81;
        float radius=.183+dt*1.628;
        float delta=length(cross(a-o,d));
        if(delta>3.1*radius)continue;
        float f=f3(vec3(p.xy*1.73+vec2(T*4.,-T*3.61),dt*.711));
        tracer+=exp(-delta/radius)*exp(-dt*13.61)*(.46+.71*f);
        ash+=exp(-sq(delta/radius))*(.16+.91*f)*ramp(.498,.284,dt);
    }
    float smoke=ramp(.179,.326,T);
    c+=smoke*(red*(tracer*.473+ash*.174)+ice*.053*ash);
    vec2 streak=vec2(0.);
    for(int i=0;i<13;++i){
        float idx=float(i);
        float life=fract(T*2.73+hash(idx+71.)*.99);
        float delta=.124*life;
        vec3 a=trajectory(max(.185,T-delta));
        a+=vec3(-.5+.83*sin(idx*14.32),-1.33-1.74*life,.56*cos(idx*2.65))*life;
        float dist=length(cross(a-o,d));
        c+=fire*warm*3.7*(1.-life)*exp(-dist*28.);
    }
    return c;
}
vec3 scene(vec3 o,vec3 d,float end, bool reflected){
    vec2 hit=traceRay(o,d,.027,end,reflected?72:112,.941,reflected?.0011:.00043);
    vec3 c;
    if(hit.y<.0)c=landscape(d);
    else{
        vec3 p=o+hit.x*d;
        vec3 n=normalAt(p,.001+.00037*hit.x);
        c=material(p,d,n,hit.y,hit.x);
        c=mix(c,vec3(.029,.082,.132),1.-exp(-.009*hit.x));
    }
    c+=trail(o,d,hit.x,.344);
    return c;
}
float vein(vec2 v) {
    vec2 id=floor(v);
    vec2 r=fract(v);
    float m=10.,s=10.;
    for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){
        vec2 b=vec2(i,j);
        vec2 c=b+.113+.774*vec2(h2(id+b),h2(id+b+741.));
        float d=length(r-c);
        s=min(s,max(m,d));m=min(m,d);
    }
    return s-m;
}
vec3 lake(vec3 o,vec3 d,float t){
    vec3 p=o+t*d;
    vec3 a=nV(p*4.17),b=nV(p*1.27);
    vec2 v=p.xz*.461+.086*b.xy+.047*a.xy;
    float crack=vein(v);
    float line=exp(-crack*47.);
    float fine=exp(-vein(v*3.14)*77.);
    vec3 n=normalize(Y+.036*(a-.5)+.021*(b-.5)+.094*line*(a-.4));
    vec3 R=reflect(d,n);
    R.y=max(.011,R.y);
    vec3 refl=scene(p+.019*Y,normalize(R),81.,true);
    float frost=f3(p*.432);
    float fres=.172+.622*pow(1.-sat(-dot(n,d)),3.);
    vec3 base=ice*(.064+.143*frost+.158*line+.056*fine);
    base+=red*fire*.107*exp(-.3*abs(p.x-flare.x))*(.39+.31*a.z);
    vec3 c=mix(base,refl,fres*(1.-.62*line-.31*frost));
    c+=ice*.084*ramp(.471,.831,frost);
    return c;
}
void main(){
    fire=pulse(.179,.247,.839,1.084,T);
    pan=.16+1.05*T;
    flare=trajectory(T);
    vec3 o=vec3(-11.63+16.74*T,1.08+1.53*T,-24.81+11.31*T);
    vec3 d=aim(o,vec3(.0,6.13+1.43*T,5.623),.841-.173*T,-.047+.074*T,uv());
    float at=d.y<-.0007?plane(o,d,.0):99.;
    vec3 c;
    if(at<77.){
        vec2 m=traceRay(o,d,.027,at,113,.947,.00043);
        if(m.y>=0.)c=scene(o,d,at,false);
        else c=lake(o,d,at);
    }else c=scene(o,d,91.,false);
    // Loose crystals cross the lens at different depths.
    vec2 v=uv();
    for(int layer=0;layer<3;layer++){
        float k=float(layer)+1.;
        vec2 grid=(v+vec2(T*.183,T*.29)*k)*vec2(41.,44.)/k;
        float r=h2(grid+12.3*k);
        vec2 q=fract(grid)-.31-.38*vec2(r,h2(grid+103.41));
        float dotD=length(vec2(q.x+.33*q.y,q.y*.74));
        c+=ice*.236*exp(-dotD*33.)*ramp(.89,.992,r);
    }
    printLight(c*.879);
}
