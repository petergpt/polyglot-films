// 09. A red lacquer ball transfers its weight from the steps to the wall.
const float run=1.5,drop=.72,radius=.691,apron=.639;
const vec3 sunlight=vec3(-.491,.628,-.603);
const vec3 scarlet=vec3(.912,.009,.013);
const vec3 limestone=vec3(.793,.728,.603);
vec3 marble;
float heading;
vec2 steps(vec3 p) {
    float idx=clamp(floor(-p.x/run+.5),.0,10.);
    vec3 q=p-vec3(-idx*run,idx*drop,0.);
    float tread=bevel(q+vec3(.0,.194,.0),vec3(.752,.191,1.31),.028);
    // Use the underside as a conservative bound across the riser.
    float support=box(q+vec3(.0,.681,.0),vec3(.746,.399,.921));
    vec2 m=vec2(tread,1.);
    m=nearer(m,vec2(support,2.));
    float stripe=box(vec3(q.x,q.y,abs(q.z)-1.291),vec3(.694,.029,.046));
    m=nearer(m,vec2(stripe,3.));
    float spine=rod(p,vec3(-15.,6.21,.0),vec3(.0,-.99,.0),.43);
    m=nearer(m,vec2(spine,3.));
    // Intervals on both sides of a cell boundary constrain the safe step length.
    float next=clamp(idx+(q.x<.0?1.:-1.),0.,10.);
    vec3 a=p-vec3(-next*run,next*drop,0.);
    m=nearer(m,vec2(bevel(a+vec3(.0,.194,.0),vec3(.752,.191,1.31),.028),1.));
    m=nearer(m,vec2(box(a+vec3(.0,.681,.0),vec3(.746,.399,.921)),2.));
    return m;
}
vec2 loggia(vec3 p) {
    vec3 q=p;
    q.z-=6.4;
    q.x=repeatS(q.x,7.791);
    q.y=repeatS(q.y-2.15,8.311);

    float c=length(vec2(q.x,max(.0,q.y-.773)));
    float empty=max(c-2.84,-q.y-3.47);
    vec2 m=vec2(max(abs(q.z)-.971,-empty),1.);
    m=nearer(m,vec2(max(abs(q.z)-1.177,abs(empty)-.144),2.));
    m=nearer(m,vec2(box(q-vec3(.0,-3.69,.0),vec3(3.927,.132,1.379)),3.));
    vec3 pillar=vec3(abs(q.x)-3.47,q.y,q.z+1.11);
    m=nearer(m,vec2(box(pillar,vec3(.246,4.23,.352)),1.));
    m=nearer(m,vec2(box(pillar-vec3(0.,.782,.0),vec3(.394,.124,.421)),3.));
    m=nearer(m,vec2(box(pillar+vec3(.0,3.129,.0),vec3(.457,.317,.424)),2.));
    return m;
}
vec2 hall(vec3 p) {
    vec2 m=steps(p+apron*X);
    m=nearer(m,steps(vec3(p.y-radius-10.*run-apron,radius-p.x+10.*drop,p.z)));
    m=nearer(m,vec2(bevel(p-vec3(.0,-.197,.0),vec3(.719,.193,1.31),.028),1.));
    m=nearer(m,vec2(bevel(p-vec3(radius+.194,.719,.0),vec3(.194,.726,1.31),.028),1.));
    m=nearer(m,loggia(p));
    vec3 a=p-vec3(-2.86,1.64,15.83);
    a.xy=rot(-1.571)*a.xy;
    m=nearer(m,loggia(a));
    vec3 q=vec3(repeatS(p.x+2.56,9.94),repeatS(p.y+.69,10.73),p.z-13.41);
    float diag=(q.y-.614*q.x)*.851;
    float bridge=max(abs(diag)-.184,max(abs(q.z)-1.634,abs(q.x)-4.316));
    m=nearer(m,vec2(bridge,3.));
    // Remote piers and an inverted loggia below the flight.
    vec3 b=vec3(p.x,p.z+2.26,-p.y);
    m=nearer(m,loggia(b));
    vec3 u=p;
    u.x=repeatS(p.x,12.72);
    m=nearer(m,vec2(box(u-vec3(.0,.0,31.31),vec3(3.63,31.8,1.351)),2.));
    return m;
}
vec2 field(vec3 p) {
    return nearer(hall(p),vec2(length(p-marble)-radius,4.));
}
vec3 emptyRoom(vec3 d){
    return mix(vec3(.388,.384,.371),vec3(.87,.85,.791),sat(.58+.42*d.y));
}
vec3 chamber(vec3 p,vec3 n,vec3 d,float t,float id,bool cheap){
    float sun=sat(dot(n,sunlight));
    float vis=cheap?1.:visibility(p+n*.024,sunlight,.031,28.,37,11.);
    float ao=cheap?.77:occlusion(p,n,.108);
    vec3 v=p*1.91;
    float rough=f3(v)+.12*(n3(37.*p)-.5);
    vec3 col=limestone*(.719+.467*rough);
    if(id==2.)col*=.39;
    if(id==3.)col=vec3(.039,.033,.027)*(.73+.64*rough);
    vec2 tile=planar(p,n);
    float seam=ramp(.012,.001,edge2(tile*vec2(.62,.845)));
    col*=1.-.319*seam;
    vec3 light=vec3(.13,.143,.156)*(.341+.7*sat(dot(n,normalize(vec3(-.376,.744,-.42)))))+.062;
    vec3 c=col*(light*ao+vec3(1.3,1.23,1.049)*sun*vis);
    vec3 k=marble-p;
    float near=length(k);
    c+=scarlet*col*.51*exp(-2.09*max(0.,near-radius))*sat(dot(n,normalize(k)));
    float contact=ramp(radius+.089,radius+.441,near);
    c*=.31+.69*contact;
    c+=vec3(.091,.083,.061)*pow(sat(dot(reflect(d,n),sunlight)),24.)*vis;
    return c;
}
vec3 lacquer(vec3 p,vec3 d,vec3 n) {
    float f=pow(1.-sat(-dot(n,d)),3.41);
    vec3 R=reflect(d,n);
    vec3 q=p+n*.014;
    vec2 hit=traceRay(q,R,.011,27.,92,.891,.0015);
    vec3 reflection=emptyRoom(R);
    if(hit.y>=0.&&hit.y<4.){
        vec3 v=q+R*hit.x;
        reflection=chamber(v,normalAt(v,.0061),R,hit.x,hit.y,true);
    }
    vec3 c=scarlet*(.218+.731*sat(dot(sunlight,n))+.324*sat(n.y));
    c*=.31+.69*ramp(-.961,-.303,dot(n,vec3(-sin(heading),cos(heading),.0)));
    c+=reflection*(.061+.816*f);
    c+=vec3(1.4,1.31,1.12)*pow(sat(dot(R,normalize(vec3(-.826,1.31,-.89)))),77.);
    c+=vec3(.917,.72,.673)*pow(sat(dot(R,sunlight)),117.);
    return c;
}
vec3 sightline(float u) {
    float a=min(10.,2.+u*16.972),b=max(.0,8.-(1.-u)*16.972);
    return a>=10.?vec3(drop*b,radius+run*b+apron*sat(b),.0):
        vec3((a-10.)*run-apron*sat(10.-a),radius+drop*(10.-a),.0);
}
void main(){
    float s=T;
    float flightA=min(10.,2.+s*16.972);
    float flightB=max(.0,8.-(1.-s)*16.972);
    float phase=fract(flightA+flightB);
    float bounce=(3.86+((flightB>.0&&flightB<1.)?1.61:.0))*phase*(1.-phase);
    bool turn=flightA>=10.;
    marble=turn?vec3(drop*flightB-bounce,radius+run*flightB+apron*sat(flightB),.0):vec3((flightA-10.)*run-apron*sat(10.-flightA),radius+drop*(10.-flightA)+bounce,.0);
    heading=1.570796*ramp(.358,.646,T);
    vec3 target=vec3(0.);
    for(int i=-5;i<=5;i++)target+=sightline(T+.009*float(i))/11.;
    float back=11.4-4.31*sin(T*PI);
    vec2 offset=rot(heading)*vec2(3.2*sin(T*5.78-1.42),3.32);
    vec3 o=target+vec3(offset,-back);
    vec3 d=aim(o,target+.22*vec3(-sin(heading),cos(heading),0.),.829+.071*sin(T*PI),heading,uv());
    vec2 hit=traceRay(o,d,.021,54.,209,.926,.00031);
    vec3 c=emptyRoom(d);
    if(hit.y>=0.){
        vec3 p=o+d*hit.x;
        vec3 n=normalAt(p,.00131+.00021*hit.x);
        if(hit.y==4.)c=lacquer(p,d,normalize(p-marble));
        else{
            c=chamber(p,n,d,hit.x,hit.y,false);
            c=mix(c,limestone*.753,1.-exp(-.023*max(0.,hit.x-11.)));
        }
    }
    printLight(c*.872);
}
