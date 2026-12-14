// 13. The quicksilver in the long court pulls itself into a trefoil.
const vec3 lightDir=vec3(-.561,.643,.521);
const vec3 sunColor=vec3(2.06,1.011,.593);
const vec3 porcelain=vec3(.921,.886,.964);
const vec3 copper=vec3(.661,.223,.051);
const vec3 flood=vec3(.633,.329,.318);
const vec3 air=vec3(.926,.512,.428);
mat3 knot;
vec3 center;
float lift;
float split;
float angle;

float wave;

// The angle of a vertical section is a first guess. Project onto each of
// the two possible tangents, then resolve distance in the normal plane.
// This keeps a circular section even at the three tight inner bends.
float braidDistance(vec3 p, float t, float reach){
    for(int i=0;i<3;i++){
        float a=1.5*t+angle;
        float u=reach*cos(a),v=-reach*sin(a);
        float r=1.191+u;
        vec3 radial=vec3(cos(t),sin(t),.0);
        vec3 tangent=vec3(-radial.y,radial.x,.0);
        vec3 at=r*radial+v*Z;
        vec3 delta=at-p;
        vec3 velocity=r*tangent+1.5*(v*radial-u*Z);
        vec3 acceleration=3.*v*tangent-(r+2.25*u)*radial-2.25*v*Z;
        float scale=dot(velocity,velocity);
        float denom=max(.438*scale,scale+dot(acceleration,delta));
        t-=clamp(dot(delta,velocity)/denom,-.59,.59);
    }
    float a=1.5*t+angle;
    vec3 point=vec3((1.191+reach*cos(a))*vec2(cos(t),sin(t)),-reach*sin(a));
    return length(p-point);
}
float quicksilver(vec3 world){
    vec3 p=knot*(world-center);
    float r=length(p.xy);
    float theta=atan(p.y,p.x);
    float reach=.671*split;
    float thickness=.312-.106*split;
    float bound=length(vec2(r-1.191,p.z))-reach-thickness;
    if(bound>.36||reach<.00001)return bound;
    float strand=min(braidDistance(p,theta,reach),braidDistance(p,theta,-reach))-thickness;
    return strand*.843;
}
vec2 arcade(vec3 p){
    p.x=abs(p.x);
    float bound=max(2.663-p.x,abs(p.z-7.)-27.);
    if(bound>.94)return vec2(bound*.88,1.);
    float k=clamp(floor(p.z/1.61+.5),-12.,20.);
    float z=p.z-1.61*k;
    float y=clamp(p.y,.0,9.7);
    float axis=4.164+.051*sq(y-3.61)-.947*ramp(5.,9.,y);
    float width=.203+.17*ramp(2.,.0,y)+.661*ramp(4.,9.1,y);
    vec2 pillar=vec2(p.x-axis,z);
    vec2 crossSection=vec2(width,.171+.34*ramp(3.71,8.94,y));
    float pillarD=box2(pillar,crossSection)-.046;
    vec2 m=vec2(.79*max(pillarD,p.y-9.2),1.);
    m=nearer(m,vec2(.78*max(box2(pillar+vec2(width+.039,.0),vec2(.021,.064)),p.y-9.2),2.));
    vec3 foot=vec3(p.x-4.817,y-.241,z);
    m=nearer(m,vec2(bevel(foot,vec3(.597,.241,.354),.049),2.));
    m=nearer(m,vec2(bevel(foot+vec3(.0,.169,.0),vec3(.692,.073,.431),.034),3.));
    m=nearer(m,vec2(bevel(foot-vec3(.0,.211,.0),vec3(.647,.051,.395),.024),1.));
    m=nearer(m,vec2(bevel(foot+vec3(.0,.047,.0),vec3(.613,.015,.371),.011),1.));
    float depth=length(vec2(p.x-5.981,p.y-3.471));
    vec2 halfArc=vec2(depth-2.714,z-.303);
    float frieze=max(box2(halfArc,vec2(.116,.062)),p.x-5.98);
    m=nearer(m,vec2(frieze,1.));
    m=nearer(m,vec2(box2(vec2(p.x-5.812,p.y-.216),vec2(.731,.316)),1.));
    m=nearer(m,vec2(box2(vec2(p.x-5.937,p.y-6.163),vec2(.723,.278)),2.));
    m=nearer(m,vec2(box(vec3(p.x-7.771,p.y-3.713,z),vec3(.55,4.14,.633)),3.));
    return m;
}
vec2 field(vec3 p){
    p.y=abs(p.y);
    vec2 m=arcade(p);
    float bound=length(p-center)-2.231;
    if(bound<m.x+.032){
        float value=bound>.376?bound:quicksilver(p);
        m=nearer(m,vec2(value,4.));
    }
    return m;
}
vec3 sky(vec3 d){
    float h=sat(d.y);
    vec3 c=mix(air,vec3(.023,.094,.346),ramp(.015,.617,h));
    vec3 q=vec3(d.xz/(h+.061)*1.44+vec2(.217,0.)*T,2.261);
    float cloud=ramp(.43,.704,f5(q+1.31*f3(q*.691)));
    c=mix(c,vec3(1.162,.643,.767),cloud*.816);
    vec3 sunDir=normalize(vec3(.061,.233,1.));
    float sun=dot(d,sunDir);
    c+=sunColor*(.316*pow(sat(sun),11.)+2.71*ramp(.9929,.9938,sun));
    c+=vec3(.77,.586,.64)*pow(sat(dot(d,lightDir)),46.);
    return c;
}
vec3 plaster(vec3 p,vec3 n,vec3 d,float t,float id){
    float grain=f3(p*vec3(8.68,1.964,7.141));
    float texture=.876+.246*grain;
    vec3 albedo=id==1.?porcelain:id==2.?copper:vec3(.221,.066,.085);
    float vis=visibility(p+n*.026,lightDir,.027,13.,23,7.);
    float ao=occlusion(p,n,.12);
    float face=sat(dot(n,lightDir));
    
    float line=abs(fract(p.y*1.746)-.5);
    if(id==1.)texture*=.817+.183*ramp(.001,.019,line);
    vec3 warm=vec3(.231,.264,.422)*(.75+.25*n.y);
    vec3 c=albedo*texture*(warm*ao+sunColor*face*vis);
    float fresnel=pow(1.-sat(-dot(n,d)),4.);
    if(id==2.)c+=sky(reflect(d,n))*vec3(.786,.293,.156)*(.174+.823*fresnel);
    c+=vec3(.316,.188,.218)*fresnel*ao;
    c+=vec3(.167,.036,.004)*ramp(1.271,.0,p.y);
    return mix(c,air,1.-exp(-.011*t-.000512*t*t));
}
// Two bounce limit. The gallery appears both on the liquid strand and the pool.
vec3 firstReflection(vec3 o,vec3 d){
    float stop=57.;
    vec2 hit=traceRay(o,d,.017,stop,74,.985,.000714);
    if(hit.y<.0){
        if(d.y>=.0)return sky(d);
        return sky(d*vec3(1,-1,1))*vec3(.42,.42,.61);
    }
    vec3 p=o+d*hit.x;
        vec3 n=normalAt(p,.0024+.00065*hit.x);
    if(p.y<0.){p.y=-p.y;n.y=-n.y;d.y=-d.y;}
    if(hit.y==4.){
        vec3 rr=reflect(d,n);
        return sky(rr)*vec3(.313,.347,.421)*(.116+.884*ramp(.741,.269,abs(rr.x)));
    }
    float front=sat(dot(n,lightDir));
    vec3 bronze=hit.y==2.?copper:hit.y==1.?porcelain:vec3(.044,.016,.087);
    return bronze*(vec3(.062,.078,.164)+sunColor*front);
}
vec3 surface(vec3 o,vec3 d,vec2 hit){
    if(hit.y<.0)return sky(d);
    vec3 p=o+d*hit.x;
    vec3 n=normalAt(p,.00134+.000151*hit.x);
    if(hit.y!=4.)return plaster(p,n,d,hit.x,hit.y);
    vec3 r=reflect(d,n);
    vec3 env=firstReflection(p+.015*n,r);
    float f=1.-sat(-dot(n,d));
    float film=.5+.5*sin(11.*f+2.41*f3(p*2.61));
    vec3 tint=mix(vec3(.714,.786,.962),vec3(.931,.782,.704),film*.647);
    vec3 c=env*tint*.919;
    c+=pow(sat(dot(lightDir,r)),201.)*sunColor*3.61;
    c+=vec3(.41,.26,.263)*pow(f,5.);
    return c;
}
vec3 water(vec3 p,vec3 d,float depth){
    float r=length(p.xz);
    vec2 v=p.xz/max(.001,r);
    vec3 noise=nV(vec3(p.xz*3.816,1.32*T));
    float h=(r-1.191)-wave;
    float ripple=cos(h*28.)*exp(-1.77*abs(h))*.084+sin(h*9.)*exp(-.263*abs(h))*.036;
    float fine=sin(31.*r+T*8.1)*.0061;
    vec2 slope=v*(ripple+fine)+.017*(noise.xy-.5);
    vec3 n=normalize(vec3(slope.x,1.,slope.y));
    vec3 b=reflect(d,n);
    b.y=max(.001,b.y);
    vec3 o=p+.003*Y;
    vec2 hit=traceRay(o,b,.007,53.,123,.962,.00043);
    vec3 c=surface(o,b,hit);
    float f=.562+.41*pow(1.-sat(-dot(n,d)),4.);
    c=mix(vec3(.133,.076,.116),c,f);
    c*=.673+.327*ramp(.2,2.36,abs(r-1.191)+lift);
    float crest=abs(ripple);
    c+=(.814+.431*noise.z)*vec3(.784,.421,.318)*crest;
    return c;
}
void main(){
    lift=ramp(.015,.604,T);
    split=ramp(.218,.84,T);
    angle=.83+1.113*T+.173*sin(6.24*T);
    wave=.16+6.15*T;
    center=vec3(.0,.382+2.171*lift+.129*sin(T*7.41),.0);
    float tilt=1.17-1.391*lift-.216*sin(T*5.021);
    mat2 a=rot(tilt),b=rot(.324-.67*T+.173*sin(T*TAU)),c=rot(1.351*T);
    knot=mat3(vec3(c[0],0.),vec3(c[1],0.),Z)*
    mat3(X,vec3(.0,a[0]),vec3(.0,a[1]))*
    mat3(vec3(b[0].x,.0,b[0].y),Y,vec3(b[1].x,.0,b[1].y));
    vec3 o=vec3(-1.671+3.717*T,1.873+.691*sin(T*5.29),-5.217-1.777*T);
    vec3 target=center-Y*(.083+.244*lift);
    vec3 d=aim(o,target,1.061,.0,uv());
    float stop=d.y<-.001?min(63.,-o.y/d.y):63.;
    vec2 hit=traceRay(o,d,.01,stop,145,.976,.000215);
    vec3 color;
    if(hit.y<.0&&stop<63.)color=water(o+stop*d,d,stop);
    else color=surface(o,d,hit);
    printLight(color);
}
