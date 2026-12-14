// The sitter. The face, throat and webbing have separate lofts, so the
// pouch can wobble under the jaw and the toes can cup over the pedals.
vec3 ankle(float s){return pedal(s)+spin(vec3(-.133,.139,0),pitchFoot(s));}
vec3 hip(float s){return bodyPoint(vec3(.353,-.145,.295*s));}
vec3 hock(float s){
    vec3 a=hip(s),b=ankle(s);
    float d=length(b-a);
    vec3 n=(b-a)/d;float u=(d*d+.86*.86-.821*.821)/(2.*d);
    vec3 bend=normalize(cross(n,Z));
    return a+n*u+bend*sqrt(max(.007,.86*.86-u*u));
}
vec3 yellow=vec3(1.,.515,.052);
vec3 footCol=vec3(1.,.321,.041);
vec3 webPos(float u,float q,float s){
    float a=pitchFoot(s),spread=mix(.04,.198,smoothstep(0.,1.,u));
    float ang=q*3.,w=abs(sin(PI*ang));
    float l=.403-.075*q*q-.048*w;
    vec3 p=vec3(-.139+l*u,.049+.086*sq(1.-u)-.026*ease(.56,1.,u)+.019*w*sin(PI*u)+.012*q*q,spread*q);
    return pedal(s)+spin(roll(p,s*(.194+.057*s*cos(crank()))),a);
}
vec3 form(float u,float v){
    float a=v*TAU,c=cos(a),s=sin(a);
    float open=openBill();
    if(group==0){
        if(id==0)return torso(u,v);
        float b=PI*(u-.5);
        vec3 p=vec3(sin(b)*.439,cos(b)*c*.363,cos(b)*s*.338);
        p.y+=.017*p.x-.026*p.x*p.x;
        return headPoint(p);
    }
    if(group==1){
        float x=.007+1.799*u;
        float cap=sqrt(max(0.,1.-sq(max(0.,(u-.962)/.038))));
        float base=sqrt(max(.0001,1.-sq(max(0.,(.134-u)/.134))));
        float w=(.281-.245*pow(u,.85))*cap*base;
        float rim=-.032-.05*sin(PI*u)+.027*exp(-sq((u-.139)/.119));
        float endHook=ease(.936,1.,u);
        float y=rim-.121*endHook;
        if(id==0){
            float crown=(.193-.147*u+.038*ease(.905,.952,u))*cap*base;
            y+=c*(c<0.?.023:crown);
            y+=.017*pow(max(c,0.),12.)*(1.-endHook);
            float nd=length(vec2((u-.247)*36.,(abs(s)-.749)*14.));
            y-=.009*(1.-ease(.51,1.02,nd))*max(.0,c);
            return headPoint(vec3(x,y,w*s));
        }
        if(id==1){
            float stretch=1.+.047*sin(2.*crank()-.74)+.195*pulse(3.58,.165)-.105*pulse(3.745,.14)+.055*pulse(4.,.18);
            float deep=(.047+.441*pow(max(.0,sin(PI*pow(u,.593))),.86)*(1.-.605*u))*cap*stretch;
            float ry=rim-.036-open*1.6*u-.044*endHook;
            if(c<0.)ry+=c*deep*(1.+.028*sin(19.*a+u*.44)*sin(PI*u));
            else ry+=.017*c;
            return headPoint(vec3(x-.158*sq(1.-u),ry,(w*1.02+.039*sq(1.-u))*(1.+.219*max(-c,0.))*s));
        }
        if(id==2){
            return headPoint(vec3(x,y-.024-.773*u*open+(.018+.813*u*open)*c,w*.978*s));
        }
        float signZ=id==3?1.:-1.;
        float taper=ease(.068,.157,u)*(1.-ease(.96,1.,u));
        return headPoint(vec3(x-.07*sq(1.-u),rim-.045-open*1.6*u-.052*endHook+.016*c*taper,(w*1.023+.037*sq(1.-u)+.013*s*taper)*signZ));
    }
    if(group==4){
        float k=float(id/2);
        float q=2.*v-1.;
        if(k==0.)return webPos(u,q,side);
        if(k<=4.){
            q=-1.+(k-1.)*(2./3.);
            vec3 p=webPos(u,q,side);
            float thick=.017+.009*(1.-u)-.011*ease(.93,1.,u);
            return p+thick*(Y*c+Z*s);
        }
        q=-1.+(k-5.)*(2./3.);
        vec3 end=webPos(1.,q,side);
        return end+spin(vec3(.027*u,-.002+.009*sin(u*3.)+.009*c*(1.-u),.011*s*(1.-u)),pitchFoot(side));
    }
    return vec3(0);
}
void faceOval(vec3 p,vec3 r,float a,vec3 col,int m){
    vec3 d=sphere();
    point(headPoint(p+spin(d*r,a)),headDir(spin(d/r,a)),col,m);
}
void main(){
    start();
    float u=uv.x,v=uv.y;
    float s=side;
    if(group==0||group==1||group==4){
        vec3 p=form(u,v);
        float h=.00061;
        vec3 a=form(min(.99997,u+h),v)-form(max(.00003,u-h),v);
        vec3 b=form(clamp(u,.00018,.99982),v+h)-form(clamp(u,.00018,.99982),v-h);
        vec3 n=normalize(cross(a,b));
        vec3 color=white;int m=FLUFF;
        if(group==0){
            color=mix(white,vec3(1.,.851,.615),.093+.11*smoothstep(3.33,3.82,p.y));
            local.z=1.-.106*ease(2.8,3.2,p.y)*(1.-ease(3.2,3.42,p.y));
        }else if(group==1){
            m=KERATIN;color=mix(vec3(.992,.358,.024),vec3(1.,.205,.018),u);
            if(id==0){
                color=mix(color,vec3(1.0,.566,.042),.82*pow(max(.0,cos(v*TAU)),2.));
                color=mix(color,vec3(.781,.041,.026),ease(.912,.975,u));
            }
            if(id==1){
                float c=cos(v*TAU),s=sin(v*TAU);
                vec3 shell=headDir(normalize(vec3(.41*(u-.24)+.34*ease(.92,1.,u),c*.78,s)));
                n=normalize(mix(-n,shell,.702));
                m=POUCH;color=mix(vec3(1.13,.294,.048),vec3(1.19,.561,.101),u);
                color=mix(color,vec3(1.23,.579,.146),sq(cos(TAU*v))*.77);
            }
            if(id==2)color=mix(vec3(.124,.012,.018),vec3(.639,.071,.027),ease(.894,.998,u));
            if(id>2)color=vec3(.936,.203,.022);
        }else {
            color=id>9?vec3(.295,.1,.018):id<2?orange:vec3(1.,.477,.089);m=WEB;
        }
        point(p,n,color,m);
    }else if(group==2){
        int k=id/2;
        vec3 d=sphere();
        float alert=1.+.101*pulse(2.993,.157)+.069*pulse(3.514,.173);
        float e=eyeOpen();
        float seq=gate(.53,.83,1.27,1.68,time)+.87*pulse(3.02,.126);
        vec3 pupil=vec3(.023-.042*seq,-.016-.021*seq+.011*boast(),0.);
        vec3 eye=vec3(.139,.095,.296*s);
        vec3 rad=vec3(1);vec3 col=white;int m=GLASS;
        vec3 offset=vec3(0);
        if(k==0){
            faceOval(vec3(.142,.087,.207*s),vec3(.208,.187,.104),-.083,vec3(.967,.607,.208),KERATIN);return;
        }
        if(k==1){rad=vec3(.144,.119+.029*e,.048);col=mix(vec3(.914,.735,.471),vec3(.099,.304,.306),e);m=KERATIN;}
        if(k==2){rad=vec3(.125,.131*e,.07);col=vec3(.029,.02,.021);m=KERATIN;}
        if(k==3){rad=vec3(.116,.115*e,.063);offset.z=.016;col=vec3(1.,.922,.746);}
        if(k==4){rad=vec3(.082,.085*e,.047);offset=pupil+Z*.048;col=vec3(.043,.313,.347);m=IRIS;}
        if(k==5){rad=vec3(.059,.062*e,.033);offset=pupil+Z*.072;col=vec3(.003,.007,.012);}
        if(k==6){rad=vec3(.019,.019*e,.009);offset=pupil+vec3(-.023,.027,.102);col=vec3(1.);m=SHINE;}
        if(k==7){rad=vec3(.008,.008*e,.005);offset=pupil+vec3(.034,-.023,.098);col=vec3(.569,.912,1.);m=SHINE;}
        if(k==8){
            float raise=.026*boast()+.056*pulse(3.114,.19);
            float ax=-.115-.227*boast()+.25*pulse(3.1,.235);
            faceOval(vec3(.133,.224+raise,s*.256),vec3(.132,.032,.058),ax,vec3(.817,.515,.235),FLUFF);return;
        }
        if(k>1&&e<.441){
            col=mix(vec3(.026,.016,.011),col,ease(.17,.441,e));
            m=KERATIN;
        }
        offset.y*=e;offset.z*=.566+.434*e;
        vec3 along=normalize(vec3(.94,0,-.359*s)),outward=vec3(.359,.249,.918*s);
        mat3 basis=mat3(along,normalize(cross(outward,along))*s,normalize(outward));
        point(headPoint(eye+basis*((offset+rad*d)*alert)),headDir(basis*(d/rad)),col,m);
    }else if(group==3){
        int k=id/2;
        vec3 a=hip(s),b=hock(s),c=ankle(s);
        if(k==0)lineTube(a,b,Z,.118,.061,vec3(.897,.231,.055),WEB);
        if(k==1)lineTube(b,c,Z,.057,.048,vec3(.966,.297,.045),WEB);
        if(k==2)oval(b,vec3(.072,.073,.061),0.,vec3(.896,.247,.037),WEB);
        if(k==3)oval(c,vec3(.073,.061,.06),-.12,footCol,WEB);
        if(k==4)oval(mix(a,b,.064),vec3(.24,.26,.188),-.22,white,FLUFF);
        if(k==5)oval(mix(a,b,.239),vec3(.168,.216,.144),-atan(a.x-b.x,a.y-b.y),white,FLUFF);
        if(k==6)oval(pedal(s)+spin(vec3(-.09,.089,0),pitchFoot(s)),vec3(.104,.05,.079),pitchFoot(s)-.34,footCol,WEB);
        }
    else if(group==5){
        float f=1.-eyeOpen();
        if(f<.271)return;
        vec3 eye=vec3(.139,.095,.296*s);
        vec3 along=normalize(vec3(.94,0,-.359*s)),outward=vec3(.359,.249,.918*s);
        mat3 basis=mat3(along,normalize(cross(outward,along))*s,normalize(outward));
        float x=u*2.-1.,d=sqrt(max(.001,1.-x*x));
        vec3 dir=vec3(0.,cos(v*TAU),sin(v*TAU));
        vec3 arc=vec3(x*.124,.011-.023*d,.026+.053*d);
        vec3 p=arc+.0125*ease(.271,.912,f)*d*dir;
        point(headPoint(eye+basis*p),headDir(basis*dir),vec3(.038,.021,.016),KERATIN);
    }else if(group==6){
        vec3 root=hip(s),end=hock(s);
        vec3 axis=normalize(end-root),across=normalize(cross(axis,Z));
        float r=hash(ident*14.325);
        float a=TAU*(float(id/2)+.269*r)/16.;
        vec3 outN=normalize(cos(a)*across+sin(a)*Z),wing=cross(axis,outN);
        float length=.429+.053*r;
        vec3 center=mix(root,end,.065+length*u);
        float profile=.207-.091*pow(u,1.46);
        float f=v*TAU;
        float edge=cos(f),scale=pow(max(.0,sin(PI*u)),.674);
        vec3 p=center+outN*(profile+.027*sin(f)*scale)+wing*.062*scale*edge;
        vec3 n=normalize(outN+wing*edge*.523+axis*.17);
        local.z=.924+.076*ease(.0,.713,u);
        local.w=edge;
        ident=.363;
        point(p,n,mix(vec3(.803,.823,.786),white,r),DOWN);
    }
}
