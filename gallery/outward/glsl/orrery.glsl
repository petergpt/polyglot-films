// Air Mail, world 16. A rotary post office in high orbit.
const vec3 key=vec3(-.591,.701,-.397);
const vec3 gold=vec3(.547,.231,.051);
const vec3 brass=vec3(.423,.162,.036);
const vec3 ivory=vec3(.846,.771,.598);
const vec3 wax=vec3(.771,.021,.009);
const vec3 indigo=vec3(.011,.071,.273);
const vec3 enamel=vec3(.013,.108,.131);
const vec3 iron=vec3(.021,.032,.047);
const vec3 ion=vec3(.081,.87,1.71);
const vec3 sunlight=vec3(1.59,1.137,.718);
const float focal=.925;
const float glassZ=-.817;
float now,closure,opening,charge,travel,spin;
vec3 mail,viewDirection;
float tooth(vec3 p,float count,float r,vec3 w,float a){
    vec2 q=spokes(rot(a)*p.xy,count);
    return box(vec3(q.x-r,q.y,p.z),w);
}
vec2 seal(vec3 p) {
    vec3 q=p-Z*glassZ;
    float bound=length(q)-.224;
    if(bound>.094)return vec2(bound,7.);
    vec2 m=vec2(cylinder(q.xzy-vec3(.0,.038,.0),.176,.034),7.);
    vec3 a=q;
    a.xy=spokes(rot(-.056*now)*q.xy,26.);
    m=nearer(m,vec2(length(vec3(a.x-.166,a.y,a.z-.032))-.022,7.));
    m=nearer(m,vec2(torus(q-Z*.003,.159,.009),7.));
    m=nearer(m,vec2(torus(q,.145,.005),3.));
    m=nearer(m,vec2(ring(q,.128,.014,.006),2.));
    m=nearer(m,vec2(torus(q+Z*.002,.112,.004),3.));
    m=nearer(m,vec2(tooth(q+Z*.006,64.,.129,vec3(.009,.0032,.004),now*.0137),3.));
    vec3 v=q;
    v.xy=spokes(rot(.067*now)*q.xy,16.);
    m=nearer(m,vec2(length(v-vec3(.153,.0,-.003))-.0051,4.));
    return m;
}
vec2 courier(vec3 w){
    vec3 p=w-mail;
    float bound=box(p-vec3(.113,.0,.0),vec3(2.193,1.184,.94));
    if(bound>.32)return vec2(bound,1.);
    float nose=max(.0,p.x-1.163);
    float shell=max(length(vec3(.634*nose,p.yz))-.696,-p.x-1.21);
    vec2 m=vec2(shell,1.);
    m=nearer(m,vec2(cylinder(p.zxy-Y*1.126,.707,.111),7.));
    m=nearer(m,vec2(cylinder(p.zxy-Y*.974,.719,.023),3.));
    m=nearer(m,vec2(cylinder(p.zxy-Y*1.274,.706,.018),3.));
    m=nearer(m,vec2(cylinder(p.zxy+Y*1.161,.714,.099),2.));
    m=nearer(m,vec2(cylinder(p.zxy+Y*1.286,.637,.061),3.));
    m=nearer(m,vec2(cylinder(p.zxy+Y*1.389,.467,.157),5.));
    float bore=.333+.348*sat(-p.x-1.296);
    m=nearer(m,vec2(max(length(p.yz)-bore,abs(p.x+1.561)-.241)*.918,2.));
    m=nearer(m,vec2(cylinder(p.zxy+Y*1.771,.521,.057),3.));
    m=nearer(m,vec2(cylinder(p.zxy+Y*1.843,.421,.041),8.));
    m=nearer(m,vec2(cylinder(p.zxy+Y*1.364,.491,.027),8.));
    // A pair of swept tail surfaces with separate brass edges.
    vec3 fin=p;
    fin.y=abs(fin.y);
    float f=sat((fin.y-.536)/.602);
    fin.x+=.83*f;
    float outside=box(fin-vec3(-.997,.836,.0),vec3(.419-.276*f,.308,.079));
    m=nearer(m,vec2(.51*outside,3.));
    float inside=box(fin-vec3(-.994,.826,.0),vec3(.371-.272*f,.269,.092));
    m=nearer(m,vec2(.51*inside,7.));
    // Mail caught beneath a bevelled travel case.
    vec3 holder=p+Z*.622;
    m=nearer(m,vec2(bevel(holder,vec3(.956,.579,.117),.089),2.));
    m=nearer(m,vec2(bevel(holder+Z*.083,vec3(.891,.528,.042),.041),3.));
    m=nearer(m,vec2(bevel(p+Z*.746,vec3(.817,.469,.016),.011),6.));
    m=nearer(m,seal(p));
    vec3 v=vec3(abs(p.x),abs(p.y),p.z);
    m=nearer(m,vec2(cylinder(v.xzy-vec3(.901,-.723,.489),.026,.026),4.));
    // Porthole on the forward cheek.
    vec3 port=p-vec3(1.649,.056,-.607);
    port.xz=rot(-.326)*port.xz;
    m=nearer(m,vec2(cylinder(port.xzy,.208,.071),2.));
    m=nearer(m,vec2(torus(port+Z*.071,.17,.029),3.));
    m=nearer(m,vec2(length(port+Z*.024)-.153,9.));
    m=nearer(m,vec2(tooth(port+Z*.087,12.,.179,vec3(.016,.013,.017),.0),5.));
    // The throat is cooled by a ribbed brass heat exchanger.
    vec3 engine=p.yzx+Z*1.471;
    m=nearer(m,vec2(tooth(engine,23.,.496,vec3(.061,.019,.164),.0),3.));
    m=nearer(m,vec2(torus(engine-Z*.237,.647,.031),3.));
    m=nearer(m,vec2(torus(engine-Z*.491,.694,.019),5.));
    return m;
}
vec2 support(vec3 p){
    p.y=abs(p.y);
    vec3 q=p-vec3(-2.911,1.921,-.136);
    vec2 m=vec2(cylinder(q.xzy,.597,.874),5.);
    m=nearer(m,vec2(cylinder(q.xzy+Y*.873,.526,.087),3.));
    m=nearer(m,vec2(cylinder(q.xzy+Y*.975,.371,.052),2.));
    m=nearer(m,vec2(torus(q+Z*1.031,.291,.034),4.));
    m=nearer(m,vec2(tooth(q+Z*.714,39.,.589,vec3(.061,.027,.109),opening+.012*now),3.));
    m=nearer(m,vec2(torus(q+Z*.959,.441,.021),5.));
    m=nearer(m,vec2(cylinder(q.xzy+Y*1.053,.093,.041),3.));
    vec3 hub=q+Z*1.031;
    hub.xy=spokes(rot(-opening*1.528)*hub.xy,8.);
    m=nearer(m,vec2(cylinder(hub.xzy-X*.193,.044,.044),3.));
    vec3 pivot=q;
    pivot.xy=rot(-opening*1.181)*pivot.xy;
    vec3 tip=vec3(2.314,-1.037,.0);
    m=nearer(m,vec2(rod(pivot,vec3(.0),tip,.216),2.));
    vec3 beam=pivot;
    beam.z=abs(beam.z);
    m=nearer(m,vec2(rod(beam,vec3(.0,.0,.197),tip+Z*.197,.083),3.));
    m=nearer(m,vec2(rod(beam,vec3(.173,.267,.163),tip+vec3(-.631,.496,.163),.103),3.));
    m=nearer(m,vec2(rod(beam,tip+vec3(-.631,.496,.163),tip+Z*.163,.116),2.));
    m=nearer(m,vec2(rod(beam,vec3(.163,-.277,.041),tip+vec3(-.148,-.196,.041),.067),5.));
    vec3 weld=pivot;
    weld.xy=rot(.4212)*weld.xy;
    weld.x-=1.314;
    weld.x=repeatN(weld.x,.317,2.);
    m=nearer(m,vec2(bevel(weld,vec3(.034,.249,.287),.026),5.));
    m=nearer(m,vec2(cylinder(weld.xzy+Y*.299,.043,.019),3.));
    vec3 shoe=pivot-tip;
    m=nearer(m,vec2(cylinder(shoe.xzy,.261,.401),3.));
    m=nearer(m,vec2(cylinder(shoe.xzy+Y*.404,.153,.052),5.));
    m=nearer(m,vec2(torus(shoe+Z*.443,.137,.018),4.));
    m=nearer(m,vec2(cylinder(shoe.xzy+Y*.461,.086,.037),3.));
    m=nearer(m,vec2(bevel(shoe+Y*.113,vec3(.372,.097,.291),.061),7.));
    vec3 shaft=vec3(-.711,1.522,.147);
    vec3 stop=tip*.736;
    stop.xy=rot(opening*1.181)*stop.xy;
    m=nearer(m,vec2(rod(q,shaft,stop,.077),3.));
    m=nearer(m,vec2(rod(q,shaft,mix(shaft,stop,.47),.134),5.));
    m=nearer(m,vec2(rod(q,vec3(.0),shaft,.177),2.));
    m=nearer(m,vec2(cylinder((q-shaft).xzy,.226,.221),3.));
    m=nearer(m,vec2(torus(q-shaft+Z*.219,.163,.023),5.));
    vec3 piston=q-shaft;
    vec3 axis=normalize(stop-shaft);
    float level=dot(piston,axis);
    float radial=length(piston-level*axis);
    float row=repeatN(level-.511,.078,5.);
    m=nearer(m,vec2(box2(vec2(row,radial),vec2(.017,.178)),3.));
    m=nearer(m,vec2(box(q+X*1.331,vec3(1.431,.297,.463)),2.));
    m=nearer(m,vec2(box(q+X*1.211+Z*.497,vec3(1.337,.061,.061)),4.));
    m=nearer(m,vec2(box(q+X*2.53,vec3(.369,1.973,.612)),3.));
    return m;
}
vec2 lattice(vec3 p,float r,float count,float a){
    float rr=length(p.xy);
    float bound=max(abs(p.z)-.648,abs(rr-r)-1.177);
    if(bound>.31)return vec2(bound,2.);
    vec3 v=p;
    v.xy=spokes(rot(a)*p.xy,count);
    v.x-=r;
    float segment=r*sin(PI/count);
    vec3 q=vec3(rr-r,p.z,.0);
    vec2 m=vec2(box2(vec2(abs(q.x)-.771,p.z),vec2(.126,.219)),2.);
    m=nearer(m,vec2(box2(vec2(abs(q.x)-.823,p.z+.214),vec2(.106,.049)),3.));
    m=nearer(m,vec2(box2(vec2(abs(q.x)-.647,p.z+.211),vec2(.031,.037)),4.));
    m=nearer(m,vec2(bevel(v,vec3(.669,.093,.106),.067),3.));
    v.y=abs(v.y);
    m=nearer(m,vec2(rod(v,vec3(-.699,.0,.0),vec3(.691,segment,.0),.046),3.));
    m=nearer(m,vec2(rod(v,vec3(.699,.0,.0),vec3(-.691,segment,.0),.036),2.));
    m=nearer(m,vec2(cylinder(v.xzy,.268,.169),2.));
    m=nearer(m,vec2(torus(v+Z*.171,.201,.041),3.));
    m=nearer(m,vec2(length(v+Z*.196)-.14,9.));
    m=nearer(m,vec2(tooth(p,count*3.,r+.981,vec3(.126,.094,.149),a),3.));
    return m;
}
vec2 mechanism(vec3 p){
    vec2 m=vec2(length(p-vec3(-3.,.0,.0))-16.,3.);
    if(m.x>.417)return m;
    m=support(p);
    // Counter-rotating tracks pass the docks at three depths.
    vec3 a=p-vec3(-3.738,-2.519,3.081);
    a.xz=rot(.213)*a.xz;
    a.yz=rot(-.349)*a.yz;
    m=nearer(m,lattice(a,6.649,22.,spin));
    vec3 b=p-vec3(-4.42,2.667,5.863);
    b.yz=rot(.471)*b.yz;
    m=nearer(m,lattice(b,8.064,23.,-spin*.69));
    vec3 c=p-vec3(-6.417,-1.267,-1.231);
    c.xz=rot(-.371)*c.xz;
    m=nearer(m,lattice(c,3.611,17.,-spin*1.419));
    return m;
}
vec2 field(vec3 p){
    vec2 m=courier(p);
    if(p.x<8.)m=nearer(m,mechanism(p)); else m.x=min(m.x,p.x-6.);
    return m;
}
float stars(vec2 uv,float size,float density){
    vec2 p=uv*size;
    float h=h2(p);
    if(h<density)return .0;
    vec2 d=fract(p)-.27-.46*vec2(h2(floor(p)+vec2(7.,9.)),h2(floor(p)+vec2(51.,13.)));
    float shine=(h-density)/(1.-density);
    float core=exp(-length(d)*(27.-14.*shine));
    return core*(.103+1.671*shine);
}
float pit(vec2 p,float radius){
    float d=length(p)/radius;
    if(d>1.493)return .0;
    float sun=dot(p/max(length(p),.001),vec2(-.67,.74));
    float wall=pulse(.267,.873,.944,1.,d);
    float rim=pulse(.931,1.013,1.038,1.27,d);
    return -.153*ramp(1.01,.847,d)-.379*wall*sun+.397*rim*(.43+sun);
}
float craters(vec2 p){
    vec2 cell=floor(p);
    vec2 shift=vec2(h2(cell+17.),h2(cell+81.));
    vec2 d=fract(p)-.37-.26*shift;
    return pit(d,.087+.177*h2(cell+5.));
}
// Correct the radial stretch of a rectilinear wide lens at the edge of
// the shot. Keep the projected position and shade a spherical lunar surface.
vec3 moon(vec3 d,vec3 c){
    vec3 direction=normalize(vec3(.857,.039,.821));
    float axis=dot(direction,viewDirection);
    vec3 v=d/max(.13,dot(d,viewDirection))-direction/max(.13,axis);
    float radius=.168+.041*(1.-axis);
    float dist=length(v);
    if(dist>radius||axis<.0)return c;
    vec3 tangent=v-direction*dot(v,direction);
    vec3 n=tangent*(dist/radius)/max(.00001,length(tangent))-direction*sqrt(sat(1.-sq(dist/radius)));
    vec3 east=normalize(cross(Y,direction));
    vec2 v0=vec2(dot(n,east),dot(n,cross(direction,east)));
    vec2 uv=v0*(1.+.208*dot(v0,v0));
    vec2 scar=uv-vec2(.172,-.412);
    float ejecta=pow(sat(n2(normalize(scar)*37.61)),3.)*.241*exp(-length(scar)*4.);
    float mare=f5(3.31*n+f3(7.93*n)*.617);
    float relief=craters(uv*2.37+.718)+.917*craters(uv*5.91)+.817*craters(uv*17.341)+.713*craters(uv*42.);
    relief+=1.31*pit(scar,.086)+1.31*pit(uv+vec2(.417,-.381),.133)+ejecta;
    vec3 rock=mix(vec3(.141,.163,.192),vec3(.437,.461,.493),ramp(.414,.511,mare));
    rock*=.651+.371*n3(n*131.41)+.374*n3(n*31.31)+relief;
    float sun=sat(dot(n,key));
    vec3 luna=rock*(vec3(.077,.124,.211)+1.967*sun);
    luna+=vec3(.176,.277,.367)*pow(1.-sat(dot(-d,n)),3.);
    return mix(c,luna,ramp(radius,radius-.0017,dist));
}
vec3 sky(vec3 d) {
    vec3 c=mix(vec3(.0018,.003,.011),vec3(.011,.023,.047),f3(d*4.173));
    vec3 p=d*2.517;
    float cloud=f5(p*1.71+nV(p*1.349));
    float haze=f5(p*3.17+1.917*cloud);
    float lane=exp(-sq((d.y-.14*d.x+.21+.167*(haze-.5))/.19));
    c+=mix(vec3(.081,.032,.057),vec3(.026,.101,.147),cloud)*lane*haze*.871;
    vec2 v=vec2(atan(d.x,d.z),asin(d.y));
    float point=stars(v,53.11,.961)+.37*stars(v,101.61,.841);
    c+=mix(vec3(.797,.911,1.37),vec3(1.316,.781,.379),n3(p*17.))*point;
    vec3 rim=normalize(vec3(-.511,-.929,.586));
    float a=dot(d,rim);
    float line=a-.756;
    c+=ion*.347*exp(-abs(line)*61.);
    if(line>.0){
        vec3 sphere=normalize(d*a-rim-d*sqrt(max(.0,a*a-.756*.756)));
        float land=f5(sphere*9.43+f3(sphere*17.37));
        float lights=ramp(.583,.761,land)*ramp(.643,.92,n3(sphere*143.71));
        vec3 world=vec3(.0017,.0041,.021)+vec3(.047,.138,.217)*land*.416;
        world+=lights*vec3(.849,.27,.066);
        c=mix(c,world,ramp(.0,.036,line));
    }
    return moon(d,c);
}
vec3 metalReflection(vec3 d){
    vec3 c=vec3(.049,.064,.093)*(.71+.37*d.y);
    float a=sat(dot(key,d));
    c+=sunlight*(pow(a,11.)*.47+pow(a,143.)*1.29);
    c+=vec3(.721,.561,.318)*exp(-24.*abs(d.y-.451));
    c+=ion*.29*exp(-16.71*abs(d.y+.691));
    c+=vec3(.81,.561,.27)*ramp(.94,.989,d.x);
    return c;
}
vec3 letter(vec3 p){
    vec2 v=p.xy;
    vec2 b=abs(v);
    vec2 margin=vec2(.817,.469)-b;
    float nearest=min(margin.x,margin.y);
    vec3 c=vec3(.977,.849,.634);
    float flap=.471*b.x/.817;
    float ink=abs(v.y-flap+.023);
    float bottom=abs(v.y+.479*b.x/.817+.011);
    float fold=min(ink,bottom);
    float mark=ramp(.0047,.0014,fold);
    c*=1.-.169*exp(-46.*fold)-.431*mark;
    c*=1.-.216*ramp(.023,.0,ink)*ramp(.0,-.006,v.y-flap+.023);
    c*=.913+.086*ramp(-.021,-.013,v.y-flap);
    c*=1.-.147*ramp(.017,.0,nearest);
    if(nearest<.068){
        float run=margin.y<margin.x?v.x:v.y;
        float stripe=(run-nearest*.61)/.149;
        float mask=ramp(.017,.024,nearest)*ramp(.067,.058,nearest)*ramp(.333,.274,bar(stripe));
        vec3 inkColor=mod(floor(stripe),2.)<1.?wax:indigo;
        c=mix(c,inkColor,mask);
    }
    vec3 grain=vec3(n3(vec3(v*446.,.73)),n3(vec3(v*251.,.11)),n3(vec3(v*117.,4.)));
    c*=.921+.173*dot(grain,vec3(.47,.39,.14));
    return c;
}
vec3 shade(vec3 o,vec3 d,vec2 hit){
    float id=hit.y,t=hit.x;
    vec3 p=o+d*t;
    vec3 q=p-mail;
    vec3 n=normalAt(p,max(.000063,.00031*t));
    vec3 r=reflect(d,n);
    float focus=.00052*t;
    bool onShip=q.x<2.289&&q.x>-2.097&&abs(q.y)<1.149&&abs(q.z)<.886;
    vec3 coords=onShip?q:p;
    vec3 base=id==1.?ivory:id==2.?enamel:id==3.?gold:id==5.?iron:id==7.?wax:brass;
    float spec=.319;
    vec3 trim=vec3(.0);
    if(id==4.)return vec3(2.316,.731,.141)*(.716+.186*cos(4.126*p.y+now*.113))*(1.-.761*ramp(.3,4.217,p.z));
    if(id==8.)return ion*(.119+6.361*charge);
    if(id==9.)return vec3(.004,.039,.071)+.619*metalReflection(r)+ion*.367*pow(1.-sat(-dot(n,d)),1.67)+ion*.071*sat(r.y);
    if(id==6.){base=letter(q);spec=.017;}
    if(id==1.&&q.x>1.987)base=wax;
    if(id==1.||id==2.||id==5.){
        vec3 finish=cladding(planar(coords,n)*vec2(3.61,5.16),focus);
        float shell=id==1.?.241:.631;
        base*=mix(1.,finish.x,shell);
        if(!onShip)trim+=vec3(.921,.416,.097)*finish.y;
    }
    if(id==3.){
        base*=.81+.387*f3(coords*26.1);
        spec=.714;
    }
    if(id==7.){
        base*=.93+.19*n3(coords*94.1);
        spec=.229;
    }
    float facing=sat(dot(n,key));
    float h=max(.000213,.00084*t);
    float ao=occlusion(p,n,max(.000617,min(.066,.011*t)));
    float vis=visibility(p+n*2.1*h,key,3.71*h,4.227,21,11.);
    float rim=pow(1.-sat(-dot(n,d)),3.);
    vec3 lit=vec3(.101,.137,.216)*(.813+.369*n.y)*ao;
    lit+=sunlight*(.139+.921*vis)*facing;
    lit+=ion*.274*sat(dot(n,vec3(.416,-.636,-.717)));
    lit+=vec3(.481,.191,.043)*sat(dot(n,vec3(.619,.547,.532)));
    vec3 c=base*lit+trim;
    c+=spec*ao*metalReflection(r)*mix(base,vec3(1.),id==3.?.12:.623);
    c+=sunlight*spec*vis*pow(sat(dot(r,key)),83.);
    c+=base*rim*.521;
    float distanceToRings=ramp(.47,3.731,p.z);
    c*=1.-.577*distanceToRings;
    c=mix(c,vec3(.029,.047,.081),distanceToRings*.193);
    float flame=exp(-1.98*length(q+X*1.916));
    c+=ion*.517*flame*charge;
    return c;
}
vec3 burn(vec3 o,vec3 d,float stop){
    if(charge<.001)return vec3(.0);
    vec3 e=o-mail+X*1.866;
    float t=-dot(e.yz,d.yz)/max(.001,dot(d.yz,d.yz));
    if(t<.0||t>stop+.13)return vec3(.0);
    vec3 g=e+t*d;
    float r=length(g.yz);
    float axial=-g.x;
    float lengthJet=charge*(3.12+.34*sin(now*1.91));
    float jet=sat(axial/max(.01,lengthJet));
    float ripple=f3(g*vec3(3.714,8.71,9.316)+vec3(now*.417,.0,.0));
    float pressure=sin(6.719*axial+.181*sin(now*.621));
    float width=(.307-.221*jet)*(1.+.581*(ripple-.5)-.143*pressure)+.019;
    float body=exp(-sq(r/width));
    float plume=exp(-sq(r/(width*2.54)));
    float trailing=exp(-sq((r-.348*jet-.136)/.149));
    float depth=ramp(lengthJet,.137,axial)*ramp(-.281,.17,axial);
    vec3 c=depth*(ion*((1.329+.281*pressure)*body+.319*plume)+vec3(1.29,1.53,1.97)*body*body);
    c+=depth*trailing*ion*.074*(.28+ripple);
    c+=ion*1.971*exp(-4.736*length(g*vec3(.711,1.,1.)));
    return c*charge*.887;
}
float iris(vec2 p){
    float a=atan(p.y,p.x);
    float radius=.108*(1.-closure);
    float rr=length(p);
    float tooth=1.-.103*closure*sq(sin(4.*a+closure*5.19+rr*31.));
    return rr-radius*tooth;
}
float distanceToSeal(float t){
    float unbounded=.087*exp(t*.091);
    if(t<39.)return unbounded;
    float d=.087*exp(.091*39.);
    return d+3.611*(1.-exp(-(t-39.)*.0763))+.0187*(t-39.);
}
void main(){
    if(frame==0){frag=vec4(.0);return;}
    now=float(frame);
    closure=ramp(31.,43.,now);
    opening=ramp(52.,74.,now);
    charge=ramp(67.,79.,now);
    float thrust=max(.0,now-72.);
    travel=.011*sq(min(24.,thrust))+.528*max(.0,thrust-24.);
    mail=vec3(travel,.0,.0);
    spin=now*.0121+.49*opening;
    float z=distanceToSeal(now);
    float yaw=.308*ramp(48.,92.,now)+.141*ramp(92.,143.,now);
    float headroom=pulse(45.,68.,73.,96.,now);
    float exit=ramp(95.,148.,now);
    float rise=.231*pulse(48.,68.,77.,103.,now);
    vec3 o=mail+vec3(-z*sin(yaw),-z*rise,glassZ-z*cos(yaw));
    vec3 target=mail+vec3(1.051*headroom-1.61*exit,.23*headroom-.39*exit,.0);
    viewDirection=normalize(target-o);
    float roll=optics.y-.311*ramp(43.,95.,now)-.057*exit;
    vec2 xy=uv();
    vec3 d=aim(o,target,focal,roll,xy);
    if(frame<43){
        vec2 hole=(o+d*((glassZ-o.z)/d.z)).xy;
        if(iris(hole)<.0){
            float gleam=.084*ramp(.071,.108,length(hole))*ramp(5.,19.,now);
            gleam*=.419+.394*cos(atan(hole.y,hole.x)+now*.13);
            frag=vec4(gleam*vec3(.217,.676,.917),gleam);
            return;
        }
    }
    vec2 hit=traceRay(o,d,.0007,42.,171,.916,.000271);
    vec3 c=hit.y<.0?sky(d):shade(o,d,hit);
    c+=burn(o,d,hit.x);
    printLight(c);
}
