// Cinema cut, frames 0–46. A gimballed survey glass catches the sail.
// Its swinging bearing and the optical track share the same pose.
uniform vec4 lensPose;
uniform float dolly;
const float stationZ=-2.35;
vec3 axisPoint;
mat3 mount;

vec3 pin, elbow, strut;
float barrel;
vec3 axisU, axisV, axisW;

float glassBorder(vec2 q){
    return length(vec2(q.x,abs(q.y)+.583))-1.113;
}
float arcBar(vec3 p,float radius,float width,float z,float thickness){
    return box2(vec2(glassBorder(p.xy)-radius,p.z-z),vec2(width,thickness));
}
vec2 instrument(vec3 q){
    float edge=glassBorder(q.xy);
    float bound=max(abs(q.z)-1.34,edge-.811);
    if(bound>.19)return vec2(bound,2.);
    // A glass cut to the intersection of two circular grinding wheels.
    vec2 m=vec2(max(edge-.074,abs(q.z-.117)-.115),10.);
    m=nearer(m,vec2(max(edge-.126,abs(q.z-.139)-.078),2.));
    m=nearer(m,vec2(arcBar(q,.047,.069,.011,.067),2.));
    m=nearer(m,vec2(arcBar(q,.131,.019,.039,.101)-.016,3.));
    m=nearer(m,vec2(length(vec2(edge-.147,q.z+.073))-.012,3.));
    m=nearer(m,vec2(arcBar(q,.168,.013,.061,.066),5.));
    m=nearer(m,vec2(length(vec2(edge-.004,q.z+.038))-.031,3.));
    m=nearer(m,vec2(length(vec2(edge-.034,q.z+.057))-.009,11.));
    m=nearer(m,vec2(length(vec2(edge-.111,q.z+.069))-.011,3.));
    m=nearer(m,vec2(length(vec2(edge-.167,q.z+.045))-.021,3.));
    // Fine alternating ticks on a curved vernier. The moving index
    // rolls over each graduation and follows the pendulum.
    float a=atan(q.x,abs(q.y)+.583);
    float pitch=.0476;
    float s=floor(a/pitch+.5);
    float halfH=mod(s,5.)<.5?.031:.018;
    vec3 tick=vec3((a-s*pitch)*1.17,edge-.067,q.z+.063);
    m=nearer(m,vec2(.76*box(tick,vec3(.006,halfH,.008)),3.));
    vec3 jewel=vec3(repeatS(a,.238)*1.26,edge-.147,q.z+.087);
    m=nearer(m,vec2(.71*(length(jewel)-.014),4.));
    vec3 v=q;
    v.x=abs(v.x);
    v-=vec3(1.121,.0,.0);
    m=nearer(m,vec2(cylinder(v.xzy,.211,.176),2.));
    m=nearer(m,vec2(cylinder(v.xzy+Y*.173,.172,.029)-.014,3.));
    m=nearer(m,vec2(torus(v+Z*.211,.161,.009),5.));
    vec3 nut=v;
    nut.xy=spokes(rot(.023*now)*v.xy,9.)-vec2(.148,.0);
    m=nearer(m,vec2(cylinder(nut.xzy+Y*.221,.011,.009),13.));
    m=nearer(m,vec2(tooth(v+Z*.131,23.,.197,vec3(.031,.014,.033),now*.033),3.));
    m=nearer(m,vec2(cylinder(v.xzy+Y*.216,.111,.02)-.007,5.));
    m=nearer(m,vec2(torus(v+Z*.231,.109,.017),3.));
    m=nearer(m,vec2(length(v+Z*.229)-.079,12.));

    // The two split bows pivot on the end bosses, passing above the
    // glass while it is face on. They spread just before it turns away.
    vec3 b=q;
    b.y=abs(b.y);
    b.yz=rot(-barrel)*b.yz;
    float hoop=length(b.xy)-1.142;
    m=nearer(m,vec2(box2(vec2(hoop,b.z),vec2(.021,.043))-.014,3.));
    m=nearer(m,vec2(box2(vec2(hoop-.043,b.z),vec2(.017,.042)),2.));
    vec3 bridge=b;
    bridge.xy=spokes(b.xy,24.);
    bridge.x-=1.152;
    m=nearer(m,vec2(bevel(bridge,vec3(.069,.036,.081),.019),3.));
    m=nearer(m,vec2(length(bridge+Z*.087)-.028,3.));
    // Counter-rotating silver bow and eight weighted meridian stops.
    vec3 front=q;
    front.yz=rot(.115+.924*ramp(7.,39.,now))*front.yz;
    float edge2=length(front.xy)-1.112;
    m=nearer(m,vec2(box2(vec2(edge2,front.z),vec2(.008,.026))-.012,13.));
    m=nearer(m,vec2(box2(vec2(edge2-.049,front.z),vec2(.016,.032)),2.));
    front.xy=spokes(rot(-.31)*front.xy,10.);
    front.x-=1.136;
    m=nearer(m,vec2(bevel(front,vec3(.087,.041,.059),.016),5.));
    m=nearer(m,vec2(cylinder(front.xzy+Y*.057,.039,.031),3.));
    // The two bright pointers rotate along the curved scales as the
    // optical station clears the line of flight.
    float cursor=(q.y<.0?-1.:1.)*(.927*sin(.083*now-.981));
    vec3 index=vec3((a-cursor)*1.14,edge-.07,q.z+.085);
    m=nearer(m,vec2(.751*bevel(index,vec3(.043,.103,.026),.013),5.));
    m=nearer(m,vec2(.751*box(index+Z*.028,vec3(.013,.081,.007)),4.));
    return m;
}
vec2 pendulum(vec3 p){
    vec3 q=p-pin;
    vec3 v=vec3(dot(q,axisU),dot(q,axisV),dot(q,axisW));
    float lengthArm=length(strut);
    vec2 m=vec2(rod(p,pin,elbow,.079),2.);
    vec3 side=v;
    side.y=abs(side.y);
    m=nearer(m,vec2(cylinder(side.yxz-vec3(.163,lengthArm*.471,.0),.036,lengthArm*.473),3.));
    m=nearer(m,vec2(cylinder(side.yxz-vec3(.163,lengthArm*.616,.0),.062,lengthArm*.266),5.));
    m=nearer(m,vec2(box(v-vec3(.314,.0,.0),vec3(.117,.219,.111)),3.));
    m=nearer(m,vec2(cylinder(v.xzy-X*.317,.132,.181),2.));
    m=nearer(m,vec2(torus(v-X*.317+Z*.177,.117,.021),3.));
    m=nearer(m,vec2(length(v-X*.317+Z*.183)-.063,4.));
    float ribs=repeatN(v.x-1.468,.121,5.);
    m=nearer(m,vec2(box(vec3(ribs,v.y,v.z),vec3(.022,.219,.089)),3.));
    return m;
}
vec2 opticField(vec3 p){
    vec3 q=mount*(p-axisPoint);
    return nearer(instrument(q),pendulum(p));
}
vec2 surveyTrace(vec3 o,vec3 d){
    float at=.00041;
    for(int i=0;i<114;i++){
        if(at>dolly+1.721)break;
        vec2 h=opticField(o+at*d);
        if(h.x<max(.000072,at*.000216))return vec2(at,h.y);
        at+=.964*h.x;
    }
    return vec2(99.,-1.);
}
vec3 surveyNormal(vec3 p,float h){
    vec2 e=vec2(h,-h);
    return normalize(e.xyy*opticField(p+e.xyy).x+e.yyx*opticField(p+e.yyx).x+
                     e.yxy*opticField(p+e.yxy).x+e.xxx*opticField(p+e.xxx).x);
}
// A faceted reflection of the station. The polished metal sees a long
// skylight, the solar sail, two light strips and the rim of a blue planet.
vec3 lightGallery(vec3 ray,float softness){
    vec3 r=normalize(ray);
    float u=dot(r,normalize(vec3(.942,.339,-.091)));
    float v=dot(r,normalize(vec3(-.16,.914,.168)));
    float width=.031+.052*softness;
    float door=ramp(.189+width,.139,abs(u+.493))*ramp(.573,.378,abs(v));
    float mullion=ramp(.03,.09,bar(u*9.41));
    float streak=exp(-abs(u-.344+.067*sin(5.67*v))*(27.-9.*softness));
    float edgeLine=exp(-abs(u-.427+.061*sin(5.71*v))*83.);
    float reflected=ramp(.068,.011,abs(v-.618));
    float blue=ramp(.128,.014,abs(v+.591));
    vec3 env=vec3(.021,.033,.071);
    env+=vec3(1.932,1.743,1.497)*door*(.291+.709*mullion);
    env+=vec3(2.741,2.137,1.847)*streak+vec3(1.914,1.67,1.419)*edgeLine;
    env+=vec3(.813,1.071,1.343)*reflected;
    env+=vec3(.096,.431,.887)*blue;
    env+=vec3(.521,.21,.097)*ramp(.69,.921,abs(r.x));
    env+=vec3(4.671,3.757,2.71)*pow(sat(dot(r,key)),91.);
    return env;
}
vec3 goldwork(vec3 o,vec3 d,vec2 hit){
    vec3 p=o+d*hit.x;
    vec3 n=surveyNormal(p,.00023+.000269*hit.x);
    float id=hit.y;
    vec3 local=mount*(p-axisPoint);
    vec3 r=reflect(d,n);
    float f=pow(1.-sat(-dot(d,n)),3.);
    vec3 patina=nV(local*vec3(179.,224.,137.));
    float hammered=f3(local*43.);
    float keyLight=sat(dot(n,key));
    vec3 base=id==2.?vec3(.004,.043,.073):id==3.?vec3(.483,.207,.042):vec3(.012,.023,.033);
    if(id==13.)base=vec3(.478,.527,.647);
    if(id==4.)return vec3(2.381,.846,.211);
    if(id==11.)return ion*(.441+.216*sin(now*.27+local.x*6.731));
    if(id==12.)return vec3(.0,.036,.073)+lightGallery(r,.23)*.313+ion*.271*f;
    if(id==10.)base=vec3(.014,.082,.121);
    vec3 pigment=base*(.71+.447*hammered+.186*patina.x);
    float ambient=sat(opticField(p+n*.033).x/.033);
    float t=.0027;
    float sun=1.;
    for(int j=0;j<14;j++){
        vec3 hitLight=p+n*.0013+key*t;
        float f=opticField(hitLight).x;
        sun=min(sun,7.*f/t);
        if(f<.0003||t>.773)break;
        t+=max(.003,f);
    }
    sun=.169+.831*sat(sun);
    float ao=.317+.683*ambient;
    vec3 radiance=vec3(.136,.209,.277)*ao+keyLight*sunlight*sun;
    radiance+=ion*.441*sat(dot(n,vec3(.673,-.647,-.359)));
    float grit=hammered*.19+patina.x*.71;
    vec3 brushed=normalize(r+.026*(patina-.5));
    vec3 polish=lightGallery(brushed,grit);
    vec3 c=pigment*radiance;
    if(id==3.||id==13.){
        float edge=glassBorder(local.xy);
        float fin=sin(edge*1246.61);
        vec3 spec=id==3.?vec3(.931,.547,.143):vec3(.713,.839,.971);
        vec3 gleam=mix(spec,vec3(1.),.281*f)*polish;
        c*=.452;
        c+=gleam*(.427+.397*f)*ao*(.519+.47*sun);
        c+=spec*vec3(.017,.019,.028)*ao;
        c*=.957+.043*fin+.111*(grit-.5);
    }else{
        c+=polish*.124*(.411+.62*f)*ao;
    }
    c+=base*f*.116;
    return c;
}
vec4 reflection(vec3 d,vec3 q){
    // A rolling reflection catches both an arc of the blue planet and
    // the bright edge of the solar sail before the glass turns away.
    vec3 n=transpose(mount)*normalize(vec3(q.x*.461,q.y*.913,-1.));
    vec3 r=reflect(d,n);
    float edge=-glassBorder(q.xy);
    float rim=exp(-19.*max(.0,edge));
    float grazing=pow(1.-sat(-dot(n,d)),2.);
    float band=exp(-sq((r.y+.36*r.x-.563-.173*q.x*q.x)/.048));
    float sweep=exp(-sq((r.x-.337*r.y-.733)/.031));
    float flash=pow(sat(dot(r,key)),53.);
    float spinLight=ramp(24.,34.,now);
    vec3 c=vec3(.016,.139,.293)*(.41+rim)+ion*(.191*band+.374*rim);
    c+=sunlight*(1.731*flash+.097*grazing);
    c+=ion*sweep*.617;
    c+=vec3(.137,.348,.473)*exp(-116.*abs(edge-.054));
    float coverage=(.017+.37*rim+.492*band+.837*flash+.57*grazing+.27*spinLight);
    float mask=max(sat(coverage+.43*sweep)*ramp(3.,14.,now),ramp(30.,34.,now));
    return vec4(mask*c,mask);
}
void main(){
    if(frame==0){frag=vec4(0.);return;}
    now=float(frame);
    closure=1.;
    opening=.0;
    charge=.0;
    travel=.0;
    spin=now*.0121;
    mail=vec3(.0);
    axisPoint=vec3(lensPose.xy,stationZ);
    mat2 a=rot(-lensPose.z),b=rot(-lensPose.w);
    mount=mat3(vec3(b[0].x,.0,b[0].y),Y,vec3(b[1].x,.0,b[1].y))*
          mat3(vec3(a[0],.0),vec3(a[1],.0),Z);
    barrel=-.76+.66*ramp(8.,36.,now);
    pin=axisPoint+transpose(mount)*vec3(-1.121,.0,.061);
    elbow=vec3(-1.72,4.70,stationZ+.131);
    strut=elbow-pin;
    axisU=normalize(strut);
    axisV=normalize(cross(Z,axisU));
    axisW=cross(axisU,axisV);

    float headroom=pulse(45.,68.,73.,96.,now);
    float roll=-.311*ramp(43.,95.,now);
    vec3 o=vec3(.0,.0,stationZ-dolly);
    vec3 target=vec3(1.051*headroom,.23*headroom,.0);
    viewDirection=normalize(target-o);
    vec3 d=aim(o,target,focal,roll,uv());
    vec2 h=surveyTrace(o,d);
    if(h.y==10.){
        vec3 q=mount*(o+h.x*d-axisPoint);
        if(frame<34&&q.z<.011&&glassBorder(q.xy)<.0){
            frag=reflection(d,q);
            return;
        }
    }
    if(h.y>.0){
        printLight(goldwork(o,d,h));
        return;
    }
    vec2 hit=traceRay(o,d,.0007,42.,171,.916,.000271);
    printLight(hit.y<.0?sky(d):shade(o,d,hit));
}
