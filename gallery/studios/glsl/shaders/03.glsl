// 03. The sun house. At the equinox a single flower parts its corolla.
const vec3 sun=vec3(-.813,.499,.300);
const vec3 solar=vec3(2.31,1.93,.94);
const vec3 smoke=vec3(.022,.066,.066);
const vec3 gold=vec3(1.,.497,.084);
float open1,open2,open3,heart,turn;
vec3 hub;
vec3 foil(vec3 p, float ang,float count,float offset,float root,float bend) {
    vec3 q=p-hub;
    q.xz=spokes(rot(turn+offset)*q.xz,count);
    q.x-=root;
    q.xy=rot(ang)*q.xy;
    q.x+=sq(clamp(q.y,0.,2.23)-.84)*bend;
    return q;
}
float petal(vec3 p, float lengthP,float width) {
    float a=p.y/lengthP;
    float h=abs(a-.5)-.5;
    float b=clamp(a,0.,1.);
    float w=width*(.03+.97*pow(max(0.,sin(b*PI)),.75)*(.66+.68*b));
    float outer=lengthP>2.25?1.:0.;
    float mid=(lengthP>1.9 && lengthP<2.25)?1.:0.;
    float theta=outer>0.?open1:(mid>0.?open2:open3);
    float span=outer>0.?.284:(mid>0.?.346:.431);
    float base=outer>0.?.44:(mid>0.?.27:.19);
    w=min(w,(base+sin(theta)*p.y)*span+.009);
    float d=max(abs(p.z)-w,h*lengthP);
    p.x-=.26*abs(p.z);
    float section=abs(p.x)-.025-.024*sat(1.-abs(p.z)/max(w,.02));
    return max(d*.73,section)*.81;
}
vec2 bloom(vec3 p) {
    vec3 q=p-hub;
    float bound=length(q-vec3(0.,.16,0.))-3.32;
    if(bound>.12)return vec2(bound,10.);
    vec2 a=vec2(petal(foil(p,open1,11.,.29,.44,.19),2.36,.628),10.);
    a=nearer(a,vec2(petal(foil(p,open2,9.,-.5,.27,.126),2.1,.58),11.));
    a=nearer(a,vec2(petal(foil(p,open3,7.,.17,.186,.144),1.62,.43),12.));
    q.xz=spokes(rot(turn)*q.xz,13.);
    q.xy=rot(.24+heart*.43)*q.xy;
    a=nearer(a,vec2(rod(q,vec3(.036,0.,0.),vec3(.154,1.09,0.),.026),13.));
    a=nearer(a,vec2(length(q-vec3(.154,1.09,0.))-.084,14.));
    return nearer(a,vec2(length(p-hub-.23*Y)-.406,14.));
}
vec2 nave(vec3 p){
    vec3 a=vec3(abs(p.x)-5.29,p.y,repeatS(p.z,5.16));
    vec2 m=vec2(length(a.xz)-.532,1.);
    m=nearer(m,vec2(length(abs(a.xz)-vec2(.44,.39))-.214,2.));
    float plinth=max(length(a.xz)-.864,abs(a.y-.59)-.46);
    plinth=min(plinth,max(length(a.xz)-.978,abs(a.y-.24)-.18));
    plinth=min(plinth,max(length(a.xz)-.881,abs(a.y-7.54)-.22));
    plinth=min(plinth,max(length(a.xz)-.741,abs(a.y-7.05)-.111));
    m=nearer(m,vec2(plinth,3.));
    // Coiling vines follow the column shafts.
    float angle=p.y*1.32+sin(p.y*1.31)*.31+floor(p.z/5.16+.5)*2.20;
    vec2 twist=rot(angle)*a.xz;
    vec2 stem=twist-vec2(.76,0.);
    float ivy=length(stem)-.044;
    float leaf=length(vec3(twist-vec2(.87,.047),repeatS(p.y,.34))*vec3(.66,.72,1.23))-.119;
    m=nearer(m,vec2(max(min(ivy,leaf),p.y-7.72)*.53,8.));
    plinth=min(plinth,cylinder(a-vec3(0.,1.12,0.),.75,.083));
    plinth=min(plinth,cylinder(a-vec3(0.,6.83,0.),.754,.074));
    m=nearer(m,vec2(plinth,3.));
    float r=length(vec2(abs(p.x)+1.76,max(p.y-6.8,0.)));
    float vault=box2(vec2(r-7.15,a.z),vec2(.387,.38));
    vault=max(vault,6.8-p.y);
    m=nearer(m,vec2(vault,1.));
    float wire=box2(vec2(r-6.81,a.z),vec2(.125,.117));
    wire=max(wire,6.8-p.y);
    m=nearer(m,vec2(wire,2.));
    vec3 w=vec3(abs(p.x)-6.91,p.y,a.z);
    float arch=length(vec2(abs(w.z)+.68,max(w.y-5.91,0.)));
    float wall=max(abs(w.x)-.49,2.86-arch);
    m=nearer(m,vec2(wall,1.));
    m=nearer(m,vec2(max(abs(w.x)-.57,abs(arch-2.88)-.11),2.));
    m=nearer(m,vec2(max(abs(w.x),max(.27-w.y,w.y-8.88))-.055,5.));
    float leadwork=max(abs(w.x)-.293,abs(length(vec2(w.z,w.y-5.93))-2.11)-.055);
    leadwork=min(leadwork,box(vec3(w.x,w.y-2.55,repeatN(w.z,.87,2.)),vec3(.239,1.38,.051)));
    m=nearer(m,vec2(leadwork,2.));
    m=nearer(m,vec2(box(w-vec3(0.,.47,0.),vec3(.91,.84,2.58)),3.));
    m=nearer(m,vec2(max(7.62-r,7.13-p.y),6.));
    m=nearer(m,vec2(27.9-p.z,7.));
    return m;
}
vec2 field(vec3 p){
    vec2 m=nave(p);
    m=nearer(m,bloom(p));
    float r=length(p.xz);
    float pl=max(r-1.734,p.y-.164);
    pl=min(pl,max(r-1.426,p.y-.363));
    pl=min(pl,max(r-1.11,p.y-.51));
    pl=min(pl,max(r-.735,p.y-1.331));
    pl=min(pl,max(r-.49,p.y-1.71));
    m=nearer(m,vec2(pl,3.));
    vec3 q=p;
    q.xz=spokes(rot(q.y*1.67)*q.xz,6.);
    q.x-=.32+.26*cos(q.y*2.983-2.);
    m=nearer(m,vec2(max(length(q.xz)-.079,p.y-2.98)*.74,2.));
    m=nearer(m,vec2(max(abs(r-1.428)-.015,abs(p.y-.362)-.025),4.));
    return m;
}
// The same circular leadwork feeds direct light and the haze.
float panes(vec2 v){
    float l=length(v);
    float ring=min(abs(l-1.741),abs(l-1.952));
    vec2 k=spokes(v,12.);
    float pet=abs(length((k-vec2(1.15,0.))*vec2(.39,1.))-.249);
    float ray=max(abs(k.y)-.034,1.73-l);
    return ramp(.028,.052,min(min(ring,pet),min(abs(l-.349),ray+.05)));
}
vec3 glass(vec2 p) {
    vec2 q=vec2(repeatS(p.x,5.16),p.y);
    vec2 rose=q-vec2(0.,5.93);
    float radius=length(rose);
    float lead=panes(rose);
    float f=f3(vec3(q*2.64,4.87));
    float g=bar(radius*.814);
    vec3 c=mix(vec3(.003,.046,.093),vec3(.014,.624,.511),ramp(.34,.866,f));
    c+=vec3(.012,.085,.194)*step(.52,h2(rot(.785)*q*3.17));
    if(radius<1.79)c=mix(vec3(.03,.105,.319),vec3(.006,.555,.418),ramp(.16,.425,g));
    vec2 k=spokes(rose,12.);
    if(length((k-vec2(1.15,0.))*vec2(.39,1.))<.249)c=mix(vec3(.944,.29,.038),vec3(.92,.836,.291),f);
    if(radius<.34)c=vec3(.995,.86,.61);
    float lattice=ramp(.015,.123,edge2(rot(.785)*q*3.17));
    c*=lead*(.075+.925*lattice)*(.21+.76*f);
    return c;
}
vec2 floorPattern(vec3 p) {
    vec2 v=rot(.785)*p.xz;
    float r=length(p.xz);
    float brass=ramp(.047,.023,abs(abs(p.x)-3.94));
    brass+=ramp(.041,.013,abs(repeatS(r-1.81,2.182)))*ramp(6.4,4.3,r);
    brass+=ramp(.022,.01,edge2(v*.79));
    return vec2(brass,h2(v*.79));
}
vec3 material(vec3 p,vec3 n,vec3 d,float id, float t,bool fast) {
    if(id==5.)return glass(p.zy)*(p.x<0.?3.5:1.26);
    if(id==6.)return glass(vec2(p.z,p.x+5.93))*.347;
    if(id==7.)return glass(vec2(p.x,p.y))*.48;
    float fall=length(p-hub);
    float rough=f3(p*4.22);
    float vis=fast?.61:visibility(p+n*.024,sun,.026,max(0.,(p.x+6.61)/.813),20,13.);
    vec3 win=p+sun*((p.x+6.77)/.813);
    float sunPatch=ramp(2.98,1.99,abs(repeatS(win.z,5.16)))*pulse(1.15,1.74,7.86,8.51,win.y);
    vis*=sunPatch;
    float nv=sat(-dot(n,d));
    vec3 h=normalize(sun-d);
    float ao=fast?.74:occlusion(p,n,.071);
    vec3 c;
    if(id>=10.){
        if(id>=14.)return vec3(3.1,1.138,.037)*(.8+heart);
        if(id>=13.)return vec3(1.51,.513,.081);
        vec3 u=id==10.?foil(p,open1,11.,.29,.44,.19):id==11.?foil(p,open2,9.,-.5,.27,.126):foil(p,open3,7.,.17,.186,.144);
        float fibre=(.5+.5*sin(102.*u.z+7.*u.y+rough*2.7))*.16;
        float rim=ramp(.031,.004,abs(u.z));
        float dist=fall/2.38;
        float tone=sat(.47+.36*(id-11.)+.31*u.y-.57*dist+fibre);
        vec3 petalColor=mix(vec3(.263,.002,.008),vec3(1.04,.092,.034),tone);
        petalColor+=vec3(.68,.23,.04)*pow(1.-nv,2.);
        float veins=sin(80.*u.z-13.*u.y+sin(u.z*7.)*4.7);
        petalColor*=.84+.16*veins;
        petalColor+=vec3(.67,.293,.031)*rim;
        c=petalColor*(.122+.83*ao+.78*vis*abs(dot(n,sun))+.17*rough);
        c+=vec3(1.,.397,.023)*(.024+.99*heart)*exp(-1.268*fall);
        c+=vec3(1.21,.732,.23)*pow(sat(dot(h,n)),24.)*vis;
        return c;
    }
    float m=f3(vec3(p.x*1.3,p.y*.65,p.z*1.3)+nV(p*1.568)*.64);
    float vein=ramp(.047,.002,abs(m-.48));
    vec3 albedo=mix(vec3(.049,.126,.12),vec3(.306,.42,.276),m)*(.84+.22*rough-.33*vein);
    if(id==2.||id==4.)albedo=vec3(.674,.319,.059)*(.53+.66*rough);
    if(id==3.)albedo=vec3(.044,.104,.076)*(.52+rough*1.18+.71*vein);
    if(id==8.)albedo=vec3(.061,.21,.017)*(.4+1.26*rough);
    if(id==0.){
        vec2 decor=floorPattern(p);
        albedo=mix(vec3(.054,.109,.084)*(.77+.36*decor.y-.17*vein),vec3(.893,.602,.192),sat(decor.x));
    }
    float facing=sat(dot(n,sun));
    c=albedo*(vec3(.114,.232,.159)*ao+solar*vis*(.075+facing))*(.62+.49*rough);
    c+=solar*vis*(.028+pow(1.-nv,3.))*pow(sat(dot(n,h)),36.);
    c+=gold*albedo*(.29+.82*heart)*exp(-.491*fall);
    c+=smoke*.11*ao*(.9+.7*n.y);
    if(id==4.)c+=gold*heart*1.41;
    return c;
}
vec3 viewRoom(vec3 o,vec3 d,float far,bool fast, out float hitT) {
    vec2 m=traceRay(o,d,.025,far,fast?92:172,.99,fast?.00091:.00046);
    hitT=m.x;
    if(m.y<0.)return smoke*.58;
    vec3 p=o+d*m.x,n=normalAt(p,.00183+.00028*m.x);
    vec3 c=material(p,n,d,m.y,m.x,fast);
    return mix(c,smoke*.71,1.-exp(-.028*m.x));
}
vec3 shafts(vec3 o,vec3 d,float end) {
    float noise=fract(52.982*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))));
    vec3 sum=vec3(0.);
    float bound=min(end,27.);
    float skip=bound/42.;
    for(int i=0;i<42;i++) {
        vec3 p=o+d*((float(i)+noise)*skip);
        vec3 w=p+sun*((p.x+6.85)/.813);
        vec2 q=vec2(repeatS(w.z,5.16),w.y);
        float trans=ramp(1.67,1.37,abs(q.x))*pulse(1.17,1.72,7.76,8.51,q.y);
        trans*=ramp(.09,.54,abs(q.y-4.026));
        trans*=ramp(.04,.22,abs(q.x+.36));
        float blade=length(q-vec2(0.,5.93));
        float muntin=ramp(.036,.127,bar(q.x*1.74+q.y*.13));
        float vapour=quick(p*.51-vec3(.73*T,.26*T,.33*T));
        vec3 tint=mix(vec3(.27,.82,.31),vec3(1.,.78,.335),ramp(2.11,1.31,blade));
        sum+=trans*muntin*(.44+.96*vapour)*tint*skip*exp(-.054*float(i));
    }
    return sum;
}
vec3 pollen(vec3 o,vec3 d,float t){
    vec3 pass=vec3(0.);
    for(int i=0;i<8;i++) {
        float z=float(i)*2.03-12.17;
        float at=(z-o.z)/d.z;
        if(at<=0.||at>=t)continue;
        vec3 p=o+d*at;
        vec2 tex=p.xy*.91+vec2(.33*sin(T*4.+z+p.y*.6),-T*1.31);
        vec2 id=floor(tex);
        float a=h2(id+z*31.),b=h2(id*17.+z*7.);
        vec2 v=fract(tex)-.27-.49*vec2(a,b);
        float peak=exp(-length(v)*(57.+31.*a))*step(.458,b);
        pass+=peak*(.24+.86*a)*(1.+.69*sin(T*8.61+z+b*24.))*vec3(1.,.829,.357);
    }
        for(int j=0;j<4;j++){
        float z=1.35-.64*float(j);
        float at=(z-o.z)/d.z;
        if(at<=0.||at>=t)continue;
        vec3 p=o+d*at-hub;
        vec2 w=p.xy;
        w.x+=.64*sin(.5*w.y+T*5.3+z*2.);
        w.y-=heart*(3.41+.87*z);
        vec2 u=w*2.65;
        float k=h2(u+12.*z);
        float radius=length(fract(u)-.255-.49*vec2(k,h2(u+7.398*z)));
        float cloud=exp(-dot(w,w)*.42)*step(.52,k)*heart;
        pass+=vec3(3.62,1.01,.04)*exp(-radius*23.)*cloud*ramp(.247,.128,radius);
    }
    return pass;
}
void main(){
    open1=.21+1.57*ramp(.06,.71,T);
    open2=.16+1.09*ramp(.17,.78,T);
    open3=.12+.73*ramp(.31,.922,T);
    turn=-.31+.473*T;
    heart=ramp(.33,.827,T);
    hub=vec3(0.,2.461+.44*heart+.071*sin(T*7.72),0.);
    vec3 o=vec3(-3.84+5.68*T,1.23+2.29*T+5.39*ramp(.365,1.18,T),-13.7+9.66*T);
    vec3 d=aim(o,vec3(-.26+.38*T,4.05-.81*T,0.),.72+.054*T,.027-.036*T,uv());
    float end=d.y<-.001?min(42.,plane(o,d,0.)):42.;
    float at;vec3 c=viewRoom(o,d,end,false,at);
    if(at==end&&end<42.){
        vec3 p=o+d*at;
        vec3 n=normalize(Y+.018*(nV(p*1.89)-.5));
        float refl;
        vec3 mirror=viewRoom(p+n*.022,reflect(d,n),36.,true,refl);
        c=material(p,Y,d,0.,at,false);
        c+=mirror*(.249+.64*pow(1.-sat(-d.y),3.));
        c=mix(c,smoke*.71,1.-exp(-.033*at));
    }
    c+=shafts(o,d,at)*(.014+.014*heart);
    c+=pollen(o,d,at);
    printLight(c*1.038);
}
