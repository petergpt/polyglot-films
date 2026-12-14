// 12. A messenger dives through the flood arches and escapes the gorge.
const vec3 key=vec3(-.412,.821,-.393);
const vec3 mist=vec3(.371,.614,.559);
const vec3 sunTint=vec3(1.71,1.49,.72);
const vec3 spray=vec3(.392,.976,.961);
vec3 ship;
mat3 aircraft;
float wings;
float gorge(float z){return 2.64*sin(.126*z-1.48)+.026*z;}
vec3 course(float z){
    return vec3(gorge(z)+2.71*sin(.152*z+.514),
                6.96+2.93*sin(.109*z+1.13)-2.39*ramp(19.,41.,z)+3.23*ramp(62.,83.,z)+13.53*ramp(89.,109.,z),z);
}
vec2 gateway(vec3 q,float gate){
    float span=gate>80.?33.:16.;
    float bound=box(q-vec3(0.,12.,0.),vec3(span+1.,18.,2.34));
    if(bound>.61)return vec2(bound,2.);
    q.x=abs(q.x);
    float r=length(vec2(q.x,(q.y-4.81)*1.17));
    float voidDoor=q.y>4.81?r:q.x;
    float arch=max(box(q-vec3(.0,6.13,.0),vec3(span,7.71,1.19)),7.83-voidDoor);
    vec2 m=vec2(arch*.84,2.);
    m=nearer(m,vec2(max(abs(q.z)-1.435,abs(voidDoor-8.18)-.337)*.84,3.));
    m=nearer(m,vec2(max(abs(q.z)-1.362,abs(voidDoor-8.976)-.211)*.84,4.));
    m=nearer(m,vec2(box(q-vec3(.0,13.82,.0),vec3(span,.197,1.637)),3.));
    m=nearer(m,vec2(box(q-vec3(.0,13.086,.0),vec3(span,.151,1.44)),4.));
    vec3 v=q-vec3(9.673,8.65,.0);
    m=nearer(m,vec2(bevel(v,vec3(.728,10.36,1.982),.32),3.));
    m=nearer(m,vec2(box(v-vec3(.0,10.31,.0),vec3(1.07,.621,2.213)),4.));
    m=nearer(m,vec2(bevel(v-vec3(.0,12.36,.0),vec3(.522,1.634,1.43),.25),2.));
    v.z=abs(v.z);
    m=nearer(m,vec2(box(v-vec3(.0,1.147,1.958),vec3(.143,7.36,.072)),5.));
    if(gate>80.){
        vec3 pillar=q-vec3(18.42,10.6,.0);
        m=nearer(m,vec2(bevel(pillar,vec3(1.684,13.43,2.213),.73),3.));
        m=nearer(m,vec2(box(pillar-vec3(.0,12.26,.0),vec3(1.82,.371,2.186)),4.));
        m=nearer(m,vec2(box(pillar-vec3(.0,15.12,.0),vec3(.421,2.76,.851)),2.));
    }
    if(gate<45.&&q.x<3.816){
        m=nearer(m,vec2(box(q-vec3(.0,14.73,.0),vec3(.982,1.21,.88)),3.));
        m=nearer(m,vec2(box(q-vec3(.0,15.831,.0),vec3(1.271,.171,1.149)),4.));
    }
    q.x=repeatS(q.x,gate>45.&&gate<80.?2.876:1.72);
    m=nearer(m,vec2(box(q-vec3(.0,14.62,.0),vec3(.373,.88,1.146)),2.));
    return m;
}
vec2 field(vec3 p){
    float ext=ramp(64.,89.,p.z);
    float side=abs(p.x-gorge(p.z));
    float rough=11.77+2.41*sin(p.z*.322+p.y*.083)+ext*15.7;
    float b=rough-side-2.65;
    if(b<2.53){
        vec3 u=p*vec3(.467,.131,.383);
        float stone=3.38*n3(u)+.64*n3(u*vec3(1.71,7.71,1.7));
        b=rough-side+(stone-2.03);
        b=max(b,p.y-(21.34+17.64*n3(u*.27)-9.417*ext));
        b*=.482;
    }else b*=.611;
    vec2 m=nearer(vec2(b,1.),vec2(p.y,6.));
    if(p.z>78.){
        vec3 q=p-vec3(0.,.0,119.);
        float idx=clamp(floor(q.x/10.7+.5),-5.,5.);
        float idz=clamp(floor(q.z/17.3+.5),0.,3.);
        float h=h2(vec2(idx+8.,idz));
        q.x-=10.7*idx+(h-.5)*2.38;
        q.z-=17.3*idz+hash(idx+4.)*3.;
        float tower=length(q.xz)-(.94+2.57*h)*(.3+.92*sat(1.-p.y*.023));
        tower=max(tower+.627*n3(p*vec3(.748,.152,.768)),p.y-(14.71+17.21*h+4.163*idz));
        m=nearer(m,vec2(.826*tower,1.));
        if(abs(idx)<5.&&idz<3.)m.x=min(m.x,3.56);
    }else m.x=min(m.x,8.);
    float gate=22.6+33.1*clamp(floor((p.z-22.6)/33.1+.5),0.,2.);
    m=nearer(m,gateway(p-vec3(gorge(gate),.0,gate),gate));
    return m;
}
vec3 satellite(vec3 d,vec3 c){
    vec3 pole=normalize(vec3(.093,.677,.747));
    vec3 right=normalize(cross(Y,pole));
    vec3 up=cross(pole,right);
    float q=dot(d,pole);
    if(q<.642)return c;
    vec2 p=rot(.329)*vec2(dot(d,right),dot(d,up))/q;
    float dist=length(p);
    float R=length(p*vec2(1.,4.61));
    vec3 ice=vec3(1.21,.882,.573);
    if(dist<.331){
        vec3 n=normalize(vec3(p,sqrt(.331*.331-dist*dist)));
        float belt=f5(n*vec3(1.41,16.49,1.8));
        vec3 gas=mix(vec3(.361,.116,.068),vec3(1.62,.84,.461),belt);
        gas*=.317+1.22*sat(dot(n,normalize(vec3(-.612,.848,.347))));
        gas+=ice*pow(1.-n.z,2.);
        c=mix(c,gas,.816);
    }
    if(p.y<.0||dist>=.331){
        float bands=pulse(.428,.461,.712,.739,R)*(1.-pulse(.539,.544,.557,.568,R));
        float w=.69+.24*sin(R*451.)+.081*sin(R*147.);
        c=mix(c,ice,bands*w);
    }
    return c;
}
vec3 sky(vec3 d) {
    float up=sat(d.y);
    vec3 c=mix(mist,vec3(.116,.384,.511),up);
    c=satellite(d,c);
    c=mix(c,vec3(1.38,1.54,1.271),.611*ramp(.444,.694,f5(vec3(2.73*d.xz/(.134+up),.782))));
    float k=sat(dot(d,key));
    c+=sunTint*(pow(k,11.)+11.*pow(k,241.));
    return c;
}
vec2 planeBody(vec3 p) {
    p.x=abs(p.x);
    float reach=2.17-.62*wings;
    float f=sat((p.x-.28)/(reach-.28));
    float sweep=.111+.688*wings;
    float dz=p.z+.233+f*sweep+.219*sin(PI*f);
    float dy=p.y+.161*sin(3.981*f)-f*f*.161;
    float width=.721-.563*f;
    float plane=max(box2(vec2(dy,dz),vec2(.065+.051*(1.-f),width)),p.x-reach);
    vec2 m=vec2(.529*plane,f>.798&&f<.913?9.:7.);
    m=nearer(m,vec2(rod(p,vec3(.0,.013,-.771),vec3(.0,.0,.693),.291),7.));
    vec3 cockpit=(p-vec3(.0,.16,.359))*vec3(1.,1.,.526);
    m=nearer(m,vec2((length(cockpit)-.246),8.));
    m=nearer(m,vec2(cylinder(p.xzy-vec3(.483,-.487,-.071),.173,.749),8.));
    m=nearer(m,vec2(cylinder(p.xzy-vec3(.483,-1.183,-.071),.184,.096),9.));
    m=nearer(m,vec2(cylinder(p.xzy-vec3(.483,-1.278,-.071),.128,.021),10.));
    vec3 fin=p-vec3(.483,.178,-.731);
    fin.x-=.369*fin.y;
    fin.z+=.487*fin.y;
    m=nearer(m,vec2(.741*box(fin,vec3(.039,.345,.223)),7.));
    m=nearer(m,vec2(box(p-vec3(reach-.056,.278,-.233-sweep),vec3(.043,.124,.155)),8.));
    return m;
}
vec2 planeRay(vec3 a,vec3 b){
    float k=-dot(a,b);
    float r=6.04-dot(a,a)+k*k;
    if(r<.0)return vec2(0.,-1.);
    r=sqrt(r);
    float t=k-r;
    for(int i=0;i<91;i++){
        vec2 m=planeBody(a+b*t);
        if(m.x<.00135)return vec2(t,m.y);
        t+=m.x;
        if(t>k+r)break;
    }
    return vec2(.0,-1.);
}
vec3 paint(vec3 a,vec3 b,vec2 m) {
    vec3 p=a+b*m.x;
    vec2 e=vec2(.0018,.0);
    vec3 n=normalize(vec3(planeBody(p+e.xyy).x-planeBody(p-e.xyy).x,planeBody(p+e.yxy).x-planeBody(p-e.yxy).x,planeBody(p+e.yyx).x-planeBody(p-e.yyx).x));
    vec3 metal=vec3(.013,.019,.027);
    if(m.y==10.)return vec3(.253,1.93,4.5);
    vec3 albedo=m.y==7.?vec3(.967,.048,.008):m.y==9.?vec3(1.02,.937,.673):metal;
    vec3 lacquer=cladding(planar(p,n)*4.71,.007);
    albedo*=.684+.356*lacquer.x;
    float w=abs(p.x);
    if(w>.631&&w<.721)albedo=mix(albedo,metal,.847);
    if(m.y==7.&&w>.617){
        float seam=abs(p.z+.491+.64*wings*w);
        albedo*=.37+.63*ramp(.007,.014,seam);
    }
    if(m.y==7.&&p.x*p.x<.009)albedo=mix(albedo,metal,.78);
    vec3 l=aircraft*key;
    float f=1.-sat(-dot(n,b));
    vec3 c=albedo*(vec3(.422,.486,.418)+sunTint*sat(dot(l,n))*.723);
    c+=.11*sky(transpose(aircraft)*reflect(b,n))*pow(f,3.);
    c+=sunTint*pow(sat(dot(l,reflect(b,n))),49.)*.87;
    c+=.16*spray*exp(-6.*length(vec3(abs(p.x)-.484,p.y+.064,p.z+1.191)));
    return c;
}
vec3 exhaust(vec3 a,vec3 b){
    vec3 c=vec3(.0);
    for(int i=0;i<2;i++){
        vec3 p=a-vec3(i==0?-.483:.483,-.071,-1.278);
        float t=-p.z/b.z;
        vec2 delta=p.xy+t*b.xy;
        float r=length(delta);
        c+=vec3(.061,.41,.73)*exp(-9.7*r);
        float l=1.53*sat(dot(delta,b.xy)*b.z/(1.53*dot(b.xy,b.xy)+.003));
        float line=length(delta-b.xy*l/max(.01,b.z));
        c+=vec3(.081,.521,1.13)*exp(-27.*line)*(1.-.63*l);
    }
    return c;
}
vec3 stoneAndWater(vec3 o,vec3 d,vec2 m){
    if(m.y<.0)return sky(d);
    vec3 p=o+m.x*d;
    float fp=.00044*m.x;
    vec3 n=normalAt(p,m.y==1.?.018+fp*2.41:.0031+fp);
    float ao=occlusion(p,n,.217);
    float sunVis=visibility(p+n*(.036+fp),key,.085,35.,33,9.);
    vec3 col;
    float fine=f3(p*4.728);
    float broad=f3(p*.722);
    if(m.y==1.) {
        vec3 chips=nV(p*6.772);
        n=normalize(n+.46*(chips-.5));
        float moss=ramp(.503,.784,broad+n.y*.536+.228*(fine-.53));
        col=vec3(.139,.16,.117)*(.31+fine+chips.x*.33);
        col=mix(col,vec3(.097,.318,.022)*(.343+fine+.67*chips.y),moss);
    }else if(m.y==6.) {
        vec3 f=nV(vec3(p.x*.953,p.z*1.48,.0)+T*1.184);
        n=normalize(n+.142*(f-.51)+.079*(nV(p*7.15)-.53));
        float k=clamp(floor((p.z-9.714)/15.37+.5),0.,5.);
        float side=(p.x-gorge(p.z))*(mod(k,2.)<1.?1.:-1.);
        float dz=p.z-(9.714+k*15.37);
        float fr=.067+.67*pow(1.-sat(-dot(n,d)),3.);
        col=vec3(.011,.172,.139)*(.821+fine);
        col=mix(col,sky(reflect(d,n))*.532,fr);
        float radius=length(vec2(dz,max(.0,7.471-side)));
        col=mix(col,vec3(.777,.95,.916),ramp(2.72,.661,radius+.772*f3(p*2.7+T*2.))*(.691+.51*fine));
    }else{
        vec2 u=planar(p,n);
        vec3 plate=cladding(u*vec2(.849,1.21),fp);
        col=m.y==2.?vec3(.093,.133,.097):m.y==3.?vec3(.217,.321,.232):vec3(.612,.379,.096);
        col*=plate.x*(.44+fine);
        float gate=22.6+33.1*clamp(floor((p.z-22.6)/33.1+.5),0.,2.);
        vec2 v=vec2(abs(p.x-gorge(gate)),(p.y-4.81)*1.17);
        float base=v.y<.0?v.x:length(v);
        float theta=v.y<.0?v.y/8.18:atan(v.y,v.x);
        vec2 shape=vec2((fract(theta*18.457)-.5)*.49,base-8.191);
        float glyph=abs(length(shape)-.128);
        float band=ramp(.028+fp,.008,glyph)*ramp(.08,.018,fp);
        if(m.y==3.)col=mix(col,vec3(.966,.617,.192),band);
        if(m.y==4.)col*=.53+.71*ramp(.12,.32,bar(theta*39.));
        if(v.y>9.4&&abs(v.x)<1.32){
            float sigil=abs(v.x)+abs(v.y-11.27);
            col=mix(col,vec3(.831,.513,.147),ramp(.079,.05,abs(sigil-.718)));
        }
        float stain=f3(p*vec3(1.86,.171,1.29))+.168*(fine-.5);
        float moss=ramp(.582,.843,stain+.311*n.y);
        col=mix(col,vec3(.092,.272,.013)*(.47+fine),moss);
    }
    vec3 light=vec3(.143,.231,.253)+sat(dot(n,key))*sunTint*sunVis;
    vec3 c=col*light*ao;
    if(m.y==5.)c+=vec3(.43,1.19,.406);
    float spec=pow(sat(dot(reflect(d,n),key)),m.y==6.?74.:9.);
    c+=sunTint*spec*sunVis*(m.y==6.?.89:.031);
    return mix(c,mist,1.-exp(-m.x*(.004+.0047*ramp(9.,.0,p.y))-.00011*m.x*m.x));
}
vec3 shafts(vec3 o,vec3 d,float depth) {
    float shafts=.0;
    float fog=.0;
    float span=min(depth,35.);
    for(int i=0;i<13;i++){
        float t=(float(i)+.5)*span/13.;
        vec3 p=o+d*t;
        vec3 peak=p+key*max(.0,24.-p.y);
        float gap=abs(peak.x-gorge(peak.z));
        float aperture=ramp(11.36,5.24,gap);
        float opening=ramp(.53,.93,n3(peak*vec3(.351,.0,.238)));
        float gate=22.6+33.1*clamp(floor((p.z-22.6)/33.1+.5),0.,2.);
        float dark=abs((p+key*max(.0,14.-p.y)).z-gate);
        float noShade=ramp(1.51,2.73,dark);
        shafts+=aperture*opening*noShade*ramp(23.,3.,p.y);
    }
    return sunTint*(.0052*shafts*span/13.);
}
vec3 curtains(vec3 o,vec3 d,float depth,vec3 c){
    for(int i=0;i<6;i++){
        float k=float(5-i);
        float z=9.714+15.37*k;
        float t=(z-o.z)/d.z;
        if(t<.075||t>depth)continue;
        vec3 p=o+t*d;
        float signX=mod(k,2.)<1.?1.:-1.;
        float x=(p.x-gorge(p.z))*signX;
        vec3 b=vec3(p.x*1.47,p.y*.316+T*5.71,k*1.33);
        float foam=f3(b*1.934);
        float lip=7.216+.704*n3(b*.473);
        float fall=ramp(lip-.36,lip+.56,x)*ramp(13.,10.,x)*ramp(34.,24.,p.y)*ramp(93.,78.,p.z);
        float streak=f5(b*vec3(3.41,.73,1.));
        float a=.372+.738*ramp(.29,.734,streak);
        float boil=ramp(4.671,.0,p.y)*ramp(4.93,8.16,x+foam);
        vec3 w=vec3(.541,.887,.782)*(.378+foam);
        c=mix(c,mix(w,mist,sat(t*.025)),sat(.79*fall*a+.54*boil)*ramp(.0,1.18,p.y));
    }
    return c;
}
void main(){
    ship=course(5.84+98.*T);
    float bank=.641*sin(.152*ship.z+.514)+.15*cos(.119*ship.z);
    wings=pulse(12.,21.,27.,35.,ship.z)+pulse(43.,53.,58.,66.,ship.z);
    vec3 forward=normalize(course(ship.z+.126)-course(ship.z-.126));
    vec3 right=normalize(cross(Y,forward));
    vec3 up=cross(forward,right);
    vec2 twist=vec2(cos(bank),sin(bank));
    aircraft=transpose(mat3(right*twist.x+up*twist.y,up*twist.x-right*twist.y,forward));
    vec3 o=course(ship.z-6.73)+vec3(1.33*cos(.113*ship.z),1.58,.0);
    vec3 target=ship+vec3(.434*cos(13.*T),.765-1.411*ramp(91.,105.,ship.z),.0);
    vec3 d=aim(o,target,.813,-.337*bank,uv());
    vec3 a=aircraft*(o-ship), b=aircraft*d;
    vec2 flyer=planeRay(a,b);
    float depth;
    vec3 c;
    if(flyer.y>.0){
        depth=flyer.x;
        c=paint(a,b,flyer);
    }else{
        vec2 m=traceRay(o,d,.03,115.,178,.961,.000426);
        depth=m.x;
        c=stoneAndWater(o,d,m);
        c=curtains(o,d,m.x,c);
    }
    if(depth>2.)c+=exhaust(a,b);
    c+=shafts(o,d,depth);
    printLight(c*(1.-.219*dot(uv(),uv())));
}
