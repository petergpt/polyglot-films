// 02. Scar tissue. The floating survey stones wake below the ribs.
float rise,rupture,spin,height;
const vec3 sun=vec3(.829,.352,.434);
const vec3 solar=vec3(2.41,1.29,.64);
const vec3 amber=vec3(.93,.41,.132);
const vec3 air=vec3(.778,.274,.105);
const vec3 mint=vec3(.083,.94,.81);

float dune(vec2 v) {
    vec2 q=rot(.42)*v;
    float h=1.69*sin(.194*q.x+.69*sin(.23*q.y)+.32*cos(.31*q.x));
    float a=sin(.157*q.y+.418*sin(.23*q.x));
    return .29+.43*h+1.12*a+.57*n2(v*.231)-.36+.44*n2(v*.09+2.94)-.24;
}
vec3 obsidian(vec3 p) {
    vec3 a=p-vec3(5.,height,10.6);
    a.xz=rot(spin)*a.xz;
    a.xy=rot(.04+.12*rise)*a.xy;
    return a;
}
vec2 stone(vec3 a) {
    // Opposing basalt pyramids. A moving split gives the suspended centre room to spin.
    float y=a.y;
    float x=max(abs(a.x),abs(a.z));
    float k=abs(y)-.38*rise;
    
    float octa=(x+.524*k-2.57)*.88;
    float side=max(-k+.113,octa);
    float groove=abs(abs(y)-1.42-rise*.38)-.041;
    float gap=max(-groove,side);
    vec2 m=vec2(gap,3.);
    m=nearer(m,vec2(max(octa+.058,groove-.02),4.));
    m=nearer(m,vec2(max((length(a.xz)-1.94),k-.153),5.));
    vec3 b=a;
    b.xz=rot(.61+spin*.82)*b.xz;
    float belt=abs(b.y)-.043;
    m=nearer(m,vec2(max(belt,box2(b.xz,vec2(2.92))),6.));
    // Four suspended tracking slivers orbit the moving stone.
    vec3 v=a;
    v.xz=spokes(rot(-2.32*rise)*v.xz,4.);
    v.x-=2.68+1.93*rise;
    v.y-=.74*sin(T*6.3);
    float slim=max(abs(v.x),abs(v.z))+.21*abs(v.y)-.334;
    m=nearer(m,vec2(slim*.92,8.));
    m=nearer(m,vec2(max(slim-.04,abs(v.y)-.09),4.));
    return m;
}
vec2 field(vec3 p){
    vec2 m=vec2(.68*(p.y-dune(p.xz)),1.);
    vec3 q=p-vec3(-3.,1.35,6.);
    q.xz=rot(.387)*q.xz;
    float count=clamp(floor(q.z/4.37+.5),0.,12.);
    q.z-=4.37*count;
    q.x+=.38*sin(count*1.72);
    float rnd=hash(count+117.);
    q.xy=rot(.16+.21*rnd)*q.xy;
    q.x+=.152*q.z;
    float r=length(q.xy);
    float radius=8.18-.21*count;
    float theta=atan(q.y,q.x);
    
    float block=repeatS(theta*radius,1.33);
    float dw=(r-radius);
    vec2 b=vec2(abs(dw),abs(q.z));
    float d=box2(b,vec2(.43+.08*rnd,.82));
    d=max(d,b.x+b.y-1.094);
    d=max(d,q.x+2.66-5.2*rnd);
    d=max(d,-q.y-1.34);
    vec2 k=vec2(abs(dw),abs(q.z));
    float link=box(vec3(dw,block,q.z),vec3(.588,.46,.94));
    link=max(link,b.x+b.y-1.23);
    link=max(max(link,q.x+2.66-5.2*rnd),-q.y-1.32);
    float groove=max(abs(dw+.08)-.06,k.y-.96);
    groove=max(max(groove,q.x+2.66-5.2*rnd),-q.y-1.32);
    m=nearer(m,vec2(min(d,link)*.79,2.));
    m=nearer(m,vec2(groove*.83,7.));
    float trim=max(max(abs(dw)-.32,abs(block)-.10),abs(q.z)-1.059);
    trim=max(max(trim,q.x+2.66-5.2*rnd),-q.y-1.32);
    m=nearer(m,vec2(trim*.79,7.));
    // Fractured opposing row. These teeth recede at half the height.
    q=p-vec3(-2.2,1.35,6.);
    q.xz=rot(.387)*q.xz;
    q.z-=4.37*count;
    q.xy=rot(.138+.271*rnd)*q.xy;
    float rc=length(q.xy)-radius-4.1;
    float broken=box2(vec2(rc,q.z),vec2(.68,.73));
    broken=max(broken,max(-q.x+1.,q.y-.6+rnd*2.3));
    m=nearer(m,vec2(broken,2.));
    // A corridor of broken armour partially buried by sand.
    vec3 kBlock=p;
    vec2 idx=floor(kBlock.xz/2.9+.5);
    float scale=h2(idx+12.);
    kBlock.xz-=idx*2.9;
    kBlock.xz=rot(scale*2.3)*kBlock.xz;
    kBlock.y-=dune(idx*2.9)-.24;
    kBlock.xy=rot(-.21-scale*.42)*kBlock.xy;
    float pillar=bevel(kBlock,vec3(.57,.12,.84),.043);
    pillar=max(pillar,.4*max(abs(p.x+6.)-7.1,1.45-abs(p.x+3.)));
    if(scale>.6)m=nearer(m,vec2(pillar*.85,9.));
    // Clamp long steps near the ground so a stone on the next tile cannot be missed.
    vec2 localP=abs(p.xz-idx*2.90);
    float guard=max(max(.32,1.85-max(localP.x,localP.y)),p.y-2.91);
    m.x=min(m.x,guard);
    m=nearer(m,stone(obsidian(p)));
    return m;
}

