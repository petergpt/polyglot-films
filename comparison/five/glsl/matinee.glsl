//! 0 3 1 paint
//! 0 3072 226 depth
//! 1 3 1 paint
//! 1 6 15900 alpha
//! 1 6 18600 alpha
//! 6 3 1 paint
// Monsoon Matinee. Coordinates in metres except for the projected city planes.
const vec2 vp=vec2(.675,.574);
const float lens=1.20,eye=.502;
const vec3 brass=vec3(1.,.53,.123), bulb=vec3(1.,.613,.212), cyan=vec3(.086,.576,.65);
float arrival(float t){return 4.25+3.46*(4.-t)+.245*sq(max(0.,4.-t));}
float steer(float t){return 1.01-.211*sq(t-1.49)-.089*sq(max(0.,t-3.3));}
float yaw(float t){return atan((steer(t-.015)-steer(t+.015))/(arrival(t-.015)-arrival(t+.015)));}
vec3 road(vec3 p,float t){
    p.xz=rot(-yaw(t))*p.xz;
    return p+vec3(steer(t),0.,arrival(t));
}
vec2 project(vec3 p){return vp+lens*vec2(p.x,eye-p.y)/max(.08,p.z);}
float distbox(vec2 p,vec2 b,float r){return box(p,b-vec2(r))-r;}
float glow(float d,float r){return 1./(1.+sq(d/r));}
float fracmid(float x){return fract(x)-.5;}
vec2 fracmid(vec2 p){return fract(p)-.5;}
#if PASS==0 && defined(FRAGMENT)
float line(vec2 p,vec2 a,vec2 b,float w){return ramp(w+PX*.55,w-PX*.55,seg(p,a,b));}
float ellipse(vec2 p,vec2 r){return ramp(1.07,.92,length(p/r));}
float ink(float d,float w){return ramp(w*.62,-w*.62,d);}
vec3 lights(vec2 q,float pitch,float radius,float fs,float chase){
    float i=floor(q.x/pitch);
    float d=length(vec2(fracmid(q.x/pitch)*pitch,q.y));
    float bulbOn=.121+.879*(.5+.5*cos(i*.49+chase*2.8-time*6.81));
    bulbOn=.092+1.47*pow(bulbOn,2.81);
    float core=ink(d-radius,fs);
    return bulbOn*(vec3(1.45,1.09,.62)*core+brass*(.57*glow(d,.061)+.12*glow(d,.182)));
}
// Rounded projecting sign box, three chasers, a gold fan and rows of
// recessed lamps. The entrance is a colonnade under the cantilever.
vec3 palace(vec2 q,float w){
    float u=q.x,v=q.y,a=abs(u);
    vec3 stone=vec3(.251,.244,.238);
    vec3 c=vec3(.058,.084,.136);
    vec2 grain=q*vec2(38.,19.);
    float patina=.77+.19*noise(grain)+.13*noise(grain*.14);
    float fin=abs(fracmid((u+.27)*1.24))*.82;
    float warm=bell((v-4.05)*.92);
    c=mix(vec3(.248,.321,.36),vec3(.651,.329,.15),warm);
    c*=.83+.13*noise(q*vec2(27.,.8));
    if(v>=3.6){
        c*=.64+.16*cos(u*23.);
        float stepped=5.84+.47*floor(max(0.,2.43-a)*2.5);
        if(v>stepped)c=mix(c,vec3(.148,.231,.318),.93);
        float lineY=stepped-.112;
        c+=brass*(1.19*bell((v-lineY)*45.)+.21*bell((v-lineY)*7.));
        float r=abs(fracmid(u*1.51));
        if(v<stepped-.28&&v>4.38&&a>.84){
            float strip=ink(r-.347,w*1.43);
            c=mix(c,vec3(.03,.061,.111),strip);
            c+=vec3(.86,.373,.091)*strip*(.17+.41*noise(vec2(floor(u*1.51),4.)));
            c*=.36+.64*ramp(.014,.041,abs(fract(3.*v)-.5));
            c+=vec3(.92,.46,.153)*bell((r-.416)*34.);
        }
        if(a<1.01){
            c=mix(c,vec3(.091,.078,.091),ramp(1.,.73,a));
            float rod=abs(fracmid(u/.201+.5))*.201;
            float l=1.-ramp(6.97-a*1.29,7.01-a*1.29,v);
            c+=l*vec3(.91,.342,.067)*(.82*bell(rod*35.)+.39*bell(rod*9.3));
            c+=cyan*bell((a-.908)*29.);
        }
        c+=brass*.09*bell((v-4.21)*4.);
    }
    if(v<3.62){
        // Stained glass lobby, ticket windows, door handles and columns.
        float x=fracmid((u+.04)/1.33)*1.33;
        float pane=abs(fracmid(x*3.007))*.332;
        c=mix(vec3(.082,.076,.076),vec3(.60,.224,.041),ramp(.12,2.28,v));
        c+=brass*(.07+.21*noise(vec2(floor((u+.04)*3.),floor(v*2.))))*ramp(.22,1.26,v);
        c+=vec3(.138,.215,.203)*bell((x+.104*sin(v*1.44))/.10);
        c*=.76+.23*noise(q*vec2(16.,1.1));
        c*=.18+.82*ramp(.017,.031,pane);
        if(v>1.92&&v<2.41){
            c=vec3(.45,.204,.081)+.36*bulb*bell(fracmid(u*5.9)*4.);
            c*=.56+.44*abs(sin((u+v)*18.8));
        }
        c*=.16+.84*ramp(.024,.041,min(abs(v-1.97),abs(v-2.39)));
        c+=bulb*bell((abs(x)-.083)*80.)*ramp(.57,.63,v)*ramp(.98,.93,v);
        if(abs(x)>.539){
            float r=(abs(x)-.539)*8.;
            c=vec3(.36,.19,.091)*(.36+.72*r)+.091*stone;
            c+=vec3(1.17,.556,.182)*bell((r-.81)*5.)*(.3+.88*ramp(.6,2.41,v));
            c+=bulb*.42*bell((v-.33)*38.);
            c*=.27+.73*ramp(.02,.48,v);
        }
        if(v<.159){
            float f=abs(fracmid(v*15.));
            c=vec3(.162,.147,.126)*(.42+.68*ramp(.07,.22,f))+.14*bulb*bell((f-.34)*16.);
        }
    }
    float side=pow(sat((a-2.67)/1.033),2.);
    float b=v+.39*side;
    if(b>=2.42 && b<3.01){
        float f=(b-2.42)/.59;
        c=vec3(.45,.175,.048)*(.62+.62*noise(vec2(13.*u,0.)));
        float j=(f+.5*f*f)*3.43;
        vec2 p=vec2(u*(.965+.097*f),fracmid(j)/6.);
        c+=lights(p,.215,.033,w,.0)*.67;
        c+=bulb*bell((f-.929)*21.)*.9;
        c*=.87+.13*cos(u*19.);
    }
    if(b>2.98 && b<4.176){
        float d=b-3.579;
        c=vec3(.284,.036,.017)+vec3(.143,.075,.043)*bell(d*1.83);
        c+=vec3(1.24,.097,.011)*(.55*bell((abs(d)-.519)*25.)+.18*bell((abs(d)-.519)*8.));
        float plate=abs(d);
        if(plate<.292){
            c=vec3(.838,.52,.234)*(.82+.16*bell(d*6.));
            c*=.82+.18*ramp(.01,.021,abs(fracmid(u*2.34)));
            c+=bulb*.226*bell((abs(d)-.231)*19.);
            vec2 diamond=vec2(fracmid((u+.21)/.51)*.51,d);
            float e=abs(diamond.x)+abs(diamond.y);
            c=mix(c,vec3(.31,.058,.029),.86*bell((e-.13)*51.));
            c=mix(c,vec3(.123,.077,.054),.86*ramp(.065,.033,e));
        }
        c+=lights(vec2(u,d-.378),.118,.031,w,1.);
        c+=lights(vec2(-u,d+.373),.118,.031,w,2.);
        c+=lights(vec2(u,d-.535),.165,.024,w,1.3)*.66;
    }
    // Brass shell ornament and central stepped jewel.
    vec2 jewel=vec2(u,v-3.53);
    float fanAngle=atan(jewel.x,max(.001,jewel.y+.19));
    float fanRadius=length((jewel+vec2(0.,.19))*vec2(1.,.77));
    if(abs(fanAngle)<1.34&&fanRadius<.861&&jewel.y>-.1){
        c=vec3(.181,.031,.018)+brass*(.104+.75*bell((fanRadius-.81)*53.));
        c+=vec3(1.52,.64,.135)*bell(9.*fracmid(fanAngle*6.61))*(.51+.8*fanRadius);
        c+=bulb*bell((fanRadius-.559)*59.);
    }
    float gem=abs(u)+abs(jewel.y)*.76;
    if(gem<.478){
        c=vec3(.117,.048,.035)+brass*(.286+.93*bell((gem-.411)*38.)+.59*bell((gem-.331)*47.));
        c+=vec3(.12,1.,.95)*ramp(.262,.197,gem)*(.72+.34*cos(27.*u));
        c+=vec3(1.25,.83,.23)*bell(gem*11.);
    }
    c+=brass*(.19*bell((b-3.0)*7.)+.21*bell((b-4.048)*6.));
    return c*patina;
}
vec3 market(vec2 q,float px){
    float z=q.x,v=q.y;
    float bay=floor(z/3.3);
    float u=fracmid(z/3.3)*3.3;
    float seed=h(bay+87.);
    float drape=2.215+.095*seed+.099*sq(u*.68);
    float y=v-drape;
    float row=abs(fracmid(z*1.95));
    vec3 c=vec3(.017,.032,.048);
    if(y>.62){
        vec2 a=q/vec2(1.27,1.92);
        vec2 win=abs(fracmid(a));
        float dark=ramp(.30,.27,win.x)*ramp(.36,.334,win.y);
        vec3 glass=vec3(.024,.044,.072)+vec3(.685,.35,.118)*ramp(.61,.99,hash(a));
        c=mix(vec3(.103,.138,.151)*(.73+.36*noise(q*7.)),glass,dark);
        c*=.42+.58*ramp(.021,.045,abs(win.y-.414));
        c+=vec3(.083,.141,.164)*bell((win.x-.351)*39.);
    }else if(y>-.144-.073*sqrt(max(.0,1.-sq(row*2.)))){
        float stripe=ramp(.274,.239,row);
        vec3 cloth=mix(vec3(.068,.331,.316),vec3(.53,.10,.047),ramp(.32,.77,seed));
        c=mix(cloth,vec3(.634,.513,.304),.69*stripe);
        c*=.68+.21*cos(z*11.9)+.13*noise(q*10.);
        c*=.61+.39*ramp(-.011,.076,y);
        c+=vec3(.24,.347,.411)*bell((y-.60)*19.);
        c+=brass*.21*bell((y+.151)*34.);
    }else{
        float side=abs(u);
        float bulbX=fracmid(z/2.17)*2.17;
        float d=length(vec2(.77*bulbX,y+.259));
        float on=.33+.67*seed;
        c+=bulb*on*(.38*glow(d,.285)+2.91*glow(d,.041));
        c+=brass*on*.19*bell((v-1.18)*1.64);
        if(v>1.16&&v<2.061){
            float cable=abs(fracmid((z-.235)*1.38));
            float hanging=abs(y+.232);
            vec2 flowers=vec2(cable/.127,fracmid(v*10.)*2.);
            float amt=ramp(.112,.053,cable);
            c=mix(c,vec3(.019,.028,.037),amt*.84);
            vec3 garland=mix(vec3(.366,.027,.014),vec3(.801,.294,.021),noise(vec2(floor(z*1.38),v*8.)));
            c=mix(c,garland,ramp(1.05,.69,length(flowers))*ramp(.74,.27,hanging)*(.47+.52*seed));
        }
        float mound=.962+.173*cos(z*3.)+.121*noise(vec2(z*13.,0.))+.12*cos(5.9*z);
        if(v>.51&&v<mound){
            vec2 tiles=q*vec2(10.,13.);
            tiles.x+=.52*mod(floor(tiles.y),2.);
            vec2 r=fracmid(tiles)+.31*(h2(tiles)-.5);
            float size=.86+.25*hash(tiles+54.);
            vec3 fruit=mix(vec3(.93,.296,.019),vec3(.254,.483,.049),sat(hash(tiles)*.72+sin(4.*z)*.65+seed*.18));
            c=mix(c,fruit*(.51+.26*on+.69*r.y),ramp(.555,.354,length(r)/size));
            c+=vec3(.43,.32,.081)*glow(length(r-vec2(-.17,.16)),.119);
            c*=.57+.44*noise(q*4.5);
            if(abs(fracmid(z*1.12))<.025)c=vec3(.074,.041,.012);
        }
        if(v<.64){
            c=vec3(.142,.064,.029)*(.36+.64*seed);
            c*=.4+.6*ramp(.1,.14,abs(fracmid(v*6.)));
        }
        if(side>1.52)c=vec3(.04,.047,.042)+brass*.12*bell((side-1.556)*22.);
        c+=bulb*on*(.103*glow(d,.45)+.56*glow(d,.109));
    }
    c*=.76+.23*noise(vec2(13.*z,v*2.8));
    c+=vec3(.083,.114,.14)*bell((v-.14)*14.);
    return mix(c,vec3(.157,.252,.316),.53*ramp(2.,29.,z));
}
float palm(vec2 p,vec2 base,float height){
    p=(p-base)/height;
    float wind=sin(time*1.7+base.x*18.);
    float t=sat(-p.y);
    vec2 tip=vec2(-.134+.011*wind,-1.);
    float stem=p.x-tip.x*t*t;
    float trunk=ramp(.026,.009,abs(stem))*(1.-step(1.,t));
    vec2 d=p-tip;
    if(length(d)>.474)return trunk;
    float silhouette=0.;
    for(int i=0;i<11;i++){
        float id=float(i);
        float a=TAU*(id+.07*wind)/11.;
        vec2 axis=vec2(cos(a),.62*sin(a)-.20);
        vec2 local=rot(-atan(axis.y,axis.x))*d;
        float u=local.x/(.227+.141*h(id+137.));
        float curl=.154*u*u*cos(a);
        float veins=.664+.336*sin(local.x*416.+local.y*72.);
        float span=.052*sin(PI*sat(u))*veins;
        silhouette=max(silhouette,ramp(span+.006,span-.004,abs(local.y-curl))*ramp(0.,.04,u)*ramp(1.,.92,u));
    }
    return max(trunk,silhouette);
}
vec3 distanceView(vec2 p){
    float x=p.x,y=p.y;
    float f=fbm(p*vec2(2.46,5.21)+vec2(time*.03,0.));
    vec3 c=mix(vec3(.066,.181,.316),vec3(.339,.552,.64),ramp(-.2,.56,y))*(.78+.45*f);
    for(int j=0;j<3;j++){
        float k=float(j);
        float w=.094+.062*k;
        float index=floor(x/w+.127*k);
        float height=.131+.33*abs(x-.71)+.168*h(index+316.*k);
        float top=.618-height+.037*k;
        float dx=abs(fracmid(x/w+.127*k))-.5;
        if(y>top || (y>top-.032&&dx<-.16)){
            vec2 uv=vec2(x*32.,y*23.);
            vec2 g=abs(fracmid(uv));
            vec3 facade=mix(vec3(.172,.318,.437),vec3(.057,.124,.184),k*.5);
            facade+=bulb*.59*ramp(.66,.951,hash(uv))*ramp(.29,.143,g.x)*ramp(.324,.17,g.y);
            facade*=.65+.29*noise(p*vec2(154.,23.));
            c=mix(c,facade,.64);
        }
    }
    float palms=max(palm(p,vec2(.61,.59),.296),palm(p,vec2(.862,.592),.239));
    c=mix(c,vec3(.047,.107,.127),palms*.84);
    // Wires sag between street lamps, against the last strip of blue sky.
    for(int i=0;i<4;i++){
        float k=float(i);
        float yy=.178+.039*k-.58*sq(x-.762)-.079*(x-.21)*k;
        c*=.58+.42*ramp(.0003,.0013,abs(yy-y));
    }
    for(int i=0;i<3;i++){
        float k=float(i),s=1./(1.+.74*k);
        vec2 b=vp+vec2(.28,.033)*s;
        vec2 top=b+vec2(-.002,-.394)*s;
        vec2 lamp=top+vec2(-.071,.012)*s;
        c=mix(c,vec3(.045,.082,.106),line(p,b,top,.0051*s));
        c=mix(c,vec3(.069,.093,.134),line(p,top,lamp,.004*s));
        float d=length(p-lamp);
        c+=bulb*(1.53*glow(d,.012*s)+.41*glow(d,.041*s));
    }
    for(int i=0;i<21;i++){
        vec3 r=h3(float(i)+192.);
        vec2 point=vec2(.29+.834*r.x,.468+.091*r.y);
        float d=length(point-p);
        c+=mix(vec3(.232,.819,.942),bulb,r.z)*(.16+.84*r.z)*glow(d,.003+.004*r.x);
    }
    return mix(c,vec3(.216,.321,.403),ramp(.435,.63,y)*.56);
}
void main(){
    vec2 p=POS;
    float y=vp.y+.022-abs(p.y-vp.y-.022);
    vec3 c=distanceView(vec2(p.x,y));
    float wet=float(p.y>vp.y+.022);
    if(p.x<.583){
        float scale=(vp.x-p.x)/2.71;
        float height=eye+(vp.y-p.y)/scale;
        vec2 q=vec2(lens/scale,abs(height));
        c=market(q,PX/scale);
        wet=float(height<0.);
    }
    if(p.x>.919){
        float scale=.102*(1.+.63*(p.x-1.37));
        float x=(p.x-1.383)/scale;
        float height=eye+(vp.y-p.y)/scale;
        if(x< -3.65){
            float edge=1.083;
            scale=.083*(p.x-vp.x)/(edge-vp.x);
            x=-3.65-1.08*(.083/scale-1.)*8.;
            height=eye+(vp.y-p.y)/scale;
            vec2 q=vec2(-x,abs(height));
            c=market(q*vec2(1.4,.828),PX/scale)*.68;
            c+=cyan*.77*bell((abs(height)-3.37)*18.);
            wet=float(height<0.);
        }else{
            vec2 q=vec2(x,abs(height));
            c=palace(q,PX/scale);
            wet=float(height<0.);
        }
    }
    // A rain-wet post anchors the end of the awning at pavement level.
    float mastBase=.618;
    vec2 z=vec2(p.x,mastBase-abs(p.y-mastBase));
    vec2 ground=vec2(.532,mastBase);
    vec2 tip=vec2(.523,.159);
    float pole=line(z,ground,tip,.0052);
    c=mix(c,vec3(.027,.044,.061)+brass*.24*line(z,ground+.003,tip+.003,.0009),pole);
    c=mix(c,vec3(.03,.062,.064),line(z,tip,tip+vec2(.081,.018),.0031));
    c=mix(c,vec3(.05,.066,.069),line(z,tip-vec2(0.,-.063),tip+vec2(.052,.013),.0024));
    float lantern=length(z-(tip+vec2(.081,.018)));
    c+=bulb*(1.13*glow(lantern,.009)+.349*glow(lantern,.031));
    c=mix(c,vec3(.191,.295,.374),.36*bell((p.x-.688)*4.7)*ramp(.18,.568,z.y));
    frag=vec4(c,wet);
}
#elif PASS==0
void main(){canvas();}
#elif PASS==1 && defined(VERTEX)
out vec3 worldPos,normal,local;
flat out int material,mirror;
flat out float matte;
const mat3 I=mat3(1.);
mat3 tilt(float a){
    float s=sin(a),c=cos(a);
    return mat3(1.,0.,0.,0.,c,s,0.,-s,c);
}
mat3 along(vec3 n){
    vec3 t=normalize(cross(abs(n.y)>.92?vec3(1,0,0):vec3(0,1,0),n));
    return mat3(t,cross(n,t),n);
}
vec3 origin,halfSize;
mat3 orient;
float fillet;
int type;
void block(vec3 point,vec3 dim,float edge,int m){
    origin=point;halfSize=dim*.5;fillet=edge;material=m;type=0;orient=I;
}
void oval(vec3 point,vec3 size,int m){
    origin=point;halfSize=size;fillet=0.;material=m;type=1;orient=I;
}
void rod(vec3 a,vec3 b,float radius,int m){
    origin=.5*(a+b);vec3 d=b-a;
    orient=along(normalize(d));type=2;halfSize=vec3(radius,radius,length(d)*.5);
    fillet=min(.011,min(radius*.5,halfSize.z*.46));material=m;
}
void model(int j){
    float side=mod(float(j),2.)>.1?1.:-1.;
    block(vec3(0.,.292,1.137),vec3(1.224,.147,1.883),.055,0);
    if(j==1)block(vec3(0.,.633,1.811),vec3(1.315,.711,.766),.157,0);
    if(j==2)block(vec3(0.,1.302,2.074),vec3(1.29,.969,.129),.058,8);
    if(j==3)block(vec3(0.,1.327,2.024),vec3(.934,.531,.102),.042,9);
    if(j==4)block(vec3(0.,1.785,1.142),vec3(1.407,.283,2.201),.138,1);
    if(j==5)block(vec3(0.,1.676,1.117),vec3(1.404,.093,2.235),.036,0);
    if(j==6)block(vec3(0.,1.709,.288),vec3(1.431,.109,.515),.04,1);
    if(j==7)block(vec3(0.,.625,.236),vec3(1.281,.694,.544),.186,0);
    if(j==8)block(vec3(0.,1.007,.161),vec3(1.316,.172,.338),.069,1);
    if(j==9)block(vec3(0.,.911,.115),vec3(1.278,.063,.316),.025,2);
    if(j==10)block(vec3(0.,.802,.033),vec3(1.154,.081,.128),.027,0);
    if(j==11)block(vec3(0.,.43,.013),vec3(1.188,.092,.141),.04,2);
    if(j==12)block(vec3(0.,.345,.066),vec3(1.125,.14,.156),.058,0);
    if(j==13)block(vec3(0.,1.35,1.968),vec3(1.218,.388,.113),.055,0);
    if(j==14)block(vec3(0.,.635,1.657),vec3(1.07,.16,.514),.065,8);
    if(j==15)block(vec3(0.,.889,1.823),vec3(1.044,.54,.16),.071,8);
    if(j==16)block(vec3(0.,.626,.894),vec3(.584,.154,.514),.063,8);
    if(j==17)block(vec3(0.,.354,1.221),vec3(1.32,.071,1.487),.029,2);
    if(j>=18&&j<20)rod(vec3(side*.578,1.026,.082),vec3(side*.606,1.695,.312),.063,1);
    if(j>=20&&j<22)rod(vec3(side*.625,.96,.129),vec3(side*.665,1.671,.361),.021,2);
    if(j>=22&&j<24)rod(vec3(side*.633,.334,1.314),vec3(side*.65,1.718,1.314),.031,2);
    if(j>=24&&j<26)rod(vec3(side*.665,1.637,.231),vec3(side*.665,1.637,2.084),.022,2);
    if(j>=26&&j<28)block(vec3(side*.617,1.302,1.885),vec3(.095,.817,.586),.046,8);
    if(j>=28&&j<30)block(vec3(side*.629,1.34,1.785),vec3(.114,.407,.451),.044,9);
    if(j>=30&&j<32)block(vec3(side*.65,.883,1.82),vec3(.042,.111,.66),.018,1);
    if(j>=32&&j<34)rod(vec3(side*.636,.321,1.342),vec3(side*.64,.323,2.077),.053,0);
    if(j>=34&&j<36)rod(vec3(side*.653,.328,.401),vec3(side*.66,.321,1.34),.042,0);
    if(j>=36&&j<38)rod(vec3(side*.626,1.033,.094),vec3(side*.788,1.408,.196),.011,2);
    if(j>=38&&j<40)oval(vec3(side*.791,1.439,.18),vec3(.063,.094,.044),0);
    if(j>=40&&j<42)oval(vec3(side*.792,1.458,.15),vec3(.058,.083,.018),2);
    if(j>=42&&j<44)rod(vec3(side*.464,.735,-.033),vec3(side*.464,.735,-.091),.069,2);
    if(j>=44&&j<46)rod(vec3(side*.464,.735,-.072),vec3(side*.464,.735,-.122),.049,10);
    if(j>=46&&j<48)rod(vec3(side*.551,.393,.019),vec3(side*.564,.592,.007),.039,0);
    if(j>=48&&j<50)rod(vec3(side*.113,.242,.0),vec3(side*.13,.513,.097),.026,2);
    if(j>=50&&j<68){
        int i=(j-50)/6,k=(j-50)%6;
        vec3 a=(i==0)?vec3(0.,.235,0.):vec3(i==1?-.62:.62,.235,1.802);
        vec3 dx=vec3(1.,0.,0.);
        float sg=i==1?-1.:1.;
        if(k==0)rod(a-.089*dx,a+.089*dx,.235,3);
        if(k==1)rod(a-.095*dx,a+.095*dx,.156,2);
        if(k==2)rod(a-.099*dx,a+.099*dx,.132,0);
        if(k==3)rod(a-.105*dx,a+.105*dx,.111,2);
        if(k==4)rod(a-.115*dx,a+.115*dx,.053,0);
        if(k==5)oval(a+vec3(.0,.194,.006),vec3(.146,.133,.268),0);
    }
    if(j==68)rod(vec3(.0,.673,.031),vec3(.0,.673,-.163),.168,0);
    if(j==69)rod(vec3(.0,.673,-.141),vec3(.0,.673,-.19),.137,2);
    if(j==70)rod(vec3(.0,.673,-.172),vec3(.0,.673,-.206),.112,4);
    // Driver and handlebars behind the front frame.
    if(j==71)oval(vec3(.0,.951,.754),vec3(.234,.324,.153),5);
    if(j==72)oval(vec3(0.,1.221,.734),vec3(.069,.129,.077),6);
    if(j==73)oval(vec3(0.,1.383,.696),vec3(.12,.165,.13),6);
    if(j==74)oval(vec3(0.,1.464,.71),vec3(.132,.108,.147),7);
    if(j==75)oval(vec3(0.,1.366,.573),vec3(.036,.047,.044),6);
    if(j==76)oval(vec3(0.,1.314,.58),vec3(.063,.022,.027),7);
    if(j>=77&&j<79)rod(vec3(.158*side,1.114,.741),vec3(.303*side,.928,.584),.071,5);
    if(j>=79&&j<81)rod(vec3(.302*side,.934,.583),vec3(.228*side,1.034,.367),.056,6);
    if(j==81)rod(vec3(-.363,1.036,.349),vec3(.363,1.036,.349),.023,0);
    if(j==82)rod(vec3(0.,.446,.316),vec3(0.,1.028,.352),.037,2);
    if(j>=83&&j<85)oval(vec3(side*.048,1.399,.572),vec3(.027,.011,.019),7);
    if(j==85)block(vec3(0.,1.606,.302),vec3(1.19,.079,.129),.033,0);
    if(j==86)rod(vec3(-.52,1.052,.023),vec3(.52,1.052,.023),.017,0);
    if(j==87)rod(vec3(-.545,1.08,.034),vec3(-.56,1.628,.231),.018,0);
    if(j==88)rod(vec3(.545,1.08,.034),vec3(.56,1.628,.231),.018,0);
    if(j==89||j==90){
        float a=.96*sin(time*5.17);
        vec3 dir=vec3(sin(a),cos(a),.321*cos(a));
        vec3 base=vec3(0.,1.078,.010);
        if(j==89)rod(base,base+.38*dir,.009,0);
        else rod(base+.21*dir,base+.545*dir,.016,0);
    }
    if(j>=91&&j<111){
        float t=(float(j)-91.)/19.,x=t*2.-1.;
        oval(vec3(.379*x,.859-.291*(1.-sq(x)),-.099),vec3(.032,.037,.029),j%4==0?10:11);
    }
    if(j==111)block(vec3(.0,1.885,.437),vec3(.415,.125,.249),.053,0);
    if(j==112)block(vec3(.0,1.905,.393),vec3(.364,.107,.199),.044,1);
    matte=type==0?.94:1.;
}
void main(){
    int j=gl_InstanceID%113;
    mirror=gl_InstanceID/113;
    model(j);
    int ix=gl_VertexID/6;
    vec2 uv=(vec2(ix%32,ix/32)+corner(gl_VertexID))/vec2(32.,16.);
    float lat=(uv.y-.5)*PI;
    float a=TAU*uv.x;
    vec3 n=vec3(unit(a)*cos(lat),sin(lat));
    vec3 rel=n*halfSize;
    if(type==0){
        vec3 sg=sign(n);
        rel=sg*(halfSize-fillet)+n*fillet;
    }
    if(type==1)n=normalize(n/halfSize);
    if(type==2){
        rel.xy=unit(a)*(halfSize.x-fillet+fillet*cos(lat));
        rel.z=sign(n.z)*(halfSize.z-fillet)+fillet*n.z;
    }
    vec3 p=origin+orient*rel;
    normal=orient*n;
    normal.xz=rot(-yaw(time))*normal.xz;
    float jolt=max(0.,time-4.);
    float load=.006*sin(13.6*time)+.032*sin(17.*jolt)*exp(-5.41*jolt);
    if(j<50||j>=68)p.y+=load;
    local=p;
    p=road(p,time);
    worldPos=p;
    if(mirror>0)p.y*=-1.;
    vec2 xy=(vp*res.y/res*2.-1.)*p.z+2.*vec2(p.x,eye-p.y)*lens*res.y/res;
    gl_Position=vec4(xy,p.z-.241,p.z);
}
#elif PASS==1
in vec3 worldPos,normal,local;
flat in int material,mirror;
flat in float matte;
vec3 paint(int m){
    if(m==0)return vec3(.012,.018,.023);
    if(m==1)return vec3(1.16,.573,.015);
    if(m==2)return vec3(.212,.268,.284);
    if(m==3)return vec3(.024,.026,.031);
    if(m==4)return vec3(5.83,4.16,2.46);
    if(m==5)return vec3(.248,.181,.117);
    if(m==6)return vec3(.235,.115,.067);
    if(m==7)return vec3(.044,.028,.022);
    if(m==8)return vec3(.019,.021,.027);
    if(m==9)return vec3(.054,.116,.15);
    if(m==10)return vec3(1.65,.226,.021);
    return vec3(.96,.395,.028);
}
void main(){
    int m=material;
    vec3 n=normalize(normal);
    vec3 rd=normalize(worldPos-vec3(0.,eye,0.));
    vec3 r=reflect(rd,n);
    vec3 lamp=normalize(vec3(.84,.43,-.31));
    float chrome=m==2?1.:0.;
    float reflected=(m==2||m==9)?1.:(m==0?.68:(m==1?.53:.12));
    vec3 hue=paint(m);
    float kd=max(.0,dot(n,lamp));
    float ambient=.43+.24*n.y;
    vec3 col=hue*(ambient*vec3(.90,.94,1.13)+kd*vec3(1.1,.697,.263));
    vec2 drops=local.xy*vec2(97.,61.)+vec2(0.,time*.83);
    float broken=noise(vec2(19.,3.)*r.xy+.08*worldPos.z);
    float fresnel=pow(1.-sat(-dot(n,rd)),3.);
    vec3 city=vec3(.052,.126,.195)*ramp(.0,.85,r.y);
    city+=vec3(.613,.224,.075)*ramp(.51,.95,r.x)*(.31+.75*broken);
    city+=vec3(.101,.372,.45)*ramp(-.66,-.96,r.x)*(.23+.4*broken);
    city+=vec3(1.18,.726,.263)*bell((r.y-.322)*22.)*ramp(.46,.97,r.x)*(.27+.91*broken);
    col+=reflected*city*(.39+fresnel+.61*chrome);
    col+=reflected*(vec3(.76,.856,1.)*pow(sat(dot(r,normalize(vec3(-.81,.54,-.26)))),56.)*.43+bulb*pow(sat(dot(r,lamp)),36.)*.91);
    if(m==3){
        float spin=(arrival(time)-4.25)/.235;
        float k=atan(local.y-.235,local.z-(local.z>.85?1.802:0.));
        col*=.73+.44*abs(sin(21.*(k+spin)));
    }
    if(m==4)col=hue*(.92+.08*cos(local.x*283.));
    if(m==10||m==11)col+=hue*(m==10?.63:.29);
    if(m==5||m==6||m==7){
        vec2 p=(gl_FragCoord.xy/res.y-vp)*worldPos.z/lens;
        p.x-=steer(time);
        col=mix(col,vec3(.107,.178,.216),.38);
        col+=vec3(.171,.216,.229)*bell((p.x+p.y*.441+.46)*10.);

    }
    col+=reflected*vec3(.071,.114,.163)*ramp(.699,.951,noise(drops));
    col=mix(col,vec3(.157,.241,.299),ramp(3.,34.,worldPos.z)*.53);
    frag=vec4(col,float(mirror));
}
#elif (PASS==3 || PASS==4) && defined(VERTEX)
out vec2 uv;
out vec4 shade;
void main(){
    float id=float(gl_InstanceID);
    vec3 r=h3(id+710.),s=h3(id+10823.);
    uv=corner(gl_VertexID)*2.-1.;
    vec2 pos,sz;vec3 c;float alpha,angle;
    #if PASS==3
        // Wheel throws the fan from the advancing contact, then leaves
        // a second low curtain as the rear axle passes the same water.
        float side=s.x<.5?-1.:1.;
        bool second=id>8340.;
        bool wake=id>=10500.;
        bool rainfall=id>=13900.;
        if(wake)second=s.z>.49;
        float start=4.+(second?.46:0.)+.243*pow(s.y,1.61);
        if(wake)start=second?4.31+1.01*r.x:4.06+.78*r.x;
        float t=max(0.,time-start);
        float v=.23+.77*r.x;
        float stretch=.57+.43*sin(PI*s.y);
        float speed=(second?.56:1.)*stretch;
        vec3 a=road(vec3(side*(second?.58:.024),.011,second?1.79:.031),start);
        float tilt=.125+1.07*pow(r.y,.79);
        float launch=(2.57+2.88*sqrt(v))*speed;
        if(mod(id,5.)<1.)launch*=.76+.24*noise(vec2(17.*v,23.*s.y));
        vec3 vel=vec3(side*launch*cos(tilt)-.42,launch*sin(tilt),-1.11-1.68*r.z);
        if(wake)vel=vec3(side*(.75+1.44*r.z)-.27,.38+1.74*s.y,-1.4-.87*r.y);
        if(rainfall){
            t=.134*fract(time*2.05+s.z);
            a=vec3((r.x-.5)*8.,.0,1.33+5.54*r.y);
            vel=vec3(.32*side,.36+s.y*.51,-.34*r.z);
        }
        vec3 pt=a+vel*t+vec3(.0,-5.26*t*t,0.);
        pt.x+=side*.171*noise(vec2(12.*v,16.*s.y))*t;
        if(!wake)pt.y+=.31*t*(noise(vec2(9.*v,16.*s.y))-.5);
        vec2 motion=project(pt+.006*(vel-vec3(0.,10.52*t,0.)))-project(pt);
        pos=project(pt);
        float radius=(.0026+.009*sq(s.z))*lens/max(.46,pt.z);
        if(wake)radius*=.81;
        bool sheet=mod(id,5.)==0.;
        if(sheet)radius*=3.69;
        sz=vec2(radius+length(motion)*.84,radius);
        angle=atan(motion.y,motion.x);
        c=mix(vec3(.252,.43,.562),vec3(1.13,.718,.331),.21+.51*s.y+.13*side);
        c+=vec3(.31,.47,.58)*r.z;
        c=mix(c,vec3(.235,.514,.692),.24+.18*exp(-5.*t));
        c+=vec3(.77,.75,.71)*ramp(.82,1.,s.y);
        alpha=ramp(.0,.018,t)*ramp(.0,.104,pt.y)*ramp(.033,.136,pt.z);
        alpha*=sheet?.112:.811;
        if(rainfall)alpha=.38*ramp(.0,.009,t)*ramp(.116,.061,t)*ramp(.0,.012,pt.y);
    #else
        float z=.12+.88*pow(r.z,2.);
        float fall=fract(r.y+time*(1.43+z*2.11));
        float drift=fract(r.x-.134*fall+.04*s.y);
        pos=vec2(drift*2.14-.17,fall*1.32-.119);
        angle=1.747+.042*s.y;
        sz=vec2((.005+.049*sq(z))*(.54+.65*s.x),.00033+.00064*z);
        float glow=bell((pos.x-1.351)*1.71)*bell((pos.y-.322)*2.64);
        c=vec3(.48,.639,.72)+bulb*.45*glow;
        alpha=.09+.311*sq(s.z);
        alpha*=.63+.55*z;
    #endif
    vec2 size=max(vec2(1./res.y),sz);
    alpha*=min(1.,sz.y/size.y);
    shade=vec4(c,alpha);
    gl_Position=vec4((pos+rot(angle)*(uv*size))*res.y/res*2.-1.,0.,1.);
}
#elif PASS==3 || PASS==4
in vec2 uv;
in vec4 shade;
void main(){
    float a=exp(-dot2(uv)*2.4)*ramp(1.,.684,dot2(uv));
    frag=vec4(shade.rgb,a*shade.a);
}
#elif defined(VERTEX)
void main(){canvas();}
#elif PASS==2
vec2 wavelets(vec2 p){
    vec2 cell=floor(p),local=fract(p);
    float stepT=time*1.77+hash(cell+83.);
    float age=fract(stepT);
    vec2 center=.25+.5*h2(cell+floor(stepT)*19.);
    vec2 d=local-center;
    float len=length(d);
    float x=len-.276*sqrt(age);
    return d/max(len,.0001)*(sin(157.*x)*bell(x*34.))*ramp(1.,.25,age)*ramp(0.,.06,age);
}
void main(){
    vec2 p=POS;
    vec4 scene=texture(buf0,UV);
    vec3 c=scene.rgb;
    vec3 light=road(vec3(0.,.673,-.206),time);
    vec2 lamp=project(light);
    vec2 delta=p-lamp;
    float d=length(delta);
    float intensity=ramp(.24,2.14,light.z);
    float f=lens/max(1.,light.z);
    vec3 blaze=vec3(1.07,.752,.393);
    float rad=f*.146;
    if(scene.a>.17){
        float z=lens*eye/max(.015,p.y-vp.y);
        vec2 gp=vec2((p.x-vp.x)*z/lens,z);
        vec2 q=gp+vec2(.16,-.131)*time;
        vec2 ring=wavelets(gp*3.11)+.64*wavelets(gp*4.51+89.);
        vec2 hit=gp-vec2(steer(4.),arrival(4.));
        float dt=max(0.,time-4.);
        float k=length(hit)-2.71*dt;
        ring+=hit/max(.001,length(hit))*sin(k*27.)*bell(k*2.14)*ramp(.0,.14,dt)*ramp(1.92,.42,dt)*3.1;
        float a=noise(q*vec2(9.,27.)),b=noise(q*vec2(31.,86.));
        float fleck=noise(q*vec2(47.,146.));
        vec2 bend=vec2(.011*(b-.5),.086*(a-.5)+.035*(b-.5));
        bend+=ring*vec2(.014,.071);
        bend*=ramp(17.,3.1,z);
        vec2 shift=UV+bend*res.y/res;
        vec3 reflected=vec3(0.);
        for(int j=-3;j<=3;j++){
            float y=float(j);
            reflected+=texture(buf0,shift+vec2(y*.00154,y*.0077*(.21+fleck))).rgb;
        }
        reflected/=7.;
        float shadow=bell((gp.x-steer(time))*.916)*ramp(-1.2,.29,gp.y-arrival(time));
        vec3 wet=vec3(.028,.094,.146)*(.451+a)+reflected*(.52+.486*b);
        wet*=1.-.814*shadow;
        vec2 vehicle=rot(yaw(time))*(gp-vec2(steer(time),arrival(time)));
        float front=length(vehicle*vec2(1.1,.77));
        float rear=length((vec2(abs(vehicle.x),vehicle.y)-vec2(.62,1.802))*vec2(1.14,.831));
        float contact=min(front,rear);
        wet*=1.-.91*bell(contact*2.84);
        wet+=vec3(.228,.336,.441)*bell((contact-.244+.08*b)*18.)*(.33+.62*a);
        wet+=vec3(.284,.402,.443)*ramp(.615,.997,a*.41+b*.27+fleck*.32);
        float wake=length(hit)-1.92*dt;
        float tail=ramp(.06,.38,dt)*ramp(2.53,1.33,dt)*bell(wake*.84);
        wet+=vec3(.11,.23,.27)*tail*(.34+.66*pow(abs(sin(wake*18.+b)),4.));
        float trail=ramp(.0,.32,dt)*ramp(1.67,.36,dt);
        float spread=1.33*dt+.25;
        float mirrorWidth=.5+.55*dt;
        float glimmer=ramp(.015,.042,p.y-vp.y);
        wet+=vec3(.27,.489,.59)*trail*bell((gp.x+.49)/spread)*bell((gp.y-3.53)/mirrorWidth)*glimmer*ramp(.297,.717,fleck);
        float tap=bell((delta.x+.416*bend.y)/(.035+.066*b));
        float wick=bell(delta.x/(.077+.052*b));
        float flicker=.45+.53*a+.44*b;
        float beam=wick*.38+tap*(.63+1.6*ramp(.59,.76,flicker*.61));
        float on=ramp(.025,.061,delta.y)*ramp(.679,.128,delta.y);
        wet+=blaze*(beam*flicker*on*intensity)*(.35+.59*ramp(.0,.31,f))*ramp(.09,.29,contact);
        wet+=vec3(.185,.217,.243)*length(ring)*ramp(.46,.807,b);
        c=mix(c,wet,ramp(.17,.83,scene.a));
    }
    // Intersect the sloped glass, including droplets and the wiper sweep.
    vec3 o=vec3(-steer(time),eye,-arrival(time));
    vec3 dir=vec3((p.x-vp.x)/lens,(vp.y-p.y)/lens,1.);
    o.xz=rot(yaw(time))*o.xz;
    dir.xz=rot(yaw(time))*dir.xz;
    float distance=(.026+(eye-1.061)*.327-o.z)/(dir.z-.327*dir.y);
    vec2 wind=o.xy+dir.xy*distance;
    if(distance>.12&&abs(wind.x)<.543&&wind.y>1.064&&wind.y<1.622){
        vec2 a=wind-vec2(.0,1.073);
        float wiped=ramp(.66,.50,length(a))*ramp(1.19,.86,abs(atan(a.x,a.y)));
        float stripe=bell((wind.x+.43*wind.y-.34)*13.);
        vec2 q=wind*vec2(87.,48.)+vec2(0.,time*.65);
        float bead=length(fracmid(q)+.51*(h2(q)-.5));
        vec3 pane=vec3(.066,.118,.161)+vec3(.172,.233,.26)*stripe;
        float swish=abs(atan(a.x,a.y)-.96*sin(time*5.17));
        c=mix(c,pane,.44-.17*wiped);
        c+=vec3(.34,.47,.55)*ramp(.24,.071,bead)*hash(q+83.)*(1.-.74*wiped);
        c*=.34+.66*ramp(.014,.043,swish);
    }
    c+=blaze*(.92*glow(d,rad)+.259*glow(d,rad*3.12))*intensity;
    c+=vec3(1.05,.813,.541)*glow(delta.y,.0021)*bell(delta.x/(rad*4.4))*.27*intensity;
    frag=vec4(c,1.);
}
#else
void main(){
    vec3 c=texture(buf1,UV).rgb;
    vec2 dir=vec2(1.,0.);
    vec3 aura=vec3(0.);
    for(int j=0;j<40;j++){
        dir=rot(2.3999632)*dir;
        vec2 pt=dir*.046*sq((float(j)+.41)/39.)*res.y/res;
        vec3 light=texture(buf1,UV+pt).rgb;
        aura+=max(light-.64,vec3(.0));
    }
    c+=aura*.021;
    c*=1.16-.71*dot2(UV-.5);
    c=max(vec3(0.),c);
    c=mix(c,1.-exp(-1.42*c),.38);
    vec3 excess=max(vec3(.0),c-.75);
    c=min(c,vec3(.75))+.25*(1.-exp(-excess/.25));
    c+=.012*(hash(gl_FragCoord.xy)-.5);
    frag=vec4(c,1.);
}
#endif
