//! 0 3 1 paint
//! 0 4800 296 depth
//! 1 3 1 paint
//! 1 6 38000 alpha
//! 1 6 20000 alpha
//! 6 3 1 paint
// Offshore Wind. A low observer, a lifting wall, a released sheet of water.
const float focal=1.11;
const float horizon=.559;
const vec2 sun=vec2(1.506,.307);
vec2 cam(){return vec2(.003*sin(time*1.42),.010*cos(time*1.09)+.009*sin(time*2.86));}
vec2 level(vec2 p){return p-vec2(.889,horizon);}
vec2 view(vec2 p){return p+cam()+vec2(0.,(p.x-.89)*.01*sin(.92*time));}
vec2 imagePt(vec2 p){return p-cam()-vec2(.0,(p.x-.89)*.01*sin(.92*time));}
float gust(vec2 p){
    float n=.53*noise(p);
    p=rot(.95)*p*2.24+17.;
    n+=.27*noise(p);
    p=rot(-.53)*p*2.09+31.;
    n+=.14*noise(p)+.065*noise(p*2.37);
    return n;
}
float chisel(vec2 p){
    float a=.514,sum=0.;
    for(int i=0;i<5;i++){
        sum+=a*(1.-abs(noise(p)*2.-1.));
        p=rot(.36)*p*2.12+19.;
        a*=.51;
    }
    return sum;
}
float strength(float x,float t){
    float built=ramp(-.31,2.04,t-.32*x);
    float face=.265+.274*built-.023*ramp(3.,6.,t);
    float center=.028+.139*t;
    float taper=ramp(1.447+.172*t,.46+.077*t,x);
    return face*mix(.063,1.,taper)*(.915+.1*bell((x-center)*2.42));
}
float hit(float x){
    return 3.705+.15*x+1.69*max(0.,x-.369)+1.14*sq(max(0.,x-.99));
}
float ridge(float x,float t){
    float a=strength(x,t);
    float swell=sin(6.22*x-1.64*t)+.46*cos(8.*x+2.7*t);
    float damp=ramp(.012,.34,a);
    return .599-a+.012*damp*swell+.016*damp*(noise(vec2(x*11.6-.89*t,t*.69))-.5);
}
float crest(float x,float t){
    float slide=x-.128*t;
    return ridge(x,t)+.037*(gust(vec2(slide*37.,t*1.81))-.5)+.007*(noise(vec2(slide*207.,t*4.1))-.5);
}
// Release line runs obliquely down the wave. After curling over the top,
// each section of the sheet accelerates into the trough independently.
float arc(float x,float t){
    float start=hit(x)-3.08;
    float hook=ramp(start,start+1.59,t);
    float descent=sat((t-hit(x)+1.96)/1.96);
    return .183*hook+.817*descent*descent;
}
float base(float x,float t){
    float a=strength(x,t);
    return .588+.152*ramp(.018,.44,a)+.024*sin(7.2*x+t*1.87)+.016*cos(13.5*x-2.28*t);
}
float curtain(float x,float t){
    float top=ridge(x,t),bot=base(x,t);
    return mix(top+.019,bot,arc(x,t));
}
vec3 sunbeam(vec2 p){
    vec2 v=p-sun;
    float d=length(v);
    vec3 beam=vec3(.92,.54,.17)*(.61*bell(d*4.3)+.57*bell(d*10.1));
    beam+=vec3(1.9,1.55,1.03)*ramp(.057,.050,d);
    beam+=vec3(.40,.26,.101)*bell(d*16.);
    return beam;
}
vec3 sky(vec2 p){
    vec2 v=p-sun;
    float d=length(v);
    vec2 x=p+vec2(time*.028,0.);
    x.x+=.28*p.y;
    float haze=gust(x*vec2(2.4,12.2)+vec2(0.,1.2));
    float cirrus=gust(x*vec2(9.,72.));
    vec3 s=mix(vec3(.112,.257,.39),vec3(.82,.784,.671),ramp(-.18,.51,p.y));
    s+=vec3(.24,.092,.012)*bell(d*1.47);
    float shade=ramp(.473,.84,haze*.86+.14*cirrus);
    vec3 cloud=mix(vec3(.26,.318,.421),vec3(.94,.674,.415),ramp(.89,.05,d)*.7+.36*p.y);
    s=mix(s,cloud,.76*shade);
    s+=vec3(.58,.363,.211)*ramp(.62,.89,cirrus)*bell((p.y-.37)*9.)*ramp(.82,.1,d);
    s+=vec3(.31,.248,.18)*bell((p.y-horizon)*18.);
    return s+sunbeam(p)*(1.-.35*shade);
}
#if PASS==1
#ifdef VERTEX
out vec3 wp;
out vec2 slope;
out float pinch;
void main(){
    vec2 ix=corner(gl_VertexID)+vec2(float(gl_VertexID/6),float(gl_InstanceID));
    vec2 uv=ix/vec2(800,296.);
    float z=.105*exp(5.68*uv.y);
    float x=mix(-1.206,1.206,uv.x)*z/focal;
    vec2 p=vec2(x,z);
    vec2 grad=vec2(0.),dist=vec2(0.);
    float height=.0,fold=.0;
    for(int i=0;i<13;i++){
        float k=float(i);
        vec2 dir=unit(1.14+2.34*sin(48.74*k));
        float fr=4.95*exp(.289*k);
        float w=sqrt(3.09*fr);
        float a=.0143*pow(.764,k)*ramp(4.,.63,fr*z*.006);
        float phase=fr*dot(dir,p)+time*w+12.45*k;
        float u=sin(phase),v=cos(phase);
        height+=a*u;
        grad+=dir*(fr*a*v);
        dist+=dir*(a*v*.81);
        fold+=u*fr*a;
    }
    p+=dist;
    vec3 world=vec3(p.x,height-.112,p.y);
    vec2 pix=imagePt(vec2(.889,horizon)+vec2(world.x,-world.y)*focal/world.z);
    gl_Position=vec4((pix*res.y/res*2.-1.)*world.z,world.z-.125,world.z);
    wp=world;slope=grad;pinch=fold;
}
#else
in vec3 wp;
in vec2 slope;
in float pinch;
void main(){
    vec2 px=view(POS);
    vec2 p=wp.xz;
    vec2 d=slope;
    float activeWaves=ramp(5.,.5,p.y);
    vec2 ripples=p*404.+vec2(-5.,7.)*time;
    d+=.125*(vec2(noise(ripples),noise(ripples+123.))-.5)*ramp(1.7,.24,p.y);
    d+=.137*(vec2(noise(p*92.+time*3.),noise(p*136.-vec2(time*1.74,0.)))-.5)*activeWaves;
    vec3 n=normalize(vec3(-d.x,1.-.62*pinch,-d.y));
    vec3 rd=normalize(wp);
    vec3 rr=reflect(rd,n);
    vec3 sunDir=normalize(vec3(sun.x-.889,horizon-sun.y,focal));
    float f=pow(sat(1.+dot(rd,n)),3.8);
    float glint=sat(dot(rr,sunDir));
    float glow=ramp(.33,1.55,px.x+.35*rr.x);
    vec3 deep=mix(vec3(.006,.047,.082),vec3(.014,.165,.18),glow);
    deep+=vec3(.01,.092,.098)*ramp(.04,.36,pinch);
    vec3 shine=mix(vec3(.098,.301,.342),vec3(1.08,.71,.36),glow*ramp(.73,1.,glint));
    shine=mix(shine,vec3(.195,.346,.418),ramp(.33,.84,rr.y));
    shine*=.62+.38*ramp(-.21,.27,rr.y);
    vec3 c=mix(deep,shine,.19+.79*f);
    c+=vec3(1.48,.98,.39)*(1.83*pow(glint,470.)+.46*pow(glint,71.)+.11*pow(glint,14.))*glow;
    c+=vec3(.68,.87,.83)*ramp(.14,.54,pinch)*ramp(.42,.78,noise(p*85.-time));
    float haze=ramp(2.6,25.,p.y);
    c=mix(c,vec3(.63,.61,.521),.63*haze);
    frag=vec4(c,wp.z);
}
#endif
#elif PASS==3 || PASS==4
#ifdef VERTEX
out vec2 coord;
out float alpha;
out vec3 color;
out float grain;
void main(){
    float id=float(gl_InstanceID);
    vec3 r=h3(id+900.);
    vec3 s=h3(id+63500.);
    vec2 uv=corner(gl_VertexID)*2.-1.;
    vec2 pt,sz;
    float angle;
    float a;
    #if PASS==3
        float life=.37+.84*r.y;
        float age=fract(s.x+time/life);
        float dt=age*life;
        float x=-.13+2.10*r.x;
        vec2 emitter=vec2(x,crest(x,time-dt));
        float rise=ramp(.04,.31,strength(x,time-dt));
        float burst=ramp(1.18,2.68,time);
        vec2 vel=vec2(-.125-.27*r.z,-.038-.209*s.y-.067*burst);
        pt=emitter+dt*(vel+vec2(-.27*dt,.245*dt));
        pt+=.009*age*vec2(sin(12.*dt+id),cos(dt*10.+id));
        float radius=mix(.00065,.00299,s.z*s.z);
        bool haze=mod(id,8.)<2.;
        if(haze)radius=.009+.024*r.z;
        sz=vec2(radius*(1.18+1.22*age),radius);
        angle=atan(vel.y+.46*dt,vel.x);
        float back=ramp(.017,-.002,pt.y-ridge(pt.x,time));
        a=.82*rise*back*ramp(.0,.107,age)*ramp(1.,.107,age)*ramp(hit(x)+.5,hit(x)-.1,time);
        a*=haze?.071:1.14;
        color=mix(vec3(.74,.902,.954),vec3(1.49,1.28,.87),ramp(.0,1.3,pt.x));
        a*=.34+.76*burst;
        if(id>=25000.){
            // Threads detach from the breaking edge and are overtaken by it.
            float l=.11+.29*s.z;
            float f=fract(time/l+r.x);
            float d=f*l;
            float src=-.15+s.y*2.18;
            float when=time-d;
            float drop=curtain(src,when);
            float dy=(curtain(src,when+.012)-drop)/.012;
            float h=arc(src,when);
            pt=vec2(src+.056*d+.089*r.z*d,drop+d*(.85*dy+.12*r.y+d*.68));
            pt.y+=(r.y-.54)*.059;
            float mist=.00083+.00266*s.x;
            bool cluster=mod(id,12.)<2.;
            if(cluster)mist=.006+.016*s.x;
            sz=vec2(mist,mist*(1.12+2.35*f));
            angle=-.35-.28*s.z;
            color=mix(vec3(.34,.673,.642),vec3(1.16,1.02,.812),ramp(.03,1.71,src));
            a=ramp(.04,.29,h)*ramp(.08,.21,strength(src,when))*ramp(1.,.14,f)*ramp(.0,.07,f)*ramp(hit(src)+.12,hit(src)-.06,time);
            a*=cluster?.124:.69;
        }
    #else
        float x=-.12+2.06*r.x;
        float start=hit(x)+s.z*.36;
        float t=time-start;
        float life=1.06+.64*s.x;
        float age=sat(t/life);
        float dt=age*life;
        float speed=.275+1.285*r.z;
        pt=vec2(x,base(x,start)) + vec2((.39*s.y-.15)*dt,dt*(1.04*dt-speed));
        pt.x+=dt*(.165+.106*sin(x*12.));
        float radius=.00082+.0039*r.y*r.y;
        bool foam=mod(id,11.)<4.;
        if(foam)radius=.008+.030*s.x;
        sz=vec2(radius,radius*1.23);
        angle=3.*r.x;
        a=ramp(0.,.043,t)*ramp(1.,.42,age)*ramp(.92,.79,pt.y);
        a*=foam?.16:.76;
        color=mix(vec3(.34,.55,.58),vec3(.99,1.04,.98),ramp(.81,.28,pt.y)+.13*r.z);
        color+=vec3(.39,.24,.08)*ramp(.42,1.56,pt.x);
    #endif
    alpha=a;
    coord=uv;
    grain=s.y*35.;
    vec2 scaled=max(vec2(1.12/res.y),sz);
    alpha*=min(1.,(sz.x*sz.y)/(scaled.x*scaled.y));
    vec2 pix=imagePt(pt)+rot(angle)*(uv*scaled);
    gl_Position=vec4((pix*res.y/res)*2.-1.,0.,1.);
}
#else
in vec2 coord;
in float alpha;
in vec3 color;
in float grain;
void main(){
    float r2=dot2(coord);
    float a=alpha*exp(-3.52*r2)*ramp(1.,.69,r2);
    frag=vec4(color*(.84+.24*noise(coord*6.+grain)),a);
}
#endif
#elif defined(VERTEX)
void main(){canvas();}
#elif PASS==0
void main(){
    vec2 p=view(POS);
    vec3 c=sky(p);
    if(p.y>horizon)c=vec3(.57,.56,.447);
    frag=vec4(c,50.);
}
#elif PASS==2
// Light travels down and across the sheet. Curved UV traces carry bubbles
// and sun caustics up the face, across the overhang and down the lip.
vec3 wall(vec2 p,vec3 water,float h0,float b0,float end){
    float x=p.x,y=p.y;
    float smoothTop=ridge(x,time);
    float depth=b0-smoothTop;
    float v=(y-smoothTop)/max(.044,depth);
    float foot=end-smoothTop;
    float z=(y-end)/max(.044,b0-end);
    float sh=arc(x,time);
    
    vec2 cur=vec2(x-.153*time+.178*sin(3.31*v+.22*x),v+.419*time+.081*x);
    vec2 rough=vec2(noise(cur*vec2(5.,4.)),noise(cur*vec2(7.,5.)+15.))-.5;
    cur+=rough*.125;
    float braids=gust(cur*vec2(16.,3.));
    float strands=gust(cur*vec2(82.,14.));
    float fine=gust(cur*vec2(277.,54.));
    float n=.49*braids+.30*strands+.21*fine;
    float glass=.49+.48*cos(4.7*x-2.82*v+.61*time);
    float light=(.47+.53*ramp(-.13,1.28,x))*(.79+.29*glass);
    light*=.80+.63*n;
    float a=bell((.18+.34*sh-v)*2.06);
    vec3 deep=vec3(.006,.066,.089);
    vec3 jade=mix(vec3(.009,.375,.362),vec3(.098,.754,.502),ramp(.33,.93,x+.18*glass));
    vec3 emerald=mix(deep,jade,.16+.84*a);
    emerald*=light;
    emerald+=vec3(.31,.44,.137)*bell((x-1.24)*3.53)*a*light;
    float shadow=ramp(.78,.041,z)*ramp(.028,.19,sh);
    shadow*=.65+.34*ramp(1.4,.65,x);
    emerald*=1.-.916*shadow;
    emerald+=vec3(.015,.048,.062)*shadow;
    float tendril=chisel(cur*vec2(32.,8.)+rough);
    float flecks=ramp(.579,.84,n)*(.52+.62*strands)+.76*ramp(.826,.958,tendril)*ramp(.43,.68,braids);
    emerald+=vec3(.48,.80,.73)*flecks*(1.-.74*shadow)*ramp(.23,.84,v);
    emerald+=vec3(.10,.23,.234)*ramp(.08,.88,v)*ramp(.34,.723,n);
    // The airborne lip curves forward and becomes a falling curtain.
    float u=(y-smoothTop)/max(.055,foot);
    float flowU=x+.051*sin(u*3.1+.6*x)-time*.137;
    vec2 ruffles=vec2(gust(vec2(x-.11*time,y-.41*time)*vec2(29.,20.)),
                      gust(vec2(x-.22*time,y-.22*time)*vec2(39.,27.)))-.5;
    vec2 sheet=vec2(flowU*14.,u*2.83-time*3.18)+.48*ruffles;
    vec2 eddy=vec2(noise(sheet),noise(sheet+51.))-.5;
    float flutes=gust(sheet*vec2(4.8,1.28)+eddy*.91);
    float bubbles=gust(sheet*vec2(12.4,4.7)+eddy*1.92);
    vec2 drift=vec2(x-.148*time,y-.327*time);
    float speckle=.51*gust(drift*vec2(118.,72.)+ruffles*.79)+.49*gust(drift*vec2(42.,26.)+ruffles*.57);
    float air=.27*flutes+.28*bubbles+.24*gust(sheet+eddy)+.21*speckle;
    float milk=ramp(.147,.83,sh)*ramp(.312,.73,air+.087*u);
    vec3 lip=mix(vec3(.015,.284,.264),vec3(.19,.825,.587),sat(.13+.78*flutes+.27*air));
    lip*=.52+.38*light;
    lip=mix(lip,vec3(.428,.719,.706),milk);
    lip+=vec3(.54,.87,.70)*(.18*bell((u-.11)*4.15)+.295*bell((u-.944)*11.)+.135*bubbles);
    lip+=vec3(.38,.235,.108)*ramp(.33,1.37,x)*(.58+.6*air);
    float spindrift=ramp(.33,.76,air+.13*bubbles);
    lip+=vec3(.49,.58,.55)*spindrift*bell((u-.107)*6.);
    lip*=.79+.31*speckle;
    lip+=vec3(.399,.459,.442)*ramp(.544,.88,speckle+.18*ruffles.x+.075*sh);
    float dangler=(air-.5)*(.043+.093*sh)+.021*(flutes-.5);
    float border=end+dangler;
    float white=ramp(.42,.82,air)*ramp(.02,.7,sh);
    lip+=vec3(.57,.72,.61)*white*bell((y-border+.013)*52.);
    vec3 c=mix(emerald,lip,ramp(.004,-.003,y-border));
    c+=vec3(.85,.98,.88)*ramp(.27,.87,bubbles)*bell((y-h0-.007)*62.);
    c=mix(c,water,ramp(b0-.071,b0+.037,y+.05*(n-.5)));
    return c;
}
vec3 cascade(vec2 p,vec3 c,float heel){
    float x=p.x,y=p.y;
    float t=time-hit(x);
    if(t<-.16)return c;
    float life=max(0.,t);
    float strike=1.-exp(-3.36*life);
    float push=ramp(-.02,1.39,t);
    // The impact sends spray up while the boiling foam rolls toward the lens.
    float lift=.586*strike*exp(-.47*max(0.,t-1.));
    vec2 q=vec2(x-.128*time,y-.256*time);
    vec2 flow=vec2(sin(q.y*12.+.82*cos(q.x*17.)),cos(q.x*16.-time*3.));
    vec2 sub=q+.016*flow;
    vec2 d=vec2(gust(sub*vec2(6.4,8.25)),gust(sub*vec2(6.7,10.6)+17.))-.5;
    sub+=.042*d;
    float clump=gust(sub*vec2(11.,15.)+vec2(-.25*time,.81*time));
    vec2 eddy=vec2(cos(18.*sub.y+1.3*time),sin(14.*sub.x-2.*time));
    vec2 islands=sub+.014*eddy+.028*d;
    float small=gust(islands*vec2(29.,37.)+.73*d+vec2(.32*time,-.87*time));
    float spray=gust(islands*vec2(75.,94.)+1.53*d);
    float pores=gust(islands*vec2(224.,248.)+1.51*d);
    float n=.344*clump+.232*small+.208*spray+.216*pores;
    float line=heel-lift+.043*sin(9.*x-time*3.42)*strike+.047*d.x*strike;
    float j=(.147*(clump-.5)+.16*(small-.5)+.12*(pores-.5)+.106*d.x)*strike;
    float v=(y-line-j);
    float fall=ramp(-.022,.059,v);
    float below=ramp(.106,-.039,y-heel-.363*push-.218*d.y);
    float ridges=chisel(islands*vec2(56.,74.));
    float sunlit=ramp(.25,.75,.51*clump+.23*small+.22*spray+.22*d.x+.072);
    vec3 cyan=vec3(.022,.141,.189);
    float white=ramp(.246,.735,n+.091*small+.103*d.x-.046);
    vec3 foam=mix(vec3(.216,.402,.433),vec3(.911,.966,.935),white);
    foam*=.73+.28*sunlit+.083*spray;
    foam+=vec3(.277,.211,.114)*(1.-ramp(.004,.227,v))*ramp(.21,.71,spray);
    foam+=vec3(.231,.142,.069)*ramp(.02,1.49,x)*(.64+.38*spray);
    float holes=ramp(.52,.352,n+.061*(ridges-.51))*ramp(.51,.96,y);
    foam=mix(foam,cyan,.57*holes);
    foam+=vec3(.33,.47,.47)*ramp(.748,.927,ridges)*ramp(.57,.8,y);
    float action=ramp(-.057,.102,t+.118*d.x+.117*(n-.5));
    return mix(c,foam,action*fall*below);
}
void main(){
    vec2 p=view(POS);
    vec4 back=texture(buf0,UV);
    float x=p.x,y=p.y;
    float heel=base(x,time);
    float power=strength(x,time);
    float y0=crest(x,time);
    float end=curtain(x,time);
    float t=time-hit(x);
    float crash=ramp(.136,1.36,t);
    y0=mix(y0,.508+.037*sin(time*4.+8.*x),crash);
    vec3 c=back.rgb;
    if(y>y0-.008){
        vec3 face=wall(p,c,y0,heel,end);
        float mask=ramp(y0-.0016,y0+.0016,y)*ramp(.026,.117,power);
        c=mix(c,face,mask);
    }
    c=cascade(p,c,heel);
    frag=vec4(c,1.);
}
#else
void main(){
    vec3 c=texture(buf1,UV).rgb;
    vec2 stepdir=vec2(0.,1.);
    vec3 glow=vec3(0.);
    for(int i=0;i<22;i++){
        stepdir=rot(2.3999632)*stepdir;
        vec2 d=stepdir*(.031*sqrt((float(i)+.5)/22.));
        glow+=max(vec3(0.),texture(buf1,UV+d*res.y/res).rgb-.82);
    }
    c+=glow*.013;
    c*=1.08-.48*dot2(UV-.5);
    c=max(vec3(0.),c);
    c=mix(c,1.-exp(-1.29*c),.31);
    vec3 high=max(vec3(0.),c-.73);
    c=min(c,vec3(.73))+.27*(1.-exp(-high/.27));
    c+=.014*(hash(gl_FragCoord.xy)-.5);
    frag=vec4(c,1.);
}
#endif
