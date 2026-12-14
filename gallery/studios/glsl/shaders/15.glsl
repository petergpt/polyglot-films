// 15. A city on four articulated piers leaves the flooded plain.
// Lengths are in city units. Feet are locked in world space during support.
const vec3 sun=vec3(.316,.213,.924);
const vec3 sunbeam=vec3(1.976,.481,.167);
const vec3 dusk=vec3(.562,.176,.151);
const vec3 evening=vec3(.163,.176,.282);
const vec3 lamp=vec3(1.716,.397,.069);
const vec3 copper=vec3(.327,.148,.058);
const vec3 green=vec3(.068,.137,.132);
const vec3 bone=vec3(.416,.337,.236);
const vec3 iron=vec3(.068,.061,.059);
const float stride=3.61;
const float L1=2.117,L2=2.316;
vec3 capital;
vec3 hip[4], knee[4], shoe[4];
vec3 thigh[4], shin[4];
vec3 splash[4];
float since[4];
float clockwork;

void walk(){
    clockwork=.134+1.814*T;
    float bob=.071*cos(4.*TAU*clockwork+.916)+.051*sin(2.*TAU*clockwork);
    capital=vec3((clockwork-1.02)*stride,3.837+bob,.0);
    for(int i=0;i<4;i++){
        float fore=mod(float(i),2.)<1.?-1.:1.;
        float side=i<2?-1.:1.;
        float phase=fract(clockwork+(i==0?.0:i==1?.75:i==2?.5:.25));
        float u=sat((phase-.742)/.258);
        float height=.813*pow(max(.0,sin(PI*u)),1.71);
        float dx=stride*(.371-phase+ramp(.0,1.,u));
        hip[i]=capital+vec3(2.063*fore,.0,1.516*side);
        shoe[i]=vec3(hip[i].x+dx+.367*fore,.253+height,1.774*side);
        // The support foot at this phase also locates the previous splash.
        splash[i]=vec3(hip[i].x+stride*(.371-phase)+.367*fore,.0,1.774*side);
        since[i]=phase;
        vec3 d=shoe[i]-hip[i];
        float r=length(d);
        d/=r;
        float l=(r*r+L1*L1-L2*L2)/(2.*r);
        vec3 bend=normalize(cross(Z,d))*fore;
        knee[i]=hip[i]+d*l+bend*sqrt(max(.0,L1*L1-l*l));
        thigh[i]=(knee[i]-hip[i])/L1;
        shin[i]=(shoe[i]-knee[i])/L2;
    }
}
vec3 section(vec3 p,vec3 d){
    vec3 x=normalize(cross(d,Z));
    return vec3(dot(p,x),dot(p,d),dot(p,cross(x,d)));
}
vec2 limb(vec3 p,int i){
    vec3 k=knee[i];
    float bound=length(p-k)-3.141;
    if(bound>.58)return vec2(bound,1.);
    vec3 a=section(p-hip[i],thigh[i]);
    a.y-=L1*.5;
    vec2 m=vec2(bevel(a,vec3(.293,.956,.312),.114),1.);
    m=nearer(m,vec2(bevel(a,vec3(.196,1.064,.337),.076),2.));
    m=nearer(m,vec2(bevel(a+Y*.286,vec3(.334,.191,.369),.041),3.));
    m=nearer(m,vec2(bevel(a+Y*.284,vec3(.341,.033,.377),.019),4.));
    m=nearer(m,vec2(cylinder(vec3(a.x+.331,a.y,a.z),.066,1.061),2.));
    vec3 b=section(p-k,shin[i]);
    b.y-=L2*.5;
    m=nearer(m,vec2(bevel(b,vec3(.163,1.16,.191),.049),2.));
    m=nearer(m,vec2(bevel(b-Y*.433,vec3(.239,.349,.252),.061),3.));
    b.z=abs(b.z);
    m=nearer(m,vec2(cylinder(b-Z*.239,.071,1.12),5.));
    m=nearer(m,vec2(cylinder(b-Y*.316-Z*.239,.113,.58),2.));
    vec3 c=p-k;
    c.z=abs(c.z);
    m=nearer(m,vec2(cylinder(c.xzy,.414,.395),2.));
    m=nearer(m,vec2(cylinder(c.xzy-Y*.394,.314,.071),1.));
    m=nearer(m,vec2(torus(c-Z*.47,.198,.023),4.));
    m=nearer(m,vec2(cylinder(c.xzy-Y*.441,.127,.076),2.));
    vec3 f=p-shoe[i];
    m=nearer(m,vec2(bevel(f+Y*.081,vec3(.613,.177,.421),.09),2.));
    m=nearer(m,vec2(bevel(f-Y*.123,vec3(.39,.174,.361),.073),1.));
    m=nearer(m,vec2(box(f+Y*.061,vec3(.618,.039,.434)),3.));
    return m;
}
vec2 temple(vec3 p){
    float r=length(p.xz);
    vec2 m=vec2(cylinder(p-Y*.664,1.223,.691),1.);
    m=nearer(m,vec2(cylinder(p-Y*1.328,1.341,.116),3.));
    m=nearer(m,vec2(cylinder(p-Y*1.579,1.118,.196),2.));
    m=nearer(m,vec2(cylinder(p-Y*1.768,1.237,.046),5.));
    vec3 v=p-Y*1.746;
    float dome=max(length(v)-1.131,-v.y);
    m=nearer(m,vec2(dome,6.));
    vec2 a=spokes(p.xz,16.);
    vec3 q=vec3(a.x,p.y,a.y);
    m=nearer(m,vec2(box(q-vec3(1.213,.816,.0),vec3(.122,.691,.086)),3.));
    float rib=max(length(v)-1.149,abs(q.z)-.026);
    m=nearer(m,vec2(max(rib,-v.y),5.));
    m=nearer(m,vec2(cylinder(p-Y*2.941,.174,.276),3.));
    m=nearer(m,vec2(cylinder(p-Y*3.51,.044,.479),5.));
    m=nearer(m,vec2(length(p-Y*3.271)-.119,4.));
    return m;
}
vec2 minaret(vec3 p,float h){
    vec2 m=vec2(cylinder(p-Y*(.5*h),.297,.5*h),1.);
    m=nearer(m,vec2(cylinder(p-Y*(h-.417),.363,.072),5.));
    m=nearer(m,vec2(cylinder(p-Y*h,.416,.079),3.));
    m=nearer(m,vec2(cylinder(p-Y*(h+.221),.291,.167),2.));
    m=nearer(m,vec2(length(p-Y*(h+.369))-.317,6.));
    m=nearer(m,vec2(cylinder(p-Y*(h+.821),.054,.352),5.));
    m=nearer(m,vec2(length(p-Y*(h+1.17))-.071,4.));
    return m;
}
vec2 citadel(vec3 p){
    vec3 q=p-capital;
    float bound=box(q-vec3(.0,2.163,.0),vec3(3.817,3.671,2.192));
    if(bound>.471)return vec2(bound,2.);
    vec2 m=vec2(bevel(q,vec3(2.641,.641,1.499),.391),2.);
    vec3 v=q;
    v.x=abs(v.x); v.z=abs(v.z);
    m=nearer(m,vec2(cylinder(v.xzy-X*2.063,.523,1.814),2.));
    m=nearer(m,vec2(cylinder(v.xzy-vec3(2.063,1.821,.0),.371,.117),5.));
    m=nearer(m,vec2(torus(v-vec3(2.063,.0,1.937),.216,.053),3.));
    m=nearer(m,vec2(bevel(q-Y*.584,vec3(3.367,.213,1.953),.114),3.));
    m=nearer(m,vec2(bevel(q-Y*.861,vec3(3.228,.197,1.87),.037),1.));
    m=nearer(m,vec2(bevel(q-Y*1.082,vec3(3.412,.083,1.994),.048),5.));
    vec3 pipe=v-vec3(.0,-.183,1.331);
    pipe.x=repeatN(pipe.x,.417,3.);
    m=nearer(m,vec2(cylinder(pipe,.137,.541),3.));
    m=nearer(m,vec2(cylinder(pipe+Y*.459,.164,.041),5.));
    m=nearer(m,vec2(cylinder(v.yxz-vec3(-.431,.0,1.515),.046,1.672),3.));
    m=nearer(m,vec2(cylinder(v.yxz-vec3(-.233,.0,1.509),.061,1.641),3.));
    vec3 cradle=v-vec3(.0,-.503,.0);
    m=nearer(m,vec2(bevel(cradle,vec3(1.23,.337,1.051),.129),3.));
    m=nearer(m,vec2(bevel(cradle+Y*.298,vec3(1.121,.089,1.021),.069),2.));
    vec3 beam=v-vec3(.0,.281,1.616);
    beam.x=repeatN(beam.x,.481,6.);
    m=nearer(m,vec2(box(beam,vec3(.086,.33,.184)),3.));
    float channel=1.-sq(q.x/2.76);
    float top=mix(4.14,3.592,sat((q.x+2.761)/5.522));
    float height=top-1.363*channel;
    vec3 cable=vec3(q.x,q.y-height,v.z-1.389);
    m=nearer(m,vec2(.651*box(cable,vec3(2.761,.023,.019)),2.));
    float xx=clamp(floor(q.x/.271+.5),-10.,10.)*.271;
    float rise=mix(4.14,3.592,sat((xx+2.761)/5.522))-1.363*(1.-sq(xx/2.76));
    vec3 bead=vec3(q.x-xx,q.y-rise+.043,v.z-1.389);
    m=nearer(m,vec2(length(bead)-.047,4.));
    vec3 wall=v-vec3(.0,1.297,1.834);
    wall.x=repeatN(wall.x,.361,9.);
    m=nearer(m,vec2(box(wall,vec3(.105,.178,.106)),3.));
    m=nearer(m,temple(q-vec3(.341,1.137,.0)));
    m=nearer(m,minaret(v-vec3(2.759,1.096,1.389),q.x<.0?1.931:1.362));
    vec3 block=q-vec3(-1.771,1.594,.0);
    m=nearer(m,vec2(bevel(block,vec3(.691,.576,1.183),.093),1.));
    vec3 stack=block;
    stack.z=abs(stack.z)-.619;
    m=nearer(m,vec2(cylinder(stack-Y*1.241,.216,.956),2.));
    m=nearer(m,vec2(cylinder(stack-Y*2.131,.283,.089),3.));
    vec3 cabin=q-vec3(2.243,1.547,.0);
    m=nearer(m,vec2(bevel(cabin,vec3(.644,.474,.877),.113),1.));
    m=nearer(m,vec2(bevel(cabin-Y*.431,vec3(.741,.095,.936),.037),3.));
    m=nearer(m,vec2(cylinder(cabin.zxy-Y*.648,.311,.341),2.));
    m=nearer(m,vec2(cylinder(cabin.zxy-Y*.991,.234,.056),4.));
    return m;
}
vec2 field(vec3 p){
    p.y=abs(p.y);
    vec2 m=citadel(p);
    for(int i=0;i<4;i++){
        if(abs(p.z-knee[i].z)>m.x+.881)continue;
        m=nearer(m,limb(p,i));
    }
    return m;
}
vec3 sky(vec3 d){
    float h=max(.0,d.y);
    vec3 c=mix(vec3(1.051,.243,.139),vec3(.042,.061,.183),ramp(.0,.573,h));
    vec3 p=vec3(d.xz/(h+.113)*1.383-vec2(.173,.048)*T,3.172);
    float cloud=f5(p+.71*nV(p*.73));
    float vapor=f3(p*3.64+cloud*1.83);
    c=mix(c,mix(vec3(.176,.076,.134),vec3(.937,.316,.181),vapor),.864*ramp(.397,.714,cloud+.149*vapor));
    float heat=sat(dot(sun,d));
    c+=sunbeam*(.281*pow(heat,8.)+1.61*pow(heat,134.)+5.31*ramp(.9954,.9959,heat));
    return c;
}
vec3 rock(vec3 d,vec3 c){
    float x=atan(d.x,d.z);
    for(int i=0;i<4;i++){
        float k=float(i);
        float height=.026+.19*f5(vec3(x*4.73+k,1.316+k*4.6,.346));
        height*=1.71-.31*k;
        height+=.013*f3(vec3(x*69.61,2.147+k,.391));
        height-=.086*exp(-2.913*abs(x-.463));
        vec3 col=mix(vec3(.417,.119,.111),vec3(.044,.039,.087),k*.316);
        col+=.091*sunbeam*pow(sat(dot(d,sun)),11.);
        float cloud=f3(vec3(x*7.13,d.y*11.491,k));
        col*=.73+.489*cloud;
        col+=vec3(.139,.061,.077)*ramp(.09,.0,d.y);
        c=mix(c,col,ramp(height+.002,height-.001,d.y));
    }
    return c;
}
vec3 shade(vec3 p,vec3 d,float t,float id,bool mirrored){
    vec3 n=normalAt(p,.0018+.00034*t);
    vec3 q=p-capital;
    vec3 local=q;
    vec3 nn=n;
    bool leg=false;
    if(q.y<.26){
        float closest=.173;
        for(int i=0;i<4;i++){
            float h=limb(p,i).x;
            if(h>closest)continue;
            closest=h;
            leg=true;
            vec3 a=section(p-hip[i],thigh[i]);
            vec3 b=section(p-knee[i],shin[i]);
            if(length(p-knee[i])<.571)local=p-knee[i];
            else if(length(p-shoe[i])<.793)local=p-shoe[i];
            else if(a.y<L1-.161&&length(a.xz)<.677){local=a;nn=section(n,thigh[i]);}
            else{local=b;nn=section(n,shin[i]);}
        }
    }
    vec2 u=planar(local,nn);
    vec3 metal=cladding(u*3.17,t*.00047);
    float grain=f3(local*4.61);
    float oxide=f3(local*vec3(7.2,1.43,7.31));
    vec3 base=id==1.?bone:id==2.?iron:id==3.?copper:id==5.?vec3(.749,.421,.159):green;
    base*=metal.x*(.337+grain);
    base*=.69+.74*oxide;
    if(id==4.)return lamp*(1.419+.28*sin(T*9.68));
    float ao=.86;
    float light=1.;
    if(!mirrored){
        ao=occlusion(p,n,.127);
        light=visibility(p+n*.029,sun,.064,8.7,23,9.);
    }
    float key=sat(dot(n,sun));
    vec3 color=base*(vec3(.173,.172,.268)*ao+key*light*sunbeam);
    float rim=pow(1.-sat(-dot(n,d)),3.);
    color+=rim*base*sunbeam*.347;
    color+=pow(sat(dot(reflect(d,n),sun)),41.)*light*sunbeam*.78;
    if(id==1.&&q.y>.73){
        vec2 a=u*vec2(4.42,5.36);
        vec2 f=abs(fract(a)-.5);
        float window=ramp(.167,.096,f.x)*ramp(.386,.272,f.y);
        color+=lamp*window*ramp(.28,.47,h2(a));
    }
    if(!leg&&q.y>.0)color+=lamp*metal.y*.21;
    float distanceFade=.013+.016*ramp(3.,.0,p.y);
    return mix(color,dusk*.39,1.-exp(-distanceFade*t));
}
vec3 lands(vec3 o,vec3 d,float maxDist,bool mirrored){
    vec2 hit=traceRay(o,d,.031,maxDist,157,.939,.000394);
    if(hit.y<.0)return rock(d,sky(d));
    vec3 p=o+d*hit.x;
    return shade(p,d,hit.x,hit.y,mirrored);
}
vec3 floodPlain(vec3 o,vec3 d,float t){
    vec3 p=o+d*t;
    vec3 uvw=vec3(p.x*.74,p.z*2.43,T*.637);
    vec3 w=nV(uvw)+.287*nV(uvw*3.713);
    vec2 slope=(w.xy-.643)*vec2(.115,.188);
    float foam=.0;
    for(int i=0;i<4;i++){
        vec2 x=p.xz-splash[i].xz;
        float r=length(x)-.393;
        float wave=r-since[i]*4.116;
        slope+=normalize(x)*cos(wave*17.)*.066*exp(-1.31*abs(wave)-since[i]);
        foam+=ramp(.219,.0,abs(wave+.269*(w.z-.48)))*(1.-since[i])*(.26+.71*n3(p*7.67));
    }
    vec3 n=normalize(vec3(slope.x,1.,slope.y));
    vec3 ray=reflect(d,n);
    ray.y=max(.001,ray.y);
    vec3 c=lands(p+Y*.036,ray,53.,true);
    float fresnel=.21+.633*pow(1.-sat(-dot(n,d)),3.);
    c=mix(vec3(.027,.027,.061),c,fresnel);
    c+=sunbeam*pow(sat(dot(ray,sun)),193.)*.77;
    c+=vec3(.547,.317,.231)*foam;
    return c;
}
// Integrate two wind-driven plumes in back-to-front slices. The smoke
// broadens and bends to leeward as it leaves the pair of stacks.
vec3 vapor(vec3 o,vec3 d,float depth,vec3 c){
    float heating=pulse(.169,.397,.65,.84,T);
    for(int i=0;i<17;i++){
        float z=2.049-.256*float(i);
        float t=(z-o.z)/d.z;
        if(t>depth)continue;
        vec3 p=o+d*t-capital-vec3(-1.771,3.819,.0);
        float h=p.y;
        if(h<-.058||h>3.179)continue;
        float width=.238+.453*h;
        vec2 offset=vec2(p.x+.629*h+1.28*h*h,abs(p.z)-.619);
        offset.x/=(1.+1.27*h);
        if(length(offset)>width*1.917)continue;
        vec3 q=p*1.416+vec3(T*6.83,-T*2.11,.0);
        vec3 ripple=nV(q*1.237);
        float dist=length(offset+(ripple.xy-.5)*width*.976);
        float cloud=f5(q*2.34+1.96*ripple);
        float profile=ramp(width*1.331,width*.29,dist);
        float alpha=profile*ramp(2.57,.128,h)*(.331+.47*heating)*ramp(.247,.613,cloud);
        vec3 dust=mix(vec3(.032,.031,.073),vec3(.474,.247,.193),ramp(.295,.714,cloud+.329*offset.y));
        dust+=sunbeam*pow(sat(dot(d,sun)),59.)*.127;
        c=mix(c,dust,alpha);
    }
    return c;
}
// The crest is a wind-torn annulus. Its radius and the ripple phase share
// the instant and location of the most recent planted stance.
vec3 impact(vec3 o,vec3 d,float depth,vec3 c){
    for(int i=0;i<4;i++){
        float age=since[i];
        if(age>.51)continue;
        vec3 delta=o-splash[i];
        float closest=-dot(delta.xz,d.xz)/dot(d.xz,d.xz);
        vec3 near=delta+d*closest;
        if(length(near.xz)>2.39||near.y<-.73||near.y>1.717)continue;
        float u=age/.51;
        float top=.151+.592*max(.0,4.*u*(1.-u));
        float reach=.512+1.541*u;
        for(int j=0;j<14;j++){
            float t=closest+2.123-.327*float(j);
            vec3 p=delta+d*t;
            if(t>depth||p.y<.0||p.y>top)continue;
            float r=length(p.xz);
            float ring=abs(r-reach-.711*p.y);
            if(ring>.416)continue;
            vec3 q=p*vec3(5.13,4.83,4.319);
            float spray=n3(q*1.371-age*8.173);
            float breakup=f3(q*vec3(1.71,.58,1.71)-age*11.317);
            float shell=ramp(.263,.006,ring+.146*(spray-.611));
            float air=ramp(.396,.603,breakup+.407*spray-.463*p.y/top);
            float alpha=shell*air*ramp(1.,.0,u)*ramp(top,top*.453,p.y);
            vec3 splashColor=vec3(.47,.366,.391)*(.371+.973*spray);
            splashColor+=sunbeam*(.125+.557*spray)*pow(sat(dot(d,sun)),11.);
            c=mix(c,splashColor,.83*alpha);
        }
        // Individual drops leave the impact ring on ballistic paths.
        float rain=.0;
        if(u<.851){
            vec2 right=normalize(vec2(d.z,-d.x));
            vec2 img=vec2(dot(near.xz,right),near.y);
            for(int j=0;j<92;j++){
                float id=float(i*101+j);
                float angle=TAU*hash(id);
                float rnd=hash(id+819.);
                float a=age*(2.93+.47*hash(id+11.));
                float h=(1.96+3.86*rnd)*a-6.86*a*a;
                vec2 radial=vec2(cos(angle),sin(angle))*(.537+(.611+1.691*hash(id+48.))*a);
                vec2 point=vec2(dot(radial,right),h+d.y*dot(radial,d.xz));
                if(h<.0||closest+dot(radial,d.xz)>depth)continue;
                vec2 delta=img-point;
                delta.y*=.621+.379*sin(5.1*a);
                rain+=ramp(.023,.006,length(delta))*(.44+.77*rnd);
            }
            c+=vec3(1.44,.777,.471)*rain;
        }
    }
    return c;
}
float feather(vec2 p,vec2 a,vec2 b){
    vec2 v=p-a,w=b-a;
    return length(v-w*sat(dot(v,w)/dot(w,w)));
}
vec3 flock(vec3 o,vec3 d,float stop,vec3 c){
    if(stop<12.)return c;
    for(int i=0;i<33;i++){
        float k=float(i);
        float a=hash(k+42.),b=hash(k+112.),h=hash(k+327.);
        float z=5.9+7.11*b;
        float t=(z-o.z)/d.z;
        if(t>stop)continue;
        float flight=ramp(.196+.187*a,1.114+.069*h,T);
        vec2 at=vec2(5.151+5.164*hash(k+581.)+flight*(3.216+3.96*a),.187+(4.84+6.31*h)*flight);
        vec2 q=o.xy+d.xy*t-at;
        if(abs(q.x)>.447||abs(q.y)>.372)continue;
        float beat=T*(31.41+9.41*h)+k;
        q=rot(-.236*sin(beat*.19))*q;
        q.x=abs(q.x);
        float land=ramp(.0,.071,flight);
        vec2 elbow=vec2(.141,.081+.086*sin(beat))*land;
        vec2 tip=elbow+vec2(.143+.046*cos(beat),-.041+.163*sin(beat-.841))*land;
        float f=length(q*vec2(.441,.861))-.031;
        if(land>.14){
            f=min(f,feather(q,vec2(.0),elbow)-.026);
            f=min(f,feather(q,elbow,tip)-.018);
        }
        c=mix(c,vec3(.023,.016,.029),ramp(.009,-.006,f)*.93);
    }
    return c;
}
void main(){
    walk();
    float a=-.567+.847*T;
    float range=13.29-.741*T;
    vec3 o=vec3(capital.x+range*sin(a),2.527-1.193*T+.217*sin(T*4.181),-range*cos(a));
    vec3 target=capital+vec3(.39+.521*T,.162,.0);
    vec3 d=aim(o,target,1.076-.031*T,.0,uv());
    float stop=d.y<-.001?min(83.,-o.y/d.y):83.;
    vec2 hit=traceRay(o,d,.017,stop,151,.957,.000348);
    vec3 c;
    if(hit.y>.0)c=shade(o+d*hit.x,d,hit.x,hit.y,false);
    else if(stop<83.)c=floodPlain(o,d,stop);
    else c=rock(d,sky(d));
    float depth=min(stop,hit.x);
    c=flock(o,d,depth,c);
    c=vapor(o,d,depth,c);
    c=impact(o,d,depth,c);
    printLight(c*(1.-.241*dot(uv(),uv())));
}
