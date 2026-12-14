// 14. The observatory wakes. The optical axis swings independently of the
// lids and the drive train. All light on the cornea is generated here.
const vec3 gold=vec3(.826,.391,.097);
const vec3 brass=vec3(.417,.178,.059);
const vec3 brass2=vec3(.791,.548,.271);
const vec3 oxide=vec3(.041,.096,.091);
const vec3 steel=vec3(.097,.084,.074);
const vec3 obsidian=vec3(.017,.023,.031);
const vec3 burn=vec3(.049,.641,.728);
const vec3 lamp=vec3(-.524,.674,-.521);
float lid,awakens,power,rotation,pupil,focus;
mat3 gaze;

float gear(vec3 p,float radius,float teeth,float angle,float w){
    vec2 q=spokes(rot(-angle)*p.xy,teeth);
    q.x-=radius;
    float b=.048-.22*q.x;
    return .95*bevel(vec3(q,p.z),vec3(.064,b,w),.009);
}
vec2 axle(vec3 p) {
    float r=length(p.xy);
    vec2 m=vec2(cylinder(p.xzy,.228,.29),3.);
    m=nearer(m,vec2(cylinder(p.xzy+vec3(.0,.283,.0),.197,.062),2.));
    m=nearer(m,vec2(cylinder(p.xzy+vec3(.0,.349,.0),.121,.038),4.));
    m=nearer(m,vec2(torus(p+Z*.338,.142,.017),5.));
    vec3 key=p+Z*.393;
    key.xy=rot(rotation*.8)*key.xy;
    m=nearer(m,vec2(box(key,vec3(.076,.014,.012)),3.));
    return m;
}
// At the pitch circle the 48-tooth crown turns half as fast as a pinion.
vec2 pinion(vec3 p){
    float r=length(p.xy);
    if(r>1.037)return vec2(r-.883,2.);
    float a=PI/24.-2.*rotation;
    vec2 m=vec2(gear(p,.81,24.,a,.097),2.);
    m=nearer(m,vec2(ring(p,.684,.083,.117),2.));
    m=nearer(m,vec2(torus(p+Z*.116,.711,.028),5.));
    m=nearer(m,vec2(ring(p+Z*.118,.619,.028,.033),3.));
    vec3 v=p;
    v.xy=spokes(rot(-a)*p.xy,6.);
    m=nearer(m,vec2(bevel(v-vec3(.413,.0,.0),vec3(.223,.071,.062),.028),2.));
    m=nearer(m,vec2(box(v-vec3(.413,.0,-.064),vec3(.187,.011,.014)),5.));
    m=nearer(m,vec2(ring(p,.274,.054,.097),5.));
    m=nearer(m,axle(p));
    return m;
}
vec2 shutters(vec3 p) {
    float r=length(p);
    vec3 q=p;
    q.y=abs(q.y);
    q.yz=rot(-lid)*q.yz;
    float slice=-q.y;
    float plate=max(max(abs(r-1.23)-.051,slice),p.z-.04);
    vec2 m=vec2(plate,7.);
    m=nearer(m,vec2(max(max(abs(r-1.281)-.034,abs(q.y-.042)-.039),p.z-.05),5.));
    m=nearer(m,vec2(max(max(abs(r-1.289)-.018,abs(q.y-.151)-.012),p.z-.05),2.));
    vec3 v=p;
    v.x=abs(v.x);
    v.z+=.421;
    v.x-=1.248;
    m=nearer(m,vec2(cylinder(v.xzy,.233,.131),3.));
    m=nearer(m,vec2(torus(v+Z*.131,.186,.038),5.));
    m=nearer(m,vec2(cylinder(v.xzy+vec3(0.,.156,.0),.134,.052),2.));
    m=nearer(m,vec2(torus(v+Z*.216,.084,.013),8.));
    return m;
}
vec2 field(vec3 p){
    float r=length(p.xy);
    vec2 m=vec2(1.057-p.z,4.);
    m=nearer(m,vec2(length(p)-1.157,1.));
    if(r<1.78)m=nearer(m,shutters(p));
    else m.x=min(m.x,r-1.51);
    vec3 q=p+Z*.189;
    m=nearer(m,vec2(ring(q,1.413,.15,.192),3.));
    m=nearer(m,vec2(ring(q,1.527,.044,.222),2.));
    m=nearer(m,vec2(torus(q+Z*.186,1.327,.049),5.));
    m=nearer(m,vec2(torus(q+Z*.197,1.428,.012),8.));
    if(r>1.136){
        vec3 tooth=p+Z*.193;
        m=nearer(m,vec2(gear(tooth,1.62,48.,rotation,.122),5.));
        vec3 pin=tooth;
        pin.xy=spokes(p.xy,8.)-vec2(2.43,.0);
        m=nearer(m,pinion(pin));
        vec3 v=q;
        v.xy=spokes(rot(-rotation)*p.xy,16.);
        m=nearer(m,vec2(cylinder(v.xzy-vec3(1.432,-.212,.0),.049,.027),5.));
        vec3 s=p;
        s.xy=spokes(rot(PI/8.)*p.xy,8.)-vec2(2.125,.0);
        s.z-=.223;
        m=nearer(m,vec2(gear(s,.858,25.,-rotation*.72,.139),3.));
        m=nearer(m,vec2(ring(s,.711,.091,.15),2.));
        m=nearer(m,vec2(cylinder(s.xzy,.357,.167),4.));
        vec3 v2=s;
        v2.xy=spokes(rot(rotation*.72)*v2.xy,5.);
        m=nearer(m,vec2(box(v2-vec3(.498,.0,.0),vec3(.21,.078,.119)),3.));
        m=nearer(m,vec2(torus(s+Z*.16,.168,.043),8.));
        vec3 lidPin=p;
        lidPin.xy=spokes(rot(PI/8.)*p.xy,8.);
        lidPin-=vec3(2.783,.0,.0);
        m=nearer(m,vec2(bevel(lidPin-vec3(.437,.0,.131),vec3(.551,.097,.739),.062),4.));
        m=nearer(m,vec2(cylinder(lidPin.xzy+vec3(.0,.631,.0),.141,.092),5.));
        m=nearer(m,vec2(torus(lidPin+Z*.716,.091,.022),3.));
        m=nearer(m,vec2(ring(p,3.371,.092,.542),3.));
    }else m.x=min(m.x,1.39-r);
    return m;
}
vec3 studio(vec3 d){
    vec3 c=vec3(.018,.027,.032)*(.814+.751*d.y);
    vec2 p=d.xy/max(.07,-d.z);
    p=rot(-.31)*p;
    vec2 v=p-vec2(-.614,.503);
    float slit=ramp(.0,-.088,box2(v,vec2(.631,.286)));
    float bars=ramp(.081,.16,bar(v.x*4.281))*ramp(.07,.11,bar(v.y*4.91+.186));
    c+=vec3(.682,.921,1.046)*slit*bars*1.172;
    c+=vec3(.73,.357,.103)*exp(-5.*length(d-lamp));
    c+=vec3(1.616,.743,.269)*pow(sat(dot(d,lamp)),101.);
    c+=vec3(.261,.501,.517)*exp(-82.*abs(p.y+.841))*ramp(.53,.29,abs(p.x-.061));
    c+=vec3(.473,.171,.039)*ramp(.091,.024,abs(p.x-1.17))*ramp(1.31,.741,abs(p.y));
    return c;
}
vec3 eye(vec3 p,vec3 n,vec3 d){
    vec3 local=gaze*p;
    vec3 dir=gaze*refract(d,n,1./1.297);
    vec2 q=local.xy+dir.xy*((-.841-local.z)/max(.05,dir.z));
    float r=length(q);
    float a=atan(q.y,q.x);
    vec2 u=q/max(.001,r);
    float h=sat((r-pupil)/(.732-pupil));
    vec3 v=vec3(u*(1.+.131*h)*21.,r*3.71);
    float striae=n3(v);
    float fine=n3(v*vec3(4.77,4.77,2.54));
    float fibre=f3(v*1.911+vec3(1.37*sin(9.*r+a*4.)));
    float fold=sin((h*43.+striae*4.731+fibre*7.16));
    float lashes=ramp(.247,.732,.517*striae+.383*fine+.217*fibre);
    float density=.052+1.428*sq(lashes)*(.782+.218*fold);
    vec3 iris=mix(vec3(.072,.594,.469),vec3(.014,.083,.146),h)*density;
    float fire=ramp(.119,.0,abs(r-pupil));
    float vein=abs(h-.436-.071*sin(17.*a)-.09*(striae-.618)-.017*fine);
    iris*=.94-.61*ramp(.073,.0,vein);
    iris+=vec3(.667,.183,.029)*ramp(.018,.003,vein)*fine;
    iris+=vec3(.661,.351,.061)*fire*(.097+.961*fine);
    iris*=.223+1.194*power;
    iris*=ramp(.754,.61,r);
    iris*=ramp(pupil-.003,pupil+.003,r);
    iris+=burn*pow(sat(fibre*.874+.614*fine-.36),4.)*1.7*power*step(pupil,r);
    if(r>.719){
        vec2 uv=vec2(a*21.,r*7.4);
        float tooth=ramp(.16,.21,bar(uv.x));
        iris=vec3(.029,.051,.064)*(.31+.691*striae);
        iris+=gold*ramp(.009,.003,abs(r-.738));
        iris+=brass*tooth*pulse(.741,.748,.783,.802,r);
        iris+=burn*power*.25*ramp(.007,.003,abs(r-.824));
    }
    float shade=1.-ramp(lid-.291,lid+.027,abs(atan(p.y,-p.z)));
    iris*=.37+.63*shade;
    iris*=.054+.946*awakens;
    vec3 refl=reflect(d,n);
    float fresnel=pow(1.-sat(-dot(n,d)),3.);
    vec3 c=iris+studio(refl)*(.167+.771*fresnel);
    c+=vec3(.972,.801,.461)*pow(sat(dot(refl,lamp)),416.)*1.443;
    c+=vec3(.019,.041,.057)*pow(1.-abs(dot(n,d)),2.);
    return c;
}
vec3 machinery(vec3 p,vec3 n,vec3 d,float id){
    float r=length(p.xy);
    vec3 ref=reflect(d,n);
    vec3 base=id==2.?brass:id==3.?steel:id==4.?obsidian:brass2;
    if(id==7.)base=brass*.761;
    if(id==8.){
        float w=.077+.632*power;
        float v=ramp(2.11,1.31,r);
        return burn*w*(.174+.716*v)*(.63+.37*n3(p*22.));
    }
    // The brushed finish travels with each shaft and the eyelid engraving.
    vec3 local=p;
    vec2 pin=spokes(p.xy,8.)-vec2(2.43,.0);
    if(length(pin)<.896&&p.z<-.031){
        local.xy=rot(2.*rotation-PI/24.)*pin;
    }else if(r>1.341&&r<1.684&&p.z<.0){
        local.xy=rot(-rotation)*p.xy;
    }else if(r<1.289&&p.z<-.31){
        local.y=abs(local.y);
        local.yz=rot(-lid)*local.yz;
    }
    float dirt=f3(local*6.147);
    float rust=f5(local*13.69);
    vec3 scratch=nV(local*vec3(67.,118.,51.));
    float scale=.41+.891*rust+.331*scratch.z;
    base*=scale;
    base=mix(base,oxide*.41,ramp(.589,.79,dirt+.271*(rust-.5)));
    n=normalize(n+.091*(scratch-.5));
    float ao=occlusion(p,n,.041);
    float light=visibility(p+n*.012,lamp,.012,3.,27,7.7);
    float key=sat(dot(n,lamp));
    vec3 color=base*(vec3(.107,.116,.13)*ao+vec3(1.281,.771,.366)*light*key);
    float spec=pow(sat(dot(ref,lamp)),39.);
    color+=studio(ref)*base*.613*ao+gold*spec*light*.73;
    float spill=sat(1.-abs(r-1.23)*1.431)*sat(dot(n,normalize(vec3(-p.xy,-.711))));
    color+=burn*power*spill*(.134+.143*ao);
    if(id==2.&&length(pin)>.613&&length(pin)<.773&&p.z<-.284){
        vec2 rivet=spokes(rot(2.*rotation-PI/24.)*pin,18.)-vec2(.663,.0);
        color*=.19+.81*ramp(.012,.024,length(rivet));
        color+=gold*ao*.351*ramp(.009,.002,length(rivet-vec2(.003,-.008)));
    }
    float edge=pow(1.-sat(-dot(d,n)),4.);
    color+=base*.473*edge*ao;
    if(id==4.&&p.z>.92){
        float rings=bar(r*9.);
        float slots=bar(atan(p.y,p.x)*31.);
        color+=gold*ramp(.061,.027,rings)*step(.391,slots)*.83;
    }
    if(id==7.){
        vec3 q=p;
        q.y=abs(q.y);
        q.yz=rot(-lid)*q.yz;
        vec2 u=vec2(atan(q.x,-q.z),asin(sat(q.y/1.28)));
        float loop=abs(fract(u.x*6.27)-.5);
        float height=.36+.173*cos(u.x*39.38);
        float engraving=ramp(.011,.002,abs(u.y-height));
        engraving+=.73*ramp(.009,.003,abs(u.y-height-.045));
        engraving+=ramp(.007,.002,abs(u.y-.692));
        engraving+=pulse(.722,.749,.807,.829,u.y)*ramp(.086,.031,loop);
        color+=gold*engraving*(.224+.41*light);
    }
    return color;
}
vec3 dust(vec3 o,vec3 d,float stop){
    vec3 c=vec3(.0);
    for(int i=0;i<11;i++){
        float k=float(i);
        float z=-.68-k*.349;
        float t=(z-o.z)/d.z;
        if(t<.316||t>stop)continue;
        vec2 p=o.xy+t*d.xy;
        vec2 u=(p+vec2(.216*sin(k+T*5.4),-.427*T-.061*k))*4.71;
        float rnd=h2(u+k*33.);
        vec2 v=fract(u)-.213-.573*vec2(rnd,h2(u+.172+k));
        float fall=exp(-length(v)*(67.-k*4.2));
        c+=vec3(.831,.471,.143)*fall*step(.867,rnd)*(.91+.87*sin(.83*k+T*11.));
    }
    return c;
}
void main(){
    awakens=ramp(.043,.373,T);
    focus=ramp(.752,.887,T);
    float blink=pulse(.582,.626,.641,.693,T);
    lid=.044+.707*awakens+.082*sin(T*7.86)*awakens-.639*blink;
    power=awakens*(.753+.421*focus-.713*blink);
    vec3 o=vec3(1.59-1.93*T,-.731+.903*T,-4.45+1.26*T);
    float pan=mix(-.437+.761*ramp(.373,.447,T),atan(o.x/o.z),focus);
    float tilt=mix(-.089+.224*ramp(.394,.483,T),atan(o.y/o.z),focus);
    mat2 a=rot(pan),b=rot(tilt);
    gaze=mat3(vec3(a[0].x,.0,a[0].y),Y,vec3(a[1].x,.0,a[1].y))*mat3(X,vec3(.0,b[0]),vec3(.0,b[1]));
    pupil=.427-.118*ramp(.167,.391,T)+.034*sin(12.*T)-.085*focus;
    rotation=T*.293+.84*awakens+.272*blink+.38*focus;
    vec3 d=aim(o,vec3(-.481*(1.-T),.091-.124*T,-.074),.943,.181*(1.-T),uv());
    vec2 hit=traceRay(o,d,.016,10.,138,.957,.000228);
    vec3 c=vec3(.014,.008,.004);
    if(hit.y>.0){
        vec3 p=o+hit.x*d;
        vec3 n=normalAt(p,.00112);
        c=hit.y==1.?eye(p,n,d):machinery(p,n,d,hit.y);
    }
    c+=dust(o,d,hit.x);
    float beam=exp(-3.186*length(uv()-vec2(-.691,.441)));
    c+=vec3(.072,.049,.017)*beam;
    printLight(c);
}
