//! 3 3 1 paint
//! 0 3 1 paint
//! 0 4608 166 depth
//! 0 4608 24 depth
//! 0 36864 14 depth
//! 0 288 360 depth
//! 1 3 1 paint
//! 6 3 1 paint
// The Rose Court. Units are metres. The supporting toe is the origin.
#define STEP (PASS-1)
const vec3 camera=vec3(0.,1.066,-3.95);
const vec2 principal=vec2(.888889,.418);
const vec3 sunDir=vec3(-.6417,.7165,-.2731);
const float focal=1.52;
const vec3 gold=vec3(1.,.596,.136);
float integral(float t,float span){
    float u=sat(t/span);
    return span*u*u*u*(1.-.5*u)+max(0.,t-span);
}
float turn(float t){
    float d=t-1.5;
    return 4.*PI*(integral(d,.305)-integral(d-2.695,.305))/2.695;
}
float motion(float t){return ramp(1.41,1.92,t)*ramp(4.68,4.18,t);}
float spread(float t){
    float dt=max(0.,t-4.47);
    float lift=ramp(1.47,2.245,t)*ramp(5.328,4.316,t);
    return lift*(.989+.028*sin(5.69*t))+.079*exp(-2.59*dt)*sin(11.024*dt);
}
vec3 rotateBody(vec3 p,float a){p.xz=rot(a)*p.xz;return p;}
float late(float t){return ramp(4.31,5.88,t);}
vec3 pelvis(){
    float m=motion(time),e=late(time);
    vec3 x=vec3(.091-.102*ramp(.13,1.363,time)+.079*e,.932+.037*m,.064);
    x.y+=.009*cos(time*3.92)-.023*bell((time-1.28)*7.)-.027*bell((time-4.645)*6.);
    x.x+=.014*sin(2.*PI*time*.594);
    x.z+=.019*cos(turn(time));
    return x;
}
float spineAngle(){return turn(time)-.263*bell((time-1.272)*3.4)+.073*sin(4.1*time)*motion(time)-.091*late(time);}
vec3 torso(float r){
    vec3 p=pelvis();
    p+=vec3((-.026+.021*sin(time*2.36))*(1.-motion(time)),r,.014*sin(time*2.93))*(r/.48);
    p.y=pelvis().y+r;
    return p;
}
float faceAngle(){
    float a=turn(time);
    return a-.94*sin(a)-.23*(1.-ramp(.1,1.5,time))+.16*bell((time-4.73)*3.);
}
vec3 headTransform(vec3 p){
    p.xy=rot(.079*cos(3.15*time)-.086*late(time))*p.xy;
    p.yz=rot(-.114*sin(time*3.36)-.116*late(time))*p.yz;
    return rotateBody(p,faceAngle())+torso(.686)+vec3(.0,.0,-.016);
}
vec3 waist(){return torso(.134);}
vec2 groundPoint(vec2 p){
    float d=focal*camera.y/max(.002,p.y-principal.y);
    return vec2((p.x-principal.x)*d/focal,d+camera.z);
}
#if PASS==0 && defined(FRAGMENT)
// Local planes meet in perspective at piers. Each arcade has an extruded
// reveal. The same intersection is evaluated beneath the line of the tiles.
float lobes(vec2 p){
    p=abs(p);
    float a=max(p.x,p.y);
    float b=.70710678*(p.x+p.y);
    return min(a,b);
}
vec3 garden(vec3 rd){
    vec2 q=vec2(rd.x,abs(rd.y));
    float sky=ramp(.257,.025,q.y);
    float branches=fbm(q*vec2(13.,7.)+vec2(.0,1.27));
    float leaves=fbm(q*vec2(92.,76.)+vec2(.046*sin(time*1.31),.0));
    vec3 c=mix(vec3(.444,.716,.808),vec3(1.167,.978,.601),sky*.81);
    float tree=ramp(.48,.735,branches+leaves*.183+.324*sky);
    vec3 foliage=mix(vec3(.031,.197,.183),vec3(.493,.698,.451),ramp(.3,.66,leaves));
    foliage+=vec3(.361,.259,.125)*ramp(.619,.679,branches);
    return mix(c,foliage,tree)+vec3(.172,.134,.077);
}
vec3 zellige(vec2 q){
    vec2 r=fract(q)-.5;
    float a=lobes(r);
    float b=lobes(abs(r)-.5);
    vec3 blue=vec3(.022,.204,.242);
    vec3 ivory=vec3(.927,.797,.541);
    vec3 col=mix(blue,vec3(.068,.348,.339),ramp(.181,.223,a));
    col=mix(col,ivory,ramp(.03,.006,abs(a-.25)));
    col=mix(col,gold*.91,ramp(.139,.119,b));
    col=mix(col,ivory,ramp(.021,.0,abs(b-.177)));
    return col;
}
vec3 archLight(vec2 q,float span,float radius,float spring,float z,float side,float layer){
    float x=q.x,y=q.y;
    float a=abs(x),ds=y-spring;
    float radial=length(vec2(a,ds));
    float angle=atan(x,max(.001,ds));
    vec3 sandstone=vec3(.811,.613,.407);
    vec3 cream=vec3(.982,.867,.667);
    vec3 brick=vec3(.609,.213,.151);
    float k=noise(q*vec2(25.,9.));
    float grain=fbm(q*12.1);
    vec3 c=sandstone;
    if(y<spring){
        float w=span*.5-radius;
        float r=(span*.5-a)/max(w,.02);
        float neck=ramp(.019,.048,abs(ds+.125));
        float center=bell((r-.44)*3.);
        c=mix(cream,sandstone,.15+.52*abs(r));
        c*=.596+.41*center+.115*k;
        if(y<.351)c=zellige(vec2(a,y)*5.66);
        float b=min(abs(y-.343),abs(y-.386));
        c=mix(c,gold,.72*bell(b*121.));
        if(y>spring-.27){
            c=mix(cream,sandstone,.37+.23*cos(101.*y));
            c*=.62+.29*ramp(.014,.107,abs(ds+.135));
            c=mix(c,gold,ramp(.018,.006,abs(ds+.141)));
            c=mix(c,zellige(q*7.2),.42*bell((ds+.073)*26.));
        }
        c*=.75+.28*ramp(.0,.34,y);
        c*=1.-.23*bell((y-.29)*27.);
    }else{
        float over=radial-radius;
        float vous=angle/PI*23.+.5;
        float red=mod(floor(vous),2.);
        c=mix(cream,brick,red);
        c*=.93+.12*hash(vec2(floor(vous),layer));
        c=mix(c,cream*.61,ramp(.03,.0,abs(fract(vous)-.5+.5)));
        if(over>.34){
            c=mix(sandstone,cream,.18+.33*grain);
            vec2 tile=fract(q*vec2(3.67,4.09))-.5;
            float star=lobes(tile);
            c*=.88+.113*bell((star-.28)*21.);
            c*=.72+.26*ramp(.012,.071,abs(fract((y+.019)*2.92)-.5));
        }
        if(over<.067)c=mix(gold,sandstone,.36+.33*cos(331.*over));
        if(abs(over-.334)<.056)c=mix(vec3(.183,.147,.083),cream,.55+.41*cos((over-.334)*119.));
        if(abs(over-.449)<.064)c=zellige(vec2(angle*14.6,over*8.+.95));
    }
    vec2 beam=q+vec2(z*.683,-.31*z);
    float reflected=.22*bell((q.y-.32)*4.7);
    float cone=1.-ramp(-.46,.19,(q.x+.52*q.y)-1.22);
    float leaf=fbm(beam*vec2(4.7,6.52));
    float castValue=sin(2.48*(q.y+.58*q.x)+.72*z)+1.77*(leaf-.463);
    float sunlit=.187+.89*ramp(-.17,.43,castValue);
    c*=.91+.179*grain;
    vec3 diffuse=mix(vec3(.493,.65,.86),vec3(1.19,1.064,.933),sunlit*.81);
    c*=diffuse*(.674+.396*sunlit);
    c+=vec3(.141,.083,.054)*reflected;
    c*=mix(vec3(1.),vec3(.628,.647,.663),ramp(.04,.79,layer));
    if(side>.01){
        c*=vec3(.743,.801,.822);
        c+=vec3(.102,.074,.042)*bell((layer-.13)*4.04);
    }
    return c;
}
float archDistance(vec2 q,float radius,float spring){
    float y=q.y;
    if(y>spring)return length(vec2(q.x,y-spring))-radius;
    float edge=radius+.043;
    edge-=.051*ramp(spring-.34,spring-.09,y);
    edge-=.041*ramp(.34,.276,y);
    edge-=.053*bell((y-.083)*22.);
    return abs(q.x)-edge;
}
void main(){
    vec2 p=POS;
    vec3 dir=vec3((p.x-principal.x)/focal,(principal.y-p.y)/focal,1.);
    vec3 c=garden(dir);
    float nearest=64.,wet=float(dir.y<0.);
    float best=0.;
    vec2 qBest=vec2(0.);
    vec4 shape=vec4(0.);
    // Travelling down the central axis of the colonnade.
    for(int i=0;i<8;i++){
        float k=float(i/2),layer=mod(float(i),2.);
        float z=3.48+3.26*k+.345*layer;
        float span=3.63,r=1.438,spring=1.67;
        float d=z-camera.z;
        vec3 pos=camera+dir*d;
        vec2 q=vec2(pos.x-span*floor(pos.x/span+.5),abs(pos.y));
        float sd=archDistance(q,r,spring);
        if(sd>=0.&&d<nearest){
            nearest=d;wet=float(pos.y<0.);
            qBest=q;shape=vec4(span,r,spring,layer);
            best=0.;
        }
    }
    // A near transverse arcade frames both sides.
    for(int i=0;i<44;i++){
        float layer=float(i)/43.;
        float d=(2.211+.237*layer)/max(.0001,abs(dir.x));
        vec3 pos=camera+dir*d;
        float span=3.68,r=1.413,spring=1.756;
        vec2 q=vec2((fract((pos.z-.643)/span+.5)-.5)*span,abs(pos.y));
        float sd=archDistance(q,r,spring);
        if(sd>=0.&&d<nearest&&pos.z<5.2){
            nearest=d;wet=float(pos.y<0.);qBest=q;
            shape=vec4(span,r,spring,layer);best=1.;
        }
    }
    if(nearest<63.){
        c=archLight(qBest,shape.x,shape.y,shape.z,nearest,best,shape.w);
        c=mix(c,vec3(.939,.827,.691),.53*ramp(4.1,19.2,nearest));
    }
    c+=vec3(.15,.115,.072)*bell((p.x-.461)*2.27)*ramp(.58,.081,p.y);
    frag=vec4(c,wet);
}
#elif PASS==0
void main(){canvas();}
#elif PASS==1
#ifdef VERTEX
void main(){canvas();}
#else
void main(){
    vec2 uv=UV;
    vec2 p=POS;
    vec4 raw=texture(buf3,uv);
    vec3 c=raw.rgb;
    vec2 d=vec2(1.,.0);
    float radius=.0022+.0034*bell((p.x-.89)*2.84);
    for(int i=0;i<36;i++){
        d=rot(2.3999632)*d;
        c+=texture(buf3,uv+d*(radius*res.y/res)*sqrt((float(i)+.51)/36.)).rgb;
    }
    c/=37.;
    float luma=dot(c,vec3(.284,.595,.121));
    c=mix(vec3(luma),c,.72);
    c*=vec3(.923,.962,1.011);
    float back=bell((p.x-.89)*2.71);
    c*=.697+.205*back;
    c+=vec3(.14,.122,.088)*back;
    vec2 v=vec2(p.x-.665*p.y,p.y);
    float shaft=bell((v.x-.23)*8.17)+.46*bell((v.x-.46)*11.4)+.174*bell((v.x+.09)*9.4);
    c+=vec3(.333,.234,.131)*shaft*ramp(.71,.0,p.y);
    frag=vec4(c,raw.a);
}
#endif
#elif STEP>=1 && STEP<=4
// Surface material identifiers. Skin, velvet, gilt, hair, portrait, petals.
const int SKIN=0,SILK=1,GILT=2,HAIR=3,FACE=4,ROSE=5,SKIRT=6,TRIM=7,BOOT=8,TORSO=9,HEM=10;
#ifdef VERTEX
out vec3 point,normal,rest;
out vec2 st;
flat out int material,reflected,kind;
const vec3 right=vec3(1.,0.,0.);
const vec3 up=vec3(0.,1.,0.);
const vec3 front=vec3(0.,0.,-1.);
vec3 roundSection(vec3 axis,float a){
    vec3 x=normalize(cross(axis,rotateBody(front,spineAngle())));
    vec3 y=normalize(cross(normalize(axis),x));
    return x*cos(a)+y*sin(a);
}
vec3 orb(float a,float v){return vec3(sin(a)*sin(PI*v),-cos(v*PI),-cos(a)*sin(PI*v));}
vec3 tube(vec3 p,vec3 q,float a,float v,float r){
    return mix(p,q,v)+r*roundSection(q-p,a);
}
float signSide(int k){return k%2==0?1.:-1.;}
struct Arm {vec3 shoulder,elbow,wrist,hdir,width,palm;float fan;};
Arm gesture(float side){
    float s=side;
    float rise=ramp(.0,1.376,time-.108*s);
    float reach=s<0.?ramp(1.61,2.376,time)*ramp(3.466,2.69,time):ramp(2.936,3.657,time)*ramp(4.72,4.05,time);
    float end=ramp(4.283,5.496,time+.073*s);
    float lift=mix(.596,2.361,rise)-.765*reach+.106*sin(time*4.73+s);
    float flex=mix(.562,3.756,rise)-2.091*reach+.126*sin(time*5.08+s*.972);
    float angle=mix(.42,4.144,rise)-2.37*reach+.261*sin(time*7.56+s*1.627);
    lift=mix(lift,1.334+.202*s,end);
    flex=mix(flex,1.771+.139*s,end);
    angle=mix(angle,1.62+.17*s+.21*sin((time-4.91)*3.1),end);
    float yaw=spineAngle();
    vec3 sh=torso(.478)+rotateBody(vec3(s*.153,.003+.013*s*sin(time*4.02),0.),yaw);
    vec3 upper=normalize(vec3(s*sin(lift),-cos(lift),.154-.162*rise-.224*end));
    vec3 lower=normalize(vec3(s*sin(flex),-cos(flex),-.247+.127*sin(4.1*time+s)));
    vec3 el=sh+.301*rotateBody(upper,yaw);
    vec3 wr=el+.253*rotateBody(lower,yaw);
    vec3 axis=normalize(vec3(s*sin(angle),-cos(angle),-.121-.29*sin(time*4.6+s)));
    vec3 width=normalize(cross(axis,front))*s;
    vec3 n=normalize(cross(axis,width));
    float twist=(.484+.546*sin(6.8*time+.77*s))*(1.-end)+.126*end;
    vec3 b=width*cos(twist)+n*sin(twist);
    float fan=.20+.18*sin(time*6.104+s)+.73*ramp(4.83,5.618,time);
    return Arm(sh,el,wr,rotateBody(axis,yaw),rotateBody(b,yaw),rotateBody(cross(axis,b),yaw)*s,fan);
}
struct Leg {vec3 hip,knee,ankle,toe;float heading,raise;};
Leg stance(float s){
    bool standing=s<0.;
    float spin=turn(time);
    float m=motion(time);
    float free=ramp(1.536,2.118,time)*ramp(4.892,4.09,time);
    vec3 toe=vec3(0.);
    float dir=spin+.158;
    float rise=.05+.91*m;
    if(!standing){
        float crossleg=.106+.088*sq(sin(spin*.50));
        float lifted=.119+.074*sq(cos(spin*.54));
        toe=rotateBody(mix(vec3(.256,.0,.008),vec3(crossleg,lifted,.032+.052*sin(spin)),free),spin);
        dir=spin-.47-.22*free;rise=.24+.74*free;
    }
    vec3 ankle=toe+rotateBody(vec3(.0,.089+.062*rise,.137-.054*rise),dir);
    vec3 hip=pelvis()+rotateBody(vec3(s*.084,-.011,.016),spin);
    vec3 mid=mix(ankle,hip,.493);
    float dd=length(hip-ankle);
    float bend=standing?.091-.068*m:.062+.157*free;
    vec3 knee=mid+rotateBody(normalize(vec3(s*(.267+.365*free),.035,-.769))*bend,spin);
    return Leg(hip,knee,ankle,toe,dir,rise);
}
// Both halves of a limb use the same moving cross-section at the bend.
vec3 bentTube(vec3 start,vec3 hinge,vec3 end,float t,float a,float radius){
    vec3 left=hinge-start,right=end-hinge;
    vec3 p=hinge+left*(t*2.-1.);
    vec3 q=hinge+right*(t*2.-1.);
    float w=ramp(.412,.588,t);
    vec3 axis=normalize(mix(left,right,w));
    vec3 c=mix(p,q,w);
    return c+radius*roundSection(axis,a);
}
vec3 bodySurface(float a,float v){
    float u=sat(v);
    float y=mix(-.045,.519,u);
    float waist=bell((u-.391)/.238);
    float r=.159-.041*waist+.012*bell((u-.785)*10.)-.015*bell((u-.65)*12.);
    float z=.113-.030*waist+.018*bell((u-.805)*10.);
    float cap=ramp(.861,.991,u);
    r=mix(r,.048,cap);
    z=mix(z,.048,cap);
    vec3 p=vec3(sin(a)*r,y,-cos(a)*z);
    p.z-=.018*bell((u-.762)*12.)*bell((abs(sin(a))-.46)*4.)*ramp(.15,.61,cos(a));
    p.z+=.014*bell((u-.218)*6.);
    return torso(y)+rotateBody(vec3(p.x,.0,p.z),mix(turn(time),spineAngle(),ramp(.08,.85,u)));
}
#if STEP==1
vec3 shape(int k,vec2 uv,out int m,out vec3 reference){
    float a=TAU*uv.x,v=uv.y;
    float s=signSide(k);
    vec3 n=orb(a,v);
    m=SKIN;
    reference=n;
    if(k==0){
        m=TORSO;
        return bodySurface(a,v);
    }
    if(k==1){
        vec3 start=torso(.457),end=headTransform(vec3(.0,-.045,.018));
        return tube(start,end,a,v,.042+.054*bell(v*4.)+.019*bell((v-1.)*3.5));
    }
    if(k==2){
        m=FACE;
        float lip=n.y;
        vec3 p=n*vec3(.090*(1.+.16*min(.0,n.y)),.119,.096);
        p.z+=.008*n.y;
        float nose=bell(p.x/.0127)*bell((p.y+.015)*32.);
        float eye=bell((abs(p.x)-.034)/.019)*bell((p.y-.009)*83.);
        p.z+=(-.023*nose+.006*eye-.009*bell((p.y+.054)*39.))*ramp(.1,.76,-n.z);
        p.z-=.006*bell((p.y+.098)*42.);
        reference=p;
        return headTransform(p);
    }
    if(k==3||k==4){
        m=HAIR;
        vec3 p=k==3?vec3(0.,.043,.036)+n*vec3(.099,.088,.094):vec3(0.,.077,.113)+n*vec3(.078,.069,.069);
        reference=p;
        return headTransform(p);
    }
    if(k==5||k==6){
        return headTransform(vec3(s*.084,-.024,.004)+n*vec3(.017,.031,.018));
    }
    if(k==7||k==8){
        m=GILT;
        vec3 ear=headTransform(vec3(.093*s,-.046,-.004));
        float sway=.16*sin(time*9.4+s)+.25*motion(time);
        vec3 torus=vec3((.017+.0031*cos(a))*cos(TAU*v),-.021+(.022+.0031*cos(a))*sin(TAU*v),.0031*sin(a));
        torus.xy=rot(sway)*torus.xy;
        return ear+rotateBody(torus,faceAngle());
    }
    if(k==9||k==10){
        m=GILT;
        return headTransform(vec3(s*.093,-.044,-.004)+n*.0086);
    }
    if((k>=11&&k<=30)||(k>=41&&k<=44)||k==49||k==50){
        Arm b=gesture(s);
        if(k>=11&&k<=14){
            float t=.5*v+(k>=13?.5:.0);
            float radius=.032+.017*bell((t-.161)*5.7)+.009*bell((t-.651)*10.2)-.011*ramp(.687,.986,t);
            return bentTube(b.shoulder,b.elbow,b.wrist,t,a,radius);
        }
        if(k==15||k==16){
            float taper=sin(v*PI);
            return b.wrist+b.hdir*(v*.089-.009)+b.width*(.021+.014*taper+.009*v)*cos(a)+b.palm*(.016+.004*taper)*sin(a);
        }
        if(k>=17&&k<=26){
            int j=(k-17)/2;
            bool thumb=j==0;
            float delta=thumb?2.:2.5-float(j);
            float len=thumb?.058:.081-.008*abs(delta-.39);
            float width=thumb?.011:.0088;
            float spread=thumb?.47+.21*b.fan:delta*(.034+.125*b.fan);
            vec3 ax=normalize(b.hdir+b.width*spread);
            vec3 base=b.wrist+b.hdir*(thumb?.024:.069)+b.width*delta*(thumb?.013:.017);
            float crook=(.011+.005*abs(delta))*(1.-.83*b.fan);
            vec3 p=base+ax*len*v+b.palm*(crook*v*v-.002*sin(PI*v));
            return p+roundSection(ax,a)*width*(1.-.34*v)*ramp(1.027,.891,v);
        }
        if(k==27||k==28||k==49||k==50){
            m=GILT;
            float end=k>44?.884:.963;
            return tube(b.elbow,b.wrist,a,end-.036*v,.0247+.003*bell((v-.5)*4.)+.003*float(k>44));
        }
        if(k==29||k==30){
            m=SILK;
            vec3 dir=b.elbow-b.shoulder;
            float rr=.052+.015*bell(v*3.)+.027*sq(v)*(1.+.28*cos(11.*a+.34*time));
            return b.shoulder+dir*(v*.378-.054)+roundSection(dir,a)*rr;
        }
        if(k==41||k==42){
            m=SILK;
            return b.shoulder+n*vec3(.061,.053,.059);
        }
        return b.elbow+n*.029;
    }
    if((k>=31&&k<=40)||k==51||k==52){
        Leg l=stance(s);
        if(k>=31&&k<=34){
            float t=.5*v+(k>=33?.5:.0);
            float r=.047+.043*bell((t-.129)*4.8)+.011*bell((t-.68)*10.7)-.015*ramp(.73,.949,t);
            return bentTube(l.hip,l.knee,l.ankle,t,a,r);
        }
        if(k==35||k==36){
            m=BOOT;
            float z=mix(-.066,.179-.062*l.raise,v);
            float y=.0012+.24*max(.0,z)*l.raise+.052*ramp(.31,.87,v);
            float width=.038+.011*bell((v-.291)*5.);
            float taper=sqrt(max(.0,1.-sq(max(.0,abs(v-.5)-.322)/.178)));
            vec3 p=vec3(width*taper*cos(a),y+.026*(1.+sin(a))*taper,z);
            return l.toe+rotateBody(p,l.heading);
        }
        if(k==37||k==38){
            vec3 ball=l.toe+rotateBody(vec3(0.,.034,.012),l.heading);
            vec3 p=tube(ball,l.ankle,a,v,.033+.009*bell(v*4.));
            if(v<.27)m=BOOT;
            return p;
        }
        if(k==39||k==40){
            m=BOOT;
            return l.ankle+n*vec3(.039,.040,.038);
        }
        m=GILT;
        return tube(l.ankle,l.knee,a,.079-.026*v,.036);
    }
    if(k==45||k==46){
        m=HAIR;
        return headTransform(vec3(s*.073,.025,.012)+n*vec3(.023,.041,.063));
    }
    if(k==47){
        m=GILT;
        return torso(.519)+vec3(.053*sin(a),-.024*sq(max(.0,cos(a)))+.014*v,-.056*cos(a));
    }
    if(k==48){
        m=GILT;
        return torso(.473)+rotateBody(vec3(0.,.009,-.092)+n*vec3(.011,.016,.005),spineAngle());
    }
    if(k==53||k==54){
        m=GILT;
        vec3 x=gesture(s).wrist;
        return x+n*.023;
    }
    if(k==55||k==56){
        m=GILT;
        return headTransform(vec3(s*.031,.119,.077)+n*vec3(.005,.027,.004));
    }
    if(k<71){
        m=ROSE;
        float idx=float(k-57);
        float r=.009+.0035*idx;
        float turn=idx*2.39;
        vec3 p=n*vec3(.018,.012,.006)+vec3(r*.74,.0,-.038+.0013*idx);
        p.xy=rot(turn)*p.xy;
        return headTransform(vec3(.079,.061,.008)+p);
    }
    m=GILT;
    float f=(float(k)-71.)/11.;
    float angle=mix(-1.26,1.26,f);
    vec3 p=torso(.514);
    return p+rotateBody(vec3(.074*sin(angle),-.024*cos(angle),-.083*cos(angle))+.0058*n,spineAngle());
}
#elif STEP==2
vec3 shape(int k,vec2 uv,out int m,out vec3 reference){
    float a=TAU*uv.x,v=uv.y;
    float s=signSide(k);
    reference=vec3(0.);
    m=TRIM;
    if(k<2){
        float layer=float(k);
        float neck=.877+.023*abs(sin(a))-.044*sq(max(.0,cos(a)));
        float d=.051+.022*sin(14.*a+3.*v+.79*layer);
        float f=neck-v*.084-.051*layer;
        vec3 outward=rotateBody(vec3(sin(a),0.,-cos(a)),spineAngle());
        return bodySurface(a,f)+outward*(.012+.026*v+.009*layer+.009*v*sin(21.*a+layer));
    }
    if(k==2||k==3){
        Arm b=gesture(s);
        float r=.055+.049*v+.012*v*sin(13.*a+time*2.59);
        vec3 axis=b.elbow-b.shoulder;
        return b.shoulder+axis*(.043+.206*v)+roundSection(axis,a)*r;
    }
    float y=.321+.022*v+.09*float(k==5)+.006*cos(a*13.);
    vec3 outward=rotateBody(vec3(sin(a),.0,-cos(a)),turn(time));
    m=GILT;
    return bodySurface(a,y)+outward*.014;
}
#elif STEP==3
// A conical skirt with six overlapping bias-cut strips. Successive rings
// lag both the angular velocity and the radial lift of the waist.
vec3 shape(int k,vec2 uv,out int m,out vec3 reference){
    float a=TAU*uv.x;
    float v=uv.y;
    float tier=float(k-1);
    float t=k==0?v:clamp(.151*tier+.211*v+.028,.0,1.);
    float delay=.211*t+.024*sin(a*3.)*t;
    float boom=spread(time-delay);
    float spin=turn(time-delay);
    float after=max(0.,time-4.45);
    spin+=.28*t*sin(7.86*after)*exp(-2.56*after);
    float drag=sin(5.7*time+4.*a-3.*t);
    float flounce=.025*sin(5.*a+7.2*t-2.39*time)+.014*sin(13.*a-3.*t+time);
    float open=.257+.874*boom+.091*t;
    float fold=sin(a*13.+1.78*t+1.76*sin(3.*a+time))*.62+.38*sin(a*19.-2.86*t-1.3*time);
    float ripple=sin(19.*a+4.2*t+.42*tier+1.1*time)+.32*sin(32.*a+3.2*t-2.1*time);
    float radius=.132+sin(open)*t*.989+(fold*.071+flounce)*t*(1.-.46*boom);
    float drop=cos(open)*t*.873;
    float sweep=boom*t*(.067*sin(a*3.+1.84*time)+.045*sin(6.*a-2.16*t+.8*time));
    float y=-drop+sweep+.022*t*fold+.004*drag;
    if(k>0){
        float lift=.007+(.061+.018*ripple+.007*sin(a*15.+4.*v))*v*v*(.41+.65*t);
        radius+=lift*cos(open)+.019*ramp(.019,.196,t);
        y+=lift*sin(open)-.016*v+.006*v*ripple;
    }
    y+=.012*boom*sin(a*2.+time*3.04);
    vec3 offset=vec3(sin(a+spin)*radius,y,-cos(a+spin)*radius);
    reference=vec3(fold,ripple,t);
    m=k==0?HEM:SKIRT;
    return waist()+offset;
}
#else
vec3 shape(int k,vec2 uv,out int m,out vec3 reference){
    m=ROSE;
    float id=float(k);
    vec3 r=h3(id+27.),s=h3(id+389.);
    float start=1.37+.974*s.z;
    float finish=4.28+.732*r.x;
    float launched=ramp(start,start+.762+.51*s.y,time);
    float age=max(0.,time-start);
    float fall=sat((time-finish)/(.67+.35*r.y));
    float height=(.069+1.767*s.x)*launched*(1.-fall*fall);
    float radius=.39+.941*r.z+(.123+.21*s.y)*launched;
    float angle=TAU*r.y+turn(time-.314*s.y)*(.49+.42*r.x);
    angle+=.279*launched*sin(min(time,finish+.67+.35*r.y)*3.01+s.z*TAU);
    float spin=time*(3.+3.87*r.y);
    float raised=ramp(.0,.128,height);
    if(k>126){
        radius=1.18+1.91*r.z;
        angle=TAU*s.z;
        height=0.;raised=0.;
    }
    vec3 center=vec3(radius*sin(angle),.008+height,radius*cos(angle));
    center.y+=.101*raised*sin(3.4*time+r.y*11.);
    center.y=max(.008,center.y);
    float u=uv.x*2.-1.,v=uv.y;
    float size=.012+.025*s.z;
    float width=pow(max(.0,sin(PI*v)),.52)*sin(v*1.33+.501);
    vec3 p=vec3(u*.73*width,.26*u*u+.23*v*v,1.77*(v-.5)-.19*bell(7.1*u)*v*v)*size;
    p.yz=rot(raised*spin)*p.yz;
    p.xy=rot(raised*(spin*.57+31.*r.x))*p.xy;
    p.xz=rot(angle+TAU*s.x)*p.xz;
    reference=vec3(r.xy,v);
    return center+p;
}
#endif
void main(){
    const int counts[4]=int[4](83,12,7,180);
    const int widths[4]=int[4](32,48,384,6);
    const int heights[4]=int[4](24,16,16,8);
    const int num=counts[STEP-1],w=widths[STEP-1],hgt=heights[STEP-1];
    int ix=gl_VertexID/6;
    vec2 uv=(vec2(ix%w,ix/w)+corner(gl_VertexID))/vec2(w,hgt);
    int k=gl_InstanceID%num;
    reflected=gl_InstanceID/num;
    kind=k;
    vec3 tangent[3];
    for(int i=0;i<3;i++){
        int m;vec3 r;
        vec2 dx=i==0?vec2(.0):i==1?vec2(.00084,0.):vec2(.0,.0012);
        vec2 u=uv+dx;
        u.y=clamp(u.y,.00021,1.0);
        if(i==2&&uv.y>.997)u.y=.99886;
        vec3 pos=shape(k,u,m,r);
        tangent[i]=pos;
        if(i==0){point=pos;rest=r;material=m;}
    }
    vec3 n=cross(tangent[1]-point,tangent[2]-point);
    if(uv.y>.997)n*=-1.;
    normal=n*inversesqrt(max(1.e-21,dot(n,n)));
    st=uv;
    vec3 v=point;
    if(reflected==1)v.y*=-1.;
    v-=camera;
    vec2 q=(principal*res.y/res*2.-1.)*v.z+2.*vec2(v.x,-v.y)*focal*res.y/res;
    gl_Position=vec4(q,v.z-.51,v.z);
}
#else
in vec3 point,normal,rest;
in vec2 st;
flat in int material,reflected,kind;
vec3 portrait(vec3 p,vec3 skin){
    float x=abs(p.x),y=p.y,z=p.z;
    float line=.064-.023*sq(x/.085)+.008*sin(37.*p.x);
    float hair=max(ramp(line-.001,line+.002,y),ramp(-.001,.016,z));
    vec3 c=skin;
    if(z<-.016){
        vec2 q=vec2(x-.034,y-.008);
        float arch=.0027-.004*sq(q.x/.018)+.103*q.x;
        float lid=q.y-arch;
        float eye=ramp(.021,.016,abs(q.x));
        float blink=max(bell((time-1.038)*21.),bell((time-4.819)*19.));
        lid+=.006*blink;
        c=mix(c,vec3(.527,.232,.127),eye*.45*bell((lid-.004)*174.));
        c=mix(c,vec3(.955,.818,.632),eye*bell((lid+.0035)*241.)*(1.-blink));
        float iris=length((q+vec2(.002,.001))*vec2(1.,1.09));
        c=mix(c,vec3(.032,.014,.011),ramp(.0063,.0049,iris)*(1.-blink));
        c+=vec3(.877,.788,.608)*bell(length(q+vec2(.004,-.001))*727.)*(1.-blink);
        c=mix(c,vec3(.063,.012,.012),ramp(.025,.018,abs(q.x))*bell(lid*391.));
        c=mix(c,vec3(.107,.039,.019),ramp(.026,.018,abs(q.x))*bell((lid-.018)*307.));
        c=mix(c,vec3(.764,.183,.095),.26*bell(length((q+vec2(-.012,.031))*vec2(34.,52.))));
        c=mix(c,vec3(.244,.099,.047),.47*bell(length(vec2(x-.007,y+.025))*278.));
        float smile=.004+.003*late(time);
        float mouth=y+.054-smile*sq(x/.023);
        mouth-=.0012*bell((x-.007)*163.);
        float lip=ramp(.029,.014,x)*bell(mouth*138.);
        c=mix(c,vec3(.721,.043,.056),lip);
        c=mix(c,vec3(.274,.026,.031),.72*ramp(.026,.017,x)*bell((mouth-.001)*420.));
        c+=vec3(.147,.069,.041)*bell((mouth+.004)*401.)*ramp(.026,.017,x);
    }
    return mix(c,vec3(.051,.024,.021),hair);
}
void main(){
    vec3 n=normalize(normal);
    vec3 v=normalize(camera-point);
    if(dot(n,v)<.0)n=-n;
    float facing=sat(dot(n,v));
    float edge=1.-facing;
    float direct=sat(dot(n,sunDir));
    float halfLight=sat(.54+.51*dot(n,sunDir));
    float spec=sat(dot(n,normalize(sunDir+v)));
    float bounce=sat(.39-.61*n.y);
    vec3 skin=vec3(.824,.465,.269);
    vec3 color=skin;
    int m=material;
    if(m==TORSO){
        float line=.867+.018*abs(sin(st.x*TAU))-.041*sq(max(.0,cos(st.x*TAU)));
        m=st.y<line?SILK:SKIN;
    }
    if(m==FACE||m==SKIN){
        if(m==FACE)color=portrait(rest,skin);
        vec3 tint=vec3(.51,.431,.484)+vec3(.58,.56,.471)*halfLight+vec3(.275,.231,.182)*direct;
        color=color*tint+vec3(.189,.091,.055)*pow(edge,2.)+vec3(.105,.09,.07)*pow(spec,28.);
        color+=vec3(.081,.036,.019)*bounce;
        if(point.y<1.119)color*=.76+.173*direct;
    }else if(m==GILT){
        color=gold*(.441+.46*halfLight+.35*direct);
        color+=vec3(1.33,.954,.416)*(pow(spec,31.)+.47*pow(edge,2.3));
    }else if(m==HAIR){
        float sheen=.71+.26*cos(rest.x*537.+21.*rest.z);
        color=vec3(.034,.016,.015)*(1.+.41*halfLight);
        color+=vec3(.211,.106,.047)*sheen*(.79*pow(edge,3.)+.91*pow(spec,16.));
    }else{
        float r=st.x;
        float u=st.y;
        float yarn=.971+.029*cos(r*TAU*131.+u*5.);
        vec3 red=vec3(.71,.014,.036);
        float trim=0.,embroider=0.,ao=1.;
        if(m==SKIRT){
            float k=float(kind);
            red=mix(vec3(.331,.007,.041),vec3(.828,.017,.052),.29+.52*ramp(.0,.91,u));
            red*=.86+.16*cos(2.17*k);
            trim=max(ramp(.947,.981,u),.73*bell((u-.889)*93.));
            float scallop=.791+.035*sin(31.*TAU*r);
            embroider=.56*bell((u-scallop)*62.)+.22*bell((u-.739)*131.);
            ao=(.58+.437*ramp(.112,.79,u))*(.879+.099*rest.x+.072*rest.y)*(.82+.19*n.y);
        }
        if(m==HEM){
            red=vec3(.36,.006,.019);
            ao=.82;trim=ramp(.986,.999,u);
        }
        if(m==TRIM){
            red=vec3(.808,.017,.037);
            trim=ramp(.89,.941,u);
            embroider=.45*bell((u-.81+.044*cos(TAU*r*24.))*27.);
            ao=.76+.24*u;
        }
        if(m==SILK){
            if(material==TORSO){
                red=vec3(.573,.01,.029);
                float line=abs(abs(fract(r+.5)-.5)-.107-.029*sin(u*8.));
                trim=.74*bell((line-.014)*263.);
                embroider=.54*bell((line+.008*cos(u*95.))*224.);
                embroider+=.21*bell((u-.44)*138.);
            }else trim=ramp(.916,.963,u);
        }
        if(m==ROSE){
            red=mix(vec3(.524,.0,.033),vec3(.994,.064,.091),.43+.53*u);
            if(STEP==4)red=mix(red,vec3(.984,.191,.182),.62*rest.y);
        }
        if(m==BOOT){
            red=vec3(.413,.009,.029);
            if(kind==35||kind==36)trim=.74*bell((u-.383)*54.);
        }
        vec3 silk=red*(.354+.819*halfLight+.218*direct);
        silk+=vec3(.139,.028,.035)*(.56*pow(edge,1.86)+.69*pow(spec,18.));
        silk+=vec3(.074,.016,.015)*bounce;
        vec3 braid=gold*(.502+.632*halfLight+.22*direct);
        braid+=vec3(1.048,.86,.363)*(.31*pow(edge,2.)+.84*pow(spec,25.));
        color=mix(silk,braid,sat(trim+embroider))*yarn*ao;
    }
    frag=vec4(color,float(reflected));
}
#endif
#elif defined(VERTEX)
void main(){canvas();}
#elif STEP==5
float tile(vec2 p){return max(abs(p.x),abs(p.y));}
float floral(vec2 v){return min(tile(v),tile(rot(.785398)*v));}
vec3 paving(vec2 p){
    vec2 q=rot(.785398)*(p+.14)/.521;
    vec2 r=fract(q)-.5;
    float seed=hash(q);
    float value=fbm(p*4.48);
    float width=min(.075,max(.0012,.39*length(fwidth(q))));
    vec3 cream=vec3(.744,.646,.532)*(.91+.126*seed+.081*value);
    vec3 blue=vec3(.031,.222,.242);
    vec3 c=cream;
    float flower=floral(r);
    float corner=floral(abs(r)-.5);
    c=mix(c,blue,.74*ramp(.145+width,.145-width,flower));
    c=mix(c,vec3(.638,.201,.083),ramp(.066+width,.066-width,flower));
    c=mix(c,blue,.56*ramp(.154+width,.154-width,corner));
    c*=.57+.43*ramp(.0,.012+width,.5-tile(r));
    float sun=.536+.636*ramp(.266,.731,fbm(p*.91)+.264*sin(p.x*2.9+p.y*1.03));
    float shade=bell((p.x-.33)*1.91)*bell((p.y-.057)*3.53);
    shade+=.62*bell((p.x-.917)*1.28)*bell((p.y-.138)*4.19);
    float disc=spread(time);
    shade+=disc*.31*bell((p.x-.427)*.92)*bell((p.y-.12)*1.23);
    c*=1.-.63*sat(shade);
    return c*sun;
}
void main(){
    vec4 raw=texture(buf0,UV);
    vec3 c=raw.rgb;
    vec2 gp=groundPoint(POS);
    vec3 floorColor=paving(gp);
    if(raw.a>.01){
        float d=length(gp);
        vec2 dir=gp/max(.016,d);
        float wave=.0;
        for(int i=0;i<5;i++){
            float start=i==0?.077:i==1?1.315:i==2?2.984:i==3?4.552:5.203;
            float age=max(.0,time-start);
            float x=d-.707*age;
            wave+=sin(x*56.)*bell(x*6.23)*ramp(.0,.18,age)*exp(-.763*age);
        }
        vec2 n=gp*vec2(13.,19.);
        vec2 dv=vec2(noise(n+time*.43),noise(n*1.513-time*.48))-.5;
        vec2 ripple=vec2(.004,.008)*dv+vec2(.031,.065)*wave*dir;
        ripple*=ramp(6.5,.19,d);
        vec4 sampleReflection=texture(buf0,UV+ripple);
        vec3 reflection=mix(raw.rgb,sampleReflection.rgb,sampleReflection.a);
        float f=.535+.194*ramp(.89,4.2,gp.y);
        vec3 wet=mix(floorColor,reflection,f);
        wet=mix(reflection,wet,ramp(.015,.135,POS.y-principal.y));
        wet+=vec3(.85,.72,.41)*pow(abs(wave),2.07)*ramp(.19,.83,.47+.52*dir.x);
        wet+=vec3(.141,.192,.204)*.23;
        wet*=1.-.48*bell(length(gp*vec2(.88,1.11))*6.);
        wet*=1.-.43*(1.-motion(time))*bell(length((gp-vec2(.256,.008))*vec2(.94,1.13))*7.2);
        c=mix(c,wet,raw.a);
    }
    frag=vec4(c,1.);
}
#else
void main(){
    vec2 uv=UV;
    vec3 c=texture(buf1,uv).rgb;
    vec2 px=1./res;
    vec3 across=texture(buf1,uv+vec2(px.x,0.)).rgb+texture(buf1,uv-vec2(px.x,0.)).rgb;
    vec3 down=texture(buf1,uv+vec2(0.,px.y)).rgb+texture(buf1,uv-vec2(0.,px.y)).rgb;
    vec3 neighborhood=(across+down)*.25;
    c=mix(c,neighborhood,.345*ramp(.065,.44,length(c-neighborhood)));
    vec3 bloom=vec3(.0);
    vec2 stepd=vec2(0.,1.);
    for(int i=0;i<18;i++){
        stepd=rot(2.3999632)*stepd;
        vec2 x=uv+stepd*res.y/res*.021*sqrt(float(i)/18.);
        bloom+=max(vec3(.0),texture(buf1,x).rgb-.736);
    }
    c+=bloom*.021;
    c*=1.093-.527*dot2(uv-.5);
    c=max(c,vec3(0.));
    vec3 peak=max(c-.76,vec3(.0));
    c=min(c,vec3(.76))+.24*(1.-exp(-peak/.24));
    c+=.0121*(hash(gl_FragCoord.xy)-.5);
    frag=vec4(c,1.);
}
#endif
