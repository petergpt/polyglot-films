//! 0 3 1 paint
//! 6 3 1 paint
// Rain on a Butterfly — sculpted lamellae, a rolling cap and two mergers.
#ifdef VERTEX
void main(){canvas();}
#else
vec2 course(float t){
    return vec2(.203+.202*t+.0033*t*t,.225+.085*t+.0014*t*t+.014*sin(t*2.-.38));
}
vec2 flex(vec2 p){
    float a=p.x*4.9-p.y*2.5, b=2.*time;
    return vec2(.012*sin(a-b)+.009*cos(.7*b+p.y*4.),.014*cos(.86*a-.83*b)+.009*sin(p.y*6.+1.7*b));
}
vec2 center(float t){
    float d1=max(0.,t-2.),d2=max(0.,t-3.5);
    vec2 p=course(t);
    p+=vec2(.017,.007)*(sin(11.*d1)*exp(-4.*d1)+1.45*sin(10.*d2)*exp(-3.8*d2));
    return p+flex(p);
}
vec2 waiting(float t,float r){
    vec2 v=course(t)+vec2(.92,.392)*r;
    return v+flex(v);
}
#if PASS==0
// Rows of broad scales with a bifurcated distal edge. Local coordinates run
// across and then down each scale. Overlap order is fixed in wing space.
vec3 lamella(vec2 q,vec2 id,float lip,float grad,float film,float amber, float illum,float pitch){
    float k=hash(id+15.), l=hash(id+9.),u=q.x,v=q.y;
    float edge=lip-v;
    float side=abs(u)*2.;
    float apex=1.-v;
    float arc=.5+.5*cos(u*6.);
    float phase=film + .18*arc +.28*k-.135+.11*v +.07*pow(side,4.) +.023*sin(19.*u+5.*v);
    // Structural blue crossing through cyan and emerald. Amber patches are
    // pigment, interrupted by isolated dark tips and bright cover scales.
    vec3 c=mix(vec3(.055,.048,.149),vec3(.052,.225,.690),ramp(-.3,.18,phase));
    c=mix(c,vec3(.016,.69,.89),ramp(.09,.535,phase));
    c=mix(c,vec3(.03,.80,.485),ramp(.52,.87,phase));
    c=mix(c,vec3(.38,.83,.28),ramp(.89,1.19,phase));
    float pigment=ramp(.33,.76,amber+.40*(l-.5)+.10*phase);
    vec3 honey=mix(vec3(.29,.063,.019),vec3(1.30,.60,.087),ramp(-.35,.83,phase+.35*l));
    honey+=vec3(.19,.13,.054)*arc;
    c=mix(c,honey,pigment);
    if(l<.028)c*=.26;
    // Densely spaced long ribs bow into the stem and carry crossribs.
    float f=(u*(1.+.057*apex*apex)+.012*sin(v*3.+l*6.)+.002*cos(v*17.+12.*u))*(13.+floor(k*4.))+k;
    float rib=cos(f*TAU),sh=sin(f*TAU);
    float filterR=ramp(.60,.22,pitch*15.);
    float filterX=ramp(.62,.22,pitch*35.);
    float crossrib=cos(v*TAU*62.+floor(f)*7.+2.*rib);
    float glimmer=pow(max(.0,.707*rib+.707*sh),8.);
    // Tiny platelet defects move with the scale and catch grazing light.
    float grit=noise(vec2(f*1.3,v*84.)+id*293.);
    float flare=pow(grit,7.)*(.26+.50*glimmer)*ramp(.76,.17,pitch*23.);
    float sheen=.6+.4*cos(.8*TAU*phase+5.*u+1.1);
    float ribsh=.86+filterR*(.31*rib+.14*sh+.17*glimmer)+.09*filterX*crossrib;
    c*=(ribsh+.10*(grit-.5))*(.71+.50*k)*(.67+.32*arc+.11*v);
    c+=vec3(.49,.79,.98)*(.02+.74*filterR*glimmer)*(.2+.82*sheen)*(.17+.42*l)*(1.-.59*pigment);
    c+=vec3(.95,.83,.69)*(.35+.65*k)*pow(max(0.,cos(u*5.4+.8*sin(v*3.+l)+k*8.+film*2.)),18.)*.13;
    // Under-cut terminal teeth and a narrow specular rim.
    c*=.70+.30*ramp(.0,.22,edge);
    c+=vec3(.49,.78,.85)*(.27+.4*k)*bell(edge*83.)*(.3+.7*arc);
    c*=.96-.49*pow(side,6.);
    return max(c+flare,0.)*illum*grad;
}
vec3 wing(vec2 p,float samp){
    vec2 x=p-flex(p);
    x=rot(.50)*(x-vec2(.72,.53));
    float bend=.24*sin(2.25*x.y+.7)+.055*x.y*x.y+.035*sin(x.y*4.+x.x*5.);
    x.x+=bend;
    x.y+=.16*x.x*x.x-.10*x.x+.047*sin(4.2*x.x+1.);
    float fiss=abs(x.x+.44+.037*sin(x.y*3.));
    fiss=min(fiss,abs(x.x-.89+.052*cos(x.y*3.+1.)));
    float bank=ramp(.012,.14,fiss);
    vec2 uv=x+vec2(.011*noise(9.*x),.012*noise(x*10.+30.));
    uv.y+=.035*exp(-fiss*21.);
    float sw=sin(4.7*x.x-2.7*x.y-1.67*time);
    float glint=sin(9.2*x.x-4.*x.y+1.38*time+.52*sw);
    float film=.245+.35*sw+.175*glint+.12*sin(x.y*11.-time*.9)+.11*sin(x.x*22.)-.22*(1.-bank);
    float streak=.5+.5*sin(13.*x.x-2.*x.y+time*1.3);
    float illum=(.80+.26*glint+.24*streak)*(.55+.45*bank);
    float amber=.76*ramp(.077,.002,abs(x.x-.725-.033*cos(8.*x.y)))
               +.97*ramp(.15,.035,abs(x.x+.296+.075*sin(x.y*5.+1.4)))
               +.38*ramp(.8,1.04,film)+.12*noise(x*18.);
    vec2 g=uv/vec2(.049,.075);
    float row=floor(g.y),baseY=g.y-row;
    vec3 col=vec3(.018,.045,.069);
    float shadow=1.,occ=0.;
    // Select the foremost overlapping scale. Distal tips end in small teeth.
    for(int j=2;j>=0;j--){
        float y=row-float(j);
        float gx=g.x+.5*mod(y,2.)+.315*h(y+22.);
        vec2 id=vec2(floor(gx),y);
        vec2 rnd=h2(id);
        float v=(baseY+float(j))*.62+.062*(rnd.x-.5);
        float u=(fract(gx)-.5)+.044*(rnd.y-.5)*v;
        float lip=.948+.12*(hash(id+13.)-.5)-.42*u*u;
        lip+=.017*cos(27.*u+3.*rnd.x)+.007*sin(53.*u+6.*rnd.y)+.004*cos(u*125.);
        float d=max(v-lip,(abs(u)-(.452+.048*sin(v*2.19)))*.65);
        float width=max(.003,samp*8.);
        if(d<width){
            vec3 nc=lamella(vec2(u,v),id,lip,shadow,film,amber,illum,samp/.049);
            float a=ramp(width,-width,d)*(1.-occ);
            col+=(nc-vec3(.018,.045,.069))*a;
            occ+=a;
            if(occ>.999)break;
        }
        shadow*=.29+.71*ramp(-.01,.116,d);
    }
    float vein=ramp(.014,.005,fiss);
    float thread=.5+.5*cos(1790.*fiss);
    vec3 vc=vec3(.016,.035,.043)+vec3(.095,.13,.115)*(.1+.9*thread)*bell((fiss-.004)*210.);
    return mix(col,vc,vein);
}
// Signed cap height squared, planar gradient / -2, local radius.
vec4 cap(vec2 p,vec2 c,float r,float anis,float angle){
    mat2 m=rot(angle);
    vec2 d=m*(p-c);
    vec2 scale=vec2(1.+anis,1./(1.+anis));
    vec2 v=d*scale;
    return vec4(r*r-dot(v,v),transpose(m)*(v*scale),r);
}
vec4 joinCaps(vec4 a,vec4 b,float k){
    float w=sat(.5+.5*(a.x-b.x)/k);
    vec4 s=mix(b,a,w);
    s.x+=k*w*(1.-w);
    return s;
}
vec4 water(vec2 p){
    float a=max(time-2.,0.),b=max(time-3.5,0.);
    float e1=ramp(0.,.34,a),e2=ramp(0.,.425,b);
    a=max(0.,a-.041);b=max(0.,b-.058);
    float wob=.014*sin(time*10.)+.167*sin(a*24.)*exp(-4.2*a)+.218*sin(b*21.)*exp(-3.51*b);
    vec2 c=center(time);
    float rad=pow(pow(.158,3.)+e1*pow(.085,3.)+e2*pow(.105,3.),1./3.);
    vec4 cap0=cap(p,c,rad,wob,-.37+.43*sin(time*6.));
    if(e1<1.){
        vec2 x=mix(waiting(2.,.236),c,e1);
        cap0=joinCaps(cap0,cap(p,x,.085*pow(1.-e1,1./3.),0.,0.),.0001+.006*ramp(1.957,2.072,time));
    }
    if(e2<1.){
        vec2 x=mix(waiting(3.5,.286),c,e2);
        cap0=joinCaps(cap0,cap(p,x,.105*pow(1.-e2,1./3.),0.,0.),.0001+.008*ramp(3.461,3.596,time));
    }
    vec2 dry=p-flex(p);
    vec2 tile=floor(dry/.178);
    vec2 rnd=h2(tile);
    vec2 point=(tile+.24+.52*rnd)*.178;
    if(abs(point.y-(.127+.46*point.x))>.307){
        float r=.003+.029*pow(hash(tile+7.),4.);
        vec4 pearl=cap(p,point+flex(point),r,0.,0.);
        if(pearl.x>cap0.x && pearl.x>-.99*r*r)cap0=pearl;
    }
    return cap0;
}
vec3 lighting(vec3 n){
    vec3 ref=reflect(vec3(0,0,-1),n);
    vec2 a=rot(.35)*(ref.xy-vec2(-.41,-.50)-vec2(.039*sin(1.5*time),.052*cos(1.3*time)));
    vec3 sky=mix(vec3(.055,.122,.11),vec3(.43,.64,.77),ramp(.46,-.96,ref.y));
    float soft=bell(a.x*2.4)*bell(a.y*5.)*ramp(-.25,.8,ref.z);
    sky+=vec3(.88,.98,1.14)*soft*2.1;
    sky+=vec3(4.,4.2,4.3)*ramp(.02,-.022,box(a,vec2(.17,.044))-.03)*ramp(.15,.6,ref.z);
    sky+=vec3(2.,2.6,2.8)*ramp(.937,.998,dot(ref,normalize(vec3(-.83,-.45,-.24))));
    sky+=vec3(1.8,1.28,.65)*ramp(.950,.997,dot(ref,normalize(vec3(.75,.23,-.55))));
    for(int i=0;i<7;i++){
        vec3 l=normalize(vec3(-.7,-.4,.95)+(h3(float(i)+182.)-.5)*1.14);
        sky+=vec3(1.7,2.,2.2)*ramp(.997,.9995,dot(ref,l));
    }
    return sky;
}
vec3 photo(vec2 p,float footprint){
    vec4 d=water(p);
    float r=d.w;
    float z=sqrt(max(0.,d.x));
    float edge=d.x/(r*r);
    float depth=clamp(edge,-1.,1.);
    vec3 n=normalize(vec3(d.yz,max(.002*r,z)));
    vec3 ray=refract(vec3(0.,0.,-1.),n,.745);
    vec2 through=p+ray.xy*(z+.41*r)/max(.01,-ray.z);
    vec2 uv=edge>0.?through:p;
    vec3 c=wing(uv,footprint*(edge>0.?.68:1.));
    // Rake of sky light, internal glints and a crescent caustic down-sun.
    vec2 v=d.yz/max(.0001,r);
    float sun=dot(v,vec2(.72,.69));
    if(edge>0.){
        vec3 sky=lighting(n);
        float fr=.049+.87*pow(1.-n.z,3.);
        c*=.63+.47*ramp(.0,.69,depth);
        c*=vec3(.948,1.,1.06);
        c+=vec3(.58,.88,1.)*bell((length(v-vec2(.21,.23))-.529)*18.)*ramp(.24,.95,sun)*.85;
        c=mix(c,sky,fr);
        c+=.49*max(vec3(0.),sky-.89);
        c+=vec3(.75,.88,1.)*bell((depth-.055)*58.)*(.24+.76*abs(sun));
    }else{
        float d0=length(v-vec2(.25,.30));
        c*=.38+.62*ramp(.84,1.32,d0);
        c*=.37+.63*ramp(-.002,-.146,edge);
        c+=vec3(.34,.69,.69)*bell((d0-.843)*21.)*ramp(.89,1.28,sun)*ramp(1.4,1.24,length(v));
    }
    return c;
}
void main(){
    vec2 p=POS;
    vec3 c=vec3(0.);
    const vec2 jitter=vec2(.124,.368);
    vec2 j=jitter;
    for(int i=0;i<4;i++){
        c+=photo(p+j*PX,PX*.54);
        j=vec2(-j.y,j.x);
    }
    vec2 v=p-center(time);
    float defocus=min(.018,.013*pow(max(0.,abs(v.y+.32*v.x)-.17),1.17)+.005*dot(v,v));
    frag=vec4(c*.25,defocus);
}
#else
void main(){
    vec2 uv=UV, aspect=vec2(res.y/res.x,1.);
    vec4 src=texture(buf0,uv);
    vec3 c=src.rgb;
    vec3 glow=vec3(0.);
    float radius=src.a;
    vec2 dir=vec2(1.,0.);
    for(int k=1;k<=36;k++){
        dir=rot(2.39996323)*dir;
        vec2 d=aspect*dir*sqrt(float(k)/36.);
        vec3 v=texture(buf0,uv+radius*d).rgb;
        c+=v;
        glow+=max(vec3(0.),texture(buf0,uv+.013*d).rgb-.82);
    }
    c=c/37.+.46*glow/36.;
    c*=1.08-.31*dot2(uv*2.-1.);
    c=pow(max(vec3(0.),c),vec3(.89));
    c=mix(c,1.-exp(-1.52*c),.35);
    c+=.016*(hash(gl_FragCoord.xy)-.5);
    frag=vec4(c,1.);
}
#endif
#endif
