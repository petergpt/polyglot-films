// 06. Deep repository. A bell-shaped machine swims between submerged tablets.
const vec3 shallow=vec3(.029,.328,.437);
const vec3 abyss=vec3(.001,.019,.041);
const vec3 sun=vec3(-.34,.879,.339);
const vec3 mint=vec3(.053,.976,.744);
const vec3 rose=vec3(1.21,.143,.20);
vec3 bell;
float beat,stroke,breath,shine;
vec3 bellFrame(vec3 p) {
    vec3 v=p-bell;
    v.xy=rot(.269-.137*sin(T*5.44))*v.xy;
    v.yz=rot(-.11)*v.yz;
    return v;
}
float seabed(vec2 v) {
    return -.69+.72*sin(.316*v.x+.81*cos(.41*v.y))+.316*n2(v*.38);
}
vec2 keeper(vec3 p){
    vec3 a=bellFrame(p);
    float bound=box(a-vec3(0.,-1.369,0.),vec3(3.11,4.37,3.04));
    if(bound>.17)return vec2(bound,7.);
    float r=length(a.xz);
    float u=atan(a.z,a.x);
    float lobe=sin(13.*u+beat*.33);
    float y=a.y+.064*lobe*ramp(1.15,1.86,r);
    float height=1.26+.394*stroke;
    float radius=1.904-.459*stroke;
    float skirt=length(vec2(r/radius,y/height))-1.;
    vec2 m=vec2(max(skirt*1.16,-y-.086),7.);
    m=nearer(m,vec2(length(vec2(r-radius,y+.098))-.054,8.));
    m=nearer(m,vec2(length(a+vec3(0.,.21,0.))-.553,9.));
    vec3 q=a;
    float down=-a.y;
    float t=sat(down*.23);
    q.x+=t*(.54*sin(3.*t+beat*.73)+.46*t);
    q.z+=t*(.41*cos(4.*t-beat*.43));
    vec2 f=spokes(rot(t*.83-.22*beat)*q.xz,7.);
    float slink=f.x-.491-.147*sin(down*3.27+beat);
    float d=length(vec2(slink,f.y))-.139+.127*t;
    m=nearer(m,vec2(max(max(d,-down),down-3.81)*.76,10.));
    vec2 spun=rot(beat*.063-.84*t)*q.xz;
    vec2 g=spokes(spun,22.);
    float angle=atan(spun.y,spun.x);
    float curl=radius*.84-.14*sin(beat+down*1.93)-.63*t+.18*t*sin(4.*angle+2.31*down);
    float last=4.13+.86*sin(5.*angle+1.71)+.531*sin(2.*angle);
    float line=length(vec2(g.x-curl,g.y))-(.028-.021*sat(down/last));
    m=nearer(m,vec2(max(max(line,-down),.24*(down-last))*.68,11.));
    return m;
}
vec2 slabField(vec3 p) {
    vec3 a=vec3(abs(p.x)-5.73,p.y,p.z);
    float k=clamp(floor(a.z/6.97+.5),-2.,4.);
    a.z-=k*6.97;
    float h=h2(vec2(k,sign(p.x)));
    a.xy=rot((h-.38)*.14)*a.xy;
    a.xz=rot((h-.5)*.53)*a.xz;
    float top=7.62+6.18*h;
    float stone=max(bevel(a-vec3(0.,5.,0.),vec3(.75,8.72,1.84),.123),a.y-top);
    vec2 m=vec2(stone,2.);
    m=nearer(m,vec2(box(a-vec3(0.,top-.44,0.),vec3(.872,.267,1.928)),3.));
    vec3 kPalm=vec3(a.x,a.y,abs(a.z)-1.726);
    m=nearer(m,vec2(max(box(kPalm-vec3(0.,4.81,0.),vec3(.901,8.23,.119)),a.y-top),3.));
    m=nearer(m,vec2(box(a-vec3(0.,.92,0.),vec3(1.03,.168,2.127)),3.));
    m=nearer(m,vec2(box(a-vec3(0.,.12,0.),vec3(.933,.72,2.063)),2.));
    vec3 detail=a;detail.z=repeatN(detail.z,.62,2.);
    m=nearer(m,vec2(max(abs(detail.x)-.821,max(abs(detail.z)-.044,max(.17-a.y,a.y-top+.3))),3.));
    float discs=length(vec2(a.z,repeatS(a.y,2.08)))-.716;
    m=nearer(m,vec2(max(abs(abs(a.x)-.812)-.087,max(abs(discs)-.053,max(1.3-a.y,a.y-top+.3))),3.));
    vec3 fern=vec3(a.x+.91,a.y,a.z);
    fern.z=repeatN(fern.z,.331,5.);
    float kelpH=2.47+.693*sin(a.z*4.672)+.72*h;
    float sway=.197*sin(1.72*p.y+2.71*T+1.13*a.z)+.087*sin(3.75*p.y+a.z-6.31*T);
    float width=.088*pow(sat(1.-sq(p.y/kelpH)),.618)+.01;
    float kelp=max(abs(fern.x+sway)-.019,abs(fern.z)-width);
    kelp=max(kelp,fern.y-kelpH);
    m=nearer(m,vec2(kelp*.71,5.));
    vec3 b=vec3(abs(p.x)-12.36,p.y,p.z-2.31);
    b.z=repeatN(b.z,3.13,11.);
    m=nearer(m,vec2(box(b-vec3(0.,4.26,0.),vec3(1.214,8.26,1.024)),4.));
    return m;
}
vec2 trail(vec3 p){
    vec3 q=p;
    float u=q.x-(T-.51)*14.4;
    float y=4.46+.81*sin(u*.49+T*4.17)+.47*sin(u*.721+floor((p.z-5.71)/.93+.5)*2.37+T*4.);
    vec3 v=vec3(u,q.y-y,q.z-5.71);
    float guard=box(v,vec3(12.55,1.911,1.833));
    if(guard>.46)return vec2(guard*.71,6.);
    vec3 id=floor(v/vec3(1.18,.721,.93)+.5);
    v-=id*vec3(1.18,.721,.93);
    float r=h3(id+7.);
    v-=vec3(.171,.178,.194)*sin(id*2.5+r*TAU);
    float lengthF=.164+.132*r;
    v.z+=.061*sin(v.x*9.33-19.73*T+4.31*r);
    float head=(length(v*vec3(.292,.87,1.723))-.29*lengthF)*.58;
    float tail=max(abs(v.z)-.021,abs(v.y)-max(0.,(-v.x-.147)*.458));
    tail=max(tail,max(-v.x-lengthF-.124,v.x+.176));
    float d=min(head,tail);
    if(max3(abs(id)/vec3(10.,2.,1.))>1.||r<.32)d=.26;
    return vec2(min(.28,d)*.76,6.);
}
vec2 field(vec3 p) {
    vec2 m=slabField(p);
    m=nearer(m,keeper(p));
    m=nearer(m,trail(p));
    return nearer(m,vec2(.72*(p.y-seabed(p.xz)),1.));
}
float caustic(vec3 p){
    vec2 x=p.xz-p.y*sun.xz/sun.y;
    vec3 a=vec3(x*.62,T*.87);
    vec3 b=nV(a+1.71*nV(a*1.112+4.22));
    float r=abs(b.x-.487)+.16*abs(b.g-.441);
    float l=abs(b.y-.56)+.13*abs(b.z-.39);
    return .78*exp(-13.2*r)+.68*exp(-18.2*l);
}
vec3 jelly(vec3 p,vec3 n,vec3 d,float id) {
    vec3 a=bellFrame(p);
    float u=atan(a.x,a.z);
    float l=length(a.xz);
    float nv=sat(-dot(n,d));
    float rim=pow(1.-nv,2.);
    float streak=abs(sin(13.*u-.33*beat));
    float rib=exp(-15.*streak);
    float channel=ramp(.014,.064,bar(u*26./TAU+.086*sin(14.*a.y+beat)));
    float veins=ramp(.88,1.,sin(u*52.+sin(3.1*a.y+beat)));
    float f=f3(a*5.);
    float band=pow(.5+.5*sin(6.47*a.y+beat*1.36),5.);
    float speckle=pow(n3(a*27.),9.);
    if(id==7.) {
        vec3 c=mix(vec3(.029,.061,.337),vec3(.817,.053,.048),.72*f+.28*shine);
        c*=.27+.64*sat(n.y)+.83*rim+.32*band;
        c+=rose*(.33*veins+.31*band)*f;
        c+=vec3(.83,.313,.193)*(.031+rim+rib+.93*speckle);
        c+=vec3(.11,.621,.819)*rim*.76;
        c+=vec3(1.16,.225,.061)*sat(.86-l*.48);
        return c;
    }
    if(id==8.)return vec3(.891,.361,.179)*(.97+1.22*shine+rib)+mint*.19;
    if(id==9.)return vec3(8.,2.751,.19)*(.82+.71*shine);
    if(id==10.)return mix(rose,vec3(.417,.392,.835),sat(-.287*a.y))*(.26+rim+.59*f)+mint*band*.32;
    return mix(vec3(.735,.209,.415),mint,sat(-.287*a.y))*(.21+.72*f+band*1.11+.43*rim+.086*channel);
}
vec3 surface(vec3 p,vec3 n,vec3 d,float id,float t){
    if(id>=7.)return jelly(p,n,d,id);
    if(id==5.)return vec3(.048,.113,.025)*(.19+n3(p*3.71))*(.58+.26*p.y+.12*sin(83.*p.z+3.87*p.y));
    if(id==6.)return vec3(.071,.126,.174)*(.31+.79*n.y)+vec3(.177,.592,.663)*pow(sat(dot(reflect(d,n),sun)),4.1);
    vec2 v=planar(p,n);
    float f=f3(p*2.41);
    float caust=caustic(p);
    float occ=occlusion(p,n,.097);
    float light=sat(dot(n,sun));
    float shade=visibility(p+n*.041,sun,.032,8.1,16,8.);
    vec3 c;
    vec3 rock=mix(vec3(.061,.103,.143),vec3(.229,.381,.356),f);
    if(id==1.){
        float stripe=.51*sin(v.x*24.2+sin(v.y*.91)*7.8+n2(v)*4.8)+.52*n3(p*29.8);
        rock=vec3(.16,.351,.379)*(.63+.4*f+.17*stripe);
    }else if(id==3.)rock=vec3(.18,.165,.064)*(.37+1.2*f);
    else {
        vec3 j=cladding(v*1.47,t/res.y);
        rock*=j.x*(.49+.37*f);
        vec2 glyphUV=v*vec2(4.71,4.81);
        vec2 tile=fract(glyphUV)-.5;
        float circ=abs(length(tile)-.281);
        float slash=abs(abs(tile.x)-.177);
        float code=h2(glyphUV);
        float stroke=code<.51?circ:min(slash,abs(tile.y));
        float glyph=ramp(.061,.027,stroke)*ramp(.46,.36,max(abs(tile.x),abs(tile.y)))*step(.288,code);
        float lead=exp(-1.72*abs(p.y-12.76*T+1.1));
        float line=ramp(.087,.022,bar(v.x*.69));
        rock+=mint*(.74*glyph+.17*line)*(.49+2.14*lead)*ramp(.28,.71,j.x);
    }
    c=rock*(.29*occ+(.4+1.97*caust)*light*shade);
    float len=length(p-bell);
    c+=rose*rock*exp(-.496*len)*shine;
    return c;
}
vec3 water(vec3 o,vec3 d,float t){
    float h=.5+.5*d.y;
    vec3 c=mix(abyss,shallow,pow(sat(h),3.57));
    float g=pow(sat(dot(d,sun)),4.);
    float jitter=fract(52.982*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))));
    float skip=min(46.,t)/27.;
    float flux=.0;
    for(int i=0;i<27;++i){
        float dist=(float(i)+jitter)*skip;
        vec3 v=o+d*dist;
        vec2 q=v.xz-v.y*sun.xz/sun.y;
        float a=n3(vec3(q*.31,T*.661));
        float r=ramp(.46,.925,a);
        float shield=ramp(1.61,2.41,abs(repeatS(q.y+2.17,6.97)));
        flux+=skip*r*r*shield*exp(-.081*dist);
    }
    return c+vec3(.167,.749,.781)*flux*(.173+.36*g);
}
vec3 motes(vec3 o,vec3 d,float t){
    vec3 sum=vec3(0.);
    for(int i=0;i<10;++i){
        float k=float(i);
        float z=-10.7+k*2.13;
        float at=(z-o.z)/d.z;
        if(at<.38||at>t)continue;
        vec2 p=o.xy+at*d.xy;
        p+=vec2(.49*sin(T*2.4+z),-1.8*T);
        vec2 q=p*1.62;
        float h=h2(q+k*17.);
        vec2 v=fract(q)-.25-.5*vec2(h,h2(13.+q));
        float r=length(v);
        float s=exp(-r*(57.+21.*h))*ramp(.24,.035,r)*step(.649,h);
        sum+=s*vec3(.231,.674,.796)*exp(-.062*at);
    }
    return sum;
}
void main(){
    beat=T*TAU*3.26;
    stroke=pow(.5+.5*sin(beat),1.74);
    breath=.5+.5*sin(beat-.72);
    shine=.57+.43*sin(beat+.16);
    bell=vec3(-3.+5.62*T,3.49+3.31*T-.146*cos(beat),.86-.83*T);
    vec3 o=vec3(-.2+3.32*T,1.631+2.72*T,-11.42+5.43*T);
    vec3 d=aim(o,mix(vec3(-.61,3.61,.91),vec3(1.89,5.53,.18),T),.81-.097*T,-.091+.183*T,uv());
    vec2 hit=traceRay(o,d,.021,43.,189,.974,.000395);
    vec3 c=water(o,d,hit.x);
    if(hit.y>=0.) {
        vec3 p=o+d*hit.x;
        vec3 n=normalAt(p,.0011+hit.x*.00033);
        vec3 k=surface(p,n,d,hit.y,hit.x);
        vec3 trans=exp(-vec3(.171,.094,.081)*hit.x);
        if(hit.y>=7.)trans=exp(-vec3(.063,.047,.041)*hit.x);
        c=mix(c,k,trans);
    }
    c+=motes(o,d,hit.x);
    printLight(c*.916);
}
