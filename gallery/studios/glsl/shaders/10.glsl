// 10. The die falls. A billet spreads, flash solidifies and scale scatters.
const vec3 fire=vec3(1.,.179,.018);
const vec3 torch=vec3(1.95,.889,.143);
const vec3 tungsten=vec3(.428,.612,.745);
float age,hammer,crush,glow,thickness,rotation,burst;
vec2 piston(vec3 p) {
    vec3 q=p-vec3(.0,hammer,.0);
    float r=length(q.xz);
    vec2 m=vec2(cylinder(q-.443*Y,2.831,.443),1.);
    m=nearer(m,vec2(cylinder(q-1.071*Y,3.137,.191),2.));
    m=nearer(m,vec2(cylinder(q-1.28*Y,2.873,.113),3.));
    m=nearer(m,vec2(cylinder(q-2.78*Y,2.454,1.58),4.));
    m=nearer(m,vec2(cylinder(q-4.24*Y,3.174,.241),2.));
    m=nearer(m,vec2(cylinder(q-9.03*Y,1.24,5.31),5.));
    vec3 rib=vec3(spokes(rot(rotation)*q.xz,19.),q.y);
    m=nearer(m,vec2(bevel(rib-vec3(2.59,.0,2.75),vec3(.344,.274,1.128),.068),5.));
    m=nearer(m,vec2(box(rib-vec3(2.892,.0,2.742),vec3(.079,.063,.719)),3.));
    float rivet=length(vec3(rib.x-2.836,rib.y,rib.z-.51))-.173;
    m=nearer(m,vec2(rivet,2.));
    return m;
}
vec2 base(vec3 p) {
    float r=length(p.xz);
    vec2 m=vec2(cylinder(p+.252*Y,3.378,.251),1.);
    m=nearer(m,vec2(cylinder(p+1.499*Y,3.19,1.084),4.));
    m=nearer(m,vec2(cylinder(p+.62*Y,3.42,.078),3.));
    m=nearer(m,vec2(cylinder(p+2.931*Y,4.216,.472),2.));
    vec3 q=vec3(spokes(p.xz,22.),p.y);
    m=nearer(m,vec2(box(q-vec3(3.23,.0,-1.574),vec3(.33,.281,.784)),5.));
    float radius=1.613*sqrt(1.067/thickness);
    float disc=slab(r-radius+.061,abs(p.y-.5*thickness)-.5*thickness+.061)-.061;
    return nearer(m,vec2(disc,6.));
}
vec2 foundry(vec3 p){
    vec3 a=vec3(abs(p.x)-5.83,p.y,p.z-.87);
    vec2 m=vec2(cylinder(a,1.112,19.),5.);
    m=nearer(m,vec2(cylinder(a,1.31,1.38),2.));
    m=nearer(m,vec2(cylinder(a-Y,1.389,.125),3.));
    m=nearer(m,vec2(cylinder(a-.5*Y,1.469,.237),4.));
    m=nearer(m,vec2(box(a-vec3(.0,4.32,1.321),vec3(1.379,16.,.793)),4.));
    m=nearer(m,vec2(box(a-vec3(.0,6.836,-.25),vec3(1.431,1.072,1.106)),4.));
    vec3 u=vec3(abs(p.x)-7.2,p.y,p.z-8.37);
    m=nearer(m,vec2(cylinder(u,.628,14.),7.));
    m=nearer(m,vec2(cylinder(u-7.41*Y,1.412,1.183),2.));
    m=nearer(m,vec2(cylinder(u+2.81*Y,1.742,.182),2.));
    vec3 b=vec3(repeatS(p.x,6.521),p.y,p.z-14.57);
    float stack=cylinder(b,1.926,15.);
    stack=min(stack,cylinder(vec3(b.x,repeatS(p.y,2.13),b.z),2.064,.141));
    m=nearer(m,vec2(stack,4.));
    m=nearer(m,vec2(box(b-vec3(.0,4.62,-2.64),vec3(3.28,.237,1.078)),5.));
    m=nearer(m,vec2(box(vec3(b.x,b.y-5.59,b.z+3.67),vec3(3.282,.058,.052)),2.));
    m=nearer(m,vec2(box(vec3(repeatS(b.x,.924),b.y-5.09,b.z+3.67),vec3(.047,.511,.047)),2.));
    m=nearer(m,vec2(box(vec3(repeatS(b.x,.938),b.y-3.91,b.z+3.51),vec3(.296,.064,.131)),3.));
    m=nearer(m,vec2(abs(p.z-20.41)-.416,4.));
    m=nearer(m,vec2(abs(p.y+3.419)-.026,8.));
    vec2 plate=spokes(p.xz,32.);
    float ring=box(vec3(plate.x,plate.y,p.y)-vec3(6.38,.0,-3.241),vec3(1.326,.581,.183));
    float vat=cylinder(u+3.16*Y,1.82,.37);
    m=nearer(m,vec2(min(ring,vat),2.));
    vec3 t=vec3(repeatS(p.x,3.72),p.y,p.z);
    m=nearer(m,vec2(box(t-vec3(.0,-3.26,11.19),vec3(1.74,.191,2.23)),5.));
    return m;
}
vec2 field(vec3 p) {return nearer(nearer(piston(p),base(p)),foundry(p));}
vec3 hotMetal(vec3 p,vec3 n) {
    float r=length(p.xz);
    vec2 v=spokes(p.xz,12.);
    float h=p.y/thickness;
    
    float f=f5(vec3(p.xz*2.14,p.y*.84+.243*T));
    float slag=ramp(.36,.689,f);
    vec3 c=mix(vec3(.543,.038,.007),vec3(3.671,1.282,.184),.32+.65*slag);
    c+=vec3(.968,.291,.057)*glow;
    if(n.y>.39){
        float tooth=max(abs(v.y)-.126,max(v.x-2.274,.84-v.x));
        float hub=min(abs(r-1.827)-.063,abs(r-.671)-.095);
        float stamp=min(tooth,hub);
        float inlay=ramp(.049,.003,stamp);
        float cool=ramp(.623,.984,T);
        c=mix(c,vec3(.248,.027,.005)*(1.11+slag),cool*(.88+.12*f));
        c=mix(c,vec3(.068,.008,.004)+vec3(.363,.057,.007)*slag,crush*inlay);
        c+=fire*cool*inlay*.91;
        c+=torch*2.8*crush*exp(-39.*abs(stamp));
        c+=torch*crush*ramp(.461,.321,r);
    }
    c*=.62+.614*ramp(.071,.913,h);
    return c;
}
vec3 shade(vec3 p,vec3 n,vec3 d,float id,float at) {
    if(id==6.)return hotMetal(p,n);
    if(id==7.) {
        float f=f5(vec3(atan(p.x,p.z)*61.,p.y*1.37+34.1*T,p.z));
        return mix(fire,torch*2.,ramp(.25,.786,f));
    }
    if(id==3.)return fire*(.707+2.37*burst+.62*glow);
    vec2 uv=planar(p,n);
    vec3 panel=cladding(uv*.86,at/res.y);
    float rough=f5(p*2.71);
    vec3 albedo=vec3(.147,.119,.102)*panel.x*(.37+1.27*rough);
    if(id==2.)albedo*=vec3(2.13,1.52,.723);
    if(id==1.&&p.y>0.&&n.y<-.64){
        vec2 v=spokes(p.xz,12.);
        float r=length(p.xz);
        float stamp=min(max(abs(v.y)-.117,max(v.x-2.274,.84-v.x)),min(abs(r-1.827)-.063,abs(r-.671)-.095));
        albedo*=1.-.88*ramp(.043,.0,stamp);
    }
    if(id==4.)albedo*=.427;
    if(id==5.)albedo*=vec3(1.043,1.361,1.581);
    n=normalize(n+.092*(nV(vec3(uv*vec2(1.62,14.63),7.32))-.5));
    vec3 R=reflect(d,n);
    float ao=occlusion(p,n,.053);
    vec3 c=albedo*tungsten*(.083+.14*sat(n.y))*ao;
    float fres=pow(1.-sat(-dot(n,d)),2.1);
    c+=tungsten*(.024+.105*fres)*sat(.29+.71*R.y)*ao;
    vec3 source=vec3(.0,thickness*.5,.0)-p;
    float dist=length(source);
    vec3 l=source/max(.01,dist);
    float s=pow(sat(dot(R,l)),12.7);
    float w=exp(-.548*max(.0,dist-1.814));
    c+=fire*(albedo*(.106+sat(dot(n,l)))+(.094+.467*rough)*s)*w*(2.284+4.41*glow+5.86*burst);
    vec3 f=vec3(sign(p.x)*7.2,p.y,8.37)-p;
    float decay=exp(-.159*length(f));
    vec3 reflection=vec3(.041,.142,.244)*pow(sat(dot(R,normalize(vec3(-.19,.91,-.39)))),13.);
    c+=reflection*(.214+.786*rough);
    c+=fire*(albedo*.789+pow(sat(dot(R,normalize(f))),10.))*decay*(1.+.35*sin(T*9.1));
    if(id==1.||id==2.) {
        float rim=exp(-4.21*min(abs(p.y),abs(p.y-hammer)));
        c+=fire*rim*(.076+.63*glow);
    }
    if(id==8.){
        float x=f5(vec3(p.xz*.761,T*.673));
        float dist=abs(length(p.xz)-4.661);
        float gutter=ramp(.411,.277,dist);
        gutter+=ramp(.686,.571,abs(abs(p.x)-7.21));
        float slit=ramp(.196,.041,edge2(p.xz*vec2(1.32,2.74)));
        c+=fire*(.027+.17*slit+2.14*gutter)*ramp(.177,.711,x);
    }
    c+=panel.y*fire*.51;
    return c;
}
// Each layer has its own launch delay, speed distribution and quadratic fall.
// The camera sees a narrow set of angular bins, avoiding a loop over every spark.
vec3 sparks(vec3 o,vec3 d,float stop) {
    if(age<-.014)return vec3(0.);
    vec3 c=vec3(.0);
    for(int i=0;i<23;i++){
        float j=float(i);
        float dir=TAU*hash(j+24.338);
        float dt=age-.114*pow(hash(12.+j),2.);
        if(dt<0.)continue;
        float z=(2.583+dt*6.76)*sin(dir);
        float t=(z-o.z)/d.z;
        if(t<0.||t>stop)continue;
        float fall=dt*dt*52.71;
        float side=sign(cos(dir));
        vec2 p=o.xy+t*d.xy-vec2(2.622*cos(dir),.26-fall);
        p.x*=side;
        float a=atan(p.y,p.x);
        if(a<-.387||a>2.07)continue;
        float sides=87.+floor(hash(j+237.)*139.);
        float bin=floor((a+PI)*sides/TAU);
        for(int k=-1;k<=1;k++){
            float cBin=bin+float(k);
            float rnd=h2(vec2(j,cBin));
            float u=(cBin+.226+.59*rnd)*TAU/sides-PI;
            float speed=(6.91+31.71*h2(vec2(j+171.,cBin)))*(.74+.53*abs(cos(u)));
            vec2 v=vec2(cos(u),sin(u));
            vec2 x=p-v*speed*dt;
            float width=.005+.021*rnd;
            vec2 velocity=normalize(v*speed-vec2(.0,105.42*dt));
            float streak=dot(x,velocity);
            float tail=.048+.236*rnd;
            float offset=length(x-velocity*clamp(streak,-tail,.0));
            float hot=(exp(-sq(offset/width))+.138*exp(-33.62*offset))*ramp(-tail,.014,streak);
            float weight=pulse(-.39,-.1,1.341,1.98,u);
            c+=mix(fire,torch,.69*rnd)*hot*exp(-2.2*dt)*weight*3.73;
        }
    }
    return c;
}
vec3 embers(vec3 o,vec3 d,float t) {
    vec3 c=vec3(.0);
    for(int i=0;i<8;i++){
        float k=float(i);
        float z=-7.41+k*2.57;
        float at=(z-o.z)/d.z;
        if(at<=.0||at>=t)continue;
        vec2 p=o.xy+at*d.xy;
        p.y-=T*(2.36+3.62*hash(k));
        p.x+=sin(3.72*T+.32*p.y+z)*.387;
        vec2 v=p*.847;
        float h=h2(v+k*77.31);
        vec2 f=fract(v)-.21-.57*vec2(h,h2(v+41.));
        float speck=exp(-length(f*vec2(1.,.587))*(41.+36.*h))*ramp(.697,.946,h);
        c+=fire*speck*(.704+glow)*2.16;
    }
    return c;
}
void main(){
    age=T-.439;
    crush=ramp(.427,.471,T);
    thickness=1.067-.675*crush;
    float lift=4.84*(1.-sq(sat((T-.084)/.343)));
    float recoil=T<.471?.0:.331*sin(47.*(T-.471))*exp(-11.4*(T-.471));
    hammer=thickness+lift+max(.0,recoil)+4.06*ramp(.531,.921,T);
    rotation=.71*T+.42*crush;
    burst=age<0.?.0:exp(-15.1*age);
    glow=pulse(.417,.485,.611,1.126,T);
    vec3 o=vec3(-5.7+9.66*T,2.71+1.282*T+4.2*ramp(.54,1.04,T),-10.63+2.916*T);
    float kick=T<.428?.0:.293*sin((T-.428)*99.63)*exp(-(T-.428)*20.1);
    vec3 target=vec3(.0,1.94-1.574*T+recoil*.21+kick,.0);
    vec3 d=aim(o,target,.833+.059*T,-.06+.119*T+.017*recoil,uv());
    vec2 hit=traceRay(o,d,.031,56.,159,.969,.00037);
    vec3 c=vec3(.014,.017,.027);
    if(hit.y>=0.){
        vec3 p=o+d*hit.x;
        vec3 n=normalAt(p,.00031*hit.x+.0016);
        c=shade(p,n,d,hit.y,hit.x);
        c=mix(c,vec3(.046,.017,.009),1.-exp(-.018*hit.x));
    }
    vec3 focus=vec3(.0,.31,.0)-o;
    float q=length(cross(focus,d));
    float gas=f3((o+d*min(length(focus),hit.x))*.632-Y*T*4.71);
    c+=fire*exp(-.375*q)*gas*glow*.374;
    c+=sparks(o,d,hit.x)+embers(o,d,hit.x);
    printLight(c*.879);
}