vec3 sky(vec3 d){
    float y=sat(d.y);
    vec3 c=mix(air*1.68,vec3(.119,.195,.29),ramp(.008,.52,y));
    c=mix(c,vec3(.028,.047,.086),ramp(.28,.89,y)*.61);
    vec3 ray=normalize(vec3(.489,.308,.819));
    c=moonBody(d,ray,.135,sun,vec3(.925,.679,.479),c);
    float cloud=f5(vec3(d.xz/(.056+y)*vec2(.73,2.4)+1.03*T,1.32));
    c+=vec3(.49,.29,.202)*pow(sat(2.*cloud-.57),2.)*ramp(.71,.07,y);
    float hill=(f5(vec3(d.xz*9.,4.2))-.25)*.51+.03;
    if(d.y<hill){
        float strata=f3(vec3(d.xz*14.,d.y*7.));
        c=mix(c,air*(.65+.37*strata),ramp(0.,.003,hill-d.y));
    }
    float mesa=f5(vec3(d.xz*8.+1.3,.7));
    if(d.y<.096*ramp(.34,.62,mesa)+.042)c=air*(.25+.41*mesa+.214*f3(d*37.));
    return c;
}
float ripples(vec2 v) {
    float a=n2(v*.94);
    float k=v.x*37.83+sin(v.y*3.72+sin(v.x*2.41))+a*9.19+1.46*sin(v.y*.81)-T*2.61;
    return (sin(k)+.24*sin(2.*k))*(.05+1.22*n2(v*.28+2.221));
}
vec3 stoneFace(vec3 p, vec3 n, vec3 d, float id, float at) {
    vec3 a=obsidian(p);
    vec3 base=vec3(.012,.014,.017);
    vec3 m=abs(a);
    vec2 v=vec2(m.x>m.z?a.z:a.x,abs(a.y));
    float f=f5(a*2.31);
    vec3 j=cladding(v*2.3,at/res.y);
    base*=.42+f*1.2;
    base+=vec3(.021,.015,.009)*ramp(.46,.53,f)*j.x;
    vec3 R=reflect(d,n);
    float gloss=pow(1.-sat(-dot(n,d)),3.);
    float edge=(max(m.x,m.z)-min(m.x,m.z));
    float seam=step(edge,.132)+ramp(.019,.006,bar(v.x*.877));
    vec3 c=base*(.46+solar*sat(dot(n,sun)))+vec3(.032,.043,.055)*(.19+.35*f+gloss)*ramp(-.37,.47,R.y);
    c+=vec3(.139,.084,.025)*seam;
    if(id==4. || id==5.)c=mint*(.13+rise*1.68);
    if(id==8.)c=vec3(.31,.138,.043)*(.17+.83*sat(dot(n,sun)));
    if(id==6.)c=mix(vec3(.34,.155,.044)*(.68+.52*n.y),mint*5.,ramp(.006,.034,abs(n.y)));
    c+=mint*ramp(.57,.104,abs(a.y)-rise*.38)*.26;
    vec2 glyph=vec2(m.x>m.z?m.z:m.x,a.y)*vec2(14.,7.);
    float script=max(ramp(.071,.016,bar(glyph.x)),ramp(.075,.013,bar(glyph.y)));
    float crack=step(.64,h2(glyph))*step(.3,h2(glyph*.37));
    c+=mint*rise*(j.y*.42+.37*script*crack);
    return c;
}
vec3 light(vec3 p,vec3 n,vec3 d,float id, float at) {
    float sunVis=visibility(p+n*.025,sun,.025,24.,23,15.);
    float occ=occlusion(p,n,.104);
    float rough=f3(p*4.8);
    vec3 albedo;
    if(id==1.) {
        vec2 v=rot(.37)*p.xz;
        float w=ripples(v);
        float scale=ramp(26.,3.,at)*.0036;
        vec2 grad=(vec2(ripples(v+vec2(.012,0.)),ripples(v+vec2(0.,.012)))-w)/.012;
        n.xz-=rot(-.37)*grad*scale;n=normalize(n);
        vec3 dust=nV(p*46.);
        albedo=mix(vec3(.212,.067,.018),vec3(.57,.275,.118),sat(.87*f3(p*.26)+.39*(rough-.5)+.1*w))*(.78+.38*dust.r);
        float hole=length(p.xz-vec2(5.,10.6));
        albedo*=1.-.91*rise*exp(-.36*hole*hole);
    }else if(id==2.||id==7.||id==9.){
        vec2 v=planar(p,n);
        vec3 panel=cladding(v*1.1,at/res.y);
        float m=f5(vec3(v*vec2(6.,.62),3.44));
        albedo=mix(vec3(.115,.060,.033),vec3(.74,.632,.484),ramp(.19,.78,rough*.47+m*.53))*panel.x;
        if(id==7.)albedo=vec3(.107,.069,.041);
        if(id==9.)albedo*=.41;
        albedo*=.62+.34*h2(v*vec2(6.,5.));
        n=normalize(n+.135*(nV(p*5.15)-.5));
    }else return stoneFace(p,n,d,id,at);
    vec3 c=albedo*(solar*sat(dot(n,sun))*sunVis+.117*vec3(.71,.91,1.46)*(.67+.52*n.y)*occ);
    c+=albedo*amber*.19*occ*sat(-n.y+.57);
    if(id==1.) {
        float glint=pow(quick(203.*p),31.);
        c+=vec3(1.,.85,.57)*glint*sunVis*.32*ramp(19.,2.,at);
    }
    vec3 a=obsidian(p);
    c+=mint*rise*.44*exp(-.13*dot(a,a));
    return c;
}
// Fine material spirals upward in the downdraft while a coarser ring blows outward.
vec3 spindrift(vec3 o,vec3 d,vec3 c,float at) {
    vec3 centre=vec3(5.,0.,10.6);
    float t0=dot(centre-o,d);
    float near=max(0.,t0-9.);
    float end=min(at,t0+9.);
    if(end<=near)return c;
    float stepT=(end-near)/29.;
    float offset=fract(52.982*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))));
    float depth=0.;
    vec3 acc=vec3(0.);
    for(int i=0;i<29;i++){
        float t=near+(float(i)+offset)*stepT;
        vec3 v=o+t*d-centre;
        float r=length(v.xz);
        float height=max(0.,v.y-.81);
        float radius=1.45+height*.21+4.74*rise;
        float ring=exp(-sq(r-radius)*.73-height*.48);
        float col=exp(-sq(r-1.83)*1.27-height*.39);
        vec3 a=vec3(rot(.23*height-1.63*T)*v.xz*.72,height*.6-2.8*T);
        float density=(1.31*ring+col*.96)*stepT*rupture;
        density*=ramp(.19,.81,f3(a));
        acc+=exp(-depth)*density*mix(vec3(.259,.112,.045),vec3(.903,.536,.225),ramp(-3.,4.,v.x));
        depth+=density;
    }
    vec3 axis=vec3(5.,0.,10.6);
    float dist=abs(d.x*(axis.z-o.z)-d.z*(axis.x-o.x));
    float left=dot(axis.xz-o.xz,d.xz)/dot(d.xz,d.xz);
    float y=o.y+d.y*left;
    float beam=exp(-7.*dist)*ramp(.87,1.,rise)*ramp(height-4.61,height-5.06,y)*step(left,at+.12);
    return c*exp(-depth)+acc+mint*beam*2.39;
}
void main(){
    rise=ramp(.116,.89,T);
    rupture=pulse(.08,.341,.535,1.23,T);
    spin=.63+rise*.92+.08*T;
    height=-.61+8.31*rise;
    vec3 o=vec3(-8.3+13.46*T,2.34+2.43*T+.29*cos(T*6.8),-11.1+9.36*T);
    vec3 d=aim(o,vec3(-.4+1.93*T,3.82+2.77*T,12.4),.795-.093*T,-.046+.059*T,uv());
    vec2 hit=traceRay(o,d,.035,87.,149,.93,.00044);
    float t=hit.x;
    vec3 p=o+t*d;
    vec3 c;
    if(hit.y<0.) c=sky(d);
    else {
        vec3 n=normalAt(p,max(.002,t*.00043));
        c=light(p,n,d,hit.y,t);
        c=mix(c,air,1.-exp(-.0065*max(t-4.,0.)-.0031*t*exp(-p.y*.29)));
    }
    c=spindrift(o,d,c,t);
    float nearMist=ramp(.03,-.29,d.y);
    float wind=pow(f3(vec3(p.xz*vec2(.72,1.1)-vec2(3.7,1.1)*T,p.y*.41)),2.);
    c=mix(c,amber,.145*wind*nearMist);
    // Windblown sand lies in uneven sheets across the valley.
    vec3 dust=o+min(t,26.)*d;
    float heightAbove=max(0.,dust.y-dune(dust.xz));
    float veil=exp(-.65*heightAbove)*f3(vec3(dust.x*.43-3.*T,dust.y*1.8,dust.z*.5));
    c=mix(c,amber,veil*.15);
    printLight(c*.782);
}
