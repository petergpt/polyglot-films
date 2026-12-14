// 05. A lightning collector distributes a storm through the ridge.
const vec3 violet=vec3(.281,.126,1.);
const vec3 lightning=vec3(.424,.611,1.);
const vec3 amber=vec3(1.,.179,.036);
const vec3 air=vec3(.022,.035,.094);
const vec3 mainTower=vec3(.0,.0,8.2);
const vec3 east=vec3(13.5,0.,1.6);
const vec3 west=vec3(-16.4,0.,12.3);
float leader,flash,relay,charge,spin;
vec2 collector(vec3 a){
    float r=length(a.xz);
    float outer=max(r-4.39,abs(a.y-8.)-11.);
    if(outer>.7)return vec2(outer,1.);
    float radius=.69+1.58*pow(sat(1.-a.y*.083),2.);
    float body=max(r-radius,a.y-12.412);
    vec2 m=vec2(body*.91,1.);
    m=nearer(m,vec2(cylinder(a-vec3(0.,12.01,0.),1.883,.374),2.));
    m=nearer(m,vec2(cylinder(a-vec3(0.,12.57,0.),1.629,.096),3.));
    m=nearer(m,vec2(cylinder(a-vec3(0.,15.6,0.),.146,3.4),4.));
    m=nearer(m,vec2(cylinder(a-vec3(0.,14.91,0.),.422,1.97),1.));
    float coil=box2(vec2(r-.675,repeatN(a.y-14.11,.371,4.)),vec2(.372,.092));
    m=nearer(m,vec2(coil,2.));
    m=nearer(m,vec2(length(a-vec3(0.,19.,0.))-.207,3.));
    vec3 q=a;q.xz=spokes(q.xz,8.);
    float support=rod(q,vec3(2.62,-.42,.0),vec3(.89,9.47,.0),.33);
    support=min(support,rod(q,vec3(.89,9.33,0.),vec3(3.27,13.19,.0),.181));
    support=min(support,rod(q,vec3(3.27,13.19,.0),vec3(3.4,14.86,0.),.113));
    m=nearer(m,vec2(support,2.));
    m=nearer(m,vec2(box(q-vec3(3.38,14.45,0.),vec3(.211,.82,.217)),4.));
    m=nearer(m,vec2(length(q-vec3(3.38,15.41,0.))-.237,3.));
    m=nearer(m,vec2(length(vec2(r-3.35,a.y-14.1))-.16,3.));
    m=nearer(m,vec2(length(vec2(r-3.23,a.y-13.25))-.14,4.));
    m=nearer(m,vec2(length(vec2(r-2.54,a.y-12.))-.12,4.));
    float lower=box2(vec2(r-1.37,repeatN(a.y-7.53,.79,3.)),vec2(.51,.094));
    m=nearer(m,vec2(lower,2.));
    vec3 k=vec3(spokes(rot(spin)*a.xz,19.).x,a.y,spokes(rot(spin)*a.xz,19.).y);
    m=nearer(m,vec2(box(k-vec3(3.42,13.77,0.),vec3(.451,.22,.33)),2.));
    return m;
}
float heightField(vec2 v) {
    float r=length(v-vec2(0.,6.));
    return -2.46+2.11*n2(v*.18)+.42*sin(v.x*.91)+ramp(16.,43.,r)*8.24*f3(vec3(v*.14,.1));
}
vec2 field(vec3 p) {
    vec2 m=collector(p-mainTower);
    vec2 b=collector((p-east)/.62);b.x*=.62;m=nearer(m,b);
    b=collector((p-west)/.794);b.x*=.794;m=nearer(m,b);
    float bottom=.43*(p.y-heightField(p.xz));
    m=nearer(m,vec2(bottom,5.));
    vec3 q=p;
    q.xz=rot(.39)*q.xz;
    vec2 idx=floor(q.xz/3.7+.5);
    float r=h2(idx);
    q.xz-=idx*3.7+.49*vec2(h2(idx+141.)-.5,h2(idx+71.)-.5);
    q.xz=rot(2.3*r)*q.xz;
    float z=ramp(13.,29.,length(idx*3.7));
    float top=2.61*r+4.7*z*(.38+.52*r)-.62;
    float d=max((max(abs(q.x),abs(q.z))-.38-r*.53),q.y-top);
    d=min(d,max(max(abs(q.x),abs(q.z))-.31-r*.27,q.y-top-.58));
    d=min(d,max(max(abs(q.x+.13),abs(q.z))-.062,q.y-top-1.18));
    float guard=max(abs(q.y-2.)-6.2,max(.64,2.8-max(abs(q.x),abs(q.z))));
    return nearer(m,vec2(min(d,guard),6.));
}
vec3 clouds(vec3 o,vec3 d) {
    vec3 c=air*1.24;
    float hill=f5(vec3(d.x*6.46,d.z*7.,1.61))*.54-.312;
    if(d.y<hill)c=air*.69;
    if(d.y<-.055)return c;
    float layer=(25.-o.y)/max(.15,d.y);
    float maxDist=(38.-o.y)/max(.15,d.y);
    float skip=(maxDist-layer)/19.;
    float phase=fract(52.982*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))));
    float optical=0.;
    vec3 sum=vec3(0.);
    for(int i=0;i<19;i++){
        vec3 p=o+d*(layer+(float(i)+phase)*skip);
        vec3 v=p-vec3(0.,29.,8.);
        float l=length(v.xz);
        v.xz=rot(.132*T+.92*exp(-.00083*l*l))*v.xz;
        vec3 q=vec3(v.x*.071-T*.462,v.y*.195,v.z*.091);
        vec3 dome=q+nV(q*.797)*1.38;
        float f=f5(dome)+.23*(f3(dome*4.82)-.5);
        float density=ramp(.375,.786,f)*ramp(24.,28.,p.y)*.57*skip;
        float halo=exp(-.00396*l*l);
        vec3 light=mix(vec3(.003,.007,.027),vec3(.119,.047,.151),ramp(.73,.37,f));
        light+=violet*(.145+.39*leader)*halo*(.3+.7*f);
        light+=lightning*flash*halo*1.67*(.16+.86*ramp(.77,.428,f));
        light+=amber*.044*exp(-.012*sq(l-21.5));
        sum+=exp(-optical)*density*light;
        optical+=density;
    }
    vec3 high=vec3(.097,.095,.23)*.65;
    return mix(c,sum+high*exp(-optical),ramp(max(-.053,hill-.014),max(.173,hill+.05),d.y));
}
vec3 face(vec3 p,vec3 n,float id,float t,vec3 d){
    vec2 v=planar(p,n);
    vec3 j=cladding(v*1.51,t/res.y);
    vec3 R=reflect(d,n);
    float ao=occlusion(p,n,.047);
    float power=charge;
    if(id<4.5)power*=ramp(.29,.59,T-.097*ramp(6.1,10.,length(p.xz-mainTower.xz)));
    vec3 c=vec3(.0);
    vec3 light=vec3(0.);
    vec3 paint=vec3(.146,.143,.193)*j.x;
    if(id==2.)paint*=vec3(1.63,.917,.545);
    if(id==4.)paint*=vec3(2.18,1.72,1.37);
    if(id==3.)c+=violet*(.28+1.94*leader+8.43*power)+lightning*.415*charge;
    if(id==5.) {
        float f=f5(vec3(v*.62,.921));
        float river=ramp(.028,.003,abs(f-.49))*ramp(.27,.641,n2(v*.14));
        float lava=f3(p*1.68);
        c+=amber*(river*(.26+2.6*lava*lava)+.021*lava);
        paint=vec3(.097,.032,.041)*lava;
    }
    if(id==6.) {
        paint*=.26+.93*f3(p*2.761);
        float window=ramp(.143,.213,edge2(v*vec2(5.42,7.76)))*step(.79,h2(v*vec2(5.42,7.76)));
        float area=ramp(.27,.67,n2(p.xz*.188));
        float cityPower=ramp(.53,.774,T-.004*length(p.xz));
        c+=amber*window*(.12+.68*cityPower)*ramp(.95,.64,n.y)*(.41+1.15*area);
    }
    for(int i=0;i<3;i++){
        vec3 centre=(i==0?mainTower:(i==1?east:west));
        float scale=i==0?1.:(i==1?.62:.794);
        vec3 g=p-centre;
        vec3 q=centre+scale*vec3(.0,17.,0.)-p;
        float dist=length(q);
        vec3 dir=q/max(.01,dist);
        float sun=sat(dot(n,dir));
        float strike=(i==0?flash:relay);
        vec3 lightColour=lightning*(strike*15.1+.59*leader)+violet*(.31+1.57*charge);
        float fall=1./(1.+.081*dist*dist);
        vec3 spec=lightColour*pow(sat(dot(R,dir)),21.)*.97;
        c+=(paint*sun*lightColour+spec)*fall*ao;
        float ringDist=length(vec2(length(g.xz)-3.34*scale,g.y-14.1*scale));
        c+=violet*(.036+1.84*power)*exp(-ringDist*2.17);
    }
    float rim=pow(1.-sat(-dot(d,n)),2.31);
    light+=mix(vec3(.17,.049,.029),vec3(.24,.238,.57),sat(n.y+.47))*(.51+.63*leader+2.14*flash);
    c+=paint*light*ao;
    c+=lightning*sat(R.y+.17)*(.061+.73*flash+.38*charge)*rim;
    c+=amber*(.092+.21*charge)*sat(-R.y)*(rim+.024);
    c+=amber*j.y*.914;
    return c;
}
// The lightning lives in the plane containing the two electrodes, including the forks.
float makeArc(float u,float id){
    float w=sqrt(max(.0,u*(1.-u)));
    float time=2.21*T;
    vec2 p=vec2(u*9.87,id+time);
    float sum=.61*n2(p)+.27*n2(p*2.42)+.15*n2(p*5.91)+.09*n2(p*12.71)+.054*n2(p*29.71);
    return (.591-sum)*w*.473;
}
float thread(vec2 p,vec2 a,vec2 b,float seedN){
    vec2 v=b-a;
    float len=length(v);
    vec2 dir=v/len;
    vec2 q=p-a;
    float u=sat(dot(q,dir)/len);
    vec2 side=vec2(-dir.y,dir.x);
    float pt=clamp(floor(u*84.)-1.,0.,81.)/84.;
    vec2 prev=v*pt+side*len*makeArc(pt,seedN);
    float best=len;
    for(int k=1;k<4;k++){
        float u1=pt+float(k)/84.;
        vec2 next=v*u1+side*len*makeArc(u1,seedN);
        vec2 edge=next-prev;
        best=min(best,length(q-prev-edge*sat(dot(q-prev,edge)/dot(edge,edge))));
        prev=next;
    }
    return best;
}
vec3 arc(vec3 o,vec3 d,float stop,vec3 a,vec3 b,float seedN,float power) {
    if(power<.001)return vec3(0.);
    vec3 axis=normalize(b-a);
    vec3 up=normalize(cross(axis,o-a));
    vec3 normal=cross(axis,up);
    float at=dot(a-o,normal)/dot(d,normal);
    if(at<0.||at>stop+.076)return vec3(0.);
    vec3 q=o+d*at-a;
    vec2 p=vec2(dot(q,axis),dot(q,up));
    float l=length(b-a);
    float dist=thread(p,vec2(0.),vec2(l,.0),seedN);
    float forks=100.;
    for(int j=0;j<7;j++){
        float i=float(j);
        float u=.093+.118*i;
        vec2 orig=vec2(u,makeArc(u,seedN))*l;
        float r=hash(43.+i+seedN);
        vec2 tip=orig+vec2(.19+.17*r,(.061+.21*r)*(j%2==0?1.:-1.))*l;
        forks=min(forks,thread(p,orig,tip,seedN+i+13.));
    }
    float thickness=1.12*at/res.y;
    vec3 c=vec3(.48,.716,1.)*exp(-dist/max(thickness,.038))*14.;
    float u=sat(p.x/l);
    float spray=length(p-vec2(u,makeArc(u,seedN))*l);
    c+=lightning*(1.84*exp(-dist*6.71)+.31*exp(-.93*mix(abs(p.y),spray,.34)));
    c+=violet*2.42*exp(-forks/max(.015,thickness*.88))+lightning*.123*exp(-forks*6.1);
    return c*power;
}
void main(){
    leader=pulse(.018,.237,.311,.639,T);
    flash=pulse(.278,.34,.377,.596,T);
    relay=pulse(.385,.559,.686,.932,T);
    charge=ramp(.337,.617,T);
    spin=1.34*T+.87*charge;
    vec3 o=vec3(-15.8+26.33*T,6.26+11.72*T,-17.76+6.51*T);
    vec3 d=aim(o,vec3(1.24+1.82*T,10.42+2.53*T,7.61),.755-.086*T,-.116+.21*T,uv());
    vec2 hit=traceRay(o,d,.021,77.,163,.97,.00042);
    vec3 c;
    if(hit.y<0.)c=clouds(o,d)+lightning*flash*.093*ramp(.27,-.02,d.y);
    else{
        vec3 p=o+d*hit.x;
        vec3 n=normalAt(p,.00034*hit.x+.00071);
        c=face(p,n,hit.y,hit.x,d);
        vec3 low=air*.898+amber*.031*exp(-.227*abs(p.y));
        low+=lightning*flash*.104;
        c=mix(c,low,1.-exp(-.017*hit.x-.0011*sq(max(0.,hit.x-28.))));
    }
    float valleyT=min(57.,(o.y-4.2)/max(.047,-d.y));
    vec3 mist=o+d*min(hit.x,valleyT);
    float cloud=ramp(11.9,.37,mist.y)*f3(mist*vec3(.12,.3,.11)+vec3(T,.15*T,.74*T));
    vec3 fogTint=air*(.67+.81*cloud)+amber*.034+lightning*flash*.076;
    c=mix(c,fogTint,.84*cloud*ramp(6.,27.,hit.x));
    vec3 tip=mainTower+vec3(0.,19.,0.);
    c+=arc(o,d,hit.x,tip,tip+vec3(6.1,21.,-.63),21.,flash+.19*leader);
    c+=arc(o,d,hit.x,tip,west+vec3(0.,19.*.794,0.),1.,relay*.83);
    c+=arc(o,d,hit.x,tip,east+vec3(0.,19.*.62,0.),35.,ramp(.43,.62,T)*(.69+.24*sin(T*15.2)));
    printLight(c*.83);
}
