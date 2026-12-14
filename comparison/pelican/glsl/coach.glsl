// Enamel, ivory pinstriping and chrome · a step-through roadster.
const vec3 seat=vec3(-.654,1.761,0),steer=vec3(.827,1.521,0),fork=vec3(.956,1.178,0);
vec3 hub(int i){return vec3(i==0?rear:front,radius,0);}
vec3 chain(float s){
    vec3 a=hub(0),b=drive;
    float theta=atan(b.y-a.y,b.x-a.x),alpha=asin((ring-cog)/length(a-b));
    float straight=cos(alpha)*length(a-b),big=(PI+2.*alpha)*ring,small=(PI-2.*alpha)*cog;
    vec3 up=spin(Y,theta+alpha),lo=spin(-Y,theta-alpha);
    float perimeter=2.*straight+big+small;
    s=mod(s*perimeter-crank()*ring,perimeter);
    if(s<straight)return mix(a+cog*up,b+ring*up,s/straight);
    s-=straight;
    if(s<big)return b+ring*spin(up,-s/ring);
    s-=big;
    if(s<straight)return mix(b+ring*lo,a+cog*lo,s/straight);
    return a+cog*spin(lo,-(s-straight)/cog);
}
void main(){
    start();
    float r=uv.x,v=uv.y;
    float s=side;
    if(group==0){
        arc(hub(id),.61,vec2(.060,.056),wheel(),wheel()+TAU,tyre,RUBBER);
    }else if(group==1){
        int i=id%10;vec3 c=hub(id/10);
        float rad=.548,z=0.;vec2 tube=vec2(.018,.038);vec3 col=chrome;int m=CHROME;
        if(i<=1){z=s*.0525;rad=.598;tube=vec2(.023,.0045);col=vec3(.97,.831,.571);m=IVORY;}
        else if(i<=3){z=s*.056;rad=.613;tube=vec2(.002,.0016);col=red;m=ENAMEL;}
        else if(i<=5){z=s*.044;rad=.573;tube=vec2(.006,.0025);col=charcoal;m=RUBBER;}
        else if(i<=7){z=s*.038;rad=.546;tube=vec2(.009,.0038);col=red;m=ENAMEL;}
        else if(i==8){rad=.533;tube=vec2(.01,.022);col=gold;m=GOLD;}
        arc(c+Z*z,rad,tube,0.,TAU,col,m);
    }else if(group==2){
        vec3 c=hub(id/18);
        float a=wheel()+float((id%18)/2)*TAU/9.+.16*s;
        vec3 p=c+spin(X*.069,a-s*.566)+Z*s*.071;
        vec3 q=c+spin(X*.531,a)+Z*s*.011;
        lineTube(p,q,Z,.0055,.0038,vec3(.51,.572,.589),CHROME);
    }else if(group==3){
        int i=id%4;
        vec3 c=hub(id/4);
        float a=id<4?.19:.76,b=id<4?3.61:2.873;
        if(i==0)arc(c,.721,vec2(.019,.076),a,b,red,ENAMEL);
        else if(i<3)arc(c-.001*Y+s*.072*Z,.713,vec2(.005,.004),a,b,gold,GOLD);
        else arc(c,.704,vec2(.008,.069),a,b,red2,ENAMEL);
    }else if(group==4){
        int i=id%12;
        vec3 c=hub(id/12);
        float z=.0,w=.086,t=.046;vec3 col=chrome;int m=CHROME;
        if(i<2){z=.073*s;w=.01;t=.083;col=gold;m=GOLD;}
        else if(i<4){z=.083*s;w=.007;t=.062;col=tyre;}
        else if(i<6){z=.098*s;w=.012;t=.045;}
        else if(i<8){z=.146*s;w=.014;t=.052;col=gold;m=GOLD;}
        else if(i<10){z=.157*s;w=.004;t=.039;col=charcoal;}
        else if(i==10){t=.032;w=.173;}
        rod(c+Z*(z-w),c+Z*(z+w),t,col,m);
    }else if(group==5){
        vec3 back=hub(0),ahead=hub(1);
        if(id==0)rod(drive,seat,.049,red,ENAMEL);
        if(id==1)rod(fork,steer,.074,red,ENAMEL);
        if(id==2)arch(drive,-.01*X+.714*Y,.419*X+.715*Y,fork+.064*Y-.02*X,Z,vec2(.055),red,ENAMEL);
        if(id==3)arch(mix(drive,seat,.72),vec3(-.237,.855,0),vec3(.32,.87,0),steer-.081*Y+.018*X,Z,vec2(.044),red,ENAMEL);
        if(id==4)arch(mix(drive,seat,.719)+Z*.044,vec3(-.232,.851,.044),vec3(.32,.87,.044),steer-.081*Y+.018*X+Z*.044,Z,vec2(.004),gold,GOLD);
        if(id==5)arch(drive+Z*.055,vec3(-.01,.714,.055),vec3(.419,.715,.055),fork+.064*Y-.02*X+Z*.055,Z,vec2(.005),gold,GOLD);
        if(id==6||id==7)arch(back+.119*s*Z,back+.332*X+.119*s*Z,drive-.25*X+.088*s*Z,drive+.058*s*Z,Z,vec2(.026),red,ENAMEL);
        if(id==8||id==9)arch(back+.119*s*Z,back+.403*Y+.124*s*Z,seat-.283*X-.238*Y+.056*s*Z,mix(drive,seat,.84)+.032*s*Z,Z,vec2(.027),red,ENAMEL);
        if(id==10||id==11)arch(fork+.077*s*Z,fork-.174*Y+.122*s*Z,ahead-.289*X+.119*s*Z,ahead+.12*s*Z,Z,vec2(.035,.028),red,ENAMEL);
        if(id==12||id==13)rod(back+.126*s*Z,back-.711*X+.103*Y+.06*s*Z,.009,chrome,CHROME);
        if(id==14||id==15)rod(ahead+.126*s*Z,ahead-.642*X+.33*Y+.06*s*Z,.009,chrome,CHROME);
        if(id==16)rod(mix(drive,seat,.903),seat+.073*Y,.036,chrome,CHROME);
        if(id==17)rod(steer-.032*Y,vec3(.709,1.855,0),.043,chrome,CHROME);
        if(id==18||id==19)arch(vec3(.822,1.84,0),vec3(.891,1.865,.363*s),vec3(.785,1.935,.382*s),vec3(.474,1.924,.451*s),Y,vec2(.024),chrome,CHROME);
        if(id==20||id==21)rod(vec3(.68,1.929,.404*s),vec3(.445,1.917,.458*s),.043,hide,LEATHER);
        if(id==22||id==23)rod(vec3(.459,1.918,.456*s),vec3(.432,1.917,.461*s),.046,gold,GOLD);
        if(id==24)arch(vec3(.73,1.825,0),vec3(.73,1.858,0),vec3(.8,1.851,0),vec3(.85,1.837,0),Z,vec2(.039),chrome,CHROME);
        if(id==25)rod(steer+.04*X,vec3(1.08,1.684,0),.024,gold,GOLD);
        if(id==26)arch(vec3(.671,1.895,.428),vec3(1.24,1.94,.29),vec3(1.215,1.36,.038),vec3(1.,1.212,.025),Z,vec2(.009),charcoal,RUBBER);
        if(id==27)arch(vec3(.622,1.88,-.43),vec3(.991,1.582,-.35),vec3(1.02,1.187,-.13),fork+Z*.074,Z,vec2(.009),charcoal,RUBBER);
    }else if(group==6){
        if(id==0)oval(seat+.103*Y,vec3(.378,.083,.231),-.057,hide,LEATHER);
        if(id==1)oval(seat+.065*Y,vec3(.355,.067,.189),-.01,charcoal,LEATHER);
        if(id==2)oval(seat+vec3(.199,.104,0),vec3(.189,.048,.097),.023,hide,LEATHER);
        if(id==3)oval(vec3(1.047,1.697,0),vec3(.145,.114,.113),.0,red,ENAMEL);
        if(id==4)oval(vec3(1.116,1.697,0),vec3(.066,.107,.109),.0,chrome,CHROME);
        if(id==5)oval(vec3(1.159,1.697,0),vec3(.041,.088,.088),.0,vec3(.965,.765,.304),BEAM);
        if(id==6)oval(vec3(.753,1.978,.349),vec3(.079,.078,.077),.0,gold,GOLD);
        if(id==7)oval(vec3(.753,1.952,.349),vec3(.084,.027,.081),.0,charcoal,CHROME);
        if(id==8)oval(vec3(.753,2.05,.349),vec3(.018),0.,chrome,CHROME);
        if(id==9)oval(steer,vec3(.087,.044,.081),.35,gold,GOLD);
        if(id==10)oval(fork,vec3(.094,.067,.12),.35,chrome,CHROME);
        if(id==11)oval(vec3(-1.984,.868,0),vec3(.061,.085,.062),.25,red2,GLASS);
        if(id==12)oval(drive,vec3(.103,.103,.122),.0,red,ENAMEL);
        if(id==13)oval(mix(drive,seat,.857),vec3(.065,.024,.064),.37,gold,GOLD);
    }else if(group==7){
        vec3 c=(id<3?drive:hub(0))+Z*.168;
        float rr=id<3?ring:cog;int i=id%3;
        if(i==0)arc(c,rr-.015,vec2(.019,.013),crank(),crank()+TAU,gold,GOLD);
        else if(i==1)arc(c,rr-.043,vec2(.011,.009),0.,TAU,chrome,CHROME);
        else arc(c,.057,vec2(.026,.021),0.,TAU,chrome,CHROME);
    }else if(group==8){
        float a=float(id/2)/112.;
        vec3 p=chain(a)+Z*.168,q=chain(a+1./112.)+Z*.168;
        if(id%2==0)rod(p-.019*Z,p+.019*Z,.012,tyre,CHROME);
        else rod(p+.017*Z,q+.017*Z,.0106,(id/2)%2==0?chrome:vec3(.24,.225,.194),CHROME);
    }else if(group==9){
        int i=id/2;
        vec3 p=pedal(s),d=drive+.223*s*Z,shaft=p-.101*s*Z;float a=pitchFoot(s);
        if(i==0)lineTube(d,shaft,Z,.037,.024,chrome,CHROME);
        if(i==1)rod(p-.11*s*Z,p+.096*s*Z,.023,tyre,CHROME);
        if(i==2||i==3)rod(p+spin(X*.082*(i==2?1.:-1.),a)-Z*.084,p+spin(X*.082*(i==2?1.:-1.),a)+Z*.084,.021,charcoal,RUBBER);
        if(i==4||i==5)rod(p+Z*.088*(i==4?1.:-1.)-spin(X*.082,a),p+Z*.088*(i==4?1.:-1.)+spin(X*.082,a),.018,gold,GOLD);
        if(i==6)rod(d-.11*s*Z,d+.018*s*Z,.047,chrome,CHROME);
        if(i==7)rod(shaft-.016*s*Z,shaft+.02*s*Z,.029,chrome,CHROME);
        if(i>7&&id<22){
            vec3 c=drive+Z*.165;
            float a=crank()+float(id-16)*TAU/6.;
            arch(c+.041*spin(X,a),c+.105*spin(X,a+.23),c+.14*spin(X,a+.31),c+.231*spin(X,a+.19),Z,vec2(.019,.011),chrome,CHROME);
        }
        if(id>=22&&id<28){
            vec3 c=hub(0)+Z*.164;
            float a=wheel()+float(id-22)*TAU/6.;
            rod(c+.034*spin(X,a),c+.142*spin(X,a),.011,chrome,CHROME);
        }
        if(id==28||id==29)rod(vec3(.69,1.929,.401*s),vec3(.672,1.929,.404*s),.046,gold,GOLD);
        if(id==30||id==31)rod(vec3(.524,1.847,.453*s),vec3(.72,1.886,.39*s),.014,chrome,CHROME);
        if(id>=32){
            vec3 c=hub((id-32)/2);float a=wheel()-.86;
            rod(c+.476*spin(X,a)+Z*s*.003,c+.536*spin(X,a)+Z*s*.003,.007,gold,GOLD);
        }
    }else if(group==10){
        if(id<4)oval(hub(id/2)+Z*.164*s,vec3(.036,.036,.017),wheel(),chrome,CHROME);
        else if(id<6)oval(pedal(s)+Z*.099*s,vec3(.021),0.,gold,GOLD);
        else if(id<8)oval(drive+Z*.239*s,vec3(.042,.042,.022),.0,gold,GOLD);
        else if(id<10)oval(vec3(.431,1.917,.461*s),vec3(.016,.045,.045),.0,hide,LEATHER);
        else if(id<12)oval(vec3(.825,1.838,.03*s),vec3(.058,.053,.042),0.,chrome,CHROME);
        else if(id<14)oval(pedal(s)-Z*.101*s,vec3(.032),0.,chrome,CHROME);
        else oval(vec3(-1.985,.902,.021*s),vec3(.038,.057,.042),.12,vec3(.622,.004,.009),GLASS);
    }else if(group==11){
        if(id<4){
            int i=id/2;
            float a=wheel()+.16+float(i*4+2)*TAU/9.;
            vec3 c=hub(i);
            vec3 p=c+spin(X*.069,a-.566)+Z*.071;
            vec3 q=c+spin(X*.531,a)+Z*.011;
            vec3 d=q-p;
            vec3 center=mix(p,q,.736);
            if(id%2==0)oval(center,vec3(.036,.061,.012),atan(d.y,d.x),chrome,CHROME);
            else oval(center+Z*.009,vec3(.027,.052,.009),atan(d.y,d.x),vec3(.947,.416,.045),GOLD);
        }else if(id<8){
            vec3 c=seat+vec3(-.057-.119*float((id-4)/2),.097,.213*s);
            oval(c,vec3(.012),.0,gold,GOLD);
        }else{
            vec3 pivot=id<10?hub(0):hub(1);
            float a=id<10?(id==8?.19:3.61):(id==10?.76:2.873);
            oval(pivot+spin(.721*X,a),vec3(.018,.013,.074),a,red,ENAMEL);
        }
    }
}
